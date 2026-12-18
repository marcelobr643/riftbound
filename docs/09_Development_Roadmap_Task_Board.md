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

## Prototype 0.1 — tarefas pequenas
| ID | Tarefa | Depende de | Critério de conclusão | P | Status |
|---|---|---|---|---|---|
| P-01 | Criar estrutura do Explorer (pastas, Configs vazias, ServerMain/ClientMain) | S-02, S-04 | Play sem erros no Output; Services logam Init/Start | P0 | REVIEW (estrutura no repo; falta testar Play no Studio) |
| P-02 | NumberFormatter + Utility (rate limiter) | P-01 | testes manuais: 1234→1.23K, 1.5e6→1.5M; rate limiter bloqueia excesso | P1 | BLOCKED |
| P-03 | PlayerDataService: carregar/salvar perfil, timestamp | P-01, Q-12 | dados persistem entre sessões no Studio (API Services ligado); sem perda ao sair | P0 | BLOCKED |
| P-04 | EconomyService: loop único de produção + orbes coletáveis (D-017, D-024, D-025) | P-03, Q-27, Q-28 | Energy é gerada a 10/s (± multiplicadores), coletada pelo jogador e só então entra no saldo exibido no HUD | P0 | BLOCKED |
| P-05 | Ilha pequena + portal + área da dimensão (greybox) | Q-10 | jogador chega à dimensão pelo portal; volta ao hub | P0 | BLOCKED |
| P-06 | RiftService: entrar/sair da dimensão; produção continua no hub (D-013); combate só na dimensão? (Q-20) | P-04, P-05 | comportamento igual ao decidido em Q-05 | P0 | BLOCKED |
| P-07 | Slimey seguindo o jogador (CreatureController, placeholder) | P-05 | Slimey segue sem atravessar terreno de forma evidente; sem lag perceptível | P1 | BLOCKED |
| P-08 | CombatService: 1 inimigo com HP, dano automático, respawn | P-04, P-06 | inimigo perde HP pelo DPS calculado no servidor; morre e reaparece | P0 | BLOCKED |
| P-09 | Recompensa ao derrotar o inimigo, acumulada fora da dimensão sem limite e entregue ao entrar no portal (D-019, D-026) | P-08 | com o jogador na dimensão, saldo sobe pelo valor do Config; fora dela, acumula e é entregue ao entrar; só o servidor concede | P0 | BLOCKED |
| P-09b | BillboardGui do portal (5 ícones + x N até 99) | P-09 | contagem bate com o servidor; atualiza ao acumular e zera ao entregar | P1 | BLOCKED |
| P-10 | UpgradeService + UpgradeUI: Energy Generator, Power Core, Stability Core (D-016, curvas em 08 §3.1) | P-04, Q-21 | compra válida desconta Energy e aplica efeito; compra sem saldo é recusada; spam de cliques não duplica | P0 | BLOCKED |
| P-11 | Barra de Dimensional Instability (servidor) | P-06 | barra sobe durante exploração e dispara o evento no limiar | P1 | BLOCKED |
| P-12 | EventService + EventController: Energy Burst com timing | P-11 | Perfect/Good/Miss aplicados pelo servidor; evento expira se ignorado | P0 | BLOCKED |
| P-13 | MainHUD mínimo (Energy, EPS, barra, HP do inimigo) | P-04 | valores batem com o servidor; layout ok em 16:9 e em celular emulado | P1 | BLOCKED |
| P-14 | Ganho offline com limite | P-03, Q-09 | ao voltar, recebe ganho correto até o limite | P2 | BLOCKED |
| P-15 | Teste de jogo do 0.1 com o critério de sucesso | P-01…P-13 | Arthur (e se possível 2–3 testers) confirmam: entende rápido, quer o próximo upgrade, gosta do Energy Burst | P0 | BLOCKED |

## Ordem sugerida
P-01 → P-02 → P-03 → P-04 → P-13 (ver números) → P-05 → P-06 → P-07 → P-08 → P-09 → P-10 → P-11 → P-12 → P-14 → P-15.

## Próximo passo
Arthur testa P-01 no Studio (`rojo serve` + Connect + Play). Responder Q-27 e Q-28 antes de P-04.
