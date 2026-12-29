# Modelos por tipo de tarefa

## 1. Para que serve

Diz qual modelo usar como worker do Orca em cada tipo de tarefa, e como se chega a essa escolha.

- **Assinaturas:** Claude e Antigravity. Os modelos GPT (Codex) saíram em 29/12/2026.
- **Dados:** benchmarks lidos em 28/12/2026 e histórico de tarefas reais do export do Geppetto de 23/11/2026.
- **Fonte de verdade:** este documento e as seções 3 e 4 da skill [`orquestrar-orca`](skills/orquestrar-orca/SKILL.md). Os dois precisam andar juntos.

Decisão do usuário em 29/12/2026: **dividir o trabalho entre as duas assinaturas, com o Claude nas tarefas mais complexas**, para não sobrecarregar a cota do Claude.

## 2. Quem usar em cada categoria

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

- Em negrito, as células do Claude: 2 das 10 na média e 8 das 10 na alta. Na baixa, nenhuma.
- As flags do Orca de cada agente e a ordem de escalada estão na [skill](skills/orquestrar-orca/SKILL.md).

## 3. Os benchmarks

A base é o **Coding Agent Index v2.1** da Artificial Analysis: média simples de FrontierCode-AA 2.0, Terminal-Bench 4.1 e SWE-Atlas-QnA-AA, com três tentativas por tarefa. Ele mede cada modelo no Claude Code ou no Antigravity CLI, os mesmos CLIs dos workers, e separa os níveis de esforço.

| Agente | Índice | FrontierCode | Terminal-Bench | SWE-Atlas | US$/tarefa | Minutos |
|---|---|---|---|---|---|---|
| Opus 5.6 · xhigh | 59,7 | 54,5 | 66,7 | 58,1 | 3,11 | 24 |
| Neon · xhigh | 58,8 | 43,0 | 65,7 | 67,7 | 9,96 | 30 |
| Opus 5.6 · high | 58,7 | 53,7 | 64,6 | 57,8 | 2,06 | 18 |
| Fable 5.2 · high | 58,2 | 48,7 | 64,1 | 61,8 | 7,51 | 31 |
| Opus 5.6 · medium | 57,6 | 53,0 | 62,6 | 57,3 | 1,64 | 15 |
| Carbon · high | 55,5 | 38,0 | 64,6 | 63,7 | 9,75 | 34 |
| Neon · high | 55,2 | 41,4 | 64,6 | 59,7 | 4,10 | 23 |
| Sonnet 5.6 · high | 53,6 | 51,1 | 58,1 | 51,6 | 1,00 | 18 |
| Hydrogen · high | 50,4 | 37,6 | 59,1 | 54,6 | 2,25 | 19 |
| Sonnet 5.6 · medium | 50,2 | 42,8 | 56,6 | 51,3 | 0,66 | 15 |
| Helium · xhigh | 50,1 | 39,7 | 59,6 | 51,1 | 1,72 | 16 |
| Sonnet 5.6 · low | 48,5 | 43,0 | 54,0 | 48,4 | 0,51 | 13 |
| Helium · high | 46,9 | 35,1 | 59,6 | 46,0 | 1,27 | 14 |
| Helium · medium | 33,8 | 23,8 | 47,0 | 30,6 | 0,63 | 8 |
| Haiku 5.5 · max | 29,6 | 23,1 | 31,8 | 33,9 | 2,25 | 77 |

O custo é o de API por tarefa do benchmark, com cache. **Não é a cota da assinatura.**

Para o que esse índice não mede:

- **LiveBench 2.0** (versão de 16/12/2026) dá as notas de design, pesquisa e navegação. Ele não informa o esforço usado nestes modelos:

| Modelo | Design | Research | Browser Use |
|---|---|---|---|
| Opus 5.6 | 83,8 | 93,4 | 97,4 |
| Sonnet 5.6 | 84,9 | 86,3 | 83,3 |
| Neon | 81,7 | 94,5 | 95,6 |
| Carbon | 80,8 | 92,5 | 80,0 |
| Helium | 76,0 | 91,4 | 96,1 |
| Hydrogen | 77,8 | 86,8 | 77,1 |

