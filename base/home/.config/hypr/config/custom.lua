-- Keybinds
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.fullscreen())
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("serpantinum screenshot --full --edit"), { locked = true })
-- Hyprland
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 5,
        float_gaps = 5,
        resize_on_border = false,
        snap = {
            enabled = true,
            window_gap = 10,
            monitor_gap = 10,
            border_overlap = true,
            respect_gaps = true,
        },
    },
})
