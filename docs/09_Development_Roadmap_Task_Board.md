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
| E-07 | Upgrades globais | E-05 | P0 | MERGED (PR #7), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-08 | Ovo 2 e combate | E-04, E-07 | P0 | MERGED (PR #8), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-09 | Drops e altar | E-08 | P0 | MERGED (PR #9), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-10 | Instabilidade e Energy Burst | E-08 | P0 | MERGED (PR #10), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-11 | Abertura Rift | E-04 | P1 | MERGED (PR #11), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-12 | HUD e HUD Rifters | E-05 | P1 | MERGED (PR #13), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-13 | Tutorial | E-04…E-10 | P1 | MERGED (PR #14), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-14 | Offline (1%, sem limite) | E-05 | P2 | MERGED (PR #12), testado no Studio pelo Claude; falta a conferência do Arthur |
| E-15 | Arte da primeira impressão | decisão de arte (13 §7) | P1 | MERGED (PRs #16 e #18): Slimey, Ember, ovos, ilhas, hub e cavernas das dimensões |
| E-16 | Teste de jogo | todas | P0 | DONE: Arthur testou e aprovou (2026-12-21) |

Próximo marco: **Prototype 0.2**, plano no doc 15 (Etapas 17 a 24), aprovado (D-071).

| ID | Tarefa | Depende de | Prioridade | Status |
|---|---|---|---|---|
| E-17 | Rift Surge | E-10 | P0 | MERGED (PR #21): círculo 3 s → Energy x2 por 20 s; Burst espera o Surge |
| E-18 | Nível do jogador | E-17 | P0 | MERGED (PR #22): XP de inimigos e eventos, títulos, slots (Lv 5 = +1 de cada) |
| E-19 | Mais Rifters | E-18 | P0 | MERGED (PR #23): Frost, Nyx, Solarius e Pebble com placeholder; arte espera as referências do Arthur |
| E-20 | Ovo 3 | E-19 | P0 | MERGED (PR #24): Crystal Egg (D-074) e Pebble carregador (D-075) |
| E-21/22 | Invasores e Boss Breach | E-20 | P1 | ADIADAS: Arthur ainda vai definir o visual dos Invasores (2026-12-21) |
| E-23 | Sons e música | E-20 | P1 | EM ANDAMENTO (branch etapa-23-sons): código pronto (SoundConfig, Sfx, MusicController, botões Sound/Music salvos no perfil); faltam escolher os sons (biblioteca do Roblox + CC0, aprovado pelo Arthur) |
| Arte | Modelos de Pebble, Frost, Nyx e Solarius | E-19 | P1 | PRONTOS no Blender (art\*_v1.blend, fora do git); esperando aprovação do Arthur para enviar ao Roblox. Gatilhos Pickup/Carry na branch etapa-19-arte-novos-rifters |

**Pausado em 2026-12-21, 15:25 (pedido do Arthur).** Para retomar: aprovar os modelos (card), escolher os sons e testar a E-23.

Critérios de conclusão de cada etapa: coluna "Entrega testável" do plano 13 §5. DONE só após teste do Arthur no Studio e merge do PR.

## Para o Arthur conferir (feito enquanto você estava fora, 2026-12-19)
Tudo abaixo está no código com números ILUSTRATIVOS em `src/shared/Config`. Mudar um número é só editar o config.
- 🧠 **Ritmo dos upgrades** (08 §3.2): com 1 Slimey o Energy Generator chega ao nível 5 em ~1,5 min. Rápido demais?
- 🧠 **Stability Core:** implementado como "janela maior no Energy Burst" (+10% por nível), como no plano 13. O doc 08 §3.1 falava em multiplicador do Perfect.
- 🧠 **Nome do inimigo 1:** "Rift Mite" (provisório). 60 de vida, 4 de dano a cada 2 s; Ember mata em ~3 golpes.
- **Combate:** até 3 inimigos por vez, um novo a cada 5 s depois do primeiro lutador; o soco do jogador dá 10 de dano (alcance 10 studs).
- **Drops do Rift Mite:** Copper 70% (1–2), Iron 22%, Gold 6%, Diamond 1,5%, Ruby 0,3%. Gold ou melhor conta como drop raro (aviso + impact frame).
- **Energy Burst:** a barra enche 2%/s na própria dimensão e +8% por inimigo; o anel leva 1,6 s até o alvo; Perfect ±0,07 s (×3 por 10 s), Good ±0,18 s (×1,5).
- **Ganho offline:** 1% sem limite (D-063), entregue como orbes em volta dos coletores (a Energy continua coletável, D-017), com aviso "Welcome back!". Ou prefere direto no saldo?
- **Combate com o jogador fora:** os inimigos e o Ember continuam lutando mesmo com você na ilha, e o Slimey apanha quando o Ember morre (a produção cai até ele voltar). Está ok assim?
- **Tutorial:** a seta só aparece para alvos no mesmo lugar que você (ilha ou dimensão). Em perfis que já jogaram, o tutorial passa direto.
- **Impact frames** (D-066): golpe final em inimigo (forte se foi o seu soco, leve se foi um Rifter perto), troca de raridade na abertura de ovo, revelação do Rifter, Perfect/Good no Energy Burst, drop raro.
- **Tutorial:** 9 dicas curtas em inglês (TutorialConfig), com seta no mundo e brilho no botão Upgrades.

## Próximo passo
Arthur pediu para seguir as etapas sem parar (2026-12-19, 21:55). Cada etapa vira um PR, é testada no Studio do PC dele pela sessão Remote Control e entra no main. Em 2026-12-19 (manhã) as Etapas 8 a 14 foram testadas no Studio e entraram no main (PRs #8 a #14), com correções feitas durante os testes: texto de dano inteiro, Miss não apaga um buff melhor, cena do ovo no mundo não trava sem PlayerModule, texto do Secret legível. Etapa 15 precisa do Blender MCP ligado; Etapa 16 precisa do Arthur jogando.
