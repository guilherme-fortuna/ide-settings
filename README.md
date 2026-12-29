# ide-settings

Minhas configurações de IDE (editor e terminal) e de ADE (agentes de IA que desenvolvem comigo).

| Pasta | O que tem | Como usar |
|---|---|---|
| [`ide/vscode/`](ide/vscode/) | `settings.json` do VS Code (e forks: Antigravity, Cursor) por stack | [ide/README.md](ide/README.md) |
| [`shell/`](shell/) | Aliases de terminal (git, Laravel e atalhos gerais) e o [visual do terminal](shell/README.md#visual-do-terminal) para macOS e Pop!_OS | [shell/README.md](shell/README.md) |
| [`ade/`](ade/) | Skills compartilhadas entre Claude Code, Codex, Antigravity e Cursor, e os [modelos por tipo de tarefa](ade/modelos-por-tarefa.md) | [ade/README.md](ade/README.md) |

## Começo rápido

```bash
git clone https://github.com/guilherme-fortuna/ide-settings.git ~/Herd/ide-settings
cd ide-settings
bash instalar.sh          # git, aliases, config e binds do editor (--visual inclui o visual do terminal)
./ade/install.sh --orca   # liga as skills nos agentes e instala a skill do Orca
```

O `instalar.sh` funciona no macOS, no Pop!_OS/Ubuntu e no Git Bash. Antes de trocar um arquivo que já existe, ele pergunta e guarda um backup.

Se o editor ficou com a configuração antiga, `bash instalar.sh editor` aplica a do repositório sem perguntar (também com backup).

Para salvar no repositório os binds e as extensões da máquina atual:

```bash
bash instalar.sh exportar
```
