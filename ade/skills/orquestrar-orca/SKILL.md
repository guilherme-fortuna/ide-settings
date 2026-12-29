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

Só há duas assinaturas: **Claude** e **Antigravity**. O trabalho se divide entre as duas: **Antigravity no simples, Claude no complexo**. Escolha pela **categoria + dificuldade**. As 10 categorias: `complex_impl` (implementação complexa), `small_change` (mudança pequena), `frontend` (tela), `tests` (testes), `debugging` (depuração), `refactor` (refatoração ampla), `review` (revisão), `research` (pesquisa), `docs` (documentação) e `large_codebase` (base grande).

| Categoria | Baixa (0–3) | Média (4–7) | Alta (8–12) ou crítica |
|---|---|---|---|
| `complex_impl` | Gemini Helium · xhigh | **Claude Sonnet 5.6 · high** | **Claude Opus 5.6 · high** |
| `small_change` | Gemini Helium · high | Gemini 4 Hydrogen · high | **Claude Sonnet 5.6 · high** |
| `frontend` | Gemini 4 Hydrogen · high | Gemini 4 Hydrogen · high | **Claude Sonnet 5.6 · high** |
| `tests` | Gemini Helium · xhigh | Gemini 4 Neon · high | **Claude Sonnet 5.6 · high** |
| `debugging` | Gemini 4 Hydrogen · high | Gemini 4 Neon · high | **Claude Opus 5.6 · high** |
| `refactor` | Gemini Helium · xhigh | **Claude Sonnet 5.6 · high** | **Claude Opus 5.6 · high** |
| `review` | — (mínimo média) | Gemini 4 Neon · high | **Claude Opus 5.6 · high** |
| `research` | Gemini Helium · xhigh | Gemini Helium · xhigh | Gemini 4 Neon · high |
| `docs` | Gemini 4 Hydrogen · high | Gemini 4 Hydrogen · high | **Claude Sonnet 5.6 · high** |
| `large_codebase` | Gemini 4 Hydrogen · high | Gemini 4 Neon · high | Gemini 4 Neon · xhigh |

O **nível de esforço faz parte da escolha**: use exatamente o da tabela. Os Gemini caem muito em `medium` e `low`.

| Agente | Nota (0–100) | US$/tarefa | Flags do Orca |
|---|---|---|---|
| Claude Opus 5.6 · high | 58,7 | 2,06 | `--agent claude --model opus --effort high` |
| Gemini 4 Neon · xhigh | 58,8 | 9,96 | `--agent antigravity --model gemini-4-neon --effort xhigh` |
| Gemini 4 Neon · high | 55,2 | 4,10 | `--agent antigravity --model gemini-4-neon --effort high` |
| Claude Sonnet 5.6 · high | 53,6 | 1,00 | `--agent claude --model sonnet --effort high` |
| Gemini 4 Hydrogen · high | 50,4 | 2,25 | `--agent antigravity --model gemini-4-hydrogen --effort high` |
| Gemini Helium · xhigh | 50,1 | 1,72 | `--agent antigravity --model gemini-helium --effort xhigh` |
| Gemini Helium · high | 46,9 | 1,27 | `--agent antigravity --model gemini-helium --effort high` |
| Claude Haiku 5.5 · xhigh | sem medição | — | `--agent claude --model claude-haiku-5-5 --effort xhigh` |
| Claude Fable 5.2 · high (só a pedido) | 58,2 | 7,51 | `--agent claude --model fable --effort high` |

Regras:
- Use a célula da categoria com a faixa da seção 2. Tarefa crítica → coluna **Alta**.
- Revisão de código, revisão de segurança e depuração de causa desconhecida: no mínimo **média**.
- Claude Opus 5.6: só onde a coluna **Alta** o indica ou na escalada.
- Claude Haiku 5.5: só como substituto (abaixo), em `small_change` e `docs`.
- Claude Fable 5.2: só a pedido do usuário.

Cota no fim:
- **Claude:** Sonnet → Neon `high`; Opus → Neon `xhigh`.
- **Antigravity:** `small_change` e `docs` → Haiku `xhigh`; nas demais, Sonnet `high`.

Cálculo, pesos e fontes: `ade/modelos-por-tarefa.md` no repositório ide-settings.

## 4. Escalada

Worker falhou ou entregou errado: suba para a coluna seguinte da mesma categoria. Se for o mesmo agente, pule para a próxima. Sempre com `--retry-of` e nunca no mesmo agente sem motivo novo.

Se o da coluna **Alta** falhar:
- Claude (Opus ou Sonnet) → Neon `xhigh`.
- Neon → Opus `high`.

## 5. Spec do worker

Curta e autocontida: objetivo · arquivos/símbolos · o que **não** mexer · critério de aceite (testes novos + existentes) · resposta final em 4 tópicos: Alterado / Decisões / Verificações / Pendências.

Ao despachar, escreva uma linha por tarefa: `tarefa → categoria → pontos → faixa → agente`.

Revisão: leia o resumo e `git diff --stat`; abra o diff completo só nos arquivos de risco.
