# Modelos por tipo de tarefa

## 1. Para que serve

Diz qual modelo usar como worker do Orca em cada tipo de tarefa, e como se chega a essa escolha.

- **De onde vêm os dados:** export do Geppetto de 23/11/2026 (skill `geppetto-agentes`), com o histórico de 365 tarefas reais. Os benchmarks são os da revisão de 29/11/2026 da mesma skill. Preços, modelos e IDs foram conferidos em 21/12/2026. Você não precisa ter essa skill: os dados estão aqui.
- **Ajustes à mão:** os agentes do Codex (GPT) entraram depois, sem histórico. Em 15/12/2026 foram atualizados os modelos e o contexto do Codex, os custos e a ordem das categorias. Os preços de tabela foram conferidos nessa data.
  - Em 21/12/2026: saiu o Gemini 3.8 Flash, que não aparece mais em `agy models` (no Antigravity, só no Gemini Enterprise). Sonnet e Opus passaram para a versão 5.6 (os aliases `sonnet` e `opus` já apontam para ela; exige Claude Code 2.1.354 ou mais novo). Entraram Gemini 4 Carbon, Gemini 4 Neon, Gemini Helium e Claude Fable 5.2. A ordem das categorias e a dificuldade alta foram decididas de novo.
  - Em 21/12/2026, por decisão do usuário: o Claude Opus 5.6 passou a ser também worker, só em `complex_impl`, e é a escolha da dificuldade alta nessa categoria.
- **Fontes:** platform.claude.com/docs/en/about-claude/pricing · code.claude.com/docs/en/model-config · aistudio.google.com/docs/pricing · antigravity.google/docs/models · developers.openai.com/api/docs/pricing
- **Fonte de verdade:** este documento e a seção 3 da skill [`orquestrar-orca`](skills/orquestrar-orca/SKILL.md). Os dois precisam andar juntos.

## 2. A ficha de cada modelo e o cálculo

O Claude Opus 5.6 é o orquestrador (coordena os workers) e também worker, só em `complex_impl` de dificuldade alta ou crítica. Os outros são só workers.

| Modelo | Comando Orca | Capacidade (1–5) | Benchmark (0–100) | Custo (1–5) | Velocidade | Contexto | US$/1M entrada / saída | Preço combinado (US$/1M) | Tarefa típica (US$) | Prompt longo (entrada/saída · combinado · tarefa típica) |
|---|---|---|---|---|---|---|---|---|---|---|
| GPT-6.3 Astra · high | `--agent codex --model gpt-6.3-astra --effort high` | 4,8* | 80* | 5 | slow | 272K | 8 / 40 | 14,40 | 24,00 | >272K: 16/60 · 24,80 · 42,00 |
| Claude Fable 5.2 · high | `--agent claude --model fable --effort high` | 4,9 | 82 | 5 | moderate | 1000K | 8 / 40 | 14,40 | 24,00 | — |
| Claude Opus 5.6 · xhigh (orquestrador; worker só em `complex_impl`) | `--agent claude --model opus --effort xhigh` | 4,6* | 82* | 4 | moderate | 1000K | 4 / 20 | 7,20 | 12,00 | — |
| Gemini 4 Carbon · medium | `--agent antigravity --model gemini-4-carbon-medium` | 4,6* | 81 | 4 | moderate | 1000K | 4 / 20 | 7,20 | 12,00 | — |
| GPT-6.2 Sol · medium | `--agent codex --model gpt-6.2-sol --effort medium` | 4,3 | 78 | 3 | moderate | 500K | 2 / 10 | 3,60 | 6,00 | >272K: 4/15 · 6,20 · 10,50 |
| Claude Sonnet 5.6 · medium | `--agent claude --model sonnet --effort medium` | 4,1* | 78* | 3 | fast | 1000K | 2 / 10 | 3,60 | 6,00 | — |
| Gemini 4 Neon · medium | `--agent antigravity --model gemini-4-neon-medium` | 3,95* | 79 | 3 | fastest | 512K | 3 / 15 | 5,40 | 9,00 | — |
| Gemini Helium · medium | `--agent antigravity --model gemini-helium-medium` | 3,7* | sem medição | 3 | fastest* | 512K | 1,50 / 7,50 | 2,70 | 4,50 | — |
| Gemini 4 Hydrogen · medium | `--agent antigravity --model gemini-4-hydrogen-medium` | 3,55 | 75 | 3 | fastest | 1000K | 1,50 / 7,50 | 2,70 | 4,50 | — |
| GPT-6.1 Terra · medium | `--agent codex --model gpt-6.1-terra --effort medium` | 3,5 | 73 | 2 | fast | 500K | 1 / 5 | 1,80 | 3,00 | >272K: 2/7,50 · 3,10 · 5,25 |
| Claude Haiku 5.5 · xhigh | `--agent claude --model claude-haiku-5-5 --effort xhigh` | 2,6 | 64 | 1 | fastest | 1000K | 0,10 / 0,50 | 0,18 | 0,30 | >100K: 0,50/2,50 · 0,90 · 1,50 |
| GPT-6 Luna · medium | `--agent codex --model gpt-6-luna --effort medium` | 2,4 | 41 (série antiga) | 1 | fast* | 272K | 0,10 / 0,50 | 0,18 | 0,30 | >272K: 0,20/0,75 · 0,31 · 0,53 |

