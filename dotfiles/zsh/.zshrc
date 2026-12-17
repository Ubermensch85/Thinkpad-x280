# ==============================================================================
# ~/.zshrc
# Zsh 5.9.2 — ThinkPad X280 / Arch Linux / Hyprland 0.57.2
#
# Ordine ufficiale di caricamento:
#   1. Opzioni core, ambiente e PATH (typeset -U)
#   2. History avanzata
#   3. Completamento (compinit con cache 24h zero-fork)
#   4. Prompt Nord + Git (vcs_info via add-zsh-hook)
#   5. Alias, funzioni e Zoxide
#   6. Plugin nell'ordine canonico:
#        fzf -> fzf-tab (dopo compinit) -> zsh-autosuggestions
#        -> zsh-syntax-highlighting -> zsh-history-substring-search (ultimo)
# ==============================================================================

# ── 1) Opzioni Core, Sicurezza & Ambiente ────────────────────────────────────
setopt no_clobber       # Impedisce sovrascrittura accidentale con '>' (usa '>|' per forzare)
setopt no_beep          # Disattiva il bell sonoro
setopt auto_cd          # Consente di entrare nelle directory digitando solo il percorso
setopt correct          # Suggerisce correzioni per errori di battitura nei comandi
setopt no_check_jobs    # Non avvisa di job in background alla chiusura della shell
setopt no_hup           # Non invia SIGHUP ai job in background alla chiusura

# PATH deduplicato nativamente da Zsh
typeset -U path PATH
path+=("$HOME/.local/bin")

export EDITOR='micro'
export VISUAL='micro'
export COLORTERM='truecolor'
export GH_NO_KEYRING=1

# Segreti / API keys locali (fuori da Git, permessi 600)
[[ -r "$HOME/.zsh_secrets" ]] && source "$HOME/.zsh_secrets"

# ── 2) History Avanzata ──────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt share_history        # Condivide e salva incrementalmente la history tra sessioni
setopt extended_history     # Salva timestamp e durata dei comandi
setopt hist_ignore_all_dups # Rimuove duplicati meno recenti dalla history
setopt hist_ignore_space    # Ignora comandi che iniziano con spazio
setopt hist_reduce_blanks   # Normalizza spazi superflui
setopt hist_verify          # Mostra il comando espanso prima di eseguirlo

# ── 3) Completamento (compinit con cache giornaliera zero-fork) ──────────────
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)

autoload -Uz compinit bashcompinit
zmodload -F zsh/stat b:zstat
zmodload zsh/datetime

ZSH_COMPDUMP="${ZSH_COMPDUMP:-$HOME/.zcompdump}"
if [[ -r "$ZSH_COMPDUMP" ]] && (( EPOCHSECONDS - $(zstat +mtime "$ZSH_COMPDUMP") < 86400 )); then
    compinit -C -i -d "$ZSH_COMPDUMP"
else
    compinit -i -d "$ZSH_COMPDUMP"
fi
bashcompinit 2>/dev/null

setopt auto_menu
setopt complete_in_word
setopt always_to_end

zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list \
    'm:{a-zA-Z}={A-Za-z}' \
    'r:|[._-]=* r:|=*' \
    'l:|=* r:|=*' \
    'r:|?=**'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#81A1C1}%d%f'
zstyle ':completion:*:warnings' format '%F{#BF616A}nessun risultato%f'
zstyle ':completion:*' complete-options true
zstyle ':completion:*:options' description yes
zstyle ':completion:*:options' auto-description '%d'

# ── 4) Prompt Nord-Arch con Git (vcs_info + add-zsh-hook) ────────────────────
autoload -Uz add-zsh-hook colors vcs_info && colors

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr '%F{#A3BE8C}●%f'
zstyle ':vcs_info:git:*' unstagedstr '%F{#EBCB8B}●%f'
zstyle ':vcs_info:git:*' formats '%F{#81A1C1}[%b]%f %c%u '
zstyle ':vcs_info:git:*' actionformats '%F{#BF616A}[%b|%a]%f %c%u '

