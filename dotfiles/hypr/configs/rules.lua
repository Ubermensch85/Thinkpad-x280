-- =============================================================================
-- ~/.config/hypr/configs/rules.lua
-- Hyprland 0.57.2 — Window Rules e Layer Rules
-- Ref: https://wiki.hypr.land/configuring/core/rules/
--
-- Effetti statici (valutati all'apertura):
--   float, tile, fullscreen, maximize, move, size, center, pseudo,
--   monitor, workspace, pin, no_initial_focus, suppress_event
-- Effetti dinamici (rivalutati al cambio di stato/proprietà):
--   opacity, border_color, border_size, rounding, no_blur, no_shadow,
--   no_focus, idle_inhibit, render_unfocused, no_shortcuts_inhibit, ...
-- =============================================================================

local OPAQUE        = "1.0 override 1.0 override"
local GEFORCE_CLASS = "^([Gg]e[Ff]orce.*|geforcenow-electron)$"

--- Helper idiomatico Lua per finestre floating + centrate.
---@param name string
---@param match table<string, string|number|boolean>
---@param extra? table<string, any>
local function float_centered(name, match, extra)
    local spec = {
        name   = name,
        match  = match,
        float  = true,
        center = true,
    }
    if extra then
        for k, v in pairs(extra) do
            spec[k] = v
        end
    end
    return hl.window_rule(spec)
end

-- ════════════════════════════════════════════════════════════════════════════
-- REGOLE GLOBALI (Comportamento Base & Compatibilità XWayland)
-- ════════════════════════════════════════════════════════════════════════════

-- Ignora richieste arbitrarie di massimizzazione (app Electron, browser, ecc.)
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix drag & drop su XWayland (regola ufficiale Hyprland)
hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- ════════════════════════════════════════════════════════════════════════════
-- DIALOG E FINESTRE MODALI
-- ════════════════════════════════════════════════════════════════════════════

-- Qualsiasi finestra riconosciuta nativamente come modale (Wayland/XWayland)
float_centered("modal-windows", { modal = true })

-- Fallback per dialog che non dichiarano il flag modal (app legacy / XWayland)
float_centered("dialog-titles", {
    title = "^(Open File|Open Folder|Save As|Save File|Salva come|Apri|Preferences|Settings|Impostazioni|Print|Stampa|Alert|Confirm|Error|Warning|About|Find|Search).*$",
})

-- Dialog specifici di Firefox Developer Edition
float_centered("firefox-dialogs", {
    class = "^firefox-developer-edition$",
    title = "^(Opening|Save|Salva|Enter name|Alert|Confirm|Print|About Mozilla).*$",
})

-- Finestre secondarie / sessioni di AnyDesk
float_centered("anydesk-secondary", {
    class = "^(Anydesk)$",
    title = "negative:^(AnyDesk)$",
})

-- ════════════════════════════════════════════════════════════════════════════
-- SISTEMA E UTILITY FLOATING
-- ════════════════════════════════════════════════════════════════════════════

float_centered("polkit-agent",  { class = "^(hyprpolkitagent|org\\.hyprland\\.hyprpolkitagent)$" })
float_centered("floating-term", { class = "^(floating_term)$" }, { size = { 860, 600 }, pin = true })
float_centered("kitty-update",  { class = "^(kitty-update)$" },  { size = { 1050, 680 } })
float_centered("kitty-config",  { class = "^(kitty-config)$" },  { size = { 1050, 700 } })
float_centered("kitty-nmtui",   { class = "^(kitty-nmtui)$" },   { size = { 800, 560 } })
float_centered("hyprpwcenter",  { class = "^(hyprpwcenter|org\\.hyprland\\.hyprpwcenter)$" }, { size = { 820, 560 } })
float_centered("nota-scratch",  { class = "^(Nota)$" },          { size = { 900, 600 }, workspace = "special:notes" })

-- Override dimensioni per Arch Info dentro floating_term
hl.window_rule({
    name   = "floating-term-arch-info",
    match  = { class = "^(floating_term)$", title = "^(Arch Info)$" },
    size   = { 660, 360 },
    center = true,
})

-- Kitty posizionato su workspace 2
hl.window_rule({
    name  = "kitty-ws2",
    match = { class = "^(kitty)$", workspace = "2" },
    float = true,
    size  = { 820, 560 },
    move  = { 690, 150 },
})

-- Editor rapido fly-foot-write
hl.window_rule({
    name         = "fly-foot-write",
    match        = { title = "^(fly-foot-write)$" },
    float        = true,
    border_color = { colors = { "rgb(FFFFFF)", "rgb(000000)" }, angle = 0 },
})

-- ════════════════════════════════════════════════════════════════════════════
-- APPLICAZIONI SPECIFICHE
-- ════════════════════════════════════════════════════════════════════════════

-- Forza opacità piena (1.0) per browser e lettori/editor documenti
-- (mantiene la leggibilità anche se in futuro si abbassa inactive_opacity globale)
hl.window_rule({
    name    = "opaque-apps",
    match   = { class = "^(librewolf|firefox-developer-edition|[Aa]tril|org\\.gnome\\.gitlab\\.somas\\.Apostrophe)$" },
    opacity = OPAQUE,
})

-- MEGAsync: tutte le finestre floating e centrate per evitare layout deformati
float_centered("megasync", { class = "^([Mm][Ee][Gg][Aa][Ss][Yy][Nn][Cc])$" }, {
    opacity = OPAQUE,
})

-- AnyDesk: finestra principale
float_centered("anydesk-main", { class = "^(Anydesk)$", title = "^(AnyDesk)$" }, {
    size        = { 1360, 760 },
    opacity     = OPAQUE,
    border_size = 0,
})

-- Audacious: player audio compatto
float_centered("audacious", { class = "^([Aa]udacious)$" }, {
    size    = { 540, 165 },
    opacity = OPAQUE,
})

-- Dirette Streaming (MPV Picture-in-Picture)
hl.window_rule({
    name      = "mpv-pip",
    match     = { class = "^(mpv-pip)$" },
    float     = true,
    size      = { 560, 315 },
    move      = { 950, 48 },
    opacity   = OPAQUE,
    no_blur   = true,
    no_shadow = true,
})

-- ── GeForce NOW (regole cumulative: base -> launcher / sessione di gioco) ────
-- Base comune: zero trasparenza/blur/ombre, render continuo in background, shortcut libere
hl.window_rule({
    name                 = "geforcenow-base",
    match                = { class = GEFORCE_CLASS },
    opacity              = OPAQUE,
    no_blur              = true,
    no_shadow            = true,
    idle_inhibit         = "focus",
    render_unfocused     = true,
    no_shortcuts_inhibit = true,
})

-- Finestra Launcher ("GeForce NOW"): floating 1280x760 centrata
float_centered("geforcenow-launcher", {
    class = GEFORCE_CLASS,
    title = "^([Gg]e[Ff]orce [Nn][Oo][Ww])$",
}, {
    fullscreen = false,
    size       = { 1280, 760 },
})

-- Sessione Streaming di Gioco ("... su/on GeForce NOW ..."): fullscreen + idle sempre inibito
hl.window_rule({
    name         = "geforcenow-stream",
    match        = { class = GEFORCE_CLASS, title = ".*(su|on) GeForce NOW.*" },
    fullscreen   = true,
    idle_inhibit = "always",
})

-- ════════════════════════════════════════════════════════════════════════════
-- LAYER RULES (Frosted Glass / Blur su Waybar, Rofi e Mako)
-- ════════════════════════════════════════════════════════════════════════════

hl.layer_rule({
    name         = "waybar-blur",
    match        = { namespace = "^waybar$" },
    blur         = true,
    ignore_alpha = 0.5,
})

hl.layer_rule({
    name         = "rofi-blur",
    match        = { namespace = "^rofi$" },
    blur         = true,
    ignore_alpha = 0.2,
    dim_around   = true,
    animation    = "popin 85%",
})

hl.layer_rule({
    name         = "mako-blur",
    match        = { namespace = "^notifications$" },
    blur         = true,
    ignore_alpha = 0.5,
})
