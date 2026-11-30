#!/usr/bin/env bash
# skytg24.sh — Lancia Sky TG24 live in mpv
# Dipendenze: curl, jq, mpv

set -euo pipefail

API_URL="https://video.sky.it/api/v1/getLivestream?id=1"

echo "📡 Recupero token stream da Sky..."

# Chiama l'API e salva la risposta
RESPONSE=$(curl -sf "$API_URL") || {
    echo "❌ Errore: impossibile contattare l'API Sky."
    exit 1
}

# Estrai l'URL di streaming direttamente dal campo "streaming_url"
STREAM_URL=$(echo "$RESPONSE" | jq -r '.streaming_url // empty')

if [[ -z "$STREAM_URL" ]]; then
    echo "❌ Errore: streaming_url non trovato nella risposta API."
    echo "Risposta ricevuta:"
    echo "$RESPONSE" | jq .
    exit 1
fi

echo "✅ Stream URL ottenuto."
echo "▶️  Avvio mpv..."

# Disabilita swallow nativo su questo terminale (evita finestra fantasma trasparente)
# e parcheggia il terminale (tiled o floating) su special:swallow fino alla chiusura di mpv
printf '\033]0;noswallow\007'
WIN_JSON=$(hyprctl activewindow -j 2>/dev/null || true)
WIN=$(jq -r '.address // empty' <<< "$WIN_JSON")
WS=$(jq -r '.workspace.id // empty' <<< "$WIN_JSON")
WIN_CLASS=$(jq -r '.class // empty' <<< "$WIN_JSON")

if [[ -n "$WIN" && "$WIN_CLASS" == *kitty* ]]; then
    hyprctl dispatch "hl.dsp.window.move({ workspace = 'special:swallow', follow = false, window = 'address:$WIN' })" >/dev/null 2>&1 || true
    trap 'hyprctl dispatch "hl.dsp.window.move({ workspace = '"${WS:-1}"', follow = true, window = '\''address:'"$WIN"''\'' })" >/dev/null 2>&1 || true' EXIT
fi

mpv \
    --wayland-app-id=mpv-pip \
    --title="Sky TG24 — Diretta" \
    --no-terminal \
    --no-resume-playback \
    --user-agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36" \
    --referrer="https://tg24.sky.it/" \
    --force-seekable=no \
    "$STREAM_URL"
