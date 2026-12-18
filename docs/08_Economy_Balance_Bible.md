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
