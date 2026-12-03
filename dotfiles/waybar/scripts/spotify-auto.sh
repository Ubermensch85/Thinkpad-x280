#!/bin/bash

# ~/.config/waybar/scripts/spotify-auto.sh
# Gestione automatica barra Spotify basata su eventi D-Bus MPRIS (zero polling)

CONFIG="$HOME/.config/waybar/config-spotify"
STYLE="$HOME/.config/waybar/style.css"

start_bar() {
    if ! pgrep -f "waybar -c $CONFIG" > /dev/null; then
        waybar -c "$CONFIG" -s "$STYLE" >/dev/null 2>&1 &
    fi
}

stop_bar() {
    if pgrep -f "waybar -c $CONFIG" > /dev/null; then
        pkill -f "waybar -c $CONFIG" 2>/dev/null || true
    fi
}

cleanup() {
    # Termina immediatamente il subshell e i processi figli (playerctl / sleep)
    if [[ -n "${LOOP_PID:-}" ]]; then
        pkill -TERM -P "$LOOP_PID" 2>/dev/null || true
        kill -TERM "$LOOP_PID" 2>/dev/null || true
    fi
    stop_bar
    exit 0
}

trap cleanup SIGINT SIGTERM SIGHUP

run_loop() {
    while true; do
        # Ascolto eventi MPRIS nativo D-Bus (zero CPU wakeups)
        playerctl --player=brave -F metadata --format '{{status}}||{{xesam:album}}' 2>/dev/null | while IFS='||' read -r status album; do
            if [[ "$status" == "Playing" && -n "$album" ]]; then
                start_bar
            else
                stop_bar
            fi
        done

        # Se Brave si chiude, chiudi la barra e attendi la riapertura
        stop_bar
        sleep 3
    done
}

# Esecuzione in background + wait: garantisce l'interruzione istantanea su SIGTERM (hyprshutdown)
run_loop &
LOOP_PID=$!
wait "$LOOP_PID"
