#!/usr/bin/env bash
set -euo pipefail

unit=dotfiles-waybar.service
action=${1:-reload}

# Do not start a bar from GNOME or with a stale compositor environment.
if [[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} || -z ${WAYLAND_DISPLAY:-} ]] ||
   [[ ! -S ${XDG_RUNTIME_DIR:?}/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock ]]; then
    echo "Waybar: run this from the Hyprland session." >&2
    exit 1
fi

case "$action" in
    start|restart|reload)
        systemctl --user import-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP
        systemctl --user daemon-reload
        if [[ $action == reload ]]; then
            systemctl --user reload-or-restart "$unit"
        else
            # Manual restart also recovers a service stopped by the crash limit.
            if [[ $action == restart ]]; then
                systemctl --user reset-failed "$unit"
            fi
            systemctl --user "$action" "$unit"
        fi
        ;;
    toggle) systemctl --user kill --kill-whom=main --signal=SIGUSR1 "$unit" ;;
    stop) systemctl --user stop "$unit" ;;
    *) echo "Usage: $0 [start|reload|restart|toggle|stop]" >&2; exit 2 ;;
esac
