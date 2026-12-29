#!/bin/bash
# Visual do terminal: Ghostty + zsh, preto com ciano.
#   Instalar:  bash visual-terminal.sh
#   Desfazer:  bash visual-terminal.sh desfazer
#
# Tudo fica em ~/.config/terminal. Nos seus arquivos entra so UMA linha
# (no ~/.zshrc e na config do Ghostty), com backup antes.
set -eu

DIR="$HOME/.config/terminal"
ZSHRC="$HOME/.zshrc"
MARCA="# visual-terminal"
LINHA_ZSH="[ -f \"\$HOME/.config/terminal/visual.zsh\" ] && source \"\$HOME/.config/terminal/visual.zsh\" $MARCA"
LINHA_GHOSTTY="config-file = ?$DIR/ghostty.conf"
APP_SUPPORT="$HOME/Library/Application Support/com.mitchellh.ghostty"

# Usa a config do Ghostty que ja existir; se nao houver, cria a padrao.
GHOSTTY_CFG="$HOME/.config/ghostty/config"
for f in "$HOME/.config/ghostty/config.ghostty" "$APP_SUPPORT/config" "$APP_SUPPORT/config.ghostty"; do
  if [ -s "$f" ]; then GHOSTTY_CFG="$f"; fi
done

remover_linha() { # arquivo, texto
  [ -f "$1" ] || return 0
  tmp="$(mktemp)"
  grep -vF -- "$2" "$1" > "$tmp" || true
  cat "$tmp" > "$1"
  rm -f "$tmp"
}

if [ "${1:-}" = "desfazer" ]; then
  remover_linha "$ZSHRC" "$MARCA"
  remover_linha "$GHOSTTY_CFG" "$LINHA_GHOSTTY"
  echo "Pronto, visual removido. Feche o Ghostty com Cmd+Q e abra de novo."
  echo "Os programas do Homebrew continuam instalados, sem afetar nada."
  exit 0
fi

BREW="$(command -v brew || true)"
if [ -z "$BREW" ] && [ -x /opt/homebrew/bin/brew ]; then BREW=/opt/homebrew/bin/brew; fi
if [ -z "$BREW" ]; then echo "Homebrew nao encontrado. Nada foi alterado."; exit 1; fi

echo "==> 1/3 Instalando os programas"
export HOMEBREW_NO_INSTALL_UPGRADE=1
"$BREW" install starship fzf zoxide eza bat lazygit yazi \
  zsh-autosuggestions zsh-syntax-highlighting
"$BREW" install --cask font-jetbrains-mono-nerd-font \
  || echo "Aviso: a fonte nao instalou. No Ghostty nao faz falta."

mkdir -p "$DIR"
if [ ! -d "$DIR/fzf-tab" ]; then
  git clone --quiet --depth 1 https://github.com/Aloxaf/fzf-tab "$DIR/fzf-tab" \
    || echo "Aviso: o menu do Tab nao baixou. O resto funciona sem ele."
fi

echo "==> 2/3 Criando as configuracoes"

cat > "$DIR/ghostty.conf" <<'EOF'
# --- Cores: preto com ciano ---
background = #000000
foreground = #d5e6ea
cursor-color = #00e5ff
selection-background = #00495a
selection-foreground = #ffffff
palette = 0=#10181b
palette = 1=#ff5c70
palette = 2=#4be3a4
palette = 3=#ffcb6b
palette = 4=#4da3ff
palette = 5=#c792ea
palette = 6=#00e5ff
palette = 7=#c4d3d7
palette = 8=#56707a
palette = 9=#ff8492
palette = 10=#7cf0c0
palette = 11=#ffdc96
palette = 12=#82bfff
palette = 13=#ddb3f5
palette = 14=#7df2ff
palette = 15=#ffffff

# --- Janela ---
background-opacity = 0.88
background-blur = 24
window-padding-x = 14
window-padding-y = 10
window-padding-balance = true
macos-titlebar-style = transparent
unfocused-split-opacity = 0.55
font-size = 14
cursor-style = bar
mouse-hide-while-typing = true

# --- Terminal suspenso: Ctrl+Option+T em qualquer app ---
quick-terminal-position = top
keybind = global:ctrl+alt+t=toggle_quick_terminal
EOF

cat > "$DIR/starship.toml" <<'EOF'
add_newline = true
format = """
[╭─](#1c6b78)$directory$git_branch$git_status$python
[╰─](#1c6b78)$character"""
right_format = "$cmd_duration$time"

[directory]
style = "bold #00e5ff"
format = "[ \uF07C $path ]($style)[$read_only]($read_only_style)"
truncation_length = 4
truncation_symbol = "…/"

