local window_rules = {}

hl.workspace_rule({
    workspace = "1",
    default_name = "a",
    persistent = true,
})

hl.workspace_rule({
    workspace = "2",
    default_name = "b",
    persistent = true,
})

hl.workspace_rule({
    workspace = "3",
    default_name = "c",
    persistent = true,
})

hl.workspace_rule({
    workspace = "4",

    default_name = "b",
    persistent = true,
})

hl.window_rule({
    name = "Fix Xwayland Drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false
    },
    no_focus = true
})

hl.window_rule({
    name = "Firefox",
    match = { class = "^(firefox)$" },
    workspace = 1
})

hl.window_rule({
    name = "Emacs",
    match = { class = "^(emacs)$" },
    workspace = 2,
    opacity = "1.0 1.0",
    -- fullscreen_state = "3"
})

hl.window_rule({
    name = "Suppress",
    match = { class = ".*" },
    suppress_event = "maximize activate activatefocus"
})

hl.window_rule({
    name = "Steam",
    match = { class = "^(steam)$", title = "^(Steam)$" },
    workspace = 3
})

hl.window_rule({
    name = "Steam Games",
    match = { class = "^(steam_app_[0-9]+)$" },
    fullscreen = true,
    workspace = 4
})

hl.window_rule({
    name = "Idle Inhibit",
    match = { class = ".*" },
    idle_inhibit = "fullscreen"
})

hl.window_rule({
    name = "XDG Portal GTK Dialogs",
    match = { class = "^xdg-desktop-portal-gtk$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})

hl.window_rule({
    name = "Open File Dialog",
    match = { title = "^(Open File)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})

hl.window_rule({
    name = "Select File Dialog",
    match = { title = "^(Select a File)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true,
})

hl.window_rule({
    name = "Choose Wallpaper Dialog",
    match = { title = "^(Choose wallpaper)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})

hl.window_rule({
    name = "Open Folder Dialog",
    match = { title = "^(Open Folder)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})

hl.window_rule({
    name = "Save As Dialog",
    match = { title = "^(Save As)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})

hl.window_rule({
    name = "Library Dialog",
    match = { title = "^(Library)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})


hl.window_rule({
    name = "File Upload Dialog",
    match = { title = "^(File Upload)(.*)$" },
    center = true,
    size = {
        "monitor_w * 0.5",
        "monitor_h * 0.5"
    },
    float = true
})

hl.window_rule({
    name = "Picture in Picture",
    match = { title = "^(Picture(-| )in(-| )[Pp]icture)$" },
    keep_aspect_ratio = true,
    -- move = "",
    size = { "(monitor_w*0.5)", "(monitor_h*0.5)" },
    float = true,
    pin = true
})

hl.window_rule({
    name = "Volume Control",
    match = { title = "^(Volume Control)$" },
    float = true
})


hl.window_rule({
    name = "Bluetooth Devices",
    match = { title = "^(Bluetooth Devices)$" },
    float = true
})

hl.window_rule({
    name = "Anki",
    match = { class = "^(anki)$", title = "^(Add)$" },
    float = true
})

return window_rules
