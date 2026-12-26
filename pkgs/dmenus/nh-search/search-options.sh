LIMIT="${NH_SEARCH_FUZZEL_LIMIT:-40}"

query=$(nh_search_prompt "Search NixOS options...") || exit 0
[ -z "$query" ] && exit 0

nh_search_notify_transient "Searching NixOS options for '$query'..."

rc=0
results=$(nh search options --json --limit "$LIMIT" --scope=nixpkgs -- "$query" 2>/dev/null) || rc=$?
if [ "$rc" -ne 0 ]; then
    nh_search_notify "Search failed (nh exited $rc; check network or nh)"
    exit 1
fi

if ! count=$(jq -r '[(.results // [])[] | select(.type == "option")] | length' <<<"$results" 2>/dev/null) || [[ ! "$count" =~ ^[0-9]+$ ]]; then
    nh_search_notify "Failed to parse nh search results"
    exit 1
fi
if [ "$count" -eq 0 ]; then
    nh_search_notify "No NixOS options for '$query'"
    exit 0
fi

if ! formatted=$(
    # shellcheck disable=SC2016
    jq -r '
        (.results // [])[]
        | select(.type == "option")
        | ((.option_name // "") | tostring | gsub("[\t\r\n]+"; " ")) as $name
        | select($name != "")
        | ((.option_type // "unknown") | tostring | gsub("[\t\r\n]+"; " ")) as $type
        | (
            (.option_description // "")
            | tostring
            | gsub("<[^>]*>"; " ")
            | gsub("&lt;"; "<")
            | gsub("&gt;"; ">")
            | gsub("&quot;"; "\"")
            | gsub("&#39;"; "\u0027")
            | gsub("&amp;"; "&")
            | gsub("[\t\r\n]+"; " ")
            | gsub(" +"; " ")
            | ltrimstr(" ") | rtrimstr(" ")
            | if . == "" then "no description" else . end
          ) as $desc
        | "\($name)\t\($name) (\($type)) — \($desc)"
    ' <<<"$results" 2>/dev/null
); then
    nh_search_notify "Failed to format option results"
    exit 1
fi
if [ -z "$formatted" ]; then
    nh_search_notify "No NixOS options for '$query'"
    exit 0
fi

selection=$(nh_search_pick "Select option..." <<<"$formatted") || exit 0
[ -z "$selection" ] && exit 0
opt="${selection%%"$TAB"*}"

action=$(
    printf '%s\t%s\n' \
        "copy-name" "Copy option name ($opt)" \
        "copy-skeleton" "Copy '$opt = ;' skeleton" \
        "open-web" "Open on search.nixos.org" \
        | nh_search_pick_action "Action for $opt..."
) || exit 0

[ -z "$action" ] && exit 0
action_key="${action%%"$TAB"*}"

case "$action_key" in
    copy-name)
        printf '%s' "$opt" | wl-copy
        nh_search_notify "Copied '$opt'"
        ;;
    copy-skeleton)
        printf '%s = ;' "$opt" | wl-copy
        nh_search_notify "Copied '$opt = ;'"
        ;;
    open-web)
        encoded=$(nh_search_urlencode "$opt")
        nh_search_open_url "https://search.nixos.org/options?query=$encoded"
        ;;
esac
