DB="${KEEPASS_DB:-${DEFAULT_DB:-$HOME/.local/share/PasswordDB/Passwords.kdbx}}"
PW_MENU=(fuzzel --dmenu --lines=0 --width=70)
LIST_MENU=(fuzzel --dmenu --width=50)
ACTION_MENU=(fuzzel --dmenu --lines=6 --width=50)
TAB=$'\t'

escape_pango() {
    local s="$1"
    s=${s//&/'&amp;'}
    s=${s//</'&lt;'}
    s=${s//>/'&gt;'}
    printf '%s' "$s"
}

notify_info() {
    notify-send -h int:transient:1 -- "KeePass Menu" "$(escape_pango "$1")" || true
}

notify_err() {
    notify-send -u critical -- "KeePass Menu" "$(escape_pango "$1")" || true
}

cleanup() {
    unset -v password secret user totp entries
    if [ -n "${errfile:-}" ]; then
        rm -f "$errfile"
    fi
}
trap cleanup EXIT

fetch_user() {
    if ! user=$(printf '%s\n' "$password" | keepassxc-cli show -s -q -a UserName -- "$DB" "$entry" 2>"$errfile"); then
        notify_err "Failed to retrieve username for '$entry': $(<"$errfile")"
        exit 1
    fi
    if [ -z "$user" ]; then
        notify_err "Entry '$entry' has no username"
        exit 1
    fi
}

fetch_secret() {
    if ! secret=$(printf '%s\n' "$password" | keepassxc-cli show -s -q -a Password -- "$DB" "$entry" 2>"$errfile"); then
        notify_err "Failed to retrieve password for '$entry': $(<"$errfile")"
        exit 1
    fi
    if [ -z "$secret" ]; then
        notify_err "Entry '$entry' has no password"
        exit 1
    fi
}

fetch_totp() {
    local err_msg=""
    if ! totp=$(printf '%s\n' "$password" | keepassxc-cli show -q -t -- "$DB" "$entry" 2>"$errfile"); then
        err_msg=$(<"$errfile")
        if [ -n "$err_msg" ]; then
            notify_err "Failed to retrieve TOTP for '$entry': $err_msg"
        else
            notify_err "Entry '$entry' has no TOTP configured"
        fi
        exit 1
    fi
    totp=$(printf '%s\n' "$totp" | awk '
        /^Notes:/ { in_notes = 1 }
        !in_notes && !found && /^TOTP:[[:space:]]*/ {
            sub(/^TOTP:[[:space:]]*/, "")
            sub(/[[:space:]]+$/, "")
            if ($0 != "") {
                code = $0
                found = 1
            }
            next
        }
        /^[[:space:]]*$/ { next }
        {
            nonempty++
            line = $0
        }
        END {
            if (found) {
                print code
            } else if (nonempty == 1 && line ~ /^[[:space:]]*[[:alnum:]]+[[:space:]]*$/) {
                gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
                print line
            }
        }
    ')
    if [ -z "$totp" ]; then
        notify_err "Entry '$entry' has no TOTP configured"
        exit 1
    fi
}

get_focused_window() {
    local json
    command -v niri >/dev/null 2>&1 || return 1
    json=$(niri msg -j focused-window 2>/dev/null) || return 1
    # shellcheck disable=SC2016
    jq -er '
        select(type == "object" and .id != null)
        | (.id | tostring) as $id
        | ((.app_id // "") | tostring | gsub("[\t\r\n]+"; " ")) as $app
        | ((.title // "") | tostring | gsub("[\t\r\n]+"; " ")) as $title
        | (if $app != "" and $title != "" then "\($app) - \($title)"
           elif $app != "" then $app
           else $title end) as $raw
        | (if ($raw | length) > 48 then ($raw[0:45] + "...") else $raw end) as $label
        | "\($id)\t\($label)"
    ' <<<"$json" 2>/dev/null
}

verify_focus() {
    local current current_id
    if [ -z "$target_id" ]; then
        notify_err "No focused Niri window detected; refused to type (use Copy instead)"
        exit 1
    fi
    current=$(get_focused_window || true)
    current_id="${current%%"$TAB"*}"
    if [ "$current_id" != "$target_id" ]; then
        notify_err "Focused window changed; aborted typing"
        exit 1
    fi
}

check_typeable() {
    local text="$1" label="$2"
    if [[ "$text" == *$'\n'* || "$text" == *$'\r'* ]]; then
        notify_err "Refused to type $label containing newline (use Copy instead)"
        exit 1
    fi
}

type_text() {
    check_typeable "$1" "$2"
    if ! printf '%s' "$1" | wtype -d 12 -; then
        notify_err "wtype failed to type $2"
        exit 1
    fi
}

copy_sensitive() {
    local val="$1" label="$2" timeout="$3"
    local val_hash

    if ! printf '%s' "$val" | wl-copy --sensitive; then
        notify_err "wl-copy --sensitive failed; refused to copy $label"
        exit 1
    fi

    val_hash=$(printf '%s' "$val" | sha256sum)
    notify_info "Copied $label for $entry (clears in ${timeout}s)"
    unset -v val password entries user secret totp
    (
        sleep "$timeout"
        local current_hash
        if current_hash=$(wl-paste --no-newline 2>/dev/null | sha256sum) && [[ "$current_hash" == "$val_hash" ]]; then
            wl-copy --clear || true
        fi
    ) </dev/null >/dev/null 2>&1 &
}

if [ ! -f "$DB" ] || [ ! -r "$DB" ]; then
    notify_err "Database not found or unreadable: $DB"
    exit 1
fi

target_info=$(get_focused_window || true)
target_id="${target_info%%"$TAB"*}"
target_label=""
if [ -n "$target_id" ]; then
    target_label="${target_info#*"$TAB"}"
fi

errfile=$(mktemp)
password=""
entries=""
user=""
secret=""
totp=""

attempt=1
while [ "$attempt" -le "$MAX_ATTEMPTS" ]; do
    if ! password=$("${PW_MENU[@]}" --password --prompt "Master password ($attempt/$MAX_ATTEMPTS): " < /dev/null); then
        exit 0
    fi
    if [ -z "$password" ]; then
        exit 0
    fi

    if entries=$(printf '%s\n' "$password" | keepassxc-cli ls -q -R -f -- "$DB" 2>"$errfile"); then
        break
    fi

    if [ "$attempt" -eq "$MAX_ATTEMPTS" ]; then
        notify_err "Failed to unlock database after $MAX_ATTEMPTS attempts: $(<"$errfile")"
        exit 1
    fi
    attempt=$((attempt + 1))
done

entries=$(printf '%s\n' "$entries" | grep -Ev '(^$|/$|^Recycle Bin/|/Recycle Bin/)' || true)

if [ -z "$entries" ]; then
    notify_err "Database opened but no entries found"
    exit 1
fi

if ! entry=$(printf '%s\n' "$entries" | "${LIST_MENU[@]}" --prompt "Entry: "); then
    exit 0
fi
if [ -z "$entry" ]; then
    exit 0
fi

action_prompt="$entry${target_label:+ -> [$target_label]}: "
if ! action=$(
    printf '%s\n' \
        "Autotype (user + pass)" \
        "Type password" \
        "Type username" \
        "Type TOTP" \
        "Copy password (15s)" \
        "Copy TOTP (30s)" |
        "${ACTION_MENU[@]}" --prompt "$action_prompt"
); then
    exit 0
fi
if [ -z "$action" ]; then
    exit 0
fi

case "$action" in
    "Autotype (user + pass)")
        fetch_user
        fetch_secret
        check_typeable "$user" "username"
        check_typeable "$secret" "password"
        sleep 0.3
        verify_focus
        type_text "$user" "username"
        if ! wtype -k Tab; then
            notify_err "wtype failed to press Tab"
            exit 1
        fi
        sleep 0.05
        verify_focus
        type_text "$secret" "password"
        ;;
    "Type password")
        fetch_secret
        check_typeable "$secret" "password"
        sleep 0.3
        verify_focus
        type_text "$secret" "password"
        ;;
    "Type username")
        fetch_user
        check_typeable "$user" "username"
        sleep 0.3
        verify_focus
        type_text "$user" "username"
        ;;
    "Type TOTP")
        fetch_totp
        check_typeable "$totp" "TOTP"
        sleep 0.3
        verify_focus
        type_text "$totp" "TOTP"
        ;;
    "Copy password (15s)")
        fetch_secret
        copy_sensitive "$secret" "password" 15
        ;;
    "Copy TOTP (30s)")
        fetch_totp
        copy_sensitive "$totp" "TOTP" 30
        ;;
    *)
        notify_err "Unknown action: $action"
        exit 1
        ;;
esac