[git_branch]
symbol = "\uE0A0 "
style = "#c792ea"
format = "[$symbol$branch ]($style)"

[git_status]
style = "#ffcb6b"
format = "([$all_status$ahead_behind ]($style))"
modified = "~$count "
untracked = "?$count "
staged = "+$count "
deleted = "-$count "
ahead = "⇡$count "
behind = "⇣$count "

[python]
format = "[($virtualenv )](#4be3a4)"

[character]
success_symbol = "[❯](bold #00e5ff)"
error_symbol = "[❯](bold #ff5c70)"

[cmd_duration]
min_time = 2000
format = "[$duration ](#ffcb6b)"

[time]
disabled = false
time_format = "%H:%M"
format = "[$time](#56707a)"
EOF

cat > "$DIR/visual.zsh" <<'EOF'
# Carregado pelo ~/.zshrc. So age em terminais interativos.
[[ -o interactive ]] || return 0

if (( ! $+commands[brew] )) && [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
_vt_dir="$HOME/.config/terminal"
_vt_share="${HOMEBREW_PREFIX:-/opt/homebrew}/share"

# Historico grande e compartilhado entre abas
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE

# Autocompletar
if (( ! $+functions[compdef] )); then
  fpath=("$_vt_share/zsh/site-functions" $fpath)
  autoload -Uz compinit && compinit -i
fi
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always $realpath'

# Busca: Ctrl+R (historico) e Ctrl+T (arquivos, com previa)
export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border=rounded \
--color=bg+:#00303a,fg+:#ffffff,hl:#00e5ff,hl+:#00e5ff,border:#1c6b78 \
--color=prompt:#00e5ff,pointer:#00e5ff,marker:#4be3a4,info:#56707a"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {} 2>/dev/null || eza -1 --icons --color=always {}'"
(( $+commands[fzf] )) && source <(fzf --zsh)

[[ -r "$_vt_dir/fzf-tab/fzf-tab.plugin.zsh" ]] && source "$_vt_dir/fzf-tab/fzf-tab.plugin.zsh"

# Atalhos. ls, cat e cd continuam originais, para nao confundir os agentes de IA.
alias ll='eza -l --icons --git --group-directories-first'
alias la='eza -la --icons --git --group-directories-first'
alias lt='eza --tree --level=2 --icons --git-ignore'
alias lg='lazygit'

# y: navega pelas pastas; ao sair com q, o terminal fica na pasta escolhida
y() {
  local tmp="$(mktemp -t yazi-cwd.XXXXXX)" cwd
  yazi "$@" --cwd-file="$tmp"
  cwd="$(<"$tmp")"
  [[ -n "$cwd" && "$cwd" != "$PWD" ]] && builtin cd -- "$cwd"
  command rm -f -- "$tmp"
}

(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
if (( $+commands[starship] )); then
  export STARSHIP_CONFIG="$_vt_dir/starship.toml"
  eval "$(starship init zsh)"
fi

# Sugestoes enquanto digita e comandos coloridos (nesta ordem, por ultimo)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#56707a'
for _vt_p in zsh-autosuggestions zsh-syntax-highlighting; do
  [[ -r "$_vt_share/$_vt_p/$_vt_p.zsh" ]] && source "$_vt_share/$_vt_p/$_vt_p.zsh"
done
unset _vt_p _vt_dir _vt_share
true
EOF

echo "==> 3/3 Conferindo e ativando"
if ! zsh -n "$DIR/visual.zsh"; then
  echo "Erro na configuracao do zsh. Seu .zshrc nao foi alterado."; exit 1
fi
GBIN=/Applications/Ghostty.app/Contents/MacOS/ghostty
if [ -x "$GBIN" ] && ! "$GBIN" +validate-config --config-file="$DIR/ghostty.conf"; then
  echo "Aviso: o Ghostty nao reconheceu a opcao acima e vai ignora-la. Me mande essa mensagem."
fi

DATA="$(date +%Y%m%d-%H%M%S)"
ativar() { # arquivo, texto a procurar, linha
  mkdir -p "$(dirname "$1")"
  if [ -f "$1" ]; then
    if grep -qF -- "$2" "$1"; then return 0; fi
    cp "$1" "$1.backup-$DATA"
    echo "Backup: $1.backup-$DATA"
  fi
  printf '\n%s\n' "$3" >> "$1"
}
ativar "$ZSHRC" "$MARCA" "$LINHA_ZSH"
ativar "$GHOSTTY_CFG" "$LINHA_GHOSTTY" "$LINHA_GHOSTTY"

echo
echo "Pronto! Feche o Ghostty com Cmd+Q e abra de novo."
