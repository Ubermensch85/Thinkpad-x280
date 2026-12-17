-- =============================================================================
-- ~/.config/hypr/configs/execs.lua
-- Hyprland 0.57.2 — Variabili d'Ambiente e Autostart di Sessione
-- Ref: https://wiki.hypr.land/configuring/core/environment-variables/
--      https://wiki.hypr.land/configuring/core/autostart/
-- =============================================================================

local HOME      = os.getenv("HOME")
local LOCAL_BIN = HOME .. "/.local/bin"

-- ── Variabili d'Ambiente (Wayland, Toolkit e Cursore) ────────────────────────
local env_vars = {
    -- Identificazione sessione Wayland / XDG
    { "XDG_CURRENT_DESKTOP",  "Hyprland" },
    { "XDG_SESSION_TYPE",     "wayland" },
    { "XDG_SESSION_DESKTOP",  "Hyprland" },

    -- Backend grafici nativi Wayland con fallback X11/XCB
    { "GDK_BACKEND",          "wayland,x11,*" },
    { "QT_QPA_PLATFORM",      "wayland;xcb" },
    { "QT_QPA_PLATFORMTHEME", "qt6ct" },
    { "SDL_VIDEODRIVER",      "wayland" },
    { "CLUTTER_BACKEND",      "wayland" },

    -- Tema e dimensione cursore (coerenti con hyprcursor.conf e gsettings)
    { "HYPRCURSOR_THEME",     "Bibata-Original-Classic" },
    { "HYPRCURSOR_SIZE",      "24" },
    { "XCURSOR_THEME",        "Bibata-Original-Classic" },
    { "XCURSOR_SIZE",         "24" },

    -- CLI / Utility utente
    { "GH_NO_KEYRING",        "1" },
}

for _, pair in ipairs(env_vars) do
    hl.env(pair[1], pair[2])
end

-- ── Autostart Sessione (eseguito una sola volta all'avvio di Hyprland) ───────
-- Nota: i demoni nativi Hyprland sono gestiti tramite systemd --user:
--   • hyprpolkitagent.service (attivo)
--   • hyprpaper.service       (attivo)
--   • hyprsunset.service      (attivo)
--   • hypridle.service        (disabilitato: blocco schermo manuale via SUPER+CTRL+L)
hl.on("hyprland.start", function()
    -- Esporta le variabili di sessione verso DBus e systemd --user
    -- (l'opzione --systemd sostituisce la chiamata ridondante a systemctl import-environment)
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    -- Notifiche Wayland e cronologia appunti (testo + immagini)
    hl.exec_cmd("mako")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Barra di stato Waybar
    hl.exec_cmd("pkill -x waybar; waybar")

    -- Preferenze GTK / GNOME (un unico processo shell all'avvio)
    hl.exec_cmd(table.concat({
        "gsettings set org.gnome.desktop.interface text-scaling-factor 1.0",
        "gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'",
        "gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Original-Classic'",
        "gsettings set org.gnome.desktop.interface cursor-size 24",
    }, " && "))

    -- OSD Overlay (Wob) per volume e luminosità tramite FIFO
    hl.exec_cmd("rm -f $XDG_RUNTIME_DIR/wob.sock && mkfifo $XDG_RUNTIME_DIR/wob.sock && tail -f $XDG_RUNTIME_DIR/wob.sock | wob")

    -- Inizializzazione profilo display utente
    hl.exec_cmd(LOCAL_BIN .. "/display-control init")
end)
