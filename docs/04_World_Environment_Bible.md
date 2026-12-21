# 04 — World & Environment Bible

**Dono de:** hub, dimensões, biomas, pontos de interesse, ambientação, inimigos, bosses, progressão espacial.
**Status:** v0.1 · 2026-12-17

## 1. Hub central [DEFINIDO]
Compacto, não mundo aberto. Cinco pontos de interesse:
| POI | Função | No 0.1? |
|---|---|---|
| Rift Portal | acessar dimensões | Sim |
| Upgrade Station | melhorar o núcleo | Sim [RECOMENDAÇÃO: pode ser um painel de UI em vez de estação física no 0.1] |
| Creature Lab | ver e evoluir Rifters | Não |
| Summoning Gate | obter Rifters | Não |
| Leaderboard | comparar resultados | Não |

**Prototype 0.1:** "uma pequena ilha e um portal". [DEFINIDO]

## 2. Dimensão 1 — Verdant Rift [DEFINIDO]
Floresta mágica com cristais, árvores gigantes e criaturas hostis.
MVP de lançamento: uma área principal, 3 tipos de inimigos, 1 boss, 1 tabela de recompensas, progressão por estágios.
Prototype 0.1: um trecho pequeno e 1 inimigo.

Verdant Rift fica **no mesmo place** do hub, numa área separada do mapa; o portal teleporta o personagem localmente. [DEFINIDO, D-014]

## 3. Inimigos
| Inimigo | Status |
|---|---|
| Inimigo 1 (0.1) | nome, visual, HP e recompensa [ABERTO] |
| Inimigo 2 | [ABERTO] |
| Inimigo 3 | [ABERTO] |

> **Atualização 2026-12-21 (D-070):** os inimigos são os Invasores da lore (01 §2.1), com um visual próprio e padronizado que não depende da dimensão. A recomendação abaixo (inimigo temático da floresta) fica substituída. O Rift Mite atual é placeholder.

Recomendação antiga para o Inimigo 1: criatura pequena da floresta (cristal com musgo ou "broto" hostil), coerente com Verdant Rift e barata de modelar. Precisa de aprovação.

## 4. Boss — Rift Guardian [PROPOSTA]
Golem de madeira e pedra com cristal azul no peito; três fases de comportamento. Arena dentro de Verdant Rift: [ABERTO].

## 5. Progressão espacial
Hub → Portal → Verdant Rift (stages 1…N) → boss. Dimensões futuras ficam em 12.

## 6. Layout greybox do 0.1 [Etapa 3]
Gerado por `tools/BuildGreybox.luau` (rodar no Studio em modo Edit; idempotente). Ver o cabeçalho do script para o contrato de nomes.
- Ilha central 100×100 na origem, só conexão (D-057). 6 pontes de madeira até as ilhas.
- 6 ilhas de 120×120 num anel de raio 260 (a cada 60°). Em cada uma: SpawnPoint no centro, Portal no lado de fora, Altar ao lado do portal (D-041), EggSpot entre o spawn e a ponte, placa com "<Nome>'s Island".
- 6 cópias de Verdant Rift (200×200) longe do hub (Z=3000), uma por ilha, com ReturnPortal, ArrivalPoint, RifterArea (onde os Rifters coletam) e EnemyArea.
- O Baseplate e o SpawnLocation padrão foram movidos para ServerStorage.LegacyDefaults.
- Arte final da ilha do jogador entra na Etapa 15 (D-059).
- **Dimensões fechadas [D-067]:** na etapa de arte, cada Verdant Rift vira um espaço fechado (paredes + teto, ou céu próprio). Proposta técnica: ao entrar (atributo InRift), o cliente troca Sky/Atmosphere/Lighting localmente para o tema da dimensão e restaura ao sair.