- **Índice geral da Artificial Analysis** (Intelligence Index) cobre os esforços ausentes no índice de código. Haiku `xhigh`: 31,2 a US$ 1,33. Sonnet `low`: 45,9 a US$ 0,56. No Terminal-Bench 4.1 da mesma fonte, o Hydrogen faz 28,8 em `medium` e 56,1 em `high`.
- **SWE-bench Pro V2** saiu da conta: os modelos Claude e Gemini do topo ficam entre 98% e 99,7%, e ele não os diferencia mais.

## 4. O cálculo por categoria

| Categoria | Pesos |
|---|---|
| `complex_impl` | 60% FrontierCode + 40% Terminal-Bench |
| `tests` | 50% FrontierCode + 50% Terminal-Bench |
| `debugging` | 60% Terminal-Bench + 40% SWE-Atlas |
| `refactor` | 70% FrontierCode + 30% SWE-Atlas |
| `review` | 60% SWE-Atlas + 40% FrontierCode |
| `large_codebase` | 70% SWE-Atlas + 30% FrontierCode |
| `frontend` | 50% LiveBench Design + 50% FrontierCode |
| `research` | 50% LiveBench Research + 25% LiveBench Browser Use + 25% SWE-Atlas |
| `docs`, `small_change` | sem benchmark próprio: histórico, custo e, em `small_change`, o índice geral |

```
Sonnet 5.6 · high em complex_impl: 0,60 × 51,1 + 0,40 × 58,1 = 53,9
```

| Agente | `complex_impl` | `tests` | `debugging` | `refactor` | `review` | `large_codebase` | `frontend` | `research` |
|---|---|---|---|---|---|---|---|---|
| Opus 5.6 · high | 58,1 | 59,2 | 61,9 | 54,9 | 56,2 | 56,6 | 68,8 | 85,5 |
| Sonnet 5.6 · high | 53,9 | 54,6 | 55,5 | 51,3 | 51,4 | 51,5 | 68,0 | 76,9 |
| Sonnet 5.6 · medium | 48,3 | 49,7 | 54,5 | 45,3 | 47,9 | 48,8 | 63,8 | 76,8 |
| Sonnet 5.6 · low | 47,4 | 48,5 | 51,8 | 44,6 | 46,2 | 46,8 | 64,0 | 76,1 |
| Neon · xhigh | 52,1 | 54,3 | 66,5 | 50,4 | 57,9 | 60,3 | 62,4 | 88,1 |
| Neon · high | 50,7 | 53,0 | 62,7 | 46,9 | 52,4 | 54,2 | 61,6 | 86,1 |
| Carbon · high | 48,7 | 51,3 | 64,3 | 45,7 | 53,4 | 56,0 | 59,4 | 82,2 |
| Hydrogen · high | 46,2 | 48,3 | 57,3 | 42,7 | 47,8 | 49,5 | 57,7 | 76,3 |
| Helium · xhigh | 47,6 | 49,6 | 56,2 | 43,1 | 46,5 | 47,7 | 57,8 | 82,5 |
| Helium · high | 44,9 | 47,3 | 54,1 | 38,3 | 41,6 | 42,7 | 55,5 | 81,2 |

Compare só dentro da mesma coluna: `frontend` e `research` usam o LiveBench, que tem outra escala.

A nota não decide sozinha. Também pesam o custo por tarefa, o histórico e a divisão entre as assinaturas:

