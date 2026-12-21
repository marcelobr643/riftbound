# 03 — Creature Design Bible

**Dono de:** ficha de cada Rifter: papel, raridade, atributos, passiva, evolução, personalidade, requisitos de modelo/animação.
**Status:** v0.1 · 2026-12-17

## 1. Atributos [DEFINIDO como sugestão inicial]
| Atributo | Efeito |
|---|---|
| Power | dano contra inimigos |
| Energy | produção de energia |
| Luck | chance de recompensas extras |
| Stability | eficiência durante anomalias |

## 1.1 Classes de Rifters
Produtor (Energy) · Dano · Coletor (recolhe Energy e drops; substitui o Auto Collector, D-017) · Suporte (multiplicadores, sorte, instabilidade). Qual Rifter é coletor: **Q-25**.

## 2. Raridades
Common · Rare · Epic · Rift · Singularity · Secret [DEFINIDO, D-064]. Voidling ("Legendary" no briefing) precisa ser reclassificado.
Cores neon por raridade: [ABERTO] — proposta em 05.

## 3. Evolução [DEFINIDO]
Basic (aparência original) → Awakened (maior, novos detalhes e efeitos) → Ascended (transformação marcante, aura especial).
Evoluir aumenta atributos e muda o visual. Estágios iniciais podem reutilizar esqueleto e parte da geometria.
Custos e requisitos (nível mínimo, Rift Shards): [ABERTO] → 08.

## 4. Fichas

### Slimey — Common — Produção de energia (Prototype 0.1)
- **Passiva:** Energy Absorption [DEFINIDO]
  - 10 Energy/s de produção base
  - +15% de energia
  - ao participar de um Energy Burst, +5% de produção temporária
- +15% vale só para o Slimey; o +5% dura 30 s. [DEFINIDO, D-011; valores ILUSTRATIVOS]
- Power baixo (ILUSTRATIVO: 5), porque o papel dele é energia. [DEFINIDO, D-022]
- **Atributos numéricos:** [ABERTO] — briefing só dá os 10 Energy/s.
- **Elemento:** [ABERTO]
- **Personalidade:** [ABERTO] Recomendação: amigável e elástico, reage com squash & stretch.
- **Modelo/animação mínimos para o 0.1:** idle, seguir (andar/saltitar), ataque, reação ao Energy Burst. Rig simples (o corpo de slime permite poucos ossos).

### Ember — Common — Dano
Passiva, atributos, elemento, personalidade: [ABERTO]

### Frost — Rare — Coletor (Etapa 19, D-073)
- 12 Energy/s, Power 3, HP 120 [ILUSTRATIVO]. Responde Q-25: Frost é coletor.
- Visual: [ABERTO], referência a gerar (art/prompts/rifters_etapa19.md).

### Nyx — Rare — Lutadora com sorte (Etapa 19, D-073)
- Power 30, 1 ataque/s, HP 140. Passiva: 25% de chance de sortear os drops de novo em cada inimigo [ILUSTRATIVO].
- Visual: [ABERTO].

### Solarius — Epic — Coletor com bônus de equipe (Etapa 19, D-073)
- 15 Energy/s, Power 4, HP 160. Passiva: +10% de Energy em todos os coletores do dono [ILUSTRATIVO].
- Visual: [ABERTO].

### Pebble (nome provisório 🧠) — Common — Carregador (D-073, D-075)
- Mini golem de pedra, pedido do Arthur. Não produz Energy: anda bem devagar (3 studs/s) até os orbes, pega até 5 e leva ao portal da dimensão, onde a Energy entra no saldo. HP 220 [ILUSTRATIVO].
- É o primeiro da classe Coletor do doc 03 §1.1 (função "Gatherer" no código; o "Collector" do código é o produtor).
- Visual: referência do Arthur em art/refs/pebble_turnaround.png.

Regras das passivas: só valem para Rifters com slot na dimensão e param enquanto o Rifter está derrotado.

### Voidling — Legendary — Bônus de instabilidade dimensional
Passiva, atributos, elemento, personalidade: [ABERTO]

## 5. Modelo de ficha (para novos Rifters)
```
Nome:
Raridade:
Função principal:
Elemento:
Personalidade (3 adjetivos):
Atributos base: Power / Energy / Luck / Stability
Passiva: nome — efeito exato
Evoluções: Basic / Awakened / Ascended — mudanças visuais e de atributos
Requisitos de modelo: silhueta, polígonos alvo, partes reutilizadas
Animações: idle, follow, attack, special, evolve
VFX:
SFX:
Status: (PROPOSTA / APROVADO)
```
