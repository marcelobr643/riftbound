# 06 — UI/UX & HUD Bible

**Dono de:** hierarquia da interface, HUD, inventário, telas, fluxos, estados, feedback, responsividade, acessibilidade.
**Status:** v0.1 · 2026-12-17

## 1. Estilo [DEFINIDO]
Painéis escuros e transparentes, bordas grossas e arredondadas, cores neon por raridade, números grandes e animados, ícones ilustrados, animações curtas de recompensa.

## 2. HUD de referência [DEFINIDO, valores ilustrativos]
```
RIFTBOUND — ONLINE
Energy 12.5K | Shards 245 | Essence 1.2K
Verdant Rift — Stage 05
Dimensional Instability — 68%
Active Team — 2/3 slots: Slimey, Ember, [livre]
Energy Production +125/s · Team DPS 2.4K
```

## 3. HUD do Prototype 0.1 [RECOMENDAÇÃO]
- Energy (com formatação K/M/B via NumberFormatter)
- Energy Production /s
- Barra Dimensional Instability
- HP do inimigo atual
- Botão de Upgrades (abre painel com 3 upgrades)
- Overlay do Energy Burst
Fora do 0.1: Shards, Essence, Team slots, Stage.

## 3.1 BillboardGui do portal [DEFINIDO, D-019]
Pequena, acima do Rift Portal: ícones das 5 primeiras recompensas acumuladas + texto "x N" para o restante, com N exibido até 99 ("x99+" acima disso). Some ou mostra "vazio" quando não há acúmulo. Visível só para o dono das recompensas (cada jogador vê as suas; Billboard criada pelo cliente).

## 4. Telas
| Tela | Fase |
|---|---|
| MainHUD | 0.1 |
| UpgradeUI | 0.1 |
| CreatureInventory | Fase 2 |
| SummonUI | Fase 2 |
| Leaderboard | Fase 2+ |

## 5. Responsividade e acessibilidade [RECOMENDAÇÃO]
Mobile está na Fase 4 no briefing, mas a UI deve nascer responsiva (UIScale, UIAspectRatioConstraint, posições por Scale) para não refazer depois. Alvos de toque ≥ 44 px. Não depender só de cor para raridade (também texto/ícone).

## 6. Estados e feedback
Cada botão tem estados: normal, hover, pressionado, desabilitado (sem Energy suficiente). Compra bem-sucedida: animação curta + som. Falha: shake + motivo.
