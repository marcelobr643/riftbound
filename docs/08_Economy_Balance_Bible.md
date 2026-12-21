# 08 — Economy & Balance Bible

**Dono de:** moedas, custos, fórmulas, recompensas, curvas, raridades, fontes/sumidouros, balanceamento.
**Status:** v0.1 · 2026-12-17 — **todos os números aqui são ILUSTRATIVOS até serem testados.**

## 1. Recursos [DEFINIDO]
| Recurso | Função | Fonte | Sumidouro |
|---|---|---|---|
| Energy | moeda principal | exploração, combate, eventos | upgrades, summon? |
| Rift Shards | material raro | combate/boss/anomalias? | evolução, desbloqueios |
| Essence | XP de Rifters | combate? | nível dos Rifters |
Fontes e sumidouros com "?" estão [ABERTO].

## 1.1 Princípio de economia [DEFINIDO, D-020]
Nenhum upgrade pode se pagar a ponto de financiar o próximo sozinho, nem levar a dinheiro infinito. Regra prática para todo upgrade novo:
- o custo cresce com expoente maior que o ganho (ex.: custo ×1.45, ganho ×1.15 por nível);
- o tempo de retorno (custo do próximo nível ÷ ganho extra por segundo) precisa subir a cada nível;
- bônus multiplicam entre categorias e somam dentro da mesma (D-021);
- antes de aprovar um upgrade, mostrar a tabela de tempo de retorno dos 10 níveis.

## 2. Fórmulas de referência [ILUSTRATIVO]
- Custo: `Cost = BaseCost × 1.45^Level`
- Produção: `EPS = Σ Energy_i × Multiplier`
- Dano: `DPS = Σ Power_i × DamageMultiplier`
- Recompensa: `Reward = BaseReward × (1 + Bonus)`

## 3. Upgrades do núcleo [DEFINIDO: 5 upgrades, 10 níveis no lançamento]
| Upgrade | Efeito | No 0.1? |
|---|---|---|
| Energy Generator | + produção de energia | Sim [RECOMENDAÇÃO] |
| Rift Capacity | + criaturas explorando | Não (só há 1 criatura) |
| Luck Core | + chance de recompensas extras | ? |
| Stability Core | + eficiência dos eventos | Sim [RECOMENDAÇÃO] |
| ~~Auto Collector~~ | removido (D-017); a coleta automática vem de Rifters coletores | — |
| Power Core | + dano da equipe | Sim [DEFINIDO, D-016/D-018] |

### 3.1 Upgrades do Prototype 0.1 [DEFINIDO, D-016]
1. **Energy Generator** — multiplica o ganho de Energy.
2. **Power Core** — multiplica o dano da equipe.
3. **Stability Core** — aumenta o multiplicador do Energy Burst (reforça o evento, que é parte do critério de sucesso).

Regra do Arthur: a cada nível, preço e ganho crescem exponencialmente, e o preço cresce mais rápido que o ganho.

Curvas de partida [ILUSTRATIVO] — **para discutir (Q-21)**:
| Upgrade | Efeito no nível L | Custo do próximo nível |
|---|---|---|
| Energy Generator | produção × 1.15^L | 50 × 1.45^L |
| Power Core | dano × 1.15^L | 75 × 1.45^L |
| Stability Core | Perfect do Energy Burst = 3 + 0.25·L | 200 × 1.6^L |

Com essas curvas, o tempo para pagar cada nível cresce cerca de 26% por nível (1.45 / 1.15), então cada compra demora um pouco mais que a anterior. No nível 10, Energy Generator dá ×4,05 de produção e o próximo nível custa ~2.050 Energy.
Stability Core usa ganho linear porque multiplicar um multiplicador de evento por expoente sai do controle rápido. **Para discutir.**

Bônus: multiplicam entre categorias, somam dentro da mesma [DEFINIDO, D-021].

### 3.2 Tabela de retorno do 0.1 (D-020) [ILUSTRATIVO, implementado na Etapa 7]
Valores em `src/shared/Config/UpgradeConfig.luau`. Base: 1 Slimey (5 Energy/s), sem clique.
"Retorno" = custo ÷ Energy extra por segundo que o nível dá. "Juntar" = custo ÷ produção atual.

