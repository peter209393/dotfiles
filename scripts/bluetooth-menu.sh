#!/bin/sh
[ "$(uname -s)" = Linux ] || exit 0

SELF=$(readlink -f "$0")

if [ ! -t 0 ] || [ ! -t 1 ]; then
    if command -v foot >/dev/null 2>&1; then
        setsid foot --app-id=bluetooth-menu --title=Bluetooth --window-size-chars=58x18 "$SELF" >/dev/null 2>&1 &
        exit 0
    fi
    if command -v alacritty >/dev/null 2>&1; then
        setsid alacritty --class=bluetooth-menu --title=Bluetooth -e "$SELF" >/dev/null 2>&1 &
        exit 0
    fi
    exit 1
fi

power_state() {
    bluetoothctl show 2>/dev/null | awk -F': ' '/Powered:/ {print $2; exit}'
}

show_error() {
    printf '\n%s\n' "$1"
    sleep 2
}

build_menu() {
    if [ "$(power_state)" != yes ]; then
        printf 'Turn Bluetooth on|power-on|\n'
        return
    fi
    printf 'Scan for devices|scan|\n'
    printf 'Turn Bluetooth off|power-off|\n'
    connected=$(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}')
    paired=$(bluetoothctl devices Paired 2>/dev/null | awk '{print $2}')
    bluetoothctl devices 2>/dev/null | while IFS= read -r line; do
        mac=$(printf '%s\n' "$line" | awk '{print $2}')
        [ -n "$mac" ] || continue
        name=${line#Device $mac }
        [ -n "$name" ] || name=$mac
        if printf '%s\n' "$connected" | grep -qx "$mac"; then
            printf '● %s (connected)|disconnect|%s\n' "$name" "$mac"
        elif printf '%s\n' "$paired" | grep -qx "$mac"; then
            printf '○ %s|connect|%s\n' "$name" "$mac"
        else
            printf '+ %s|pair|%s\n' "$name" "$mac"
        fi
    done
}

run_action() {
    case "$1" in
        power-on) out=$(bluetoothctl power on 2>&1) ;;
        power-off) out=$(bluetoothctl power off 2>&1) ;;
        scan)
            printf 'Scanning for 8 seconds...\n'
            bluetoothctl --timeout 8 scan on >/dev/null 2>&1
            return
            ;;
        connect) out=$(bluetoothctl connect "$2" 2>&1) ;;
        disconnect) out=$(bluetoothctl disconnect "$2" 2>&1) ;;
        pair)
            out=$(printf 'agent NoInputNoOutput\ndefault-agent\npair %s\ntrust %s\nconnect %s\nquit\n' "$2" "$2" "$2" | timeout 30 bluetoothctl 2>&1)
            ;;
    esac
    case "$out" in
        *Failed*|*failed*|*not\ available*|*No\ default\ controller*|*not\ found*)
            show_error "$out" ;;
    esac
}

while :; do
    if [ "$(power_state)" = yes ]; then
        header='● connected   ○ paired   + new   Enter: action   Esc: close'
    else
        header='Bluetooth is off   Enter: turn on   Esc: close'
    fi
    choice=$(build_menu | fzf --delimiter='|' --with-nth=1 --prompt='Bluetooth> ' \
        --header="$header" --header-first --reverse --height=100%) || break
    [ -n "$choice" ] || break
    action=${choice#*|}
    action=${action%%|*}
    mac=${choice##*|}
    run_action "$action" "$mac"
done
