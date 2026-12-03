#!/usr/bin/env bash
# ThinkPad X280 — Migrazione completa all'ecosistema nativo Hyprland/Wayland
# Mantiene Atril e Nemo; sostituisce demoni/app legacy X11/GTK con alternative native.
set -euo pipefail

REPO_DIR="/home/ubermensch/Progetti/Thinkpad-x280"

NATIVE_INSTALL=(
    hyprpolkitagent
    hyprlauncher
    hypridle
    hyprlock
    hyprshutdown
    hyprpwcenter
    hyprshot
    imv
    cliphist
)

LEGACY_REMOVE=(
    polkit-kde-agent
    wofi
    rofi
    pavucontrol
    grimblast-git
    feh
    gthumb
    alacritty
    xiccd
    gammastep
    neofetch-git
    connman
    dhcpcd
    hyprshade
)

echo "=== 1. Installazione pacchetti nativi Hyprland / Wayland ==="
sudo pacman -S --needed "${NATIVE_INSTALL[@]}"

echo "=== 2. Rimozione pacchetti legacy / duplicati (Atril e Nemo mantenuti) ==="
TO_REMOVE=()
for pkg in "${LEGACY_REMOVE[@]}"; do
    if pacman -Qq "$pkg" >/dev/null 2>&1; then
        TO_REMOVE+=("$pkg")
    fi
done
if [ "${#TO_REMOVE[@]}" -gt 0 ]; then
    sudo pacman -Rns "${TO_REMOVE[@]}"
else
    echo "Nessun pacchetto legacy da rimuovere."
fi

echo "=== 3. Abilitazione servizi utente systemd nativi Hyprland ==="
systemctl --user daemon-reload
systemctl --user enable --now hyprpaper.service hyprsunset.service hyprpolkitagent.service hypridle.service

echo "=== 4. Avvio demoni sessione corrente (hyprlauncher + cliphist) e reload ==="
pkill -x polkit-kde-authentication-agent-1 2>/dev/null || true
pkill -x hyprlauncher 2>/dev/null || true
nohup hyprlauncher -d >/dev/null 2>&1 &
nohup wl-paste --type text --watch cliphist store >/dev/null 2>&1 &
nohup wl-paste --type image --watch cliphist store >/dev/null 2>&1 &
hyprctl reload >/dev/null 2>&1 || true

echo "=== 5. Aggiornamento liste pacchetti nel repository Git ==="
if [ -d "$REPO_DIR/packages" ]; then
    pacman -Qqen > "$REPO_DIR/packages/pacman-explicit.txt"
    pacman -Qqem > "$REPO_DIR/packages/aur-explicit.txt"
    pacman -Qqe  > "$REPO_DIR/packages/packages.txt"
    echo "Liste pacchetti aggiornate in $REPO_DIR/packages/"
fi

echo ""
echo "Migrazione completata!"
