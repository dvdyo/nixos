# Shared helpers for power-* scripts.

notify_err() {
    notify-send -u critical "Power menu" "$1" || true
}

confirm() {
    local label="$1"
    local ans
    local -a confirm_menu=(fuzzel --dmenu --lines=2 --width=30)
    ans=$(printf 'No\nYes\n' | "${confirm_menu[@]}" --prompt "$label? ") || return 1
    [ "$ans" = "Yes" ]
}
