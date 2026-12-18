#!/usr/bin/env bash
# Thinkpad-x280 — Script di sincronizzazione / installazione dotfiles
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Thinkpad-x280 Setup Script ==="
echo "Directory repository: $REPO_DIR"

install_user_dotfiles() {
    echo "[*] Installazione dotfiles utente in $HOME..."
    mkdir -p "$HOME/.config" "$HOME/.local/bin"

    # Hyprland
    if [ -d "$REPO_DIR/dotfiles/hypr" ]; then
        mkdir -p "$HOME/.config/hypr"
        cp -rn "$REPO_DIR/dotfiles/hypr/"* "$HOME/.config/hypr/"
        echo "  [+] Hyprland configurato in ~/.config/hypr"
    fi

    # Waybar
    if [ -d "$REPO_DIR/dotfiles/waybar" ]; then
        mkdir -p "$HOME/.config/waybar"
        cp -rn "$REPO_DIR/dotfiles/waybar/"* "$HOME/.config/waybar/"
        echo "  [+] Waybar configurato in ~/.config/waybar"
    fi

    # Kitty & MPV
    if [ -d "$REPO_DIR/dotfiles/config/kitty" ]; then
        mkdir -p "$HOME/.config/kitty"
        cp -rn "$REPO_DIR/dotfiles/config/kitty/"* "$HOME/.config/kitty/"
        echo "  [+] Kitty configurato in ~/.config/kitty"
    fi

    if [ -d "$REPO_DIR/dotfiles/config/mpv" ]; then
        mkdir -p "$HOME/.config/mpv"
        cp -rn "$REPO_DIR/dotfiles/config/mpv/"* "$HOME/.config/mpv/"
        echo "  [+] MPV configurato in ~/.config/mpv"
    fi

    # Rofi (Wayland nativo, tema Nord card)
    if [ -d "$REPO_DIR/dotfiles/config/rofi" ]; then
        mkdir -p "$HOME/.config/rofi"
        cp -rn "$REPO_DIR/dotfiles/config/rofi/"* "$HOME/.config/rofi/"
        echo "  [+] Rofi configurato in ~/.config/rofi"
    fi

    # NetworkManager dmenu (menu rete Rofi per Waybar)
    if [ -d "$REPO_DIR/dotfiles/config/networkmanager-dmenu" ]; then
        mkdir -p "$HOME/.config/networkmanager-dmenu"
        cp -ru "$REPO_DIR/dotfiles/config/networkmanager-dmenu/"* "$HOME/.config/networkmanager-dmenu/"
        echo "  [+] networkmanager-dmenu configurato in ~/.config/networkmanager-dmenu"
    fi

    # Yay (AUR mirror vaur.butterfly.so)
    if [ -d "$REPO_DIR/dotfiles/config/yay" ]; then
        mkdir -p "$HOME/.config/yay"
        cp -ru "$REPO_DIR/dotfiles/config/yay/"* "$HOME/.config/yay/"
        echo "  [+] Yay (VAUR mirror) configurato in ~/.config/yay"
    fi

    # Associazioni MIME (imv, Firefox Dev Edition, Nemo, Atril)
    if [ -f "$REPO_DIR/dotfiles/config/mimeapps.list" ]; then
        cp -u "$REPO_DIR/dotfiles/config/mimeapps.list" "$HOME/.config/mimeapps.list"
        echo "  [+] mimeapps.list aggiornato in ~/.config/mimeapps.list"
    fi

    # GTK 3.0 (tema Nemo e segnalibri Samba ProDesk / Vorke)
    if [ -d "$REPO_DIR/dotfiles/config/gtk-3.0" ]; then
        mkdir -p "$HOME/.config/gtk-3.0"
        cp -ru "$REPO_DIR/dotfiles/config/gtk-3.0/"* "$HOME/.config/gtk-3.0/"
        echo "  [+] GTK-3.0 (Nemo + bookmarks Samba) configurato in ~/.config/gtk-3.0"
    fi

    # Client Samba utente (SMB2/3, cifratura SMB3, TCP_NODELAY per GVFS-SMB)
    if [ -f "$REPO_DIR/dotfiles/smb/smb.conf" ]; then
        mkdir -p "$HOME/.smb"
        cp -u "$REPO_DIR/dotfiles/smb/smb.conf" "$HOME/.smb/smb.conf"
        echo "  [+] Client Samba configurato in ~/.smb/smb.conf"
    fi

    # PipeWire (Smart Filter EQ ThinkPad X280)
    if [ -d "$REPO_DIR/dotfiles/config/pipewire" ]; then
        mkdir -p "$HOME/.config/pipewire"
        cp -rn "$REPO_DIR/dotfiles/config/pipewire/"* "$HOME/.config/pipewire/"
        echo "  [+] PipeWire EQ configurato in ~/.config/pipewire"
    fi

    # Systemd user overrides (es. hyprsunset -i)
    if [ -d "$REPO_DIR/dotfiles/config/systemd/user" ]; then
        mkdir -p "$HOME/.config/systemd/user"
        cp -ru "$REPO_DIR/dotfiles/config/systemd/user/"* "$HOME/.config/systemd/user/"
        echo "  [+] Systemd user overrides configurati in ~/.config/systemd/user"
    fi

    # Firefox Developer Edition (user.js anti-clipping & hwaccel)
    if [ -f "$REPO_DIR/dotfiles/firefox/user.js" ]; then
        for profile in "$HOME/.mozilla/firefox/"*.dev-edition-default; do
            if [ -d "$profile" ]; then
                cp -u "$REPO_DIR/dotfiles/firefox/user.js" "$profile/user.js"
                echo "  [+] user.js aggiornato nel profilo Firefox: $(basename "$profile")"
            fi
        done
    fi

    # Zshrc
    if [ -f "$REPO_DIR/dotfiles/zsh/.zshrc" ] && [ ! -f "$HOME/.zshrc" ]; then
        cp "$REPO_DIR/dotfiles/zsh/.zshrc" "$HOME/.zshrc"
        echo "  [+] .zshrc installato in ~/"
    fi

    # Zsh custom completions
    if [ -d "$REPO_DIR/dotfiles/zsh/site-functions" ]; then
        mkdir -p "$HOME/.local/share/zsh/site-functions"
        cp -u "$REPO_DIR/dotfiles/zsh/site-functions/"* "$HOME/.local/share/zsh/site-functions/"
        echo "  [+] Zsh site-functions installate in ~/.local/share/zsh/site-functions"
    fi

    # Profili colore ICC
    if [ -d "$REPO_DIR/assets/icc" ]; then
        mkdir -p "$HOME/.local/share/icc"
        cp -u "$REPO_DIR/assets/icc/"* "$HOME/.local/share/icc/" 2>/dev/null || true
        echo "  [+] Profili colore ICC installati in ~/.local/share/icc"
    fi

    # Scripts
    echo "[*] Copia script in ~/.local/bin/..."
    find "$REPO_DIR/scripts" -type f \( -name "*.sh" -o -name "*.py" -o ! -name "*.*" \) -exec cp -u {} "$HOME/.local/bin/" \;
    chmod +x "$HOME/.local/bin/"* 2>/dev/null || true
    echo "  [+] Script utente aggiornati e resi eseguibili."
}

