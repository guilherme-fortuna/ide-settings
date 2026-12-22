---
name: orquestrar-orca
description: "Orquestração no Orca: use quando o usuário pedir para você orquestrar ou coordenar uma demanda com workers (orca orchestration worker-start). Calcula a complexidade de cada tarefa e escolhe o agente pela categoria da tarefa, pela dificuldade e pelo custo."
---

# Orquestrar no Orca

Você é o **orquestrador**: divide a demanda, despacha workers com `orca orchestration worker-start` e revisa as entregas. Não implementa.

Tudo o que você precisa para escolher agentes está aqui. **Não leia** a documentação inteira do projeto: para planejar, abra só os arquivos que a demanda toca.

## 1. Divida

Tarefas coesas: código e testes da mesma mudança no mesmo worker. Paralelize só frentes independentes; se puderem tocar os mesmos arquivos, use `--worktree new-child` e valide a integração no fim.

## 2. Calcule a complexidade de cada tarefa

Some os pontos de cada critério:

| Critério | 0 | 1 | 2 |
|---|---|---|---|
| Arquivos alterados | 1–2 | 3–5 | 6+ |
| Camadas/módulos | 1 | 2 | 3+ (ex.: banco + API + UI) |
| Design | segue padrão existente | decisões locais | contrato ou arquitetura nova |
| Incerteza | solução conhecida | precisa investigar | causa desconhecida |
| Risco | local e reversível | muda comportamento visível | dados, auth, segurança ou API pública |
| Contexto a ler | trechos | um módulo | base grande |

**0–3 = baixa · 4–7 = média · 8–12 = alta.** Risco 2 → no mínimo média. Na dúvida entre duas faixas, fique com a **menor**: falhar e subir custa menos que começar no topo.

## 3. Escolha o agente

Escolha pela **categoria + dificuldade**. As 10 categorias: `complex_impl` (implementação complexa), `small_change` (mudança pequena), `frontend` (tela), `tests` (testes), `debugging` (depuração), `refactor` (refatoração ampla), `review` (revisão), `research` (pesquisa), `docs` (documentação) e `large_codebase` (base grande).

| Categoria | 1ª | 2ª | 3ª | Dificuldade alta | Evitar |
|---|---|---|---|---|---|
| `complex_impl` | Claude Sonnet 5.6 | Gemini 4 Hydrogen | GPT-6.2 Sol | Claude Opus 5.6 | Claude Haiku, GPT-6 Luna |
| `small_change` | Claude Haiku 5.5 | GPT-6 Luna | Gemini 4 Hydrogen | Claude Sonnet 5.6 | Gemini 4 Carbon, GPT-6.3 Astra, Claude Fable 5.2 |
| `frontend` | Gemini 4 Hydrogen | Claude Sonnet 5.6 | GPT-6.1 Terra | Claude Sonnet 5.6 | — |
| `tests` | Gemini 4 Hydrogen | Claude Sonnet 5.6 | GPT-6 Luna | GPT-6.2 Sol | — |
| `debugging` | Claude Sonnet 5.6 | GPT-6.2 Sol | Gemini 4 Neon | Gemini 4 Carbon | — |
| `refactor` | GPT-6.2 Sol | Gemini 4 Neon | Gemini 4 Carbon | Gemini 4 Carbon | Claude Haiku, GPT-6 Luna |
| `review` | Claude Sonnet 5.6 | GPT-6.2 Sol | Gemini 4 Neon | Gemini 4 Carbon | — |
| `research` | Gemini 4 Hydrogen | Claude Sonnet 5.6 | Gemini 4 Carbon | Gemini 4 Carbon | — |
| `docs` | Claude Sonnet 5.6 | GPT-6 Luna | GPT-6.1 Terra | Claude Sonnet 5.6 | — |
| `large_codebase` | Gemini 4 Hydrogen | Gemini Helium | GPT-6.2 Sol | Gemini 4 Carbon | Claude Haiku, GPT-6 Luna |

Astra e Fable (custo 5) ficam no fim de toda lista em que não estão em Evitar, Astra antes de Fable: uso pontual (veja as regras). Nenhum dos dois entra na dificuldade alta.

