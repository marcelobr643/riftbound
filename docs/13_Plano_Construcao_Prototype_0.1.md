# 13 — Plano de construção do Prototype 0.1

**Status:** PROPOSTA em revisão · 2026-12-18
**Base:** decisões D-001…D-032 (11), arquitetura (07), economia (08), tarefas (09).
Destaques: **negrito** = para discutir · 🧠 = precisa de opinião humana.

## 1. O que o 0.1 precisa provar
O jogador entende o jogo rápido, quer comprar o próximo upgrade e acha divertido o Energy Burst.
Fora do 0.1: summon, inventário, evolução, Shards/Essence, Rifters coletores, boss, Rift Surge/Anomaly, arte final, sons.

## 2. Experiência alvo
1. Spawna com o Slimey ao lado; orbes de Energy surgem ao redor dele.
2. Encosta nos orbes → Energy sobe no HUD com número animado.
3. Abre Upgrades e compra Energy Generator (~30–60 s).
4. Entra no portal → Verdant Rift (mesmo place). Slimey luta sozinho.
5. Barra de Dimensional Instability enche → Energy Burst → toque no timing.
6. Volta ao hub; o portal mostra os drops acumulados; interage e coleta.
7. Repete comprando Power Core e Stability Core.

## 3. Fluxo cliente-servidor
```
SERVIDOR (autoridade)                         CLIENTE (visual e intenção)
EconomyService  tick 1x/s por jogador ──────► StateUpdate (saldo, EPS, orbes novos)
  Energy → orbes pendentes (≤150 visíveis)     OrbController desenha os orbes
                                ◄────────────  CollectOrbs(ids)  [rate limit + distância]
UpgradeService                  ◄────────────  UpgradeRequest(id)
CombatService   tick 0.25 s
  drop → RewardStorage do jogador ───────────► PortalBillboard (só os drops do próprio jogador)
                                ◄────────────  ProximityPrompt "Coletar" do portal
EventService    barra de instabilidade
  abre Energy Burst (t0) ─────────────────────► EventController (anel de timing)
                                ◄────────────  EventInteraction(tap)
```
O cliente nunca manda valores, só intenções.

## 4. Etapas (cada uma testável sozinha, um PR por etapa)

### Etapa 1 — Base (P-01, P-02)
`NumberFormatter` (K, M, B, T, Qa), `Utility.RateLimiter` (token bucket por jogador/remote), Remotes criados pelo servidor.
Teste: Play sem erros; formatações corretas.

### Etapa 2 — Dados (P-03)
ProfileStore do GitHub oficial com versão fixa (D-032). `PlayerDataService`: carrega ao entrar, salva ao sair e a cada 60 s.
Teste: valores persistem entre sessões.

### Etapa 3 — Produção e orbes (P-04)
Um loop 1x/s para todos: `EPS = Energy_Slimey × 1.15 × EnergyGenerator`. Energy vai para `PendingEnergy` (sem limite); até 150 orbes visíveis, o excedente soma no valor deles (D-028). Orbes só no cliente do dono, sem física. `CollectOrbs` valida id e distância.
Teste: Energy só sobe ao coletar; 150 orbes sem queda de FPS; ids falsos não dão Energy.

### Etapa 4 — Upgrades (P-10) · antes do mapa (D-030)
Energy Generator, Power Core, Stability Core. Antes do código, tabela de tempo de retorno dos 10 níveis para aprovação (D-020). `UpgradeUI` com 3 cartões.
Teste: compra válida; sem saldo recusa; cliques rápidos não compram em dobro.

### Etapa 5 — Mapa greybox (P-05, P-06, P-07)
Ilha, portal, área de Verdant Rift no mesmo place, portal de volta. `RiftService` teleporta e marca `InRift`. Slimey segue o jogador.
Teste: ida e volta; Slimey acompanha; produção continua no hub.

### Etapa 6 — Combate e drops no portal (P-08, P-09, P-09b)
1 inimigo por jogador, dano = `Power_Slimey × PowerCore` a cada 0.25 s, respawn curto, continua com o jogador fora. Drops vão para o `RewardStorage` (sem limite). Portal compartilhado; cada jogador vê só os próprios drops (D-031); ProximityPrompt "Coletar".
Teste: acúmulo aparece no billboard; coletar zera e soma o valor exato.

### Etapa 7 — Instabilidade e Energy Burst (P-11, P-12)
Barra no servidor; Energy Burst com `t0` do servidor; zonas Perfect/Good/Miss com folga para ping; ignorar expira sem penalidade; Slimey +5% por 30 s.
Teste: três zonas funcionam; tocar fora da janela não dá bônus.

### Etapa 8 — HUD (P-13)
Energy, Energy/s, barra, HP do inimigo, botão Upgrades; responsivo.

### Etapa 9 — Offline (P-14)
`ganho = EPS × min(tempo fora, limite) × eficiência` → vira orbes. Depende de Q-09.

### Etapa 10 — Teste de jogo (P-15)
15 min de jogo; 3 perguntas do critério de sucesso; ajustes em 08, resultados em 10.

## 5. Pontos em aberto
- 🧠 Portal: entrar atravessando e coletar pelo ProximityPrompt? (a referência visual mostra "E Enter")
- 🧠 Dentro da dimensão, drops vão para o portal ou direto para o saldo?
- **Orbes ficam no chão onde nasceram ou acompanham o Slimey?**
- **A barra de instabilidade só sobe dentro da dimensão?**
- 🧠 Q-09: limite e eficiência offline.

## 6. Riscos
| Risco | Mitigação |
|---|---|
| 150 orbes no celular | orbes simples, só no cliente do dono, sem física; medir FPS na Etapa 3 |
| Exploit em `CollectOrbs` | ids do servidor, checagem de distância, rate limit |
| Timing injusto com ping | servidor mede o tempo, janela com folga |
| Perda de dados | ProfileStore com session lock |
| Números explodirem | D-020 + tabela de retorno antes de cada upgrade |