_nord_precmd() {
    vcs_info
    print -Pn "\e]0;%~\a"
}
add-zsh-hook precmd _nord_precmd

setopt prompt_subst
PROMPT='%F{#3281EA}%~%f ${vcs_info_msg_0_}%F{#88C0D0}>%F{#81A1C1}>%F{#3281EA}>%f '

# ── 5) FZF Options (Nord + Preview) & Zoxide ─────────────────────────────────
export FZF_DEFAULT_OPTS="\
  --color=fg:#D8DEE9,bg:#2C2C2C,hl:#3281EA \
  --color=fg+:#2C2C2C,bg+:#3281EA,hl+:#EBCB8B \
  --color=info:#81A1C1,prompt:#3281EA,pointer:#BF616A,marker:#A3BE8C \
  --color=spinner:#88C0D0,header:#81A1C1,gutter:#2C2C2C \
  --height=60% --layout=reverse --border=rounded \
  --preview-window=right:50%:wrap \
  --bind='ctrl-/:toggle-preview' \
  --bind='ctrl-y:preview-up' \
  --bind='ctrl-e:preview-down'"

export FZF_CTRL_T_OPTS="\
  --preview 'bat --color=always --style=numbers --line-range=:50 {} 2>/dev/null || eza --tree --icons --level=1 {} 2>/dev/null || cat {}'"

export FZF_ALT_C_OPTS="\
  --preview 'eza --tree --icons --level=2 --color=always {}'"

if command -v zoxide &>/dev/null; then
    eval "$(zoxide init --cmd cd zsh)"
    alias cdi='__zoxide_zi'
fi

# ── 6) Alias Moderni ─────────────────────────────────────────────────────────
if command -v eza &>/dev/null; then
    alias ls='eza -lgh --icons --group-directories-first'
    alias ll='eza -lgha --icons --group-directories-first'
    alias lt='eza --tree --icons --level=2'
    alias lta='eza --tree --icons --level=2 -a'
else
    alias ls='ls --color=auto'
    alias ll='ls -la'
fi

if command -v bat &>/dev/null; then
    alias cat='bat --paging=never'
    alias less='bat --paging=always'
fi

# Sistema & pacchetti
alias update='sudo ~/Scripts/update.sh'
alias cleanup='sudo pacman -Sc && yay -Sc'

# Mount helpers
alias mountntfs='sudo mount -t ntfs-3g -o big_writes,uid=1000,gid=1000,umask=022'
alias mountfat='sudo mount -t vfat -o uid=1000,gid=1000,umask=022'
alias mountexfat='sudo mount -t exfat -o uid=1000,gid=1000,umask=022'

# VPN UniPG
alias vpn='sudo openfortivpn'
alias vpn-stop='sudo pkill -2 openfortivpn'
alias vpn-status='pgrep -a openfortivpn'

# App & streaming
alias feh='feh --scale-down'
alias mpvhdmi='mpv --profile=hdmi'
alias pomodoro='ssh pomo.sairashgautam.com.np'
alias skytg24='bash ~/Scripts/skytg24.sh'
alias telemia='bash ~/Scripts/telemia.sh'
alias tmatrix='tmatrix -C blue -c default'
alias orbita='cd ~/.gemini/antigravity/scratch/server-dashboard && npm run dev'

# ── 7) Funzioni Utili ────────────────────────────────────────────────────────
# Notifica immediata a Waybar al termine di yay
yay() {
    command yay "$@"
    local ret=$?
    pkill -RTMIN+7 -x waybar 2>/dev/null || true
    return $ret
}

bugalalla() {
    bash ~/Scripts/bugalalla.sh "${1:-best}"
}

mkcd() {
    mkdir -p "$1" && cd "$1"
}

