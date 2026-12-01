#!/usr/bin/env bash
# Liga as skills deste repositório em todos os agentes (Claude Code, Codex, Antigravity CLI, Cursor).
#
# Uma cópia só: cada agente recebe um link simbólico para a pasta da skill aqui no repo,
# então editar o SKILL.md e dar `git pull` já atualiza todos.
#
# Uso:
#   ./agent-skills/install.sh            # liga as skills deste repo
#   ./agent-skills/install.sh --orca     # também instala a skill `orchestration` do Orca (via npx)
#   ./agent-skills/install.sh --unlink   # remove os links criados por este script

set -euo pipefail

REPO_SKILLS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Pastas globais de skills de cada agente.
TARGETS=(
  "$HOME/.agents/skills"   # Cursor (e outros que seguem o padrão .agents)
  "$HOME/.claude/skills"   # Claude Code (o Cursor também lê)
  "$HOME/.codex/skills"    # Codex CLI
  "$HOME/.gemini/skills"   # Antigravity CLI (agy) e Gemini CLI
)

# Agentes para a skill `orchestration` do Orca (ids do `npx skills add -a`).
ORCA_AGENTS=(claude-code codex antigravity cursor)

mode="link"
with_orca=0
for arg in "$@"; do
  case "$arg" in
    --unlink) mode="unlink" ;;
    --orca) with_orca=1 ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "Opção desconhecida: $arg" >&2; exit 1 ;;
  esac
done

skills=()
for dir in "$REPO_SKILLS"/*/; do
  [ -f "$dir/SKILL.md" ] && skills+=("$(basename "$dir")")
done

if [ ${#skills[@]} -eq 0 ]; then
  echo "Nenhuma skill encontrada em $REPO_SKILLS" >&2
  exit 1
fi

for target in "${TARGETS[@]}"; do
  for name in "${skills[@]}"; do
    link="$target/$name"
    if [ "$mode" = "unlink" ]; then
      if [ -L "$link" ] && [ "$(readlink "$link")" = "$REPO_SKILLS/$name" ]; then
        rm "$link"
        echo "removido  $link"
      fi
      continue
    fi
    mkdir -p "$target"
    if [ -e "$link" ] && [ ! -L "$link" ]; then
      echo "pulado    $link (já existe uma pasta de verdade aí; não vou sobrescrever)"
      continue
    fi
    ln -sfn "$REPO_SKILLS/$name" "$link"
    echo "ligado    $link -> $REPO_SKILLS/$name"
  done
done

if [ "$mode" = "link" ] && [ "$with_orca" -eq 1 ]; then
  if ! command -v npx >/dev/null 2>&1; then
    echo "npx não encontrado: instale o Node.js para instalar a skill do Orca." >&2
    exit 1
  fi
  for agent in "${ORCA_AGENTS[@]}"; do
    echo "Orca orchestration -> $agent"
    npx --yes skills add stablyai/orca --skill orchestration -g -a "$agent" -y
  done
fi
