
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

# ```Agent skills```<br>

Skills compartilhadas entre Claude Code, Codex, Antigravity e Cursor (ex.: `orquestrar-orca`, para orquestrar demandas no Orca). Instalação e uso em [agent-skills/README.md](agent-skills/README.md).

```bash
./agent-skills/install.sh --orca
```
