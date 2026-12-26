CONNECT="qemu:///system"
APP_NAME="VM Menu"
TAB=$'\t'

escape_pango() {
    local s="$1"
    s=${s//&/'&amp;'}
    s=${s//</'&lt;'}
    s=${s//>/'&gt;'}
    printf '%s' "$s"
}

notify() {
    local urgency="$1" title="$2" body="$3"
    notify-send -a "$APP_NAME" -u "$urgency" -- "$title" "$(escape_pango "$body")" || true
}

run_virsh() {
    LC_ALL=C virsh --connect "$CONNECT" "$@"
}

run_virsh_ro() {
    LC_ALL=C virsh -r --connect "$CONNECT" "$@"
}

pick_vm() {
    local raw_names n selected item state display
    local -a vms=()

    if ! raw_names=$(run_virsh_ro list --all --name 2>&1); then
        notify critical "Failed to list VMs" "$raw_names"
        return 1
    fi

    while IFS= read -r n; do
        if [ -n "$n" ]; then
            vms+=("$n")
        fi
    done <<< "$raw_names"

    if [ "${#vms[@]}" -eq 0 ]; then
        notify normal "No VMs" "No libvirt domains defined."
        return 0
    fi

    selected=$(
        for item in "${vms[@]}"; do
            state=$(run_virsh_ro domstate -- "$item" 2>/dev/null || echo "unknown")
            display="${item//"$TAB"/ }"
            printf '%s\t%-24s (%s)\n' "$item" "$display" "$state"
        done | fuzzel --dmenu --with-nth 2 --prompt "VM: "
    ) || return 0

    if [ -z "$selected" ]; then
        return 0
    fi

    printf '%s\n' "${selected%%"$TAB"*}"
}

pick_action() {
    local vm="$1" state="$2"
    local -a actions

    case "$state" in
        running|idle)
            actions=("Connect" "Shutdown" "Reboot" "Force off")
            ;;
        paused)
            actions=("Resume" "Connect" "Force off")
            ;;
        "in shutdown"|crashed)
            actions=("Connect" "Force off")
            ;;
        pmsuspended)
            actions=("Wake up" "Force off")
            ;;
        *)
            actions=("Start" "Start & Connect")
            ;;
    esac

    printf '%s\n' "${actions[@]}" | fuzzel --dmenu --prompt "$vm ($state): " || true
}

connect_vm() {
    local vm="$1"
    local log_dir="${XDG_RUNTIME_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}}"
    notify normal "$vm" "Opening virt-manager console..."
    if [ -d "$log_dir" ] && [ -w "$log_dir" ]; then
        virt-manager --connect "$CONNECT" --show-domain-console="$vm" </dev/null >>"$log_dir/vm-menu-console.log" 2>&1 &
    else
        virt-manager --connect "$CONNECT" --show-domain-console="$vm" </dev/null >/dev/null 2>&1 &
    fi
}

# Try to start a VM; if it fails because a required network is inactive,
# offer to bring the network up and retry once.
start_vm() {
    local vm="$1"
    local err net="" choice err2
    local net_re="network '([^']+)' is not active"

    if err=$(run_virsh start -- "$vm" 2>&1 1>/dev/null); then
        notify normal "$vm started" "Domain is now running."
        return 0
    fi

    if [[ "$err" =~ $net_re ]]; then
        net="${BASH_REMATCH[1]}"
    fi

    if [ -n "$net" ]; then
        choice=$(printf 'No\nYes\n' | fuzzel --dmenu --prompt "Network '$net' is down. Start it? " || true)
        if [ "$choice" = "Yes" ]; then
            if run_virsh net-start -- "$net" >/dev/null 2>&1; then
                notify normal "Network '$net' started" "Retrying VM start..."
                if err2=$(run_virsh start -- "$vm" 2>&1 1>/dev/null); then
                    notify normal "$vm started" "Domain is now running."
                    return 0
                else
                    notify critical "$vm failed to start" "$err2"
                    return 1
                fi
            else
                notify critical "Failed to start network '$net'" "Check virsh net-list --all"
                return 1
            fi
        else
            notify normal "Cancelled" "Left '$net' inactive; $vm not started."
            return 1
        fi
    else
        notify critical "$vm failed to start" "$err"
        return 1
    fi
}

vm=$(pick_vm)
[ -z "$vm" ] && exit 0

state=$(run_virsh_ro domstate -- "$vm" 2>/dev/null || echo "unknown")
action=$(pick_action "$vm" "$state")
[ -z "$action" ] && exit 0

case "$action" in
    Start)
        start_vm "$vm" || exit 1
        ;;

    "Start & Connect")
        start_vm "$vm" || exit 1
        connect_vm "$vm"
        ;;

    Connect)
        connect_vm "$vm"
        ;;

    Resume)
        if err=$(run_virsh resume -- "$vm" 2>&1 1>/dev/null); then
            notify normal "$vm resumed" "Domain is running again."
        else
            notify critical "$vm resume failed" "$err"
        fi
        ;;

    "Wake up")
        if err=$(run_virsh dompmwakeup -- "$vm" 2>&1 1>/dev/null); then
            notify normal "$vm waking up" "Domain wake-up requested."
        else
            notify critical "$vm wake up failed" "$err"
        fi
        ;;

    Shutdown)
        if err=$(run_virsh shutdown -- "$vm" 2>&1 1>/dev/null); then
            notify normal "$vm shutting down" "ACPI shutdown requested."
        else
            notify critical "$vm shutdown failed" "$err"
        fi
        ;;

    "Force off")
        confirm=$(printf 'No\nYes\n' | fuzzel --dmenu --prompt "Force off '$vm'? ") || exit 0
        if [ "$confirm" != "Yes" ]; then
            exit 0
        fi
        if err=$(run_virsh destroy -- "$vm" 2>&1 1>/dev/null); then
            notify normal "$vm forced off" "Domain destroyed."
        else
            notify critical "$vm force off failed" "$err"
        fi
        ;;

    Reboot)
        if err=$(run_virsh reboot -- "$vm" 2>&1 1>/dev/null); then
            notify normal "$vm rebooting" "ACPI reboot requested."
        else
            notify critical "$vm reboot failed" "$err"
        fi
        ;;
esac
