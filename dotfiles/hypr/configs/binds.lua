-- =============================================================================
-- ~/.config/hypr/configs/binds.lua
-- Hyprland 0.57.2 — Keybindings, Dispatchers Nativi e Clamshell Mode
-- Ref: https://wiki.hypr.land/configuring/core/binds/
-- =============================================================================

local monitors = require("configs.monitors")

local HOME      = os.getenv("HOME")
local LOCAL_BIN = HOME .. "/.local/bin"
local SYS_BIN   = "/usr/local/bin"

-- ── Programmi e Modificatore Principale ──────────────────────────────────────
local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "nemo"

local vol_script    = LOCAL_BIN .. "/volume-wob.sh"
local bright_script = LOCAL_BIN .. "/brightness-wob.sh"

-- ── Applicazioni Principali ──────────────────────────────────────────────────
hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B",         hl.dsp.exec_cmd("sh " .. LOCAL_BIN .. "/firefox-hwaccel"))
hl.bind(mainMod .. " + C",         hl.dsp.exec_cmd("sh " .. LOCAL_BIN .. "/librewolf-hwaccel"))
hl.bind(mainMod .. " + G",         hl.dsp.exec_cmd(LOCAL_BIN .. "/geforcenow"))
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd("pkill -x rofi || rofi -show drun"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("pkill -x rofi || rofi -show run"))
hl.bind(mainMod .. " + V",         hl.dsp.exec_cmd("pkill -x rofi || cliphist list | rofi -dmenu -p 'Clipboard' | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + N",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + M",         hl.dsp.exec_cmd(LOCAL_BIN .. "/nota.sh"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("ghostwriter"))
hl.bind(mainMod .. " + S",         hl.dsp.exec_cmd("apostrophe"))

-- ── Sistema & Gestione Sessione ──────────────────────────────────────────────
hl.bind(mainMod .. " + Q",             hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q",     hl.dsp.window.kill())
hl.bind(mainMod .. " + E",             hl.dsp.exec_cmd("hyprshutdown -t 'Chiusura sessione...'"))
hl.bind(mainMod .. " + CTRL + L",      hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
hl.bind(mainMod .. " + Escape",        hl.dsp.exec_cmd("hyprshutdown -t 'Riavvio in corso...' --post-cmd 'systemctl reboot'"))
hl.bind(mainMod .. " + Delete",        hl.dsp.exec_cmd("hyprshutdown -t 'Spegnimento in corso...' --post-cmd 'systemctl poweroff'"))
hl.bind(mainMod .. " + R",             hl.dsp.reload_config())
hl.bind(mainMod .. " + Print",         hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m output"))
hl.bind(mainMod .. " + I",             hl.dsp.exec_cmd("sudo " .. SYS_BIN .. "/battery_check_root.py"))
hl.bind("F9",                          hl.dsp.exec_cmd(terminal .. " --class=kitty-config -e nano " .. HOME .. "/.config/hypr/hyprland.lua"))

-- ── Gestione Finestre, Display e Barra ───────────────────────────────────────
-- SUPER + O: toggle floating con ridimensionamento (1050x680) e centratura automatica
hl.bind(mainMod .. " + O", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.timer(function()
        local win = hl.get_active_window()
        if win and win.floating then
            hl.dispatch(hl.dsp.window.resize({ x = 1050, y = 680 }))
            hl.dispatch(hl.dsp.window.center())
        end
    end, { timeout = 50, type = "oneshot" })
end)

hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(LOCAL_BIN .. "/display-control toggle"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("pkill -SIGUSR1 -x waybar"))

-- ── Spostamento Finestre e Focus (Frecce + Vim HJKL) ─────────────────────────
local directions = {
    left = "left", right = "right", up = "up", down = "down",
    H    = "left", L     = "right", K  = "up", J    = "down",
}
for key, dir in pairs(directions) do
    hl.bind(mainMod .. " + " .. key,         hl.dsp.window.move({ direction = dir }))
    hl.bind(mainMod .. " + ALT + " .. key,   hl.dsp.focus({ direction = dir }))
end

-- ── Navigazione Workspace (1–10; workspace 10 mappato sul tasto 0) ───────────
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- ── Special Workspaces (Scratchpad e Note) ───────────────────────────────────
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + grave",     hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.workspace.toggle_special("notes"))

-- ── Controllo Mouse ──────────────────────────────────────────────────────────
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- ── Controlli Audio (Tasti multimediali XF86 e F1–F4) ────────────────────────
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(vol_script .. " up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(vol_script .. " down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(vol_script .. " mute"), { locked = true })
hl.bind("F3",                   hl.dsp.exec_cmd(vol_script .. " up"),   { repeating = true })
hl.bind("F2",                   hl.dsp.exec_cmd(vol_script .. " down"), { repeating = true })
hl.bind("F1",                   hl.dsp.exec_cmd(vol_script .. " mute"))
hl.bind("F4",                   hl.dsp.exec_cmd(SYS_BIN .. "/toggle-mic.sh"))

-- ── Luminosità Display (Tasti multimediali XF86 e F5–F6) ─────────────────────
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(bright_script .. " up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(bright_script .. " down"), { locked = true, repeating = true })
hl.bind("F6",                    hl.dsp.exec_cmd(bright_script .. " up"),   { repeating = true })
hl.bind("F5",                    hl.dsp.exec_cmd(bright_script .. " down"), { repeating = true })

-- ── Connettività & Risparmio Schermo (DPMS) ──────────────────────────────────
hl.bind("F8",                hl.dsp.exec_cmd(SYS_BIN .. "/toggle-wifi.sh"))
hl.bind(mainMod .. " + F10", hl.dsp.exec_cmd(SYS_BIN .. "/toggle_bluetooth.sh"))

-- Ritardo di 1s per evitare che il rilascio del tasto riattivi immediatamente il display
hl.bind(mainMod .. " + F11", function()
    hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "disable" }))
    end, { timeout = 1000, type = "oneshot" })
end)
hl.bind(mainMod .. " + F12", hl.dsp.dpms({ action = "enable" }))

-- ── Coperchio Laptop (Clamshell Mode con TV / Monitor Esterno) ───────────────
-- Chiudendo il coperchio, disattiva eDP-1 solo se è connesso almeno un altro display
hl.bind("switch:on:Lid Switch", function()
    if #hl.get_monitors() > 1 then
        hl.monitor({ output = "eDP-1", disabled = true })
    end
end, { locked = true })

-- Riaprendo il coperchio, riattiva eDP-1 direttamente via API Lua (senza ricaricare l'intera config)
hl.bind("switch:off:Lid Switch", function()
    if not hl.get_monitor("eDP-1") then
        monitors.enable_laptop()
    end
end, { locked = true })