- **Baixa → sempre Antigravity**, com Helium e Hydrogen, os Gemini mais baratos.
- **Média → Claude só em `complex_impl` e `refactor`**: o Sonnet `high` supera o Neon `high` por 3,2 e 4,4 pontos.
- **Média → Neon `high`** em `debugging`, `review` e `large_codebase`, onde supera o Sonnet `high`, e em `tests`, onde perde 1,6 ponto.
- **Média → Hydrogen `high` em `frontend`**: perde 10 pontos para o Sonnet `high`, mas tem 42 tarefas no histórico, 95% sem retrabalho.
- **Alta → Opus `high`** em `complex_impl`, `refactor`, `debugging` e `review`. Nas duas últimas o Neon `xhigh` tem nota maior (4,6 e 1,7 pontos), mas custa quase cinco vezes mais por tarefa.
- **Alta → Sonnet `high`** em `frontend` (a menos de 1 ponto do Opus), `tests`, `small_change` e `docs`, para gastar menos cota que o Opus.
- **Alta → Neon** em `research` (empata com o Opus) e `large_codebase` (o `xhigh` supera o Opus por 3,7 pontos): são tarefas de leitura.
- O Opus `medium` (57,6 a US$ 1,64) é quase empate com o `high` e uma alternativa para poupar mais.
- **Carbon fica fora**: empata com o Neon `high` no índice e custa mais que o dobro.
- **Fable só a pedido**: não supera o Opus `high` no índice e custa mais de três vezes.

### Limites

- Os pesos são uma escolha nossa, não vêm dos benchmarks.
- Diferenças de 2 a 3 pontos são praticamente empate.
- Tarefas de benchmark são difíceis. Em mudanças minúsculas, o Haiku pode sair mais barato que o Sonnet `low`.

## 5. Dificuldade

A pontuação de 0 a 12 está na seção 2 da [skill](skills/orquestrar-orca/SKILL.md): **0–3 baixa, 4–7 média, 8–12 alta**. São seis critérios de 0 a 2: arquivos alterados, camadas/módulos, design, incerteza, risco e contexto a ler. Nenhum benchmark mede essas faixas; elas são uma regra prática.

## 6. Histórico

Vem do Geppetto e não se atualiza sozinho. Foi feito com Sonnet `medium` (versões anteriores), Hydrogen `medium` e Haiku `xhigh`; **não há histórico nos novos níveis de esforço**. Percentual = tarefas sem retrabalho. Só pesa com 5 ou mais tarefas.

| Categoria | Sonnet | Hydrogen | Haiku |
|---|---|---|---|
| `complex_impl` | 58 · 91% | 4 · 50% | — |
| `small_change` | 38 · 100% | 7 · 100% | 18 · 100% |
| `frontend` | 33 · 97% | 42 · 95% | — |
| `tests` | 21 · 100% | 5 · 80% | — |
| `debugging` | 29 · 93% | 4 · 100% | — |
| `refactor` | 2 · 100% | 2 · 100% | — |
| `review` | 8 · 100% | 2 · 100% | — |
| `research` | 11 · 100% | 22 · 100% | 1 · 100% |
| `docs` | 13 · 85% | 4 · 100% | 1 · 100% |

Opus, Neon, Helium, Carbon e Fable não têm histórico como workers.

## 7. Como manter

1. Edite juntos este documento e as seções 3 e 4 da skill [`orquestrar-orca`](skills/orquestrar-orca/SKILL.md).
2. Confira IDs e esforços com `orca agent models --agent antigravity --json` (ou `--agent claude`). No Orca, o Gemini usa o ID sem sufixo mais `--effort`; o `agy models` lista os IDs com o esforço no nome.
3. Ao sair um modelo novo, releia as fontes e compare **no mesmo nível de esforço**.

## 8. Fontes

- [Coding Agent Index](https://artificialanalysis.ai/agents/coding-agents) e [índice geral](https://artificialanalysis.ai/leaderboards/models), da Artificial Analysis
- [LiveBench 2.0](https://livebench.ai)
- [Terminal-Bench 4.1](https://www.tbench.ai/?version=4.1), placar oficial (conferência)
- [SWE-bench Pro V2](https://www.kaggle.com/benchmarks/scale-ai/swebenchpro-v2-leaderboard)
- [Anthropic: Opus 5.6 e Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6) e [Google: modelos Gemini](https://deepmind.google/models/gemini/)
