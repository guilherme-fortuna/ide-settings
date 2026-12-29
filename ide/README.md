# IDE — VS Code e forks

`settings.json` por stack. Servem para o VS Code e para os editores baseados nele (Antigravity IDE, Cursor).

| Arquivo | Para quê |
|---|---|
| [`vscode/default.json`](vscode/default.json) | Base geral: terminal (Git Bash no Windows), tema e editor |
| [`vscode/laravel-settings.json`](vscode/laravel-settings.json) | Projetos Laravel/PHP (phpfmt, formatação de PHP) |
| [`vscode/react-settings.json`](vscode/react-settings.json) | Projetos React/front-end |

O [`instalar.sh`](../instalar.sh) da raiz aplica o `default.json`, os binds e as extensões no VS Code, no Cursor e no Antigravity:

| Arquivo | Para quê |
|---|---|
| [`vscode/keybindings.macos.json`](vscode/keybindings.macos.json) | Binds do macOS: Cmd+\` abre o terminal, Cmd+R lista os projetos |
| `vscode/keybindings.json` | Binds do Windows e do Linux (criado por `bash instalar.sh exportar`) |
| [`vscode/extensions.txt`](vscode/extensions.txt) | Extensões, uma por linha |

## Onde colar à mão

Abra a paleta de comandos (`Ctrl+Shift+P` no Windows, `Cmd+Shift+P` no macOS) → **Preferences: Open User Settings (JSON)** e cole o conteúdo do arquivo. Para valer só num projeto, use `.vscode/settings.json` dentro dele.

| Sistema | Arquivo de configurações do usuário |
|---|---|
| Windows | `%APPDATA%\Code\User\settings.json` |
| macOS | `~/Library/Application Support/Code/User/settings.json` |

Nos forks, troque `Code` pelo nome do editor na pasta (por exemplo `Cursor`).

O `default.json` tem caminhos do Windows (`C:\Program Files\Git\bin\bash.exe`); no macOS esses campos são ignorados.