Velocidade, da maior para a menor: `fastest` > `fast` > `moderate` > `slow`.

### As contas

**Benchmark** (0 a 100):

```
0,40 × Terminal-Bench 4.1 + 0,35 × SWE-bench Pro + 0,25 × LiveBench 2.0
(ajustado pelo nível de raciocínio)
```

Os valores são os da revisão de 29/11/2026 da `geppetto-agentes`, que passou a usar o split V2 do SWE-bench Pro. A série inteira subiu: **não compare com os números anteriores**. O do GPT-6 Luna ainda é da série antiga. O Gemini Helium não tem medição.

O export guarda **só a média final**, não a nota de cada bench. Por isso não há como refazer a conta de um modelo a partir deles. No GPT-6.2 Sol, as notas de SWE-bench Pro e LiveBench são herdadas do GPT-6.1 Sol até haver medição.

No GPT-6.3 Astra, capacidade e benchmark são **estimados** (`*`): Terminal-Bench 4.1 = 67,3% (OpenAI); SWE-bench Pro e LiveBench ainda sem medição; nota herdada do GPT-6.2 Astra.

No Claude Sonnet 5.6 e no Claude Opus 5.6, capacidade e benchmark são **herdados do 5.5** (`*`), sem medição própria.

A capacidade do Gemini Helium é **estimativa do orquestrador**: pouco acima do Hydrogen, abaixo do Neon. Reavaliar quando houver medição ou histórico.

**Preço combinado** (US$ por 1M de tokens). Perfil típico de agente: 80% entrada e 20% saída.

```
0,8 × entrada + 0,2 × saída
Astra: 0,8 × 8 + 0,2 × 40 = 6,40 + 8,00 = 14,40
```

**Custo de uma tarefa típica.** É um exemplo ilustrativo de tamanho: 1,5M tokens de entrada e 0,3M de saída. Uma tarefa real pode gastar bem mais ou bem menos.

```
1,5 × entrada + 0,3 × saída
Astra: 1,5 × 8 + 0,3 × 40 = 12,00 + 12,00 = 24,00
Sol:   1,5 × 2 + 0,3 × 10 =  3,00 +  3,00 =  6,00
```

A conta usa o preço de tabela.

**Prompt longo.** Worker de agente costuma passar de 100K tokens de prompt no meio da tarefa; para Haiku, Luna, Terra, Sol e Astra, a coluna de prompt longo é o custo realista. O limite é 100K no Haiku e 272K no Luna, no Terra, no Sol e no Astra. "—" significa sem faixa conhecida.

```
Haiku acima de 100K: 1,5 × 0,50 + 0,3 × 2,50 = 0,75 + 0,75 = 1,50
```

**Custo (1–5):** posição pelo preço oficial por token. 1 é o mais barato e 5 o mais caro: Haiku 1, Luna 1, Terra 2, Sol 3, Sonnet 3, Neon 3, Helium 3, Hydrogen 3, Carbon 4, Opus 4, Astra 5, Fable 5. A cota da assinatura segue a mesma ordem.

