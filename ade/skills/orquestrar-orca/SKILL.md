---
name: orquestrar-orca
description: "Orquestração no Orca: use quando o usuário pedir para você orquestrar ou coordenar uma demanda com workers (orca orchestration worker-start). Calcula a complexidade de cada tarefa e escolhe o agente mais barato que dá conta."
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

| Dificuldade | Agente | Flags do Orca |
|---|---|---|
| Baixa | Gemini 3.8 Flash (low) | `--agent antigravity --model gemini-3.8-flash-low` |
| Média | Gemini 3.8 Flash (medium) | `--agent antigravity --model gemini-3.8-flash-medium` |
| Alta | Claude Sonnet | `--agent claude --model sonnet --effort high` |

Exceções por categoria (prevalecem sobre a tabela):
- Revisão de código, revisão de segurança e depuração de causa desconhecida: no mínimo **Média**.

## 4. Escalada

Worker falhou ou entregou errado: refaça uma faixa acima (Baixa → Média → Alta) com `--retry-of`, nunca no mesmo agente sem motivo novo. Não use o seu próprio modelo como worker, a não ser que a opção da faixa Alta já tenha falhado.

## 5. Spec do worker

Curta e autocontida: objetivo · arquivos/símbolos · o que **não** mexer · critério de aceite (testes novos + existentes) · resposta final em 4 tópicos: Alterado / Decisões / Verificações / Pendências.

Ao despachar, escreva uma linha por tarefa: `tarefa → pontos → faixa → agente`.

Revisão: leia o resumo e `git diff --stat`; abra o diff completo só nos arquivos de risco.
