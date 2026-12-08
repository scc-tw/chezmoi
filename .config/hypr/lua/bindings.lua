-- Keep familiar shortcuts; use native Lua dispatchers for 0.57.2.
local function bind(key, action, description, options)
    options = options or {}
    options.description = description
    hl.bind(key, action, options)
end
local function run(key, command, description, options)
    bind(key, hl.dsp.exec_cmd(command), description, options)
end
local function move_workspace_windows(target)
    local workspace = hl.get_active_workspace()
    if not workspace then return end
    for _, window in ipairs(workspace:get_windows()) do
        hl.dispatch(hl.dsp.window.move({ window = window, workspace = target, follow = false }))
    end
    hl.dispatch(hl.dsp.focus({ workspace = target }))
end
local function toggle_all_float()
    local workspace = hl.get_active_workspace()
    if not workspace then return end
    for _, window in ipairs(workspace:get_windows()) do
        hl.dispatch(hl.dsp.window.float({ window = window, action = "toggle" }))
    end
end
local function toggle_animations()
    hl.config({ animations = { enabled = not hl.get_config("animations.enabled") } })
end
local game_mode = false
local function toggle_game_mode()
    if game_mode then
        hl.dispatch(hl.dsp.reload_config())
    else
        hl.config({
            animations = { enabled = false },
            decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0 },
            general = { gaps_in = 0, gaps_out = 0, border_size = 1 },
        })
        game_mode = true
    end
end

run("SUPER + RETURN", "kitty", "Open the terminal")
run("SUPER + B", "firefox", "Open the browser")
run("SUPER + E", "nautilus --new-window", "Open the filemanager")
run("SUPER + CTRL + C", "gnome-calculator", "Open the calculator")
bind("SUPER + Q", hl.dsp.window.close(), "Kill active window")
bind("SUPER + SHIFT + Q", hl.dsp.window.signal({ signal = 15 }), "Quit active window and all open instances")
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Set active window to fullscreen")
bind("SUPER + M", hl.dsp.window.fullscreen({ mode = "maximized" }), "Maximize Window")
bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }), "Toggle active windows into floating mode")
bind("SUPER + SHIFT + T", toggle_all_float, "Toggle all windows into floating mode")
bind("SUPER + J", hl.dsp.layout("togglesplit"), "Toggle split")
bind("SUPER + left", hl.dsp.focus({ direction = "left" }), "Move focus left")
bind("SUPER + right", hl.dsp.focus({ direction = "right" }), "Move focus right")
bind("SUPER + up", hl.dsp.focus({ direction = "up" }), "Move focus up")
bind("SUPER + down", hl.dsp.focus({ direction = "down" }), "Move focus down")
bind("SUPER + mouse:272", hl.dsp.window.drag(), "Move window with the mouse", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "Resize window with the mouse", { mouse = true })
bind("SUPER + SHIFT + right", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), "Increase window width with keyboard")
bind("SUPER + SHIFT + left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), "Reduce window width with keyboard")
bind("SUPER + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), "Increase window height with keyboard")
bind("SUPER + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), "Reduce window height with keyboard")
bind("SUPER + G", hl.dsp.group.toggle(), "Toggle window group")
bind("SUPER + K", hl.dsp.layout("swapsplit"), "Swapsplit")
bind("SUPER + ALT + left", hl.dsp.window.swap({ direction = "left" }), "Swap tiled window left")
bind("SUPER + ALT + right", hl.dsp.window.swap({ direction = "right" }), "Swap tiled window right")
bind("SUPER + ALT + up", hl.dsp.window.swap({ direction = "up" }), "Swap tiled window up")
bind("SUPER + ALT + down", hl.dsp.window.swap({ direction = "down" }), "Swap tiled window down")
bind("ALT + Tab", hl.dsp.window.cycle_next(), "Cycle between windows", { repeating = true })
bind("ALT + Tab", hl.dsp.window.bring_to_top(), "Bring active window to the top", { repeating = true })
run("SUPER + CTRL + R", "hyprctl reload", "Reload Hyprland configuration")
bind("SUPER + SHIFT + A", toggle_animations, "Toggle animations")
run("SUPER + PRINT", "~/.config/hypr/scripts/screenshot.sh", "Take a screenshot")
run("SUPER + SHIFT + S", "~/.config/hypr/scripts/screenshot.sh", "Take a screenshot")
run("SUPER + ALT + F", "~/.config/hypr/scripts/screenshot.sh --instant", "Take an instant full-screen screenshot")
run("SUPER + ALT + S", "~/.config/hypr/scripts/screenshot.sh --instant-area", "Take an instant area screenshot")
run("SUPER + CTRL + Q", "~/.config/ml4w/scripts/wlogout.sh", "Start wlogout")
run("SUPER + SHIFT + W", "waypaper --random", "Change the wallpaper")
run("SUPER + CTRL + W", "waypaper", "Open wallpaper selector")
run("SUPER + CTRL + RETURN", "rofi -show drun -replace -i", "Open application launcher")
run("SUPER + CTRL + K", "~/.config/hypr/scripts/keybindings.sh", "Show keybindings")
run("SUPER + SHIFT + B", "~/.config/waybar/launch.sh restart", "Reload waybar")
run("SUPER + CTRL + B", "~/.config/waybar/toggle.sh", "Toggle waybar")
run("SUPER + SHIFT + R", "hyprctl reload", "Reload hyprland config")
run("SUPER + V", "~/.config/ml4w/scripts/cliphist.sh", "Open clipboard manager")
bind("SUPER + ALT + G", toggle_game_mode, "Toggle game mode")
run("SUPER + CTRL + L", "hyprlock", "Lock screen")
bind("SUPER + Tab", hl.dsp.focus({ workspace = "m+1" }), "Open next workspace")
bind("SUPER + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }), "Open previous workspace")
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Open next workspace")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Open previous workspace")
bind("SUPER + CTRL + down", hl.dsp.focus({ workspace = "empty" }), "Open the next empty workspace")
run("XF86MonBrightnessUp", "brightnessctl -q s +10%", "Increase brightness by 10%")
run("XF86MonBrightnessDown", "brightnessctl -q s 10%-", "Reduce brightness by 10%")
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+", "Increase volume by 2%", { repeating = true, locked = true })
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-", "Reduce volume by 2%", { repeating = true, locked = true })
run("XF86AudioMute", "pactl set-sink-mute @DEFAULT_SINK@ toggle", "Toggle mute")
run("XF86AudioPlay", "playerctl play-pause", "Audio play pause")
run("XF86AudioPause", "playerctl pause", "Audio pause")
run("XF86AudioNext", "playerctl next", "Audio next")
run("XF86AudioPrev", "playerctl previous", "Audio previous")
run("XF86AudioMicMute", "pactl set-source-mute @DEFAULT_SOURCE@ toggle", "Toggle microphone")
run("XF86Calculator", "gnome-calculator", "Open calculator")
run("XF86ScreenSaver", "hyprlock", "Open screenlock")
run("code:238", "brightnessctl -d smc::kbd_backlight s +10", "")
run("code:237", "brightnessctl -d smc::kbd_backlight s 10-", "")

for i = 1, 10 do
    local target = i
    local key = i % 10
    bind("SUPER + " .. key, hl.dsp.focus({ workspace = target }), "Open workspace " .. target)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = target }), "Move window to workspace " .. target)
    bind("SUPER + CTRL + " .. key, function() move_workspace_windows(target) end, "Move all windows to workspace " .. target)
end