echo "Scegli un'opzione:"
echo "1) Installa solo dotfiles e script utente (~/.config, ~/.local/bin)"
echo "2) Mostra istruzioni per i file di sistema (root /etc)"
echo "3) Esci"
read -rp "Selezione [1-3]: " choice

case "$choice" in
    1)
        install_user_dotfiles
        echo "[+] Completato con successo!"
        ;;
    2)
        echo ""
        echo "Per installare i file di sistema, eseguire manualmente:"
        echo "  sudo cp -r $REPO_DIR/etc/greetd/* /etc/greetd/"
        echo "  sudo cp -r $REPO_DIR/etc/modprobe.d/* /etc/modprobe.d/"
        echo "  sudo cp -r $REPO_DIR/etc/udev/rules.d/* /etc/udev/rules.d/"
        echo "  sudo cp -r $REPO_DIR/etc/tlp.d/* /etc/tlp.d/"
        echo "  sudo cp -r $REPO_DIR/etc/NetworkManager/* /etc/NetworkManager/"
        echo "  sudo install -o jellyfin -g jellyfin -m 644 $REPO_DIR/etc/jellyfin/*.xml /etc/jellyfin/"
        echo "  sudo usermod -aG render,video jellyfin"
        echo "  sudo mkinitcpio -P"
        echo "  sudo udevadm control --reload-rules && sudo udevadm trigger"
        ;;
    *)
        echo "Operazione annullata."
        exit 0
        ;;
esac
