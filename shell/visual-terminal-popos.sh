#!/bin/bash
# Visual do terminal para Pop!_OS (22.04 e 24.04): zsh, preto com ciano.
#   Instalar:  bash visual-terminal-popos.sh
#   Desfazer:  bash visual-terminal-popos.sh desfazer
#
# Rode com o seu usuario, SEM sudo na frente. A senha e pedida quando precisar.
# As configuracoes ficam em ~/.config/terminal. No ~/.zshrc entra so UMA linha.
set -eu

DIR="$HOME/.config/terminal"
BIN="$HOME/.local/bin"
FONTES="$HOME/.local/share/fonts/JetBrainsMonoNerd"
ZSHRC="$HOME/.zshrc"
MARCA="# visual-terminal"
LINHA_ZSH="[ -f \"\$HOME/.config/terminal/visual.zsh\" ] && source \"\$HOME/.config/terminal/visual.zsh\" $MARCA"
LINHA_GHOSTTY="config-file = ?$DIR/ghostty.conf"
GHOSTTY_CFG="$HOME/.config/ghostty/config"
if [ -s "$HOME/.config/ghostty/config.ghostty" ]; then GHOSTTY_CFG="$HOME/.config/ghostty/config.ghostty"; fi

# Perfil proprio no GNOME Terminal (Pop!_OS 22.04); o seu perfil atual nao muda.
PERFIL="7d1f0c52-3b8e-4c1a-9a64-5e0c1a2b3c4d"
GT_LISTA="org.gnome.Terminal.ProfilesList"
GT_PERFIL="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$PERFIL/"

if [ "$(id -u)" = 0 ]; then echo "Rode sem sudo, com o seu usuario. Nada foi alterado."; exit 1; fi
USUARIO="$(id -un)"

tem_gnome_terminal() {
  command -v gnome-terminal >/dev/null && command -v gsettings >/dev/null \
    && gsettings list-schemas 2>/dev/null | grep -x "$GT_LISTA" >/dev/null
}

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
  if tem_gnome_terminal && [ -s "$DIR/perfil-anterior" ]; then
    gsettings set "$GT_LISTA" default "$(cat "$DIR/perfil-anterior")"
    lista="$(gsettings get "$GT_LISTA" list | sed "s/, '$PERFIL'//; s/'$PERFIL', //")"
    gsettings set "$GT_LISTA" list "$lista"
    rm -f "$DIR/perfil-anterior"
  fi
  if [ -s "$DIR/shell-anterior" ]; then
    sudo chsh -s "$(cat "$DIR/shell-anterior")" "$USUARIO"
    rm -f "$DIR/shell-anterior"
  fi
  echo "Pronto, visual removido. Saia da sessao e entre de novo."
  echo "Os programas continuam instalados, sem afetar nada."
  exit 0
fi

command -v apt-get >/dev/null || { echo "Este script e para Pop!_OS/Ubuntu (apt). Nada foi alterado."; exit 1; }
case "$(uname -m)" in
  x86_64)        RUST=x86_64;  GO=amd64; LG=x86_64; EZA=x86_64-unknown-linux-musl ;;
  aarch64|arm64) RUST=aarch64; GO=arm64; LG=arm64;  EZA=aarch64-unknown-linux-gnu ;;
  *) echo "Processador nao suportado: $(uname -m). Nada foi alterado."; exit 1 ;;
esac

echo "==> 1/4 Instalando a base pelo apt (vai pedir sua senha)"
sudo apt-get update || echo "Aviso: algum repositorio falhou ao atualizar. Continuando."
sudo apt-get install -y zsh git curl ca-certificates unzip fontconfig \
  zoxide bat zsh-autosuggestions zsh-syntax-highlighting

mkdir -p "$DIR" "$BIN"
export PATH="$BIN:$PATH"
FALHAS=""
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

baixar() { # programa, repositorio no GitHub, padrao do nome do arquivo
  echo "    $1"
  pasta="$TMP/$1"; mkdir -p "$pasta/x"
  url="$(curl -fsSL "https://api.github.com/repos/$2/releases/latest" \
    | grep -o '"browser_download_url": *"[^"]*"' | cut -d'"' -f4 \
    | grep -iE "/$3\$" | sed -n 1p || true)"
  if [ -n "$url" ] && curl -fsSL -o "$pasta/pacote" "$url"; then
    case "$url" in
      *.zip) unzip -q "$pasta/pacote" -d "$pasta/x" || true ;;
      *)     tar -xzf "$pasta/pacote" -C "$pasta/x" || true ;;
    esac
    achado="$(find "$pasta/x" -type f -name "$1" | sed -n 1p)"
    if [ -n "$achado" ] && install -m 755 "$achado" "$BIN/$1"; then return 0; fi
  fi
  FALHAS="$FALHAS $1"
}
tem() { command -v "$1" >/dev/null; }

