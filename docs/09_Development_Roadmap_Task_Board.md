# 09 — Development Roadmap & Task Board

**Dono de:** fases, tarefas, dependências, prioridade, status, critérios de aceite, próximos passos.
**Status:** v0.1 · 2026-12-17 · nenhuma tarefa de implementação começou.

Status possíveis: `TODO` · `BLOCKED` (aguarda decisão) · `DOING` · `REVIEW` (aguarda teste do Arthur no Studio) · `DONE` (testado e confirmado).
Prioridade: P0 (bloqueia o protótipo) · P1 (necessário no 0.1) · P2 (pode esperar).

## Fases [DEFINIDO]
| Fase | Entregas |
|---|---|
| 0 — Setup | organização do projeto, decisões abertas, ambiente |
| **Prototype 0.1** | Slimey, ilha + portal, Energy automática, 1 inimigo, Energy Burst, 3 upgrades, 1 recompensa |
| 1 — Core Gameplay | hub básico, uma dimensão, produção e combate automáticos, Energy e upgrades, Dimensional Overload, save |
| 2 — Progression | 6 criaturas, summoning, raridades, níveis e evolução, 3 inimigos, 1 boss |
| 3 — Presentation | modelos cel shading, animações, VFX, UI final, sons |
| 4 — Launch | balanceamento, multiplayer, mobile, tutorial, bugs, publicação |

Observação: o Prototype 0.1 é um subconjunto da Fase 1. Proposta: tratá-lo como o primeiro marco dentro da Fase 1.

## Fase 0 — Setup
| ID | Tarefa | Depende de | Critério de conclusão | P | Status |
|---|---|---|---|---|---|
| S-01 | Arthur revisa os 12 artefatos e esta proposta | — | aprovação ou ajustes registrados no Decision Log | P0 | DOING |
| S-02 | Responder as perguntas Q-01…Q-14 necessárias ao 0.1 (Q-03, Q-04, Q-05, Q-10, Q-12, Q-14) | S-01 | respostas no Decision Log | P0 | DONE (D-011…D-016) |
| S-03 | Colar Project Instructions nas configurações do Project | S-01 | instruções ativas | P1 | TODO |
| S-04 | Definir fluxo de código: Studio puro ou Rojo + Git | Q-13 | decisão registrada | P1 | DONE (D-023) |

## Prototype 0.1 (v2, segue o plano 13 §5)
| ID | Etapa | Depende de | P | Status |
|---|---|---|---|---|
| E-01 | Base (NumberFormatter, RateLimiter, Remotes) | — | P0 | DONE (PR #1) |
| E-02 | Dados (ProfileStore) | E-01 | P0 | DONE (PR #2) |
| E-03 | Mundo greybox (6 ilhas, central, portais, dimensões) | E-01 | P0 | DONE (PR #3) |
| E-04 | Rifters e ovos (lógica) | E-02, E-03 | P0 | MERGED (PR #4), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-05 | Energy e orbes | E-04 | P0 | MERGED (PR #5), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-06 | Clique nos Rifters | E-05 | P1 | MERGED (PR #6), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-07 | Upgrades globais | E-05 | P0 | REVIEW (PR #7) |
| E-08 | Ovo 2 e combate | E-04, E-07 | P0 | TODO |
| E-09 | Drops e altar | E-08 | P0 | TODO |
| E-10 | Instabilidade e Energy Burst | E-08 | P0 | TODO |
| E-11 | Abertura Rift | E-04 | P1 | TODO |
| E-12 | HUD e HUD Rifters | E-05 | P1 | TODO |
| E-13 | Tutorial | E-04…E-10 | P1 | TODO |
| E-14 | Offline (1%, sem limite) | E-05 | P2 | TODO |
| E-15 | Arte da primeira impressão | decisão de arte (13 §7) | P1 | TODO |
| E-16 | Teste de jogo | todas | P0 | TODO |

Critérios de conclusão de cada etapa: coluna "Entrega testável" do plano 13 §5. DONE só após teste do Arthur no Studio e merge do PR.

## Próximo passo
Arthur pediu para seguir as etapas sem parar (2026-12-19, 21:55). Cada etapa vira um PR, é testada no Studio do PC dele pela sessão Remote Control e entra no main. Arthur confere tudo quando voltar.
