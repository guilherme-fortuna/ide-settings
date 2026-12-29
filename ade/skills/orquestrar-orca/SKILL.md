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

Só há duas assinaturas: **Claude** e **Antigravity**. Escolha pela **categoria + dificuldade**. As 10 categorias: `complex_impl` (implementação complexa), `small_change` (mudança pequena), `frontend` (tela), `tests` (testes), `debugging` (depuração), `refactor` (refatoração ampla), `review` (revisão), `research` (pesquisa), `docs` (documentação) e `large_codebase` (base grande).

| Categoria | 1ª | 2ª | 3ª | Dificuldade alta |
|---|---|---|---|---|
| `complex_impl` | Claude Sonnet 5.6 · high | Gemini 4 Neon · high | Gemini Helium · xhigh | Claude Opus 5.6 · high |
| `small_change` | Claude Sonnet 5.6 · low | Claude Haiku 5.5 · xhigh | Gemini Helium · high | Claude Sonnet 5.6 · high |
| `frontend` | Claude Sonnet 5.6 · high | Gemini 4 Hydrogen · high | Gemini 4 Neon · high | Claude Opus 5.6 · high |
| `tests` | Claude Sonnet 5.6 · high | Gemini 4 Neon · high | Gemini Helium · xhigh | Claude Opus 5.6 · high |
| `debugging` | Claude Sonnet 5.6 · high | Gemini 4 Neon · high | Gemini 4 Hydrogen · high | Gemini 4 Neon · high |
| `refactor` | Claude Sonnet 5.6 · high | Gemini 4 Neon · high | Gemini Helium · xhigh | Claude Opus 5.6 · high |
| `review` | Claude Sonnet 5.6 · high | Gemini 4 Neon · high | Gemini 4 Hydrogen · high | Claude Opus 5.6 · high |
| `research` | Gemini Helium · xhigh | Gemini 4 Neon · high | Claude Sonnet 5.6 · high | Gemini 4 Neon · high |
| `docs` | Claude Sonnet 5.6 · medium | Gemini 4 Hydrogen · high | Claude Haiku 5.5 · xhigh | Claude Sonnet 5.6 · high |
| `large_codebase` | Gemini 4 Neon · high | Claude Sonnet 5.6 · high | Gemini 4 Hydrogen · high | Gemini 4 Neon · xhigh |

O **nível de esforço faz parte da escolha**: use exatamente o da tabela. Os Gemini caem muito em `medium` e `low`.

| Agente | Nota (0–100) | US$/tarefa | Flags do Orca |
|---|---|---|---|
| Claude Opus 5.6 · high | 58,7 | 2,06 | `--agent claude --model opus --effort high` |
| Gemini 4 Neon · xhigh | 58,8 | 9,96 | `--agent antigravity --model gemini-4-neon --effort xhigh` |
| Gemini 4 Neon · high | 55,2 | 4,10 | `--agent antigravity --model gemini-4-neon --effort high` |
| Claude Sonnet 5.6 · high | 53,6 | 1,00 | `--agent claude --model sonnet --effort high` |
| Gemini 4 Hydrogen · high | 50,4 | 2,25 | `--agent antigravity --model gemini-4-hydrogen --effort high` |
| Claude Sonnet 5.6 · medium | 50,2 | 0,66 | `--agent claude --model sonnet --effort medium` |
| Gemini Helium · xhigh | 50,1 | 1,72 | `--agent antigravity --model gemini-helium --effort xhigh` |
| Claude Sonnet 5.6 · low | 48,5 | 0,51 | `--agent claude --model sonnet --effort low` |
| Gemini Helium · high | 46,9 | 1,27 | `--agent antigravity --model gemini-helium --effort high` |
| Claude Haiku 5.5 · xhigh | sem medição | — | `--agent claude --model claude-haiku-5-5 --effort xhigh` |
| Gemini 4 Carbon · high (reserva) | 55,5 | 9,75 | `--agent antigravity --model gemini-4-carbon --effort high` |
| Claude Fable 5.2 · high (só a pedido) | 58,2 | 7,51 | `--agent claude --model fable --effort high` |

Regras:
- Dificuldade média → a 1ª da categoria.
- Dificuldade baixa → a 1ª da categoria; se ela for o Sonnet `high`, use o Sonnet `medium`.
- Dificuldade alta ou tarefa crítica → a coluna **Dificuldade alta**.
- Cota do Claude ou do Antigravity no fim → a primeira opção da linha que seja da outra assinatura.
- Claude Opus 5.6 só é worker na dificuldade alta ou crítica de `complex_impl`, `frontend`, `tests`, `refactor` e `review`.
- Claude Haiku 5.5: nunca em `complex_impl`, `refactor` ou `large_codebase`.
- Gemini 4 Carbon: só como reserva na escalada. Empata com o Neon `high` e custa mais que o dobro.
- Claude Fable 5.2: só a pedido do usuário.
- Revisão de código, revisão de segurança e depuração de causa desconhecida: no mínimo **média**.

Cálculo, pesos e fontes: `ade/modelos-por-tarefa.md` no repositório ide-settings.

## 4. Escalada

Worker falhou ou entregou errado: refaça com o próximo da linha da categoria, ou com o da coluna **Dificuldade alta** se a falha foi por dificuldade. Sempre com `--retry-of` e nunca no mesmo agente sem motivo novo.

Se o da **Dificuldade alta** falhar:
- Opus `high` → Neon `xhigh`.
- Neon `high` → Neon `xhigh`.
- Neon `xhigh` → Carbon `high`.
- Sonnet `high` (em `small_change` e `docs`) → Neon `high`.

## 5. Spec do worker

Curta e autocontida: objetivo · arquivos/símbolos · o que **não** mexer · critério de aceite (testes novos + existentes) · resposta final em 4 tópicos: Alterado / Decisões / Verificações / Pendências.

Ao despachar, escreva uma linha por tarefa: `tarefa → categoria → pontos → faixa → agente`.

Revisão: leia o resumo e `git diff --stat`; abra o diff completo só nos arquivos de risco.