extract() {
    if [[ ! -f "$1" ]]; then
        echo "'$1' is not a valid file" >&2
        return 1
    fi
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz)         tar xJf "$1" ;;
        *.tar.zst)        tar --zstd -xf "$1" ;;
        *.tar)            tar xf "$1" ;;
        *.bz2)            bunzip2 "$1" ;;
        *.gz)             gunzip "$1" ;;
        *.zst)            unzstd "$1" ;;
        *.rar)            unrar x "$1" ;;
        *.zip)            unzip "$1" ;;
        *.Z)              uncompress "$1" ;;
        *.7z)             7z x "$1" ;;
        *)                echo "'$1' cannot be extracted via extract()" >&2; return 1 ;;
    esac
}

# Tailscale: switch rapido tra profili (roccella / perugia) con servizio on-demand
ts-roccella() {
    sudo systemctl start tailscaled && tailscale switch roccella && tailscale up
}

ts-perugia() {
    sudo systemctl start tailscaled && tailscale switch perugia && tailscale up
}

ts-off() {
    tailscale down 2>/dev/null
    sudo systemctl stop tailscaled
}

ts-status() {
    if systemctl is-active --quiet tailscaled; then
        echo "tailscaled: attivo"
        tailscale switch --list
        echo ""
        tailscale status
    else
        echo "tailscaled: spento"
    fi
}

# ── 8) Plugin (Ordine Canonico Ufficiale) ────────────────────────────────────
# 8.1) fzf (key-bindings e completamento)
[[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
[[ -r /usr/share/fzf/completion.zsh ]]   && source /usr/share/fzf/completion.zsh

# 8.2) fzf-tab (deve essere caricato DOPO compinit e PRIMA dei plugin che wrappano widget)
if [[ -r /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
    source /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh

    zstyle ':fzf-tab:complete:*' fzf-preview ''
    zstyle ':fzf-tab:complete:*' fzf-flags '--height=60% --layout=reverse'
    zstyle ':fzf-tab:complete:(cd|ls):*' fzf-preview 'eza -1 --color=always --icons $realpath 2>/dev/null || ls -1 --color=always $realpath'
    zstyle ':fzf-tab:complete:(cat|less|nvim|vim|micro|code):*' fzf-preview 'bat --color=always --style=numbers --line-range=:50 $realpath 2>/dev/null || cat $realpath'
    zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word 2>/dev/null'
    zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-):*' fzf-preview 'echo ${(P)word}'
    zstyle ':fzf-tab:complete:kill:argument-rest' fzf-preview 'ps --pid=$word -o pid,ppid,cmd,etime,%mem,%cpu --no-headers'
    zstyle ':fzf-tab:complete:kill:*' fzf-flags '--preview-window=down:3:wrap'
fi

# 8.3) zsh-autosuggestions
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=245"
    ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20

    # Freccia destra: accetta suggerimento solo a fine riga
    _autosuggest_or_forward() {
        if [[ $CURSOR -eq ${#BUFFER} ]]; then
            zle autosuggest-accept
        else
            zle forward-char
        fi
    }
    zle -N _autosuggest_or_forward
    bindkey '^[[C' _autosuggest_or_forward
    bindkey '^E' autosuggest-accept
fi

# 8.4) Keybindings generali (prima di syntax-highlighting / history-substring-search)
bindkey '^[f' forward-word
bindkey '^[b' backward-word
bindkey '^[[1;5A' history-beginning-search-backward  # Ctrl+Up
bindkey '^[[1;5B' history-beginning-search-forward   # Ctrl+Down
bindkey '^T' fzf-file-widget                         # Ctrl+T: file finder
bindkey '^[c' fzf-cd-widget                          # Alt+C: cd interattivo
bindkey '^R' history-incremental-search-backward     # Ctrl+R: ricerca incrementale nativa

# 8.5) zsh-syntax-highlighting (penultimo)
if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# 8.6) zsh-history-substring-search (ULTIMO, dopo zsh-syntax-highlighting come da docs)
if [[ -r /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
fi
