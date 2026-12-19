# 13 — Plano de construção do Prototype 0.1 (v2)

**Status:** PROPOSTA em revisão · 2026-12-19
**Base:** decisões até D-058 (11) e detalhamento da visão (14). Substitui a v1.
Destaques: **negrito** = para discutir · 🧠 = precisa de opinião humana. Números são ILUSTRATIVOS.

## 1. O que o 0.1 precisa provar
- Os primeiros 5 minutos prendem: Rifter fofo, ilha bonita, UI limpa, o jogador entende o portal (D-033).
- O jogador quer o próximo ovo e o próximo upgrade.
- Clicar nos Rifters e o Energy Burst são divertidos, não obrigação.

## 2. Escopo do 0.1
| Entra | Fica fora |
|---|---|
| 6 ilhas por servidor + ilha central de ligação (D-052, D-057) | conteúdo na ilha central |
| 2 ovos fixos: ovo 1 grátis = Slimey; ovo 2 = 100 Energy, 100% Ember (D-050, D-053) | sorteio real, ovos nas dimensões, abertura múltipla |
| Abertura de ovo com tema Rift e escalada de raridade (D-056) | — |
| Verdant Rift (uma área por jogador) com coleta de Energy | outras dimensões |
| Orbes ao redor do Slimey, ímã de coleta com Tween, até 150 orbes (D-024, D-028, D-034, D-047) | Rifters coletores automáticos |
| Clique no Rifter: +5% por clique, teto +100%, decai (D-058) | efeito de "pegar fogo" |
| 3 upgrades globais liberados aos poucos (D-048, D-051) | mutações, máquinas |
| Depois do Ember: inimigos, combate, dano e morte de Rifters (30 s), soco do jogador (D-036, D-037, D-043, D-055) | classes, boss |
| Drops de minérios no altar da ilha com billboard por tipo (D-041, D-045) | uso dos minérios além dos upgrades |
| Barra de instabilidade + Energy Burst após os inimigos (D-043) | Rift Surge, Anomaly |
| HUD mínima, HUD Rifters (modelo 3D + status base), tutorial guiado | inventário completo |
| Save com ProfileStore, ganho offline | — |

## 3. Jornada do jogador (roteiro do tutorial)
1. Entra e nasce na própria ilha. A UI mostra só a Energy (0).
2. Um ovo pulsa na ilha. Seta: "Abra seu primeiro ovo". Abertura no mundo, com câmera próxima e fenda Rift → **Slimey**.
3. O Slimey pula, corre até o portal da ilha e entra. Seta: "Siga seu Rifter".
4. Em Verdant Rift, o Slimey rouba energia e solta orbes. Dica: "Chegue perto para coletar". Os orbes voam até o jogador.
5. Dica: "Clique no Slimey para ele trabalhar mais rápido".
6. Com ~50 Energy aparece o botão **Upgrades** → Energy Generator.
7. Com 100 Energy: seta para o ovo 2 → abertura Rift → **Ember**, que vai para a dimensão.
8. Inimigos começam a surgir; Ember (mais forte) vence fácil; o jogador pode socar. Power Core libera.
9. Drops vão para o altar da ilha; a billboard mostra os minérios por tipo. Dica: "Colete no altar".
10. A barra de instabilidade aparece; primeiro Energy Burst com instrução de uma linha. Stability Core libera.

## 4. Fluxo cliente-servidor
```
SERVIDOR (autoridade)                          CLIENTE (visual e intenção)
PlotService       atribui 1 das 6 ilhas
EggService        compra/abre ovo, decide Rifter ─► EggHatchController (cinemática Rift)
CreatureService   Rifters na dimensão, HP, morte/respawn 30 s
EconomyService    tick 1x/s: Energy → orbes ───► OrbController (até 150, ímã com Tween)
                               ◄──────────────  CollectOrbs(ids)        [distância + rate limit]
ClickBoostService              ◄──────────────  RifterClick(rifterId)   [máx. ~10/s, teto +100%]
UpgradeService                 ◄──────────────  UpgradeRequest(id)
CombatService     inimigos, dano, soco ◄───────  PunchRequest(enemyId)   [alcance + cooldown]
  drop → RewardStorage ───────────────────────► AltarBillboard (por tipo + total)
                               ◄──────────────  ProximityPrompt do altar
EventService      barra + Energy Burst ───────► EventController (anel)
                               ◄──────────────  EventInteraction(tap)
TutorialService   passo atual salvo no perfil ─► TutorialController (setas, dicas)
```

