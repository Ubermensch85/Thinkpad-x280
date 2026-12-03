#!/bin/bash
# Scratchpad veloce "Nota" — migrato da Alacritty a Kitty nativo Wayland
exec kitty --class Nota --config "$HOME/.config/kitty/nota.conf" -e nano "$HOME/nota-$(date +%F).txt"