### Forças e o que evitar

| Modelo | Forte em | Evitar em |
|---|---|---|
| GPT-6.3 Astra | `complex_impl`, `frontend`, `research`, `refactor`, `debugging*`, `review*`, `large_codebase*` | `small_change` |
| Claude Fable 5.2 | `complex_impl`, `research`, `debugging*`, `large_codebase*`, `refactor*`, `review*` | `small_change` |
| Claude Opus 5.6 | `complex_impl`, `refactor`, `debugging*`, `review*`, `large_codebase*` | `small_change` |
| Gemini 4 Carbon | `complex_impl`, `debugging`, `research`, `refactor*`, `large_codebase*`, `review*` | `small_change` |
| GPT-6.2 Sol | `complex_impl`, `debugging`, `refactor*`, `tests*`, `review*`, `large_codebase*` | — |
| Claude Sonnet 5.6 | `complex_impl`, `small_change`, `docs`, `frontend`, `tests*`, `debugging*`, `review*`, `research*` | — |
| Gemini 4 Neon | `complex_impl`, `debugging`, `frontend`, `tests*`, `small_change*`, `refactor*`, `review*`, `large_codebase*` | — |
| Gemini Helium | `complex_impl*`, `small_change*`, `tests*`, `frontend*`, `debugging*`, `docs*`, `research*`, `large_codebase*` | — |
| Gemini 4 Hydrogen | `complex_impl`, `small_change`, `tests`, `frontend`, `debugging*`, `docs*`, `research*`, `large_codebase*` | — |
| GPT-6.1 Terra | `frontend`, `small_change`, `docs`, `tests*`, `research*`, `complex_impl*` | — |
| Claude Haiku 5.5 | `small_change`, `docs*`, `research*` | `complex_impl`, `refactor`, `large_codebase` |
| GPT-6 Luna | `small_change`, `docs`, `research*`, `tests*` | `complex_impl`, `refactor`, `large_codebase` |

- As forças do Claude Opus 5.6 descrevem o modelo. Como worker, ele só entra em `complex_impl`; nas demais categorias fica fora das listas, para poupar a cota do Claude.
- O GPT-6 Luna evita `complex_impl` e `refactor`, como no catálogo, mais `large_codebase`. Esta última é decisão do orquestrador: tem a menor capacidade da tabela e 272K de contexto.
- `*` = força **estimada**, sem confirmação na documentação oficial do fornecedor.
- **Evitar** = o modelo não é usado naquela categoria.
- Categorias: `complex_impl` (implementação complexa), `small_change` (mudança pequena), `frontend` (tela), `tests` (testes), `debugging` (depuração), `refactor` (refatoração ampla), `review` (revisão), `research` (pesquisa), `docs` (documentação), `large_codebase` (análise de base grande).

### Avisos de preço

- O preço do **Gemini 4 Carbon** dobrou em 01/12/2026 (era US$ 2/10). Por isso ele tem custo 4 e é o último entre os fortes de mesma força.
- **Contexto no Codex:** 272K no Astra e no Luna, 500K no Sol e no Terra (o Astra pode ser configurado até 872K). Acima de 272K, Sol e Terra passam para o preço de prompt longo.

## 3. Como escolher (o algoritmo)

A base é a força na categoria, ajustada pelo histórico. No empate, vence o mais barato e depois o mais rápido.

1. Classifique a tarefa: categoria (uma das 10 da seção 4), dificuldade (baixa, média ou alta) e quanto contexto o agente vai precisar ler. A dificuldade vem da pontuação de 0 a 12 da seção 2 da skill [`orquestrar-orca`](skills/orquestrar-orca/SKILL.md): **0–3 baixa, 4–7 média, 8–12 alta**. "Dificuldade normal" = baixa ou média.
   - São seis critérios, de 0 a 2 pontos cada: arquivos alterados, camadas/módulos, design, incerteza, risco e contexto a ler.
   - Risco 2 vale no mínimo média. Revisão de código, revisão de segurança e depuração de causa desconhecida também.
