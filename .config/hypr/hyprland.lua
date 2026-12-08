-- Hyprland 0.57.2. The old hyprland.conf / conf/ tree is an inactive archive.
-- This directory is linked to the dotfiles repo; edit the files here directly.

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")

-- Fcitx 5 + Chewing. Export to D-Bus/systemd-launched applications too.
-- Leave GTK_IM_MODULE unset so native GTK apps use Wayland text-input-v3.
hl.env("QT_IM_MODULE", "fcitx", true)
hl.env("XMODIFIERS", "@im=fcitx", true)

hl.config({
    general = {
        gaps_in = 10,
        gaps_out = 14,
        border_size = 3,
        -- Preserve the existing palette without a wallpaper generator hook.
        col = { active_border = "rgba(f1dfdaff)", inactive_border = "rgba(390c00ff)" },
        layout = "dwindle",
        resize_on_border = true,
    },
    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 0.9,
        fullscreen_opacity = 1.0,
        blur = {
            enabled = true, size = 6, passes = 4,
            new_optimizations = true, ignore_opacity = true, xray = true,
        },
        shadow = { enabled = true, range = 30, render_power = 3, color = "rgba(00000066)" },
    },
    input = {
        kb_layout = "us",
        numlock_by_default = true,
        mouse_refocus = false,
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = false, scroll_factor = 1.0 },
    },
    dwindle = { preserve_split = true },
    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles = true,
        pass_mouse_when_bound = false,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        initial_workspace_tracking = 1,
    },
})

-- The old effective setting disabled workspace swiping. To enable it:
-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

require("lua.animations")
require("lua.rules")
require("lua.bindings")

-- Only run these when the compositor starts, never on config reload/verification.
hl.on("hyprland.start", function()
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --watch cliphist store")
    -- Waypaper starts hyprpaper if needed, then restores its saved selection.
    hl.exec_cmd("waypaper --restore")
    hl.exec_cmd("~/.config/waybar/launch.sh start")
    -- No bottom dock; launch apps with Waybar's Apps or SUPER+CTRL+Enter (Rofi).
end)
