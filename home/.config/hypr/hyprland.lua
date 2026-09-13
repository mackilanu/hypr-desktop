-- Tokyo Night / Hyprland 0.56+. See README.md for shortcuts and customization.
-- Mouse speed: -1.0 (slowest) to 1.0 (fastest); 0 is the default.
local mouseSensitivity = -0.15
local theme = dofile(os.getenv("HOME") .. "/.config/hypr/theme.lua")

-- ASUS VG34VQL3A; fallback rule also scales additional displays to 125%.
hl.monitor({ output = '', mode = 'preferred', position = 'auto', scale = 1.25 })
hl.monitor({ output = 'DP-3', mode = '3440x1440@180', position = '0x0', scale = 1.25 })
hl.env('XCURSOR_SIZE', '24')
hl.env('PATH', os.getenv('HOME') .. '/.local/bin:' .. os.getenv('PATH'))
hl.config({
    -- Keep Steam and other X11 apps crisp at native pixel size.
    xwayland = { force_zero_scaling = true },
    general = {
        layout = 'dwindle', gaps_in = 5, gaps_out = 12, border_size = 2,
        resize_on_border = true,
        col = { active_border = { colors = {'rgba(' .. theme.accent .. 'ee)', 'rgba(' .. theme.violet .. 'cc)'}, angle = 45 }, inactive_border = 'rgba(' .. theme.border .. 'cc)' },
    },
    decoration = {
        -- Subtle wallpaper visibility; fullscreen stays opaque.
        active_opacity = 0.96, inactive_opacity = 0.94, fullscreen_opacity = 1.0,
        rounding = 8,
        shadow = { enabled = true, range = 24, render_power = 3, color = 'rgba(00000088)' },
        blur = { enabled = true, size = 6, passes = 2 },
    },
    input = { sensitivity = mouseSensitivity, accel_profile = 'flat', kb_layout = 'se', follow_mouse = 1, touchpad = { natural_scroll = true } },
    dwindle = { preserve_split = true },
    misc = { disable_hyprland_logo = true, background_color = 'rgb(' .. theme.desktop .. ')' },
    animations = { enabled = true },
})
hl.curve('mint', { type = 'bezier', points = { {0.22, 1}, {0.36, 1} } })
for _, leaf in ipairs({'windows', 'fade', 'border'}) do
    hl.animation({ leaf = leaf, enabled = true, speed = 3, bezier = 'mint' })
end
hl.animation({ leaf = 'workspaces', enabled = false })
hl.on('hyprland.start', function()
    hl.exec_cmd('quickshell -c mint-auth -n')
    hl.exec_cmd('quickshell -c mint --no-duplicate')
    hl.exec_cmd('dunst')
    hl.exec_cmd('easyeffects --service-mode --hide-window')
    -- Steam autostart is enabled by the installer with --with-steam.
end)
local function app(key, command)
    hl.bind(key, hl.dsp.exec_cmd(command))
end
app('SUPER + Return', 'foot')
app('CTRL + SUPER + Q', 'hyprlock')
app('SUPER + SHIFT + B', 'foot --app-id=desktop-btop -e btop')
app('SUPER + SHIFT + F', 'nautilus --new-window')
app('SUPER + SHIFT + Return', '~/.local/bin/desktop-browser launch')
app('SUPER + Space', 'quickshell ipc -c mint call bar apps')
app('SUPER + Escape', '~/.config/hypr/scripts/session-menu')
app('SUPER + E', 'nautilus')
app('SUPER + B', 'firefox')
app('SUPER + CTRL + B', '~/.local/bin/desktop-browser launch --private')
app('SUPER + SHIFT + T', 'quickshell ipc -c mint call bar themes')
app('SUPER + N', 'dunstctl history-pop')
app('SUPER + SHIFT + N', 'dunstctl set-paused toggle')
-- Cycle tiled and floating windows within the current workspace.
local function cycleAndRaise(forward)
    hl.dispatch(hl.dsp.window.cycle_next({next = forward}))
    hl.dispatch(hl.dsp.window.alter_zorder({mode = 'top'}))
end
hl.bind('ALT + Tab', function() cycleAndRaise(true) end)
hl.bind('ALT + SHIFT + Tab', function() cycleAndRaise(false) end)
hl.bind('SUPER + Q', hl.dsp.window.close())
hl.bind('SUPER + V', hl.dsp.window.float({action = 'toggle'}))
hl.bind('SUPER + T', hl.dsp.window.float({action = 'toggle'}))
hl.bind('SUPER + F', hl.dsp.window.fullscreen({mode = 'fullscreen', action = 'toggle'}))
app('SUPER + SHIFT + R', 'hyprctl reload')
for _, direction in ipairs({'left', 'right', 'up', 'down'}) do
    hl.bind('SUPER + ' .. direction, hl.dsp.focus({direction = direction}))
end
for number = 1, 10 do
    hl.bind('SUPER + ' .. number % 10, hl.dsp.focus({workspace = number}))
    hl.bind('SUPER + SHIFT + ' .. number % 10, hl.dsp.window.move({workspace = number}))
end
hl.bind('SUPER + mouse:272', hl.dsp.window.drag(), {mouse = true})
hl.bind('SUPER + mouse:273', hl.dsp.window.resize(), {mouse = true})
app('XF86AudioRaiseVolume', 'wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+')
app('XF86AudioLowerVolume', 'wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-')
app('XF86AudioMute', 'wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle')

app('SUPER + SHIFT + S', 'quickshell -c hyprquickshot -n')

app('SUPER + SHIFT + V', 'quickshell ipc -c mint call bar clipboard')

-- Frosted glass behind the floating dock.
hl.layer_rule({match = {namespace = "mint-dock"}, blur = true, ignore_alpha = 0.2})

-- Floating utility windows. Ordinary Foot terminals keep their usual layout.
hl.window_rule({name = "floating-btop", match = {class = "desktop-btop"}, float = true, size = "1100 700", center = true})
hl.window_rule({name = "floating-files", match = {class = "org.gnome.Nautilus"}, float = true, size = "1100 750", center = true})