2. Descarte quem tem a categoria em **Evitar** e quem não comporta o contexto necessário.
3. Prefira quem é **forte** na categoria; força confirmada vale mais que estimada (`*`).
4. O histórico só pesa com 5+ tarefas na categoria: menos de 70% sem retrabalho ou mais de 50% com ajuste rebaixam o agente; 80%+ sem retrabalho e até 25% com ajuste o promovem.
5. Empate: o mais barato e, depois, o mais rápido. Se ainda empatar, o que já tem histórico: Gemini 4 Hydrogen antes do Gemini Helium.
6. Tarefa crítica, ambígua ou de dificuldade **alta**: use o de maior capacidade entre os que servem, **exceto os agentes de custo 5 (regra 7)**, mesmo que seja mais caro.
   - Em `complex_impl` de dificuldade alta ou crítica, é o **Claude Opus 5.6**. Ele e o Gemini 4 Carbon têm a mesma capacidade (4,6*) e o mesmo preço (7,20); o Opus fica à frente nessa categoria por decisão do usuário em 21/12/2026. Se ele falhar, o próximo é o Carbon.
   - Nas demais categorias o Opus segue fora das listas, para poupar a cota do Claude.
7. GPT-6.3 Astra e Claude Fable 5.2 (custo 5) são de **uso pontual**: ficam no fim de toda lista, Astra antes de Fable.
   - O Astra só entra quando o usuário pedir, ou numa tarefa crítica ou de dificuldade alta em que os fortes da categoria já falharam. Confira a cota do Codex antes. Decisão de 15/12/2026, depois que o Astra estourou a cota do Codex em 08/12/2026.
   - O Fable só entra a pedido do usuário.
8. Tarefa que falhou num agente não volta para ele sem motivo novo: refaça em outro, com `--retry-of`.
9. Código e testes da mesma mudança ficam no mesmo worker. Paralelize só frentes independentes e, se puderem mexer nos mesmos arquivos, use worktrees separados (`--worktree new-child`) e valide a integração no fim.
10. Cada spec de worker é autocontida: contexto, escopo (e o que NÃO mexer), arquivos e símbolos, contrato exato entre workers paralelos, critérios de aceite com testes novos e existentes, e resumo final.

### Exemplo (a): refatoração de dificuldade normal → GPT-6.2 Sol · medium

1. Categoria `refactor`, dificuldade normal.
2. Saem o Claude Haiku e o GPT-6 Luna, que têm a categoria em **Evitar**.
3. O GPT-6.3 Astra e o Claude Fable 5.2 são fortes, mas são de uso pontual (regra 7). Vão para o fim da lista.
4. Sol, Neon e Carbon são fortes (estimados). Desempatam pelo preço: o Sol (3,60) fica em 1º, seguido do Neon (5,40) e do Carbon (7,20).
5. Depois vêm os neutros, também por preço: Terra (1,80), Hydrogen (2,70), Helium (2,70) e Sonnet (3,60). Hydrogen e Helium empatam em preço e velocidade: vence o Hydrogen, que já tem histórico.

### Exemplo (b): implementação complexa → Claude Sonnet 5.6 · medium

1. Categoria `complex_impl`, dificuldade normal. Saem o Claude Haiku e o GPT-6 Luna.
2. O Sonnet é forte e tem 58 tarefas, com 91% sem retrabalho e 7% com ajuste (histórico herdado). A amostra pesa e **promove** o modelo. Fica em 1º.
3. O Gemini 4 Hydrogen é forte e tem só 4 tarefas, com 50% sem retrabalho. Com menos de 5 tarefas o histórico **não pesa**: ele não cai por isso. Fica em 2º.
4. Sol (3,60), Neon (5,40), Opus (7,20) e Carbon (7,20) são fortes e seguem por preço. Opus e Carbon empatam em capacidade (4,6*) e preço: o Opus fica à frente por decisão do usuário em 21/12/2026. Ele só é despachado em dificuldade alta ou crítica; nesta tarefa, de dificuldade normal, é pulado.
5. Terra e Helium vêm depois, porque a força deles é só estimada.

## 4. Quem usar em cada categoria

