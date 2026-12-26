TAB=$'\t'

nh_search_prompt() {
    fuzzel --dmenu --lines 0 --width 50 --placeholder "$1" </dev/null
}

nh_search_pick() {
    fuzzel --dmenu --width 75 --with-nth 2 --placeholder "$1"
}

nh_search_pick_action() {
    fuzzel --dmenu --with-nth 2 --placeholder "$1"
}

nh_search_escape_pango() {
    local s="$1"
    s=${s//&/'&amp;'}
    s=${s//</'&lt;'}
    s=${s//>/'&gt;'}
    printf '%s' "$s"
}

nh_search_notify() {
    notify-send -- "nh search" "$(nh_search_escape_pango "$1")" || true
}

nh_search_notify_transient() {
    notify-send -t 2000 -- "nh search" "$(nh_search_escape_pango "$1")" || true
}

nh_search_urlencode() {
    jq -rn --arg q "$1" '$q | @uri'
}

nh_search_open_url() {
    local url="$1"
    local -a browser_cmd=()
    if [ -n "${BROWSER:-}" ]; then
        read -r -a browser_cmd <<<"$BROWSER" || true
    fi
    if [ "${#browser_cmd[@]}" -eq 0 ]; then
        browser_cmd=(xdg-open)
    fi
    "${browser_cmd[@]}" "$url" </dev/null >/dev/null 2>&1 &
}
