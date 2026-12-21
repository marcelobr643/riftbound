# 02 — Game Design Document (GDD)

**Dono de:** regras e sistemas de gameplay: loop, eventos, combate, progressão, experiência do jogador.
**Não é dono de:** números (→ 08), dados de criaturas (→ 03), lugares e inimigos (→ 04).
**Status:** v0.1 · 2026-12-17

> **Atualização 2026-12-18:** a rodada 1 de detalhamento (doc 14, D-033…D-042) muda partes deste GDD: primeira dimensão sem inimigos (D-038), upgrades por Rifter (D-035), Rifters levam dano (D-037), moeda e gema como drops (D-039). Conflitos em aberto: V-09…V-14. Este documento será reescrito quando a rodada 2 fechar.

## 1. Gameplay loop [DEFINIDO]
1. Obter novos Rifters e melhorar a coleção.
2. Enviar a equipe para explorar dimensões e produzir recursos.
3. Participar de eventos para potencializar os resultados.
4. Coletar Energy, Rift Shards, Essence e outras recompensas.
5. Evoluir a equipe e o núcleo para alcançar dimensões mais difíceis.

Loop do Prototype 0.1 (reduzido): Slimey produz Energy → jogador compra upgrades (Energy Generator, Power Core, Stability Core) → Slimey luta contra um inimigo → Energy Burst aparece → jogador acerta o timing → mais Energy → próximo upgrade.

## 2. Exploração e produção
- A equipe ativa produz Energy por segundo enquanto explora uma dimensão. [DEFINIDO]
- Fórmula de referência: `EPS = Σ Energy_i × Multiplier` [ILUSTRATIVO — ver 08]
- **Coleta:** a Energy é coletável [DEFINIDO, D-017]. Não existe Auto Collector; uma classe de Rifters coletores recolhe Energy e futuros drops. Rifters produtores soltam orbes de Energy ao redor; o jogador coleta encostando; sem limite de estoque [D-024]. Coleta manual até a Fase 2 [D-025]. Até 150 orbes visíveis por jogador; o excedente soma no valor dos orbes existentes [D-028].
- **Produção no hub:** a equipe produz Energy mesmo com o jogador no hub; visualmente os Rifters seguem o jogador no hub e lutam quando ele está na dimensão. [DEFINIDO, D-013]
- **Combate fora da dimensão:** continua, mas as recompensas ficam acumuladas no portal e são coletadas quando o jogador interage com ele [D-027]. Uma BillboardGui no portal mostra as 5 primeiras recompensas e "x N" a mais (exibição até 99). [DEFINIDO, D-019] Armazenamento sem limite; o 99 é só exibição [D-026].
- **Ganhos offline:** calculados no servidor a partir do último timestamp salvo, com limite. [DEFINIDO] O valor do limite está [ABERTO] (Q-09).

## 3. Dimensional Overload (mecânica central)
Durante a exploração, uma barra de **Dimensional Instability** sobe. Em certos níveis surgem oportunidades de interação. [DEFINIDO]

| Evento | Interação | Status |
|---|---|---|
| Energy Burst | timing para multiplicar a energia recebida | DEFINIDO, entra no Prototype 0.1 |
| Rift Surge | ficar dentro de um círculo dourado 3 s (somados) para Energy ×2 por 20 s; ignorar não penaliza | DEFINIDO (D-071), Etapa 17, números em SurgeConfig |
| Dimensional Anomaly | evento aleatório com recompensa especial | PROPOSTA |
| Boss Breach | ameaça surge e a equipe a combate automaticamente | PROPOSTA |

Regras ainda abertas (não inventadas aqui):
- Velocidade de subida da barra, limiares e se ela zera após um evento. [ABERTO]
- O que acontece se o jogador ignora o evento (expira sem penalidade? penalidade?). [ABERTO] Recomendação: expira sem penalidade, para respeitar o jogador casual.
- Quais 2 eventos contam como "ativos" no lançamento. [ABERTO] Q-02.

### 3.1 Energy Burst — especificação para o Prototype 0.1 [RECOMENDAÇÃO, aguarda aprovação]
- Quando a barra atinge o limiar, aparece um indicador de timing (anel que encolhe ou ponteiro numa barra).
- O jogador toca/clica uma vez. Zonas: Perfect / Good / Miss.
- Resultado multiplica a Energy recebida por alguns segundos. Multiplicadores e duração definidos em 08 como ILUSTRATIVOS.
- O servidor decide quando o evento abre, valida a janela de tempo e aplica o bônus; o cliente só exibe e envia o toque.

## 4. Combate [DEFINIDO]
- Rifters atacam automaticamente; inimigos têm HP; a equipe gera DPS.
- Fórmula de referência: `DPS = Σ Power_i × DamageMultiplier` [ILUSTRATIVO]
- O jogador pode ativar habilidades especiais. [PROPOSTA — não entra no 0.1]
- Derrotas concedem recursos e experiência.
- [ABERTO] O inimigo do 0.1 reaparece em loop? Recomendação: sim, com respawn curto, para o combate fazer parte do idle.

### Boss: Rift Guardian [PROPOSTA, fora do 0.1]
Golem de madeira e pedra com cristal azul no peito, três fases. Interações: timing de Energy Burst, habilidade coletiva, cristal que fortalece o boss, bônus por participação ativa. Detalhe das fases: [ABERTO].

## 5. Progressão
- **Rifters:** sobem de nível com Essence; evoluem Basic → Awakened → Ascended. [DEFINIDO]
- **Núcleo:** 5 upgrades com 10 níveis cada no lançamento. [DEFINIDO] Detalhes em 08.
- **Nível do jogador (Etapa 18, LevelConfig):** XP de conta por inimigo derrotado (10), Energy Burst (Perfect 25, Good 15, Miss 5) e Rift Surge completo (20). XP para o próximo nível = 100 × 1,35^(nível−1), máximo 30. Slots: 1 coletor e 1 lutador na dimensão; nível 5 libera mais 1 de cada. Raridade maior entra primeiro; os outros descansam. [ILUSTRATIVO, recomendação de Q-06/Q-07]
- **Nível do jogador** (ilustrativo, títulos): 1 Dimensional Beginner · 5 Rift Explorer (segundo slot) · 10 Rift Hunter (primeiro boss) · 20 Dimensional Master (Awakened) · 30 Rift Breaker (Ascension). [ILUSTRATIVO]
- [ABERTO] Como o jogador ganha nível de conta (XP de quê?). Q-07.
- [ABERTO] Slots de equipe vêm do nível do jogador, do upgrade Rift Capacity, ou dos dois? Q-06.
- **Stages:** a dimensão tem estágios de dificuldade (HUD mostra "Stage 05"). Como avançar de stage está [ABERTO].

## 6. Summoning [PROPOSTA, fora do 0.1]
Summoning Gate concede novos Rifters. Custo, moeda e probabilidades: [ABERTO] Q-08.

## 7. Experiência do jogador (primeiros minutos) [RECOMENDAÇÃO]
1. Spawn na ilha com Slimey ao lado.
2. Indicação clara do portal; ao entrar, Slimey começa a produzir e lutar.
3. Em menos de 1 minuto, o primeiro upgrade fica acessível.
4. Em 2–3 minutos, o primeiro Energy Burst aparece com instrução de uma linha.
Esses tempos são metas de design, não medições.
