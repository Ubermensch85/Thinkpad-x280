-- =============================================================================
-- ~/.config/hypr/configs/input.lua
-- Hyprland 0.57.2 — Tastiera, Puntatori, Gesture e Per-Device Config
-- Hardware: ThinkPad X280 (Tastiera IT, Touchpad Synaptics TM3381, TrackPoint ELAN)
-- Ref: https://wiki.hypr.land/configuring/core/config-options/#input
--      https://wiki.hypr.land/configuring/core/devices/
-- =============================================================================

hl.config({
    input = {
        kb_layout     = "it",
        follow_mouse  = 1,
        sensitivity   = 0.4,
        accel_profile = "flat",

        touchpad = {
            natural_scroll       = false,
            tap_to_click         = true,
            disable_while_typing = true,
            scroll_factor        = 1.4,
        },
    },
})

-- Gesto nativo a 3 dita su touchpad per cambiare workspace
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Sensibilità dedicata per il TrackPoint ThinkPad (nome verificato via `hyprctl devices`)
hl.device({
    name        = "tpps/2-elan-trackpoint",
    sensitivity = 0.2,
})
