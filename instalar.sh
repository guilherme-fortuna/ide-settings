#!/bin/bash
# Prepara uma maquina com as minhas configuracoes (macOS, Pop!_OS/Ubuntu ou Git Bash).
#
#   bash instalar.sh                    git + aliases + config, binds e extensoes do editor
#   bash instalar.sh --visual           tudo acima + visual do terminal (macOS e Pop!_OS)
#   bash instalar.sh editor             so o editor, trocando sem perguntar (com backup)
#   bash instalar.sh editor Code        idem, em um editor so (Code, Cursor, Antigravity)
#   bash instalar.sh exportar           salva no repo os binds e extensoes desta maquina
#   bash instalar.sh exportar Cursor    idem, escolhendo o editor (Code, Cursor, Antigravity)
#
# Pode rodar de novo. Antes de trocar um arquivo seu, pergunta e guarda um backup.
set -eu

REPO="$(cd "$(dirname "$0")" && pwd)"
VSCODE="$REPO/ide/vscode"
EXTENSOES="$VSCODE/extensions.txt"
DATA="$(date +%Y%m%d-%H%M%S)"

case "$(uname -s)" in
  Darwin) SO=macos;   BASE="$HOME/Library/Application Support" ;;
  Linux)  SO=linux;   BASE="${XDG_CONFIG_HOME:-$HOME/.config}" ;;
  MINGW*|MSYS*|CYGWIN*) SO=windows; BASE="$(cygpath -u "$APPDATA")" ;;
  *) echo "Sistema nao suportado: $(uname -s)"; exit 1 ;;
esac
# No Mac os atalhos usam Cmd; no Windows e no Linux, Ctrl. Por isso dois arquivos.
if [ "$SO" = macos ]; then BINDS="$VSCODE/keybindings.macos.json"; else BINDS="$VSCODE/keybindings.json"; fi

confirma() { # pergunta; sem terminal para responder, vale "nao"
  [ -t 0 ] || return 1
  printf '%s [s/N] ' "$1"
  read -r resposta || return 1
  case "$resposta" in s|S|sim|Sim|SIM) return 0 ;; *) return 1 ;; esac
}

cli_do_editor() { # imprime o comando do editor, se achar
  case "$1" in Code) app="Visual Studio Code"; cmd=code ;; Cursor) app=Cursor; cmd=cursor ;; *) app="$1"; cmd=antigravity ;; esac
  no_app="/Applications/$app.app/Contents/Resources/app/bin/$cmd"
  if [ "$SO" = macos ] && [ -x "$no_app" ]; then echo "$no_app"; return 0; fi
  command -v "$cmd" 2>/dev/null || true
}

tem_editor() { [ -d "$BASE/$1/User" ] || [ -n "$(cli_do_editor "$1")" ]; }

# ---------------------------------------------------------------- exportar
if [ "${1:-}" = exportar ]; then
  ESCOLHIDO="${2:-}"
  if [ -z "$ESCOLHIDO" ]; then
    for e in Code Antigravity Cursor; do
      if [ -s "$BASE/$e/User/keybindings.json" ]; then ESCOLHIDO="$e"; break; fi
    done
  fi
  if [ -z "$ESCOLHIDO" ]; then echo "Nenhum editor com binds personalizados nesta maquina."; exit 1; fi
  if [ ! -d "$BASE/$ESCOLHIDO/User" ]; then echo "Nao achei o editor $ESCOLHIDO em $BASE."; exit 1; fi
  echo "Exportando do $ESCOLHIDO"
  if [ -s "$BASE/$ESCOLHIDO/User/keybindings.json" ]; then
    cp "$BASE/$ESCOLHIDO/User/keybindings.json" "$BINDS"
    echo "  Binds: ide/vscode/$(basename "$BINDS")"
  else
    echo "  Sem binds personalizados."
  fi
  CLI="$(cli_do_editor "$ESCOLHIDO")"
  if [ -n "$CLI" ] && LISTA="$("$CLI" --list-extensions 2>/dev/null)" && [ -n "$LISTA" ]; then
    printf '%s\n' "$LISTA" | tr -d '\r' | grep -E '^[A-Za-z0-9_-]+\.[A-Za-z0-9._-]+$' > "$EXTENSOES" || true
    echo "  Extensoes: ide/vscode/extensions.txt"
  else
    echo "  Nao consegui listar as extensoes."
  fi
  echo "Confira com 'git diff' antes do commit."
  exit 0
fi

VISUAL=nao
SO_EDITOR=nao
EDITORES="Code Cursor Antigravity"
case "${1:-}" in
  "") ;;
  editor)
    SO_EDITOR=sim
    case "${2:-}" in
      "") ;;
      Code|Cursor|Antigravity) EDITORES="$2" ;;
      *) echo "Editor desconhecido: $2 (use Code, Cursor ou Antigravity)"; exit 1 ;;
    esac ;;
  --visual) VISUAL=sim ;;
  *) sed -n '2,12p' "$0"; exit 1 ;;
esac

