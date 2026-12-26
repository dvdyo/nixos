MENU=(fuzzel --dmenu --with-nth 2)
APP_NAME="Tailscale Menu"
TAB=$'\t'
ERR_FILE=""
STATUS_JSON=""

JQ_HELPERS='
def clean: gsub("[\t\r\n]+"; " ");
def primary_ip:
  (map(strings | select(contains(":") | not)) | .[0])
  // (map(strings) | .[0])
  // "";
def peer_dns: (.DNSName // "") | sub("\\.$"; "");
def peer_ip: (.TailscaleIPs // []) | primary_ip | clean;
def peer_label:
  (if (.HostName // "") != "" then .HostName
   elif peer_dns != "" then peer_dns
   else "" end) | clean;
def peer_sort_name:
  (if (.HostName // "") != "" then .HostName else (.DNSName // "") end) | ascii_downcase;
'

cleanup() {
    if [ -n "${ERR_FILE:-}" ]; then
        rm -f "$ERR_FILE"
    fi
}
trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

escape_pango() {
    local s="$1"
    s=${s//&/'&amp;'}
    s=${s//</'&lt;'}
    s=${s//>/'&gt;'}
    printf '%s' "$s"
}

notify_err() {
    notify-send -a "$APP_NAME" -u critical -- "Tailscale" "$(escape_pango "$1")" || true
}

notify_ok() {
    notify-send -a "$APP_NAME" -- "Tailscale" "$(escape_pango "$1")" || true
}

notify_sensitive() {
    notify-send -a "$APP_NAME" -h int:transient:1 -- "Tailscale" "$(escape_pango "$1")" || true
}

copy_to_clipboard() {
    printf '%s' "$1" | wl-copy
}

copy_sensitive_to_clipboard() {
    local val="$1" timeout="${2:-60}"
    local val_hash
    if ! printf '%s' "$val" | wl-copy --sensitive; then
        return 1
    fi
    val_hash=$(printf '%s' "$val" | sha256sum)
    unset -v val
    (
        sleep "$timeout"
        local current_hash
        if current_hash=$(wl-paste --no-newline 2>/dev/null | sha256sum) && [[ "$current_hash" == "$val_hash" ]]; then
            wl-copy --clear || true
        fi
    ) </dev/null >/dev/null 2>&1 &
}

run_ts() {
    local out rc=0
    out=$(tailscale "$@" 2>&1) || rc=$?

    if [ "$rc" -ne 0 ]; then
        case "${out,,}" in
            *"access denied"*|*"--operator"*|*"must be run as root"*|*"permission denied"*)
                local pkexec_bin=""
                if [ -x /run/wrappers/bin/pkexec ]; then
                    pkexec_bin="/run/wrappers/bin/pkexec"
                elif command -v pkexec >/dev/null 2>&1; then
                    pkexec_bin="pkexec"
                fi

                if [ -n "$pkexec_bin" ]; then
                    local ts_bin
                    ts_bin=$(command -v tailscale || printf '%s' tailscale)
                    rc=0
                    out=$("$pkexec_bin" "$ts_bin" "$@" 2>&1) || rc=$?
                fi
                ;;
        esac
    fi

    if [ -n "$out" ]; then
        printf '%s\n' "$out"
    fi
    return "$rc"
}

handle_ts_error() {
    local rc="$1" prefix="$2" out="$3"
    if [ "$rc" -eq 126 ]; then
        return 0
    fi
    if [ "$rc" -eq 127 ]; then
        notify_ok "Authentication cancelled or failed"
        return 0
    fi
    notify_err "${prefix}: ${out:-exit code $rc}"
}

connect_ts() {
    local out rc=0
    out=$(run_ts up --timeout=15s) || rc=$?
    if [ "$rc" -eq 0 ]; then
        notify_ok "Connected to Tailscale"
        return 0
    fi
    if [ "$rc" -eq 126 ] || [ "$rc" -eq 127 ]; then
        handle_ts_error "$rc" "Connect failed" "$out"
        return 0
    fi

    case "${out,,}" in
        *"non-default flags"*|*"mentioning all non-default"*|*"--reset"*)
            notify_err "Connect blocked by existing Tailscale flags; run 'tailscale up' with your flags or '--reset' in a terminal"
            ;;
        *"to authenticate, visit:"*|*"https://login.tailscale.com/"*)
            local url_re='https://[^[:space:]]+'
            if [[ "$out" =~ $url_re ]]; then
                if copy_sensitive_to_clipboard "${BASH_REMATCH[0]}" 60; then
                    notify_sensitive "Authentication required. Auth URL copied to clipboard (clears in 60s)"
                    return 0
                fi
            fi
            notify_err "Authentication required; check Tailscale login"
            ;;
        *"timed out"*|*"timeout"*|*"deadline exceeded"*)
            notify_err "Connect timed out after 15s (network unreachable or login required)"
            ;;
        *)
            notify_err "Connect failed: ${out:-exit code $rc}"
            ;;
    esac
}

disable_exit_node() {
    local out rc=0
    out=$(run_ts set --exit-node=) || rc=$?
    if [ "$rc" -eq 0 ]; then
        notify_ok "Exit node disabled"
    else
        handle_ts_error "$rc" "Failed to disable exit node" "$out"
    fi
}

set_exit_node() {
    local target="$1" label="$2"
    local out rc=0
    if [ -z "$target" ]; then
        notify_err "Selected peer has no usable IP or hostname"
        return 0
    fi
    out=$(run_ts set --exit-node="$target") || rc=$?
    if [ "$rc" -eq 0 ]; then
        if [ "$label" != "$target" ]; then
            notify_ok "Exit node set to $label ($target)"
        else
            notify_ok "Exit node set to $target"
        fi
    else
        handle_ts_error "$rc" "Failed to set exit node $label" "$out"
    fi
}

handle_auth_url() {
    local copied_msg="$1" copy_err_msg="$2" fallback_msg="$3"
    local auth_url
    auth_url=$(jq -r '.AuthURL // ""' <<<"$STATUS_JSON")
    if [ -n "$auth_url" ]; then
        if copy_sensitive_to_clipboard "$auth_url" 60; then
            notify_sensitive "$copied_msg"
        else
            notify_err "$copy_err_msg"
        fi
    else
        notify_ok "$fallback_msg"
    fi
}

fetch_status() {
    local out err rc=0
    if ! ERR_FILE=$(mktemp); then
        notify_err "Failed to create temporary file"
        return 1
    fi
    out=$(tailscale status --json 2>"$ERR_FILE") || rc=$?
    err=$(<"$ERR_FILE")
    rm -f "$ERR_FILE"
    ERR_FILE=""

    if [ -n "$out" ] && jq -e 'type == "object" and has("BackendState")' >/dev/null 2>&1 <<<"$out"; then
        STATUS_JSON="$out"
        return 0
    fi

    if [ "$rc" -ne 0 ]; then
        notify_err "Unable to reach tailscaled: ${err:-${out:-exit code $rc}}"
    else
        notify_err "Unexpected response from tailscale status"
    fi
    return 1
}

get_self_ip() {
    jq -r "${JQ_HELPERS}"'
        ((.Self.TailscaleIPs // []) + (.TailscaleIPs // [])) | primary_ip | clean
    ' <<<"$STATUS_JSON"
}

get_active_exit_node_name() {
    # shellcheck disable=SC2016
    jq -r "${JQ_HELPERS}"'
        ((.Peer // {}) | to_entries | map(.value) | map(select(.ExitNode == true)) | .[0]) as $active
        | if $active != null then
            ($active | peer_label)
            | if . != "" then . else ($active | peer_ip) end
            | if . != "" then . else "Active" end
          elif .ExitNodeStatus != null then
            (((.ExitNodeStatus.TailscaleIPs // []) | (map(strings) | .[0]) // "Active") | split("/") | .[0]) | clean
          else
            "None"
          end
    ' <<<"$STATUS_JSON"
}

get_peer_fields() {
    local peer_key="$1"
    # shellcheck disable=SC2016
    jq -r --arg key "$peer_key" "${JQ_HELPERS}"'
        ((.Peer // {})[$key] // null) as $p
        | if $p == null then
            empty
          else
            (
              (($p.HostName // "") | clean),
              ($p | peer_ip),
              ($p | peer_dns | clean),
              (if $p.ExitNode == true then "true" else "false" end),
              (if $p.ExitNodeOption == true then "true" else "false" end)
            )
          end
    ' <<<"$STATUS_JSON"
}

build_main_menu() {
    local backend_state="$1"

    case "$backend_state" in
        Stopped)
            printf 'connect\t⏻  Connect (tailscale up)\n'
            ;;
        NeedsLogin)
            printf 'login\t󰌆  Needs login (copy auth URL / notify)\n'
            ;;
        NeedsMachineAuth)
            printf 'machine-auth\t󰌆  Needs machine approval (check Tailscale admin console)\n'
            ;;
        Running)
            local self_ip active_exit
            self_ip=$(get_self_ip)
            active_exit=$(get_active_exit_node_name)

            printf 'disconnect\t⏻  Disconnect (tailscale down)\n'
            if [ -n "$self_ip" ]; then
                printf 'copy-self\t󰩟  Copy own IP (%s)\n' "$self_ip"
            fi
            printf 'exit-node\t󰖂  Exit node: %s\n' "$active_exit"

            # shellcheck disable=SC2016
            jq -r "${JQ_HELPERS}"'
                (.Peer // {})
                | to_entries
                | sort_by([
                    (if .value.Online == true then 0 else 1 end),
                    (.value | peer_sort_name),
                    .key
                  ])
                | .[]
                | (.key | gsub("[\t\r\n]+"; "")) as $id
                | (if .value.Online == true then "●" else "○" end) as $dot
                | ((.value | peer_label) | if . == "" then "unknown" else . end) as $host
                | ((.value | peer_ip) | if . == "" then "no-ip" else . end) as $ip
                | ((.value.OS // "") | clean) as $os
                | (if $os != "" then " [\($os)]" else "" end) as $os_tag
                | (if .value.ExitNode == true then " [exit]"
                   elif .value.ExitNodeOption == true then " [exit-opt]"
                   else "" end) as $exit_tag
                | "peer:\($id)\t\($dot)  \($host)  (\($ip))\($os_tag)\($exit_tag)"
            ' <<<"$STATUS_JSON"
            ;;
        *)
            printf 'refresh\t󰑐  State: %s (refresh)\n' "$backend_state"
            printf 'connect\t⏻  Connect (tailscale up)\n'
            ;;
    esac
}

exit_node_menu() {
    local has_active_exit none_dot="●" menu_input peer_rows selection key

    has_active_exit=$(jq -r '
        if (
            ((.Peer // {}) | to_entries | any(.value.ExitNode == true))
            or (.ExitNodeStatus != null)
        ) then "true" else "false" end
    ' <<<"$STATUS_JSON")

    if [ "$has_active_exit" = "true" ]; then
        none_dot="○"
    fi

    menu_input="none${TAB}${none_dot}  None (disable exit node)"

    # shellcheck disable=SC2016
    peer_rows=$(jq -r "${JQ_HELPERS}"'
        (.Peer // {})
        | to_entries
        | map(select(.value.ExitNodeOption == true or .value.ExitNode == true))
        | sort_by([
            (if .value.ExitNode == true then 0 else 1 end),
            (if .value.Online == true then 0 else 1 end),
            (.value | peer_sort_name),
            .key
          ])
        | .[]
        | (.key | gsub("[\t\r\n]+"; "")) as $id
        | (if .value.ExitNode == true then "●" else "○" end) as $active_dot
        | (if .value.Online == true then "online" else "offline" end) as $online_state
        | ((.value | peer_label) | if . == "" then "unknown" else . end) as $host
        | ((.value | peer_ip) | if . == "" then "no-ip" else . end) as $ip
        | "peer:\($id)\t\($active_dot)  \($host)  (\($ip)) [\($online_state)]"
    ' <<<"$STATUS_JSON")

    if [ -n "$peer_rows" ]; then
        menu_input+=$'\n'"$peer_rows"
    fi

    if ! selection=$("${MENU[@]}" --prompt "Exit node: " <<<"$menu_input"); then
        return 0
    fi
    if [ -z "$selection" ]; then
        return 0
    fi

    key="${selection%%"$TAB"*}"
    case "$key" in
        none)
            disable_exit_node
            ;;
        peer:*)
            local peer_key="${key#peer:}"
            local host="" ip="" dns=""
            {
                IFS= read -r host || true
                IFS= read -r ip || true
                IFS= read -r dns || true
                IFS= read -r _ || true
                IFS= read -r _ || true
            } < <(get_peer_fields "$peer_key")

            local target="${ip:-${dns:-$host}}"
            local label="${host:-${dns:-$target}}"
            set_exit_node "$target" "$label"
            ;;
    esac
}

peer_action_menu() {
    local peer_key="$1"
    local host="" ip="" dns="" is_exit="" is_exit_opt=""
    {
        IFS= read -r host || true
        IFS= read -r ip || true
        IFS= read -r dns || true
        IFS= read -r is_exit || true
        IFS= read -r is_exit_opt || true
    } < <(get_peer_fields "$peer_key")

    if [ -z "$host" ] && [ -z "$ip" ] && [ -z "$dns" ]; then
        notify_err "Peer not found in Tailscale status"
        return 0
    fi

    local label="${host:-${dns:-$ip}}"
    local -a rows=()
    if [ -n "$ip" ]; then
        rows+=("copy-ip${TAB}󰩟  Copy IP ($ip)")
    fi
    if [ -n "$dns" ]; then
        rows+=("copy-dns${TAB}󰖟  Copy DNS name ($dns)")
    fi
    if [ "$is_exit" = "true" ]; then
        rows+=("disable-exit${TAB}󰖂  Disable exit node")
    elif [ "$is_exit_opt" = "true" ]; then
        rows+=("enable-exit${TAB}󰖂  Use as exit node")
    fi

    if [ "${#rows[@]}" -eq 0 ]; then
        notify_err "No actions available for $label"
        return 0
    fi

    local menu_input selection key
    menu_input=$(printf '%s\n' "${rows[@]}")

    if ! selection=$("${MENU[@]}" --prompt "$label: " <<<"$menu_input"); then
        return 0
    fi
    if [ -z "$selection" ]; then
        return 0
    fi

    key="${selection%%"$TAB"*}"
    case "$key" in
        copy-ip)
            if copy_to_clipboard "$ip"; then
                notify_ok "Copied IP: $ip"
            else
                notify_err "Failed to copy IP to clipboard"
            fi
            ;;
        copy-dns)
            if copy_to_clipboard "$dns"; then
                notify_ok "Copied DNS name: $dns"
            else
                notify_err "Failed to copy DNS name to clipboard"
            fi
            ;;
        disable-exit)
            disable_exit_node
            ;;
        enable-exit)
            set_exit_node "${ip:-${dns:-$host}}" "$label"
            ;;
    esac
}

while true; do
    fetch_status || exit 1
    backend_state=$(jq -r '(.BackendState // "") | if . == "" then "Unknown" else . end' <<<"$STATUS_JSON")

    menu_input=$(build_main_menu "$backend_state")
    if [ -z "$menu_input" ]; then
        notify_err "No menu entries available (state: $backend_state)"
        exit 1
    fi

    if [ "$backend_state" = "Running" ]; then
        prompt="Tailscale: "
    else
        prompt="Tailscale ($backend_state): "
    fi

    if ! selection=$("${MENU[@]}" --prompt "$prompt" <<<"$menu_input"); then
        exit 0
    fi
    if [ -z "$selection" ]; then
        exit 0
    fi

    key="${selection%%"$TAB"*}"
    case "$key" in
        connect)
            connect_ts
            ;;
        disconnect)
            out=""
            rc=0
            out=$(run_ts down) || rc=$?
            if [ "$rc" -eq 0 ]; then
                notify_ok "Disconnected from Tailscale"
            else
                handle_ts_error "$rc" "Disconnect failed" "$out"
            fi
            ;;
        login)
            handle_auth_url \
                "Auth URL copied to clipboard (clears in 60s)" \
                "Failed to copy auth URL to clipboard" \
                "Run 'sudo tailscale up' in a terminal to authenticate"
            ;;
        machine-auth)
            handle_auth_url \
                "Machine requires approval. Auth URL copied to clipboard (clears in 60s)" \
                "Machine requires approval. Failed to copy auth URL" \
                "Machine requires approval in the Tailscale admin console"
            ;;
        copy-self)
            self_ip=$(get_self_ip)
            if [ -n "$self_ip" ]; then
                if copy_to_clipboard "$self_ip"; then
                    notify_ok "Copied own IP: $self_ip"
                else
                    notify_err "Failed to copy own IP to clipboard"
                fi
            else
                notify_err "No Tailscale IP found for this device"
            fi
            ;;
        exit-node)
            exit_node_menu
            ;;
        peer:*)
            peer_action_menu "${key#peer:}"
            ;;
    esac
done