**Energy Generator** (custo 50 × 1.45^L; efeito ×1.15 por nível; minérios a partir do nível 6):
| Nível | Energy | Minérios | Produção | Ganho extra | Retorno | Juntar |
|---|---|---|---|---|---|---|
| 0→1 | 50 | — | ×1.00 → ×1.15 | +0.75/s | 67 s | 10 s |
| 1→2 | 73 | — | ×1.15 → ×1.32 | +0.86/s | 84 s | 13 s |
| 2→3 | 105 | — | ×1.32 → ×1.52 | +0.99/s | 106 s | 16 s |
| 3→4 | 152 | — | ×1.52 → ×1.75 | +1.14/s | 134 s | 20 s |
| 4→5 | 221 | — | ×1.75 → ×2.01 | +1.31/s | 168 s | 25 s |
| 5→6 | 320 | 5 Copper | ×2.01 → ×2.31 | +1.51/s | 212 s | 32 s |
| 6→7 | 465 | 8 Copper | ×2.31 → ×2.66 | +1.73/s | 268 s | 40 s |
| 7→8 | 674 | 13 Copper | ×2.66 → ×3.06 | +2.00/s | 338 s | 51 s |
| 8→9 | 977 | 21 Copper + 3 Iron | ×3.06 → ×3.52 | +2.29/s | 426 s | 64 s |
| 9→10 | 1.417 | 33 Copper + 5 Iron | ×3.52 → ×4.05 | +2.64/s | 537 s | 81 s |

O retorno sobe ~26% por nível (de 67 s para 537 s), então nenhum nível paga o próximo sozinho (D-020).
**Power Core** (75 × 1.45^L, ×1.15 de dano por nível, minérios a partir do nível 5) e **Stability Core** (200 × 1.6^L, +10% de janela do Energy Burst por nível, linear, minérios a partir do nível 4) seguem a mesma ideia.
Minérios só caem a partir da Etapa 9, então até lá os upgrades param no nível 5 (Energy Generator), 4 (Power Core) e 3 (Stability Core).

Liberação (D-051): Energy Generator desde o começo, com o botão Upgrades aparecendo ao juntar 50 Energy pela primeira vez (plano 13 §3, passo 6); Power Core com o primeiro lutador; Stability Core depois do primeiro Energy Burst.

🧠 **Para o Arthur conferir:** com 1 Slimey o jogador junta o nível 5 do Energy Generator em ~1,5 min. Está rápido demais ou bom para os primeiros 5 minutos?
🧠 **Stability Core:** o plano 13 diz "amplia a janela" e a seção 3.1 diz "aumenta o multiplicador do Perfect". Implementei a janela (+10% por nível), como no plano 13. Confirma?

## 4. Valores iniciais para teste do 0.1 [ILUSTRATIVO]
- Slimey: 10 Energy/s base (briefing).
- BaseCost dos upgrades: a definir no primeiro teste. Meta: o primeiro upgrade comprável em ~30–60 s.
- Energy Burst: Perfect ×3, Good ×1.5, Miss ×1 por 10 s (chute de partida).
- Inimigo 1: HP tal que Slimey o derrote em ~5–8 s no início.

## 5. Raridades e summon
Probabilidades, custo e moeda do summon: [ABERTO] Q-08.

## 6. Offline
Limite de horas offline e eficiência (100%? 50%?): [ABERTO] Q-09.

## 7. Monetização [DEFINIDO como diretriz]
Validar diversão antes de monetizar. Futuro: slots, inventário e conveniência como gamepasses; cosméticos. Não vender criaturas que quebrem o equilíbrio.

## 8. Métricas a acompanhar [DEFINIDO]
Conclusão do tutorial · segunda criatura · primeiro evento · primeiro boss · retorno D1 · tempo até o próximo objetivo.


## Ovos (Etapa 20, D-074) [ILUSTRATIVO]
| Ovo | Preço | Crescimento | Chances |
|---|---|---|---|
| Starter Egg | grátis, 1 vez | — | Slimey 100% |
| Fighter Egg | 100, 1 vez | — | Ember 100% |
| Crystal Egg | 2.500 | ×1,25 por abertura (2.500, 3.125, 3.906, 4.883…) | Pebble 50%, Frost 30%, Nyx 15%, Solarius 5% |
