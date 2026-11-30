#!/usr/bin/env bash
# telemia.sh — Avvia la diretta streaming di Telemia su mpv PIP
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
    --title="Telemia — Diretta" \
    --no-terminal \
    --no-resume-playback \
    "https://playerssl.telemia.tv/fileadmin/hls/TelemiaHD/telemia85_mediachunks.m3u8"