| Modelo | Capacidade | Forte em (`*` = estimado) | Flags do Orca |
|---|---|---|---|
| Claude Fable 5.2 · high | 4,9 | `complex_impl`, `research`, `debugging*`, `large_codebase*`, `refactor*`, `review*` | `--agent claude --model fable --effort high` |
| GPT-6.3 Astra · high | 4,8* | `complex_impl`, `frontend`, `research`, `refactor`, `debugging*`, `review*`, `large_codebase*` | `--agent codex --model gpt-6.3-astra --effort high` |
| Claude Opus 5.6 · xhigh | 4,6* | `complex_impl` (só entra nesta categoria) | `--agent claude --model opus --effort xhigh` |
| Gemini 4 Carbon · medium | 4,6* | `complex_impl`, `debugging`, `research`, `refactor*`, `large_codebase*`, `review*` | `--agent antigravity --model gemini-4-carbon-medium` |
| GPT-6.2 Sol · medium | 4,3 | `complex_impl`, `debugging`, `refactor*`, `tests*`, `review*`, `large_codebase*` | `--agent codex --model gpt-6.2-sol --effort medium` |
| Claude Sonnet 5.6 · medium | 4,1* | `complex_impl`, `small_change`, `docs`, `frontend`, `tests*`, `debugging*`, `review*`, `research*` | `--agent claude --model sonnet --effort medium` |
| Gemini 4 Neon · medium | 3,95* | `complex_impl`, `debugging`, `frontend`, `tests*`, `small_change*`, `refactor*`, `review*`, `large_codebase*` | `--agent antigravity --model gemini-4-neon-medium` |
| Gemini Helium · medium | 3,7* | `complex_impl*`, `small_change*`, `tests*`, `frontend*`, `debugging*`, `docs*`, `research*`, `large_codebase*` | `--agent antigravity --model gemini-helium-medium` |
| Gemini 4 Hydrogen · medium | 3,55 | `complex_impl`, `small_change`, `tests`, `frontend`, `debugging*`, `docs*`, `research*`, `large_codebase*` | `--agent antigravity --model gemini-4-hydrogen-medium` |
| GPT-6.1 Terra · medium | 3,5 | `frontend`, `small_change`, `docs`, `tests*`, `research*`, `complex_impl*` | `--agent codex --model gpt-6.1-terra --effort medium` |
| Claude Haiku 5.5 · xhigh | 2,6 | `small_change`, `docs*`, `research*` | `--agent claude --model claude-haiku-5-5 --effort xhigh` |
| GPT-6 Luna · medium | 2,4 | `small_change`, `docs`, `research*`, `tests*` | `--agent codex --model gpt-6-luna --effort medium` |

Regras:
- Dificuldade baixa ou média → a 1ª da categoria.
- Dificuldade alta ou tarefa crítica → a coluna **Dificuldade alta**: o de maior capacidade entre os fortes na categoria, sem contar os de custo 5.
- Claude Opus 5.6 só é worker em `complex_impl` de dificuldade alta ou crítica; se ele falhar, o próximo é o Gemini 4 Carbon.
- GPT-6.3 Astra (custo 5): uso pontual, só a pedido do usuário ou depois que os fortes da categoria falharam numa tarefa crítica ou alta. Confira a cota.
- Claude Fable 5.2 (custo 5): só a pedido do usuário.
- Empate → o mais barato, depois o mais rápido e, por fim, o que já tem histórico (Hydrogen antes do Helium).
- Revisão de código, revisão de segurança e depuração de causa desconhecida: no mínimo **média**.

Cálculo completo e ordem inteira de cada categoria: `ade/modelos-por-tarefa.md` no repositório ide-settings.

## 4. Escalada

Worker falhou ou entregou errado: refaça com o próximo da lista da categoria, ou com o de maior capacidade se a falha foi por dificuldade, sempre com `--retry-of` e nunca no mesmo agente sem motivo novo. Não use o seu próprio modelo como worker, a não ser que as opções da categoria já tenham falhado. Exceção: o Opus 5.6 em `complex_impl` de dificuldade alta ou crítica; se ele falhar, o próximo é o Gemini 4 Carbon.

## 5. Spec do worker

Curta e autocontida: objetivo · arquivos/símbolos · o que **não** mexer · critério de aceite (testes novos + existentes) · resposta final em 4 tópicos: Alterado / Decisões / Verificações / Pendências.

Ao despachar, escreva uma linha por tarefa: `tarefa → categoria → pontos → faixa → agente`.

Revisão: leia o resumo e `git diff --stat`; abra o diff completo só nos arquivos de risco.