if [ "$SO_EDITOR" = nao ]; then
# ---------------------------------------------------------------- git
echo "==> 1/4 Git"
BREW="$(command -v brew || true)"
if [ -z "$BREW" ] && [ -x /opt/homebrew/bin/brew ]; then BREW=/opt/homebrew/bin/brew; fi

# No Mac sem as ferramentas da Apple, o comando git existe mas nao funciona.
if ! git --version >/dev/null 2>&1; then
  if [ "$SO" = macos ] && [ -n "$BREW" ]; then "$BREW" install git
  elif [ "$SO" = macos ]; then
    xcode-select --install || true
    echo "Conclua a instalacao na janela que abriu e rode este script de novo."; exit 1
  elif command -v apt-get >/dev/null; then sudo apt-get update || true; sudo apt-get install -y git
  else echo "Instale o git e rode de novo."; exit 1; fi
fi
git --version

config_git() { # chave, pergunta
  atual="$(git config --global "$1" || true)"
  if [ -n "$atual" ]; then echo "  $1: $atual"; return 0; fi
  if [ -t 0 ]; then
    printf '  %s: ' "$2"; read -r valor || valor=""
    if [ -n "$valor" ]; then git config --global "$1" "$valor"; return 0; fi
  fi
  echo "  $1 ficou vazio. Depois rode: git config --global $1 \"...\""
}
config_git user.name "Seu nome nos commits"
config_git user.email "Seu e-mail nos commits"
if [ -z "$(git config --global init.defaultBranch || true)" ]; then git config --global init.defaultBranch main; fi

# ---------------------------------------------------------------- aliases
echo "==> 2/4 Aliases do terminal"
bash "$REPO/shell/instalar-aliases.sh"
fi

# ---------------------------------------------------------------- editor
if [ "$SO_EDITOR" = sim ]; then echo "==> Editor"; else echo "==> 3/4 Editor"; fi
aplicar() { # origem, destino, nome
  if [ -f "$2" ] && cmp -s "$1" "$2"; then echo "  $3: ja esta igual"; return 0; fi
  if [ -s "$2" ]; then
    if [ "$SO_EDITOR" = nao ] && ! confirma "  $3 ja existe. Trocar pelo do repo (com backup)?"; then
      echo "  $3: NAO aplicado, mantido o seu. Para trocar: bash instalar.sh editor $e"; return 0
    fi
    cp "$2" "$2.backup-$DATA"
    echo "  Backup: $2.backup-$DATA"
  fi
  cp "$1" "$2"
  echo "  $3: aplicado em $2"
}

if ! tem_editor Code && ! tem_editor Cursor && ! tem_editor Antigravity; then
  if [ "$SO" = macos ] && [ -n "$BREW" ] && confirma "Nenhum editor encontrado. Instalar o VS Code?"; then
    "$BREW" install --cask visual-studio-code
  elif [ "$SO" = linux ] && command -v apt-get >/dev/null && confirma "Nenhum editor encontrado. Instalar o VS Code?"; then
    sudo apt-get install -y code || echo "  O apt nao tem o VS Code. Baixe em https://code.visualstudio.com"
  fi
fi

ACHOU=nao
for e in $EDITORES; do
  tem_editor "$e" || continue
  ACHOU=sim
  echo "$e"
  USER_DIR="$BASE/$e/User"
  mkdir -p "$USER_DIR"
  aplicar "$VSCODE/default.json" "$USER_DIR/settings.json" settings.json
  if [ -s "$BINDS" ]; then
    aplicar "$BINDS" "$USER_DIR/keybindings.json" keybindings.json
  else
    echo "  Binds: ainda nao estao no repo. Na maquina que tem os seus: bash instalar.sh exportar"
  fi
  CLI="$(cli_do_editor "$e")"
  if [ -s "$EXTENSOES" ] && [ -n "$CLI" ]; then
    while IFS= read -r ext || [ -n "$ext" ]; do
      ext="${ext%$'\r'}"
      case "$ext" in ""|\#*) continue ;; esac
      if "$CLI" --install-extension "$ext" </dev/null >/dev/null 2>&1; then echo "  + $ext"; else echo "  Falhou: $ext"; fi
    done < "$EXTENSOES"
  fi
done
if [ "$ACHOU" = nao ]; then echo "  Nenhum editor encontrado. Instale um e rode de novo."; fi

if [ "$SO_EDITOR" = sim ]; then echo "Pronto! Feche e abra o editor."; exit 0; fi

# ---------------------------------------------------------------- visual
echo "==> 4/4 Visual do terminal"
if [ "$VISUAL" = nao ]; then echo "  Pulado. Para incluir: bash instalar.sh --visual"
elif [ "$SO" = macos ]; then bash "$REPO/shell/visual-terminal.sh"
elif [ "$SO" = linux ]; then bash "$REPO/shell/visual-terminal-popos.sh"
else echo "  Nao ha versao para Windows."; fi

echo
echo "Pronto! Abra uma aba nova do terminal e reinicie o editor."
