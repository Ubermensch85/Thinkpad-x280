#!/bin/bash
# ~/.config/waybar/scripts/gammastep_status.sh
# Stato filtro luce blu (hyprsunset / display-control) — zero-fork bash

STATE_FILE="$HOME/.cache/display_state"
state="day"

if [[ -r "$STATE_FILE" ]]; then
    read -r state < "$STATE_FILE"
else
    printf 'day\n' > "$STATE_FILE"
fi

if [[ "$state" == "night" ]]; then
    printf '{"text": "󰖔", "tooltip": "Filtro luce blu attivo", "class": "attivo"}\n'
else
    printf '{"text": "󰖨", "tooltip": "Filtro luce blu disattivato", "class": "nonattivo"}\n'
fi
