# Shared helpers for nh-search-* scripts.
# Concatenated into each script by package.nix via builtins.readFile.

nh_search_prompt() {
    fuzzel --dmenu --lines 0 --width 50 --placeholder "$1"
}

nh_search_pick() {
    fuzzel --dmenu --width 75 --with-nth 2 --placeholder "$1"
}

nh_search_pick_action() {
    fuzzel --dmenu --placeholder "$1"
}

nh_search_notify() {
    notify-send -- "nh search" "$1" || true
}

nh_search_notify_transient() {
    notify-send -t 2000 -- "nh search" "$1" || true
}

nh_search_urlencode() {
    jq -rn --arg q "$1" '$q | @uri'
}
