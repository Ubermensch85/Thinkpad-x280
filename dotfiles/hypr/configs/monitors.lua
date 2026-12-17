-- =============================================================================
-- ~/.config/hypr/configs/monitors.lua
-- Hyprland 0.57.2 — Gestione Display, Profili ICC e Scaling
-- Ref: https://wiki.hypr.land/configuring/core/monitors/
-- =============================================================================

local HOME = os.getenv("HOME")

local M = {}

-- Pannello interno ThinkPad X280 (12.5" FHD IPS AUO B125HAN02.2)
-- Calibrato con profilo ICC dedicato
M.laptop = {
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1.25,
    icc      = HOME .. "/.local/share/icc/x280-lcd.icc",
}

--- Riattiva il pannello interno con la configurazione canonica (usato in clamshell mode).
function M.enable_laptop()
    hl.monitor(M.laptop)
end

-- Applicazione configurazione pannello interno
hl.monitor(M.laptop)

-- Uscite esterne 4K (TV HDMI 43"-50" e DisplayPort / USB-C Thunderbolt)
-- Risoluzione nativa preferita con scala 2x per massima leggibilità
for _, output in ipairs({ "HDMI-A-1", "HDMI-A-2", "DP-2" }) do
    hl.monitor({
        output   = output,
        mode     = "preferred",
        position = "auto",
        scale    = 2,
    })
end

-- Regola di fallback universale per qualsiasi display non elencato sopra
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

return M
