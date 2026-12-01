# ADE — ambiente de desenvolvimento com agentes

Skills no formato `SKILL.md` (padrão aberto de Agent Skills), compartilhadas entre Claude Code, Codex, Antigravity CLI e Cursor.

| Skill | Para quê |
|---|---|
| [`orquestrar-orca`](skills/orquestrar-orca/SKILL.md) | Orquestrar uma demanda no Orca: calcula a complexidade de cada tarefa e escolhe o agente mais barato que dá conta |

## Instalar

```bash
cd ~/Herd/ide-settings
./ade/install.sh --orca
```

- Sem `--orca`, só liga as skills deste repo.
- Com `--orca`, também instala a skill `orchestration` do Orca, que ensina os comandos `orca orchestration` ao orquestrador. Precisa do Node.js (`npx`).
- `--unlink` remove os links criados pelo script.

O script não copia nada: cria um link simbólico de cada skill de `ade/skills/` em cada pasta abaixo. Skill nova = uma pasta nova em `ade/skills/<nome>/SKILL.md` e rodar o script de novo. Para atualizar, edite o `SKILL.md` aqui (ou dê `git pull`) e todos os agentes já enxergam a mudança.

| Agente | Pasta global | Como chamar a skill |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `/orquestrar-orca` |
| Codex | `~/.codex/skills/` | `$orquestrar-orca` ou `/skills` |
| Antigravity CLI (`agy`) | `~/.gemini/skills/` | `/orquestrar-orca` |
| Cursor | `~/.agents/skills/` (também lê `~/.claude/skills/`) | `/orquestrar-orca` |

## Usar no Orca

A skill vai no agente que você abre como **orquestrador** no Orca, não nos workers. Os workers recebem só a spec que o orquestrador escreve.

No começo da conversa com o orquestrador:

```text
/orquestrar-orca Implementar o filtro por data na listagem de processos.
```

Chamar pelo nome garante que a skill seja carregada. Escrever "você vai orquestrar esta demanda" também costuma funcionar, mas aí depende do modelo decidir carregá-la.

O orquestrador precisa das duas skills:

- `orchestration` (do Orca): **como** despachar (comandos, tarefas, mensagens).
- `orquestrar-orca` (daqui): **para quem** despachar (complexidade e escolha do agente).

Prefira Claude ou Codex como orquestrador. O Gemini 3.8 Flash funciona melhor como worker.

## Não faça

- Não importe o `SKILL.md` com `@` no `CLAUDE.md`/`AGENTS.md` do projeto: o `@` carrega o arquivo em toda sessão, inclusive nas dos workers. Como skill, ele só entra no contexto quando é chamado.

## Ajustar a escolha de agentes

A tabela da seção 3 do `SKILL.md` define qual agente atende cada dificuldade. Ao trocar de modelo, edite só essa tabela, conferindo os IDs com `orca agent installed`.
