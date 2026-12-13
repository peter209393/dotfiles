#!/bin/sh
# 循环切换 sway 墙纸: wallpaper-cycle.sh [next|prev|random];不带参数默认 next
# 图片库与 Hyprland/Noctalia 共用 ~/hyprland_wallpapers;sway 仅存在于 Linux,macOS 直接退出
[ "$(uname -s)" = Linux ] || exit 0

DIR="${WALLPAPER_DIR:-$HOME/hyprland_wallpapers}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/sway-wallpaper-index"

LIST=$(find "$DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' -o -iname '*.webp' \) | sort)
TOTAL=$(printf '%s\n' "$LIST" | grep -c .)

[ "$TOTAL" -gt 0 ] || { echo "没有图片: $DIR" >&2; exit 1; }

CUR=0
[ -f "$STATE" ] && CUR=$(cat "$STATE")
case "$CUR" in ''|*[!0-9]*) CUR=0 ;; esac
[ "$CUR" -ge "$TOTAL" ] && CUR=0

case "${1:-next}" in
    next)   CUR=$(( (CUR + 1) % TOTAL )) ;;
    prev)   CUR=$(( (CUR + TOTAL - 1) % TOTAL )) ;;
    random) CUR=$(shuf -i 0-$((TOTAL - 1)) -n 1) ;;
    *) echo "用法: $0 [next|prev|random]" >&2; exit 1 ;;
esac

IMG=$(printf '%s\n' "$LIST" | sed -n "$((CUR + 1))p")
mkdir -p "$(dirname "$STATE")"
swaymsg output '*' bg "\"$IMG\"" fill >/dev/null
printf '%s\n' "$CUR" > "$STATE"
echo "$IMG"