## 5. Etapas (um PR por etapa, cada uma testável sozinha)
Ordem ajustada em relação à v1: como os orbes agora só existem na dimensão, um mapa greybox mínimo vem antes dos upgrades (ajuste de D-030).

| # | Etapa | Entrega testável |
|---|---|---|
| 1 | Base | NumberFormatter, RateLimiter, Remotes criados pelo servidor |
| 2 | Dados | ProfileStore; perfil com Energy, Rifters, upgrades, passo do tutorial |
| 3 | Mundo greybox | 6 ilhas + central + pontes; portal de cada ilha leva à área de Verdant Rift daquele jogador; PlotService atribui ilha |
| 4 | Rifters e ovos (lógica) | EggService + CreatureService; ovo 1 dá Slimey, que aparece na dimensão; abertura ainda simples |
| 5 | Energy e orbes | Slimey 5/s → orbes ao redor; ímã com Tween; 150 orbes; coleta validada |
| 6 | Clique nos Rifters | +5% por clique, teto +100%, decaimento; anti-autoclicker |
| 7 | Upgrades globais | 3 upgrades, liberação progressiva, custo Energy (níveis altos + minérios); tabela de retorno aprovada antes (D-020) |
| 8 | Ovo 2 e combate | Ember; inimigos surgem; HP, dano, morte 30 s; soco do jogador |
| 9 | Drops e altar | minérios por raridade; RewardStorage; billboard por tipo + total; prompt de coleta |
| 10 | Instabilidade e Energy Burst | barra, anel de timing, Stability Core amplia a janela |
| 11 | Abertura Rift | cinemática com escalada de raridade e impact frames; versão no mundo para o ovo 1 |
| 12 | HUD e HUD Rifters | UI mínima que cresce com o progresso; ViewportFrame com modelo e status base |
| 13 | Tutorial | roteiro da seção 3, salvo no perfil |
| 14 | Offline | depende de Q-09 |
| 15 | Arte da primeira impressão | Slimey, Ember, ovo e ilha do jogador em cel shading + studs (Blender, rig) |
| 16 | Teste de jogo | 15 min com o roteiro; 3 perguntas do critério de sucesso |

## 6. Números iniciais (ILUSTRATIVOS)
- Slimey: 5 Energy/s, Power baixo. Ember: Power alto o bastante para matar inimigos iniciais em ~2–3 s.
- Ovo 2: 100 Energy (~20 s de Slimey, sem upgrades).
- Inimigo inicial: dano baixo; Rifters morrem raramente no começo.
- Minérios: cobre (comum) → ferro → ouro → diamante → rubi (raríssimo).
- Upgrades: ganho ×1.15 por nível, custo ×1.45 por nível; tabela de retorno antes da Etapa 7.

## 7. Pontos em aberto
- 🧠 **Arte no 0.1:** a primeira impressão pede Slimey, ovo e ilha bonitos (D-033). Proposta: esses três (mais o Ember) já com modelo final no 0.1 (Etapa 15); o resto em greybox.
- 🧠 **Raridades:** a abertura cita "secreto". Lista proposta: Common, Rare, Epic, Legendary, Secret (Q-01 ainda aberta).
- **Verdant Rift por jogador:** cada portal leva a uma cópia da área só daquele jogador (6 cópias no place). Visitantes podem entrar na dimensão de outro jogador?
- **Inimigos atacam quem:** Rifters e jogador, ou só Rifters?
- 🧠 Q-09: limite e eficiência do ganho offline (sugestão: 8 h a 50%).

## 8. Riscos
| Risco | Mitigação |
|---|---|
| Escopo do 0.1 cresceu (ovos, combate, tutorial, cinemática) | etapas pequenas; cinemática e arte no fim, sem bloquear a mecânica |
| 6 dimensões + 150 orbes por jogador no mesmo place | orbes só no cliente do dono; StreamingEnabled; medir FPS na Etapa 5 |
| Autoclicker | teto +100% e limite de cliques por segundo no servidor |
| Exploits de coleta e soco | ids do servidor, distância, cooldown |
| Perda de dados | ProfileStore com session lock |
