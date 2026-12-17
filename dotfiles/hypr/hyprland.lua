-- =============================================================================
-- ~/.config/hypr/hyprland.lua
-- Hyprland 0.57.2 — Configurazione Modulare Lua
-- Hardware: ThinkPad X280 (Intel Kaby Lake HD Graphics 620)
-- Documentazione ufficiale: https://wiki.hypr.land/configuring/
-- =============================================================================
--
-- Architettura dei moduli (ordine coerente con il ciclo di vita ufficiale):
--   1. configs.execs       — Variabili d'ambiente Wayland e autostart sessione
--   2. configs.monitors    — Display, profilo ICC, scaling e helper clamshell
--   3. configs.core        — Motore compositor, rendering, cursor, misc, layout
--   4. configs.appearance  — Tema visivo, bordi, blur, ombre, curve e animazioni
--   5. configs.input       — Tastiera IT, touchpad, gesture 3 dita e TrackPoint
--   6. configs.binds       — Keybindings, dispatchers nativi e clamshell mode
--   7. configs.rules       — Window rules e layer rules (con nomi espliciti)
-- =============================================================================

require("configs.execs")
require("configs.monitors")
require("configs.core")
require("configs.appearance")
require("configs.input")
require("configs.binds")
require("configs.rules")