### Resumo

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

Astra e Fable (custo 5) ficam no fim de toda lista em que não estão em Evitar, Astra antes de Fable: uso pontual (regra 7). Nenhum dos dois entra na dificuldade alta.

### Ordem completa

Ordem para dificuldade normal: força na categoria, ajustada pelo histórico; no empate, o mais barato e depois o mais rápido; os agentes de custo 5 ficam sempre no fim. Só entram agentes ativos.

#### `complex_impl`: implementação complexa

1. **Claude Sonnet 5.6 · medium** (forte · 58 tarefas, 91% sem retrabalho, 7% com ajuste): `--agent claude --model sonnet --effort medium`
2. **Gemini 4 Hydrogen · medium** (forte · 4 tarefas, 50% sem retrabalho, 25% com ajuste · amostra pequena, não pesa): `--agent antigravity --model gemini-4-hydrogen-medium`
3. **GPT-6.2 Sol · medium** (forte · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
4. **Gemini 4 Neon · medium** (forte · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
5. **Claude Opus 5.6 · xhigh** (forte · sem histórico · só em dificuldade alta ou crítica): `--agent claude --model opus --effort xhigh`
6. **Gemini 4 Carbon · medium** (forte · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
7. **GPT-6.1 Terra · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
8. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
9. **GPT-6.3 Astra · high** (forte · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
10. **Claude Fable 5.2 · high** (forte · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`
- Evitar: Claude Haiku 5.5 · xhigh, GPT-6 Luna · medium

#### `small_change`: mudança pequena/mecânica

1. **Claude Haiku 5.5 · xhigh** (forte · 18 tarefas, 100% sem retrabalho): `--agent claude --model claude-haiku-5-5 --effort xhigh`
2. **GPT-6 Luna · medium** (forte · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
3. **Gemini 4 Hydrogen · medium** (forte · 7 tarefas, 100% sem retrabalho): `--agent antigravity --model gemini-4-hydrogen-medium`
4. **Claude Sonnet 5.6 · medium** (forte · 38 tarefas, 100% sem retrabalho): `--agent claude --model sonnet --effort medium`
5. **GPT-6.1 Terra · medium** (forte · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
6. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
7. **Gemini 4 Neon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
8. **GPT-6.2 Sol · medium** (neutro · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
- Evitar: Gemini 4 Carbon · medium, GPT-6.3 Astra · high, Claude Fable 5.2 · high

#### `frontend`: frontend/UI

1. **Gemini 4 Hydrogen · medium** (forte · 42 tarefas, 95% sem retrabalho, 5% com ajuste): `--agent antigravity --model gemini-4-hydrogen-medium`
2. **Claude Sonnet 5.6 · medium** (forte · 33 tarefas, 97% sem retrabalho, 3% com ajuste): `--agent claude --model sonnet --effort medium`
3. **GPT-6.1 Terra · medium** (forte · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
4. **Gemini 4 Neon · medium** (forte · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
5. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
6. **Claude Haiku 5.5 · xhigh** (neutro · sem histórico): `--agent claude --model claude-haiku-5-5 --effort xhigh`
7. **GPT-6 Luna · medium** (neutro · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
8. **GPT-6.2 Sol · medium** (neutro · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
9. **Gemini 4 Carbon · medium** (neutro · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
10. **GPT-6.3 Astra · high** (forte · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
11. **Claude Fable 5.2 · high** (neutro · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`

#### `tests`: testes

1. **Gemini 4 Hydrogen · medium** (forte · 5 tarefas, 80% sem retrabalho): `--agent antigravity --model gemini-4-hydrogen-medium`
2. **Claude Sonnet 5.6 · medium** (forte (estimado) · 21 tarefas, 100% sem retrabalho): `--agent claude --model sonnet --effort medium`
3. **GPT-6 Luna · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
4. **GPT-6.1 Terra · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
5. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
6. **GPT-6.2 Sol · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
7. **Gemini 4 Neon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
8. **Claude Haiku 5.5 · xhigh** (neutro · sem histórico): `--agent claude --model claude-haiku-5-5 --effort xhigh`
9. **Gemini 4 Carbon · medium** (neutro · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
10. **GPT-6.3 Astra · high** (neutro · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
11. **Claude Fable 5.2 · high** (neutro · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`

#### `debugging`: depuração

1. **Claude Sonnet 5.6 · medium** (forte (estimado) · 29 tarefas, 93% sem retrabalho): `--agent claude --model sonnet --effort medium`
2. **GPT-6.2 Sol · medium** (forte · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
3. **Gemini 4 Neon · medium** (forte · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
4. **Gemini 4 Carbon · medium** (forte · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
5. **Gemini 4 Hydrogen · medium** (forte (estimado) · 4 tarefas, 100% sem retrabalho · amostra pequena, não pesa): `--agent antigravity --model gemini-4-hydrogen-medium`
6. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
7. **Claude Haiku 5.5 · xhigh** (neutro · sem histórico): `--agent claude --model claude-haiku-5-5 --effort xhigh`
8. **GPT-6 Luna · medium** (neutro · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
9. **GPT-6.1 Terra · medium** (neutro · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
10. **GPT-6.3 Astra · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
11. **Claude Fable 5.2 · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`

#### `refactor`: refatoração ampla

1. **GPT-6.2 Sol · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
2. **Gemini 4 Neon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
3. **Gemini 4 Carbon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
4. **GPT-6.1 Terra · medium** (neutro · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
5. **Gemini 4 Hydrogen · medium** (neutro · 2 tarefas, 100% sem retrabalho · amostra pequena, não pesa): `--agent antigravity --model gemini-4-hydrogen-medium`
6. **Gemini Helium · medium** (neutro · sem histórico): `--agent antigravity --model gemini-helium-medium`
7. **Claude Sonnet 5.6 · medium** (neutro · 2 tarefas, 100% sem retrabalho · amostra pequena, não pesa): `--agent claude --model sonnet --effort medium`
8. **GPT-6.3 Astra · high** (forte · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
9. **Claude Fable 5.2 · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`
- Evitar: Claude Haiku 5.5 · xhigh, GPT-6 Luna · medium

#### `review`: revisão

1. **Claude Sonnet 5.6 · medium** (forte (estimado) · 8 tarefas, 100% sem retrabalho): `--agent claude --model sonnet --effort medium`
2. **GPT-6.2 Sol · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
3. **Gemini 4 Neon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
4. **Gemini 4 Carbon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
5. **Claude Haiku 5.5 · xhigh** (neutro · sem histórico): `--agent claude --model claude-haiku-5-5 --effort xhigh`
6. **GPT-6 Luna · medium** (neutro · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
7. **GPT-6.1 Terra · medium** (neutro · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
8. **Gemini 4 Hydrogen · medium** (neutro · 2 tarefas, 100% sem retrabalho · amostra pequena, não pesa): `--agent antigravity --model gemini-4-hydrogen-medium`
9. **Gemini Helium · medium** (neutro · sem histórico): `--agent antigravity --model gemini-helium-medium`
10. **GPT-6.3 Astra · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
11. **Claude Fable 5.2 · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`

#### `research`: pesquisa

1. **Gemini 4 Hydrogen · medium** (forte (estimado) · 22 tarefas, 100% sem retrabalho): `--agent antigravity --model gemini-4-hydrogen-medium`
2. **Claude Sonnet 5.6 · medium** (forte (estimado) · 11 tarefas, 100% sem retrabalho): `--agent claude --model sonnet --effort medium`
3. **Gemini 4 Carbon · medium** (forte · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
4. **Claude Haiku 5.5 · xhigh** (forte (estimado) · 1 tarefa, 100% sem retrabalho · amostra pequena, não pesa): `--agent claude --model claude-haiku-5-5 --effort xhigh`
5. **GPT-6 Luna · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
6. **GPT-6.1 Terra · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
7. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
8. **GPT-6.2 Sol · medium** (neutro · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
9. **Gemini 4 Neon · medium** (neutro · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
10. **GPT-6.3 Astra · high** (forte · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
11. **Claude Fable 5.2 · high** (forte · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`

#### `docs`: documentação

1. **Claude Sonnet 5.6 · medium** (forte · 13 tarefas, 85% sem retrabalho): `--agent claude --model sonnet --effort medium`
2. **GPT-6 Luna · medium** (forte · sem histórico): `--agent codex --model gpt-6-luna --effort medium`
3. **GPT-6.1 Terra · medium** (forte · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
4. **Claude Haiku 5.5 · xhigh** (forte (estimado) · 1 tarefa, 100% sem retrabalho · amostra pequena, não pesa): `--agent claude --model claude-haiku-5-5 --effort xhigh`
5. **Gemini 4 Hydrogen · medium** (forte (estimado) · 4 tarefas, 100% sem retrabalho · amostra pequena, não pesa): `--agent antigravity --model gemini-4-hydrogen-medium`
6. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
7. **GPT-6.2 Sol · medium** (neutro · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
8. **Gemini 4 Neon · medium** (neutro · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
9. **Gemini 4 Carbon · medium** (neutro · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
10. **GPT-6.3 Astra · high** (neutro · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
11. **Claude Fable 5.2 · high** (neutro · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`

#### `large_codebase`: análise de base grande

1. **Gemini 4 Hydrogen · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-hydrogen-medium`
2. **Gemini Helium · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-helium-medium`
3. **GPT-6.2 Sol · medium** (forte (estimado) · sem histórico): `--agent codex --model gpt-6.2-sol --effort medium`
4. **Gemini 4 Neon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-neon-medium`
5. **Gemini 4 Carbon · medium** (forte (estimado) · sem histórico): `--agent antigravity --model gemini-4-carbon-medium`
6. **GPT-6.1 Terra · medium** (neutro · sem histórico): `--agent codex --model gpt-6.1-terra --effort medium`
7. **Claude Sonnet 5.6 · medium** (neutro · sem histórico): `--agent claude --model sonnet --effort medium`
8. **GPT-6.3 Astra · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent codex --model gpt-6.3-astra --effort high`
9. **Claude Fable 5.2 · high** (forte (estimado) · sem histórico · **uso pontual**): `--agent claude --model fable --effort high`
- Evitar: Claude Haiku 5.5 · xhigh, GPT-6 Luna · medium

## 5. Histórico

O histórico vem do Geppetto e não se atualiza sozinho.

- **Claude Sonnet 5.6 · medium:** 213 tarefas no histórico, herdado: foi feito com versões anteriores do Sonnet (alias `sonnet`). Melhor em implementação complexa (58, 91%), mudança pequena/mecânica (38, 100%).
- **Gemini 4 Hydrogen · medium:** 92 tarefas no histórico. Melhor em frontend/UI (42, 95%), pesquisa (22, 100%). Atenção em implementação complexa (4, 50%): amostra pequena.
- **Gemini 3.8 Flash · medium** (aposentado em 21/12/2026): 40 tarefas no histórico. Melhor em documentação (15, 93%), mudança pequena/mecânica (11, 100%). Rebaixado em implementação complexa (6, 67%).
- **Claude Haiku 5.5 · xhigh:** 20 tarefas no histórico. Melhor em mudança pequena/mecânica (18, 100%).
- Sem histórico ainda (a ordem usa só as forças): GPT-6.3 Astra · high, Claude Fable 5.2 · high, Claude Opus 5.6 · xhigh (como worker), Gemini 4 Carbon · medium, GPT-6.2 Sol · medium, Gemini 4 Neon · medium, Gemini Helium · medium, GPT-6.1 Terra · medium, GPT-6 Luna · medium.

Os 4 modelos GPT ainda não têm nenhuma tarefa. A posição deles vem só das forças, do preço e da velocidade.

## 6. Como manter

Ao trocar ou adicionar um modelo:

1. Edite juntos este documento e a seção 3 da skill [`orquestrar-orca`](skills/orquestrar-orca/SKILL.md) (tabela por categoria, flags e regras).
2. Confira os IDs com `agy models`, `orca agent models` e `orca agent installed`.
3. Quem mantém a skill local `geppetto-agentes` atualiza ela também.
