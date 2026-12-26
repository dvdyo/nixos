LIMIT="${NH_SEARCH_FUZZEL_LIMIT:-40}"
TERMINAL="${NH_SEARCH_TERMINAL:-footclient}"

launch_terminal() {
    local hold="$1"
    shift
    local -a hold_args=()
    if [ "$hold" = "true" ]; then
        hold_args=(--hold)
    fi

    if [ "$TERMINAL" = "footclient" ]; then
        if footclient --no-wait "${hold_args[@]}" -e "$@" </dev/null >/dev/null 2>&1; then
            return 0
        fi
        foot "${hold_args[@]}" -e "$@" </dev/null >/dev/null 2>&1 &
        return 0
    fi

    if ! command -v "$TERMINAL" >/dev/null 2>&1; then
        nh_search_notify "Terminal not found: $TERMINAL"
        exit 1
    fi

    if [ "$TERMINAL" = "foot" ]; then
        foot "${hold_args[@]}" -e "$@" </dev/null >/dev/null 2>&1 &
    elif [ "$hold" = "true" ]; then
        # shellcheck disable=SC2016
        "$TERMINAL" -e sh -c '"$@"; printf "\n[press Enter to close]"; read -r _' _ "$@" </dev/null >/dev/null 2>&1 &
    else
        "$TERMINAL" -e "$@" </dev/null >/dev/null 2>&1 &
    fi
}

query=$(nh_search_prompt "Search nixpkgs...") || exit 0
[ -z "$query" ] && exit 0

nh_search_notify_transient "Searching nixpkgs for '$query'..."

rc=0
results=$(nh search packages --json --limit "$LIMIT" -- "$query" 2>/dev/null) || rc=$?
if [ "$rc" -ne 0 ]; then
    nh_search_notify "Search failed (nh exited $rc; check network or nh)"
    exit 1
fi

if ! count=$(jq -r '(.results // []) | length' <<<"$results" 2>/dev/null) || [[ ! "$count" =~ ^[0-9]+$ ]]; then
    nh_search_notify "Failed to parse nh search results"
    exit 1
fi
if [ "$count" -eq 0 ]; then
    nh_search_notify "No results for '$query'"
    exit 0
fi

if ! formatted=$(
    # shellcheck disable=SC2016
    jq -r '
        (.results // [])[]
        | ((.package_attr_name // "") | tostring | gsub("[\t\r\n]+"; " ")) as $attr
        | select($attr != "")
        | ((.package_pname // .package_attr_name // "unknown") | tostring | gsub("[\t\r\n]+"; " ")) as $pname
        | ((.package_pversion // "") | tostring | gsub("[\t\r\n]+"; " ")) as $pver
        | (if $pver != "" then " (\($pver))" else "" end) as $ver
        | (
            (.package_description // "")
            | tostring
            | gsub("[\t\r\n]+"; " ")
            | gsub(" +"; " ")
            | ltrimstr(" ") | rtrimstr(" ")
            | if . == "" then "no description" else . end
          ) as $desc
        | "\($attr)\t\($pname)\($ver) — \($desc)"
    ' <<<"$results" 2>/dev/null
); then
    nh_search_notify "Failed to format package results"
    exit 1
fi
if [ -z "$formatted" ]; then
    nh_search_notify "No results for '$query'"
    exit 0
fi

selection=$(nh_search_pick "Select package..." <<<"$formatted") || exit 0
[ -z "$selection" ] && exit 0
attr="${selection%%"$TAB"*}"

action=$(
    printf '%s\t%s\n' \
        "copy-attr" "Copy attribute name ($attr)" \
        "copy-flake" "Copy nixpkgs#$attr" \
        "nix-shell" "nix shell nixpkgs#$attr (open terminal)" \
        "nix-run" "nix run nixpkgs#$attr (open terminal)" \
        "open-web" "Open on search.nixos.org" \
        | nh_search_pick_action "Action for $attr..."
) || exit 0

[ -z "$action" ] && exit 0
action_key="${action%%"$TAB"*}"

case "$action_key" in
    copy-attr)
        printf '%s' "$attr" | wl-copy
        nh_search_notify "Copied '$attr'"
        ;;
    copy-flake)
        printf 'nixpkgs#%s' "$attr" | wl-copy
        nh_search_notify "Copied 'nixpkgs#$attr'"
        ;;
    nix-shell)
        launch_terminal false nix shell "nixpkgs#$attr"
        ;;
    nix-run)
        launch_terminal true nix run "nixpkgs#$attr"
        ;;
    open-web)
        encoded=$(nh_search_urlencode "$attr")
        nh_search_open_url "https://search.nixos.org/packages?query=$encoded"
        ;;
esac
