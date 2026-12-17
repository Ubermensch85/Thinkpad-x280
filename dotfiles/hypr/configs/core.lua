-- =============================================================================
-- ~/.config/hypr/configs/core.lua
-- Hyprland 0.57.2 — Motore Compositor, Rendering, Cursore, Misc e Layout
-- Ref: https://wiki.hypr.land/configuring/core/config-options/
--      https://wiki.hypr.land/configuring/layouts/dwindle-layout/
--      https://wiki.hypr.land/configuring/layouts/master-layout/
-- =============================================================================

hl.config({
    ecosystem = {
        no_donation_nag = true,
        no_update_news  = true,
    },

    render = {
        -- Disattiva il direct scanout (0) per evitare sfarfallii/flicker da switch
        -- dei plane KMS su Intel HD Graphics 620 durante i cambi workspace
        direct_scanout = 0,
    },

    xwayland = {
        -- Evita la sfocatura delle app XWayland su display con scaling frazionario (1.25x)
        force_zero_scaling = true,
    },

    cursor = {
        -- Su Intel HD 620 (KMS/i915), i cursori hardware (false) riducono il carico CPU
        -- e preservano la batteria
        no_hardware_cursors  = false,
        sync_gsettings_theme = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,

        -- Window swallowing per terminale Kitty (esclusi fly-kitty e noswallow)
        enable_swallow           = true,
        swallow_regex            = "^(kitty)$",
        swallow_exception_regex  = "^(fly-kitty|noswallow)$",

        -- Risveglio DPMS su movimento mouse o pressione tasti
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,

        -- VRR disabilitato (pannello interno AUO non VRR-capable)
        vrr                      = 0,
    },

    -- Layout attivo: dwindle (impostato in appearance.lua -> general.layout)
    dwindle = {
        preserve_split = true,
        force_split    = 2,
        smart_split    = false,
    },

    -- Configurazione pronta nel caso si passi al layout master
    master = {
        new_status = "slave",
        mfact      = 0.55,
    },
})
