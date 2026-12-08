-- Native 0.57.2 rules. ML4W application rules are intentionally inactive.
hl.window_rule({
    name = "browser-tiled",
    match = { title = "^(Microsoft-edge|Brave-browser|Chromium)$" },
    tile = true,
})
hl.window_rule({
    name = "utility-float",
    match = { title = "^(pavucontrol|blueman-manager|nm-connection-editor|qalculate-gtk)$" },
    float = true,
})
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "^Picture-in-Picture$" },
    float = true, pin = true, move = "monitor_w*0.695 monitor_h*0.04",
})
hl.window_rule({
    name = "fullscreen-inhibit-idle",
    match = { class = ".*" },
    idle_inhibit = "fullscreen",
})
hl.window_rule({
    name = "volume-control",
    match = { class = ".*org.pulseaudio.pavucontrol.*" },
    float = true, size = "700 600", center = true, pin = true,
})
hl.window_rule({
    name = "chatgpt-float",
    match = { title = "(ChatGPT.*|.*chat.openai.com.*)" },
    float = true,
})
hl.window_rule({
    name = "chatgpt-position",
    match = { title = ".*chat.openai.com.*" },
    size = "500 monitor_h*0.5", move = "20 70",
})
hl.window_rule({
    name = "waypaper",
    match = { class = ".*waypaper.*" },
    float = true, size = "900 700", center = true, pin = true,
})
hl.window_rule({
    name = "bluetooth-manager",
    match = { class = "blueman-manager" },
    float = true, size = "800 600", center = true,
})
hl.window_rule({
    name = "appearance-settings",
    match = { class = "nwg-look" },
    float = true, size = "700 600", move = "monitor_w*0.1 monitor_h*0.2", pin = true,
})
hl.window_rule({
    name = "display-settings",
    match = { class = "nwg-displays" },
    float = true, size = "900 600", move = "monitor_w*0.1 monitor_h*0.2", pin = true,
})
hl.window_rule({
    name = "system-monitor",
    match = { class = "io.missioncenter.MissionCenter" },
    float = true, size = "900 600", center = true, pin = true,
})
hl.window_rule({
    name = "system-monitor-preferences",
    match = { class = "missioncenter", title = "^Preferences$" },
    float = true, center = true, pin = true,
})
hl.window_rule({
    name = "calculator",
    match = { class = "org.gnome.Calculator" },
    float = true, size = "700 600", center = true,
})
hl.window_rule({
    name = "emoji-picker",
    match = { class = "it.mijorus.smile" },
    float = true, move = "monitor_w-window_w-40 90", pin = true,
})
hl.window_rule({
    name = "share-picker",
    match = { class = "hyprland-share-picker" },
    float = true, size = "600 400", center = true, pin = true,
})
hl.window_rule({
    name = "floating-terminal",
    match = { class = "(dotfiles-floating|ml4w.dotfiles.floating)" },
    float = true, size = "1000 700", center = true,
})
hl.layer_rule({
    name = "notification-blur",
    match = { namespace = "swaync-(control-center|notification-window)" },
    blur = true, ignore_alpha = 0.5,
})
