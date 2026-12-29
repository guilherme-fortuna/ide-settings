#!/bin/bash
# Liga os atalhos do aliases.sh no seu terminal (macOS, Linux ou Git Bash).
#   Instalar:  bash shell/instalar-aliases.sh
#   Desfazer:  bash shell/instalar-aliases.sh desfazer
#
# O terminal passa a ler o aliases.sh direto do repositorio: para mudar um
# atalho, edite o arquivo (ou de git pull) e abra uma aba nova.
# Se mudar o repositorio de pasta, rode de novo.
set -eu

ALIASES="$(cd "$(dirname "$0")" && pwd)/aliases.sh"
MARCA="# ide-settings-aliases"
LINHA="[ -f \"$ALIASES\" ] && . \"$ALIASES\" $MARCA"
ACAO="${1:-instalar}"

case "$ACAO" in
  instalar|desfazer) ;;
  *) echo "Uso: bash $0 [desfazer]"; exit 1 ;;
esac
[ -f "$ALIASES" ] || { echo "Nao achei $ALIASES. Nada foi alterado."; exit 1; }

case "${SHELL:-}" in
  */zsh) PADRAO="$HOME/.zshrc" ;;
  *)     PADRAO="$HOME/.bashrc" ;;
esac

for RC in "$HOME/.zshrc" "$HOME/.bashrc"; do
  # Mexe no arquivo do shell padrao e no outro, se ele ja existir
  if [ ! -f "$RC" ]; then
    if [ "$ACAO" = desfazer ] || [ "$RC" != "$PADRAO" ]; then continue; fi
    : > "$RC"
  fi

  if [ "$ACAO" = desfazer ]; then
    grep -qF -- "$MARCA" "$RC" || continue
  elif grep -qxF -- "$LINHA" "$RC"; then
    echo "Ja estava ligado em $RC"
    continue
  fi

  if [ -s "$RC" ]; then cp "$RC" "$RC.backup-$(date +%Y%m%d-%H%M%S)"; fi
  TMP="$(mktemp)"
  grep -vF -- "$MARCA" "$RC" > "$TMP" || true
  if [ "$ACAO" = instalar ]; then printf '%s\n' "$LINHA" >> "$TMP"; fi
  cat "$TMP" > "$RC"
  rm -f "$TMP"
  if [ "$ACAO" = instalar ]; then echo "Ligado em $RC"; else echo "Removido de $RC"; fi
done

echo "Pronto! Abra uma aba nova do terminal."
