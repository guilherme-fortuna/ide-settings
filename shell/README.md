
# ```Aliases Git```<br>

C:\Program Files\Git\etc\profile.d

#### #Terminal
``````alias c='clear'``````<br>

#### #Git
```alias gs='git status'```<br>
```alias ga='git add .'```<br>
```alias gc='git commit'```<br>
```alias gck='git checkout'```<br>
```alias gp='git pull'```<br>
```alias gps='git push'```<br>
```alias lau='git push'```<br>
```alias tome='git push'```<br>
```alias gm='git commit -m'```<br>
```alias wip="git add .;git commit -m 'wip'"```<br>
```alias wips="git add .;git commit -m 'wip';git push"```<br>
```alias hotf="git add .;git commit -m 'hotfix';git push"```<br>
```alias alt="git add .;git commit -m 'alt';git push"```<br>
```alias refactor="git add .;git commit -m 'refactor';git push"```<br>
```alias empty="git add .;git commit -m 'empty';git push"```<br>
```alias hreset="git reset --hard HEAD"```<br>
```alias reset="git reset --hard"```<br>
```alias gclean="git clean -fxd"```<br>
```alias gl="git log"```<br>
```alias gam="git add .; git commit -m"```<br>
```alias gb="git branch"```<br>


#### #Laravel
```alias pa='php artisan'```<br>
```alias a='php artisan'```<br>
```alias amfs='a migrate:fresh --seed'```<br>
```alias amf='a migrate:fresh'```<br>
```alias amr='a migrate:rollback'```<br>
```alias am='a migrate'```<br>
```alias amm='a make:migration'```<br>
```alias arl='a route:list'```<br>
```alias aqueue='a queue'```<br>
```alias aql='a queue:listen'```<br>
```alias aqw='a queue:work'```<br>
```alias aqwh='a queue:work --queue=high,default'```<br>
```alias amodel='a make:model'```<br>
```alias acontrol='a make:controller'```<br>
```alias at='a test'```<br>
```alias atf='a test --filter= '```<br>
```alias avc='a view:clear; a cache:clear; a config:clear'```<br>

# Instalar os aliases

No macOS, no Linux ou no Git Bash, a partir da raiz do repositório:

```bash
bash shell/instalar-aliases.sh            # liga
bash shell/instalar-aliases.sh desfazer   # desliga
```

O terminal lê o `aliases.sh` direto do repositório: para mudar um atalho, edite o arquivo e abra uma aba nova.

# Visual do terminal

zsh com tema preto e ciano: prompt com git (Starship), sugestões do histórico, comandos coloridos e menus de busca.

| Sistema | Instalar | Desfazer |
|---|---|---|
| macOS (precisa do Homebrew) | `bash shell/visual-terminal.sh` | `bash shell/visual-terminal.sh desfazer` |
| Pop!_OS 22.04 e 24.04 (sem `sudo` na frente) | `bash shell/visual-terminal-popos.sh` | `bash shell/visual-terminal-popos.sh desfazer` |

Rode a partir da raiz do repositório. As configurações ficam em `~/.config/terminal`, e o `~/.zshrc` recebe só uma linha, com backup antes.

Depois de instalar:

- **macOS:** feche o terminal com Cmd+Q e abra de novo.
- **Pop!_OS:** saia da sessão e entre de novo. O shell padrão passa de bash para zsh, que não lê o `~/.bashrc`.
- **Ícones em quadradinhos:** escolha a fonte `JetBrainsMono Nerd Font` no terminal.

| Atalho | O que faz |
|---|---|
| Tab | Menu de completar com busca |
| Ctrl+R | Busca no histórico |
| Ctrl+T | Busca arquivos com prévia |
| `y` | Navega pelas pastas |
| `lg` | Painel do git (lazygit) |
| `z nome` | Pula para uma pasta já visitada |
| `ll`, `la`, `lt` | Listam arquivos com ícones |
| Ctrl+Option+T | Terminal suspenso (só no Ghostty do macOS) |

O `aliases.sh` também define `ll`, mas, se usar os dois, vale o do visual.