echo "==> 2/4 Baixando os programas do GitHub para ~/.local/bin"
tem starship || baixar starship starship/starship "starship-$RUST-unknown-linux-musl\.tar\.gz"
# O fzf do apt e antigo demais para o Ctrl+R e o Ctrl+T
fzf --zsh >/dev/null 2>&1 || baixar fzf junegunn/fzf "fzf-[0-9.]+-linux_$GO\.tar\.gz"
tem eza      || baixar eza eza-community/eza "eza_$EZA\.tar\.gz"
tem lazygit  || baixar lazygit jesseduffield/lazygit "lazygit_[0-9.]+_linux_$LG\.tar\.gz"
tem yazi     || baixar yazi sxyazi/yazi "yazi-$RUST-unknown-linux-musl\.zip"
# No Ubuntu/Pop o bat se chama batcat
if ! tem bat && tem batcat; then ln -s "$(command -v batcat)" "$BIN/bat"; fi

if [ ! -d "$DIR/fzf-tab" ]; then
  git clone --quiet --depth 1 https://github.com/Aloxaf/fzf-tab "$DIR/fzf-tab" || FALHAS="$FALHAS fzf-tab"
fi

if [ ! -d "$FONTES" ]; then
  echo "    fonte JetBrainsMono Nerd Font"
  mkdir -p "$TMP/fonte"
  if curl -fsSL -o "$TMP/fonte.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip \
    && unzip -q "$TMP/fonte.zip" -d "$TMP/fonte"; then
    mkdir -p "$FONTES"
    find "$TMP/fonte" -name '*.ttf' -exec cp {} "$FONTES/" \;
    fc-cache -f "$FONTES" || true
  else
    FALHAS="$FALHAS fonte"
  fi
fi

echo "==> 3/4 Criando as configuracoes"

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
unfocused-split-opacity = 0.55
font-size = 13
cursor-style = bar
mouse-hide-while-typing = true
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

typeset -U path
path=("$HOME/.local/bin" $path)
_vt_dir="$HOME/.config/terminal"
_vt_share=/usr/share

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

echo "==> 4/4 Conferindo e ativando"
if ! zsh -n "$DIR/visual.zsh"; then
  echo "Erro na configuracao do zsh. Seu .zshrc e seu shell nao foram alterados."; exit 1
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
if tem ghostty; then ativar "$GHOSTTY_CFG" "$LINHA_GHOSTTY" "$LINHA_GHOSTTY"; fi

if tem_gnome_terminal; then
  p() { gsettings set "$GT_PERFIL" "$1" "$2" 2>/dev/null || true; }
  p visible-name "Preto e ciano"
  p use-theme-colors false
  p background-color "#000000"
  p foreground-color "#d5e6ea"
  p palette "['#10181b','#ff5c70','#4be3a4','#ffcb6b','#4da3ff','#c792ea','#00e5ff','#c4d3d7','#56707a','#ff8492','#7cf0c0','#ffdc96','#82bfff','#ddb3f5','#7df2ff','#ffffff']"
  p use-theme-transparency false
  p use-transparent-background true
  p background-transparency-percent 12
  p cursor-shape ibeam
  if [ -d "$FONTES" ]; then
    p use-system-font false
    p font "JetBrainsMono Nerd Font 13"
  fi
  lista="$(gsettings get "$GT_LISTA" list)"
  case "$lista" in
    *"$PERFIL"*) ;;
    *"[]"*) gsettings set "$GT_LISTA" list "['$PERFIL']" ;;
    *) gsettings set "$GT_LISTA" list "${lista%]}, '$PERFIL']" ;;
  esac
  atual="$(gsettings get "$GT_LISTA" default | tr -d "'")"
  if [ "$atual" != "$PERFIL" ]; then
    printf '%s\n' "$atual" > "$DIR/perfil-anterior"
    gsettings set "$GT_LISTA" default "$PERFIL"
  fi
fi

SHELL_ATUAL="$(getent passwd "$USUARIO" | cut -d: -f7)"
case "$SHELL_ATUAL" in
  */zsh) ;;
  *)
    if sudo chsh -s "$(command -v zsh)" "$USUARIO"; then
      printf '%s\n' "$SHELL_ATUAL" > "$DIR/shell-anterior"
    else
      FALHAS="$FALHAS troca-do-shell"
    fi ;;
esac

echo
if [ -n "$FALHAS" ]; then
  echo "Nao deu certo:$FALHAS. O resto funciona; rode o script de novo para tentar outra vez."
fi
echo "Pronto! Saia da sessao e entre de novo para o zsh virar o padrao."
echo "Para ver agora, sem sair: exec zsh"
