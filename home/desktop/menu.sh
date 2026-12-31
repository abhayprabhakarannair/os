#!/usr/bin/env bash
set -euo pipefail

pick() {
  fuzzel --dmenu --only-match --minimal-lines --width 40 "$@"
}

row() {
  [ -z "$2" ] || printf '%-12s%s\n' "$1" "$2"
}

rows() {
  row Clock "$(date '+%a %d %b  %H:%M')"
  row Workspace "$(mmsg get all-monitors | jq -r '.monitors[] | select(.active).tags
    | map(select(.is_active or .client_count > 0) | if .is_active then "[\(.index)]" else .index end) | join(" ")')"
  for battery in /sys/class/power_supply/BAT*; do
    [ ! -e "$battery" ] || row Battery "$(< "$battery/capacity")% $(< "$battery/status")"
  done
  network=$(nmcli -e no -g TYPE,NAME connection show --active | sed -n 's/^802-[^:]*://p' | paste -sd ' ')
  row Network "${network:-Offline}"
  if [ -e /sys/class/bluetooth/hci0 ]; then
    bluetooth=$(timeout 1 bluetoothctl devices Connected | cut -d' ' -f3- | paste -sd ' ')
    row Bluetooth "${bluetooth:-Not connected}"
  fi
  row Volume "$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print $2 * 100 "%", $3}')"
  row Brightness "$(brightnessctl -c backlight -m | cut -d, -f4)"
  row Caffeine "$(pgrep -x wlinhibit > /dev/null && echo On || echo Off)"
  printf '%s\n' Reminder Clipboard Screenshot Wallpaper Apps Power
}

choice=$(rows | pick) || exit 0
case $choice in
  Clock*)
    now=$(date '+%F %H:%M')
    wl-copy "$now"
    notify-send -t 3000 "Copied $now"
    ;;
  Workspace*) mmsg dispatch toggleworkspaceoverview,all ;;
  Battery*)
    profile=$(powerprofilesctl list | sed -n 's/^[* ] \([a-z-]*\):$/\1/p' | pick --select "$(powerprofilesctl get)")
    powerprofilesctl set "$profile"
    ;;
  Network*) kitty nmtui ;;
  Bluetooth*) blueman-manager ;;
  Volume*) pavucontrol ;;
  Brightness*)
    level=$(printf '%s%%\n' 100 75 50 25 10 | pick)
    brightnessctl -c backlight set "$level"
    ;;
  Caffeine*) caffeine ;;
  Reminder)
    read -r minutes text < <(fuzzel --dmenu --prompt-only 'Remind me in minutes: ' --placeholder '15 Tea') || exit 0
    if [[ $minutes =~ ^[1-9][0-9]*$ ]]; then
      time=$(date -d "$minutes minutes" '+%F %T')
      systemd-run --user --quiet --expand-environment=no --on-calendar "$time" --timer-property AccuracySec=1s \
        notify-send -u critical -- "${text:-Reminder}"
      notify-send -t 3000 -- "Reminder at ${time:11:5}" "$text"
    else
      notify-send -t 5000 "Reminder not set" "Type minutes first, like: 15 Tea"
    fi
    ;;
  Clipboard) cliphist-fuzzel-img ;;
  Screenshot)
    case $(printf '%s\n' Screen Area | pick) in
      Screen) screenshot ;;
      Area) screenshot region ;;
    esac
    ;;
  Wallpaper)
    mkdir -p ~/Pictures/walls && cd ~/Pictures/walls
    image=$(fd -e jpg -e jpeg -e png -e webp | pick --placeholder 'Images in ~/Pictures/walls')
    wallpaper "$image"
    ;;
  Apps) fuzzel ;;
  Power)
    case $(printf '%s\n' Lock Sleep 'Log out' Restart 'Shut down' 'Reload config' | pick) in
      Lock) hyprlock ;;
      Sleep) systemctl suspend ;;
      'Log out') mmsg dispatch quit ;;
      Restart) systemctl reboot ;;
      'Shut down') systemctl poweroff ;;
      'Reload config') mmsg dispatch reload_config ;;
    esac
    ;;
esac
