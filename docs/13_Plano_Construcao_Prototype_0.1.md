# 13 — Plano de construção do Prototype 0.1

**Status:** PROPOSTA para revisão do Arthur · 2026-12-18 · nenhuma lógica de jogo foi implementada ainda.
**Base:** decisões D-001…D-028 (11), arquitetura (07), economia (08), tarefas (09).
Destaques: **negrito** = para discutir · 🧠 = precisa de opinião humana.

---

## 1. O que o 0.1 precisa provar
O jogador entende o jogo rápido, quer comprar o próximo upgrade e acha divertido o Energy Burst (critério do briefing).
Tudo que não ajuda a provar isso fica fora (summon, inventário, evolução, Shards, Essence, boss).

## 2. Experiência alvo (o que o jogador vê)
1. Spawna na ilha com o Slimey ao lado. Orbes de Energy começam a aparecer ao redor do Slimey.
2. Encosta nos orbes → Energy no HUD sobe com número animado.
3. Abre Upgrades e compra Energy Generator (primeiro upgrade em ~30–60 s).
4. Entra no portal → vai para Verdant Rift (mesmo place). Slimey luta sozinho contra o inimigo.
5. A barra de Dimensional Instability enche → Energy Burst → toque no timing → Energy multiplicada.
6. Volta ao hub. O portal mostra os drops acumulados na BillboardGui; interage com o portal e coleta.
7. Repete, comprando Power Core e Stability Core.

## 3. Fluxo cliente-servidor (visão geral)
```
SERVIDOR (autoridade)                         CLIENTE (só visual e intenção)
EconomyService  tick 1x/s por jogador ──────► StateUpdate (saldo, EPS, orbes novos)
  gera Energy → "orbes pendentes"              OrbController desenha até 150 orbes
                                ◄────────────  CollectOrbs(ids)  [rate limit + distância]
  valida → soma no saldo
CombatService  tick 0.25 s na dimensão
  aplica DPS → drop → RewardStorage (portal) ─► PortalBillboard (5 ícones + xN)
                                ◄────────────  ProximityPrompt do portal (servidor recebe direto)
  entrega tudo do storage → saldo
EventService   barra de instabilidade
  abre Energy Burst (t0) ─────────────────────► EventController mostra o anel
                                ◄────────────  EventInteraction(tap)
  calcula zona por tempo do servidor → bônus
UpgradeService                  ◄────────────  UpgradeRequest(id)
  valida saldo/nível → aplica → StateUpdate
```
Regra: o cliente nunca manda valores, só intenções. Todo número vem dos Configs e é calculado no servidor.

## 4. Etapas (em ordem), cada uma testável sozinha

### Etapa 1 — Base (P-01, P-02) · já iniciada
- Feito: estrutura Rojo, bootstrap `ServerMain`/`ClientMain`, Services/Controllers vazios.
- Falta: **você confirmar que o Play mostra `[Server] Init/Start` e `[Client] Init/Start` sem erros.**
- A fazer: `NumberFormatter` (1234 → 1.23K; K, M, B, T, Qa), `Utility.RateLimiter` (token bucket por jogador/remote), `Remotes` criados pelo servidor em `ReplicatedStorage.Remotes`.
- Teste: Play sem erros; script de teste imprime formatações esperadas.

### Etapa 2 — Dados (P-03)
- ProfileStore adicionado em `src/shared/Packages` (ou `ServerStorage`), versão fixada.
- `PlayerDataService`: carrega perfil ao entrar, salva ao sair e a cada 60 s; template = 07 §5 + `PendingEnergy`, `RewardStorage`.
- Studio: **ligar "Enable Studio Access to API Services"** no Game Settings (você faz uma vez).
- Teste: Energy mudada por comando de teste persiste ao sair e voltar.

### Etapa 3 — Produção e orbes (P-04) · D-017, D-024, D-025, D-028
- `EconomyService` tem **um loop** (1x/s) para todos os jogadores: `EPS = Energy_Slimey × (1 + 15%) × EnergyGenerator`.
- Energy gerada vai para `PendingEnergy` (sem limite). O servidor mantém até **150 orbes** por jogador (id, posição ao redor do Rifter, valor). Se já há 150, o excedente soma no valor dos orbes existentes.
- Cliente (`OrbController`) desenha os orbes (Parts ancoradas, sem colisão, criadas só no cliente do dono) e detecta toque por distância.
- `CollectOrbs(ids)`: servidor valida que cada id existe e está a ≤ raio + tolerância do personagem, soma no saldo, apaga os orbes.
- Teste: Energy sobe só ao coletar; 150 orbes não derrubam o FPS; spam de `CollectOrbs` com ids falsos não dá Energy.
- **Para discutir:** os orbes ficam ao redor do Slimey mesmo quando ele segue você (orbes "andam" junto) ou ficam no chão onde nasceram? Recomendo: ficam no chão onde nasceram, num raio ao redor do Slimey no momento.

### Etapa 4 — Mundo greybox (P-05, P-06, P-07) · D-013, D-014
- Você ou eu (pelo MCP do Studio) montamos: ilha pequena, portal, área de Verdant Rift afastada no mesmo place, portal de volta. Peças básicas, sem arte.
- `RiftService`: tocar no portal teleporta o personagem e marca `Player:SetAttribute("InRift", true)`.
- `CreatureController`: Slimey placeholder segue o jogador (cliente), com posição de referência no servidor para os orbes.
- Teste: ida e volta pelo portal; Slimey acompanha; produção continua no hub.
- 🧠 **Quer que eu construa o greybox direto no seu Studio pelo MCP, ou você prefere montar o mapa?**

### Etapa 5 — Combate e recompensas no portal (P-08, P-09, P-09b) · D-019, D-026, D-027
- `CombatService`: 1 inimigo por jogador na dimensão, HP do Config, dano = `Power_Slimey × PowerCore` a cada 0.25 s, respawn curto. Continua lutando com o jogador fora da dimensão.
- Cada derrota adiciona um drop ao `RewardStorage` do jogador (sem limite).
- Portal tem um `ProximityPrompt` "Coletar" → servidor entrega todo o storage ao saldo.
- `PortalBillboard` (cliente): 5 primeiros ícones + "x N" (N até 99, "x99+" acima).
- Teste: ficar no hub 1 min → billboard mostra acúmulo → coletar zera e soma o valor exato.
- 🧠 **O portal tem duas ações: entrar e coletar. Proposta: entrar ao atravessar o portal, coletar pelo ProximityPrompt (tecla E / toque). Ok?**
- 🧠 **Com o jogador dentro da dimensão, os drops também vão para o portal, ou caem direto no saldo?** Recomendo: sempre para o portal, e o portal de volta da dimensão tem o mesmo prompt e billboard. Uma regra só, fácil de entender.

### Etapa 6 — Upgrades (P-10) · D-016, D-018, D-020, D-021
- `UpgradeConfig`: Energy Generator, Power Core, Stability Core (curvas de 08 §3.1).
- `UpgradeService`: valida saldo e nível máximo (10), desconta, aplica, salva.
- `UpgradeUI`: 3 cartões com nível, efeito atual → próximo, custo; botão desabilitado sem saldo.
- Antes de implementar, gero a **tabela de tempo de retorno dos 10 níveis** de cada upgrade para você aprovar (D-020).
- Teste: compra válida; compra sem saldo recusada; 20 cliques rápidos não compram em dobro.

### Etapa 7 — Dimensional Instability e Energy Burst (P-11, P-12)
- Barra sobe só com o jogador na dimensão (servidor). No limiar, abre o Energy Burst com `t0` do servidor.
- Cliente mostra anel que encolhe; toque envia `EventInteraction`. Servidor calcula a zona pelo tempo dele, com folga para ping.
- Resultado: Perfect / Good / Miss → multiplicador temporário (Stability Core aumenta o Perfect). Ignorar = expira sem penalidade. Barra zera.
- Slimey ganha +5% por 30 s ao participar (D-011).
- Teste: as três zonas funcionam; tocar fora da janela não dá bônus; ping alto (simulado) ainda é justo.
- **Para discutir:** a barra também sobe com o jogador no hub? Recomendo que não, para o evento ser um motivo a mais de entrar no portal.

### Etapa 8 — HUD (P-13)
- Energy, Energy/s, barra de instabilidade, HP do inimigo, botão Upgrades. Responsivo desde já.
- Teste: valores batem com o servidor em 16:9 e no emulador de celular.

### Etapa 9 — Offline (P-14)
- Ao entrar: `ganho = EPS × min(tempo fora, limite) × eficiência` → vira `PendingEnergy` (aparece como orbes).
- 🧠 **Q-09 ainda aberta: limite e eficiência offline.** Recomendação: 8 h a 50%.

### Etapa 10 — Teste de jogo (P-15)
- Você joga 15 min seguindo o roteiro da seção 2 e responde 3 perguntas: entendeu rápido? quis o próximo upgrade? o Energy Burst foi divertido?
- Ajustes de números vão para 08 e o resultado para 10.

## 5. Como vamos trabalhar em cada etapa
1. Eu escrevo o código no repositório (branch por etapa) e abro um PR.
2. Você faz `git pull`, `rojo serve` já conectado, testa no Studio com os passos da etapa.
3. Você aprova → merge → registro no Changelog e Roadmap. Nada fica marcado como DONE sem o seu teste.
Onde ajudar, eu uso o MCP do Studio no seu PC para ler o Output e conferir objetos.

## 6. Riscos
| Risco | Mitigação |
|---|---|
| 150 orbes pesarem no celular | orbes simples, só no cliente do dono, sem física; medir FPS na Etapa 3 |
| Exploit em `CollectOrbs` | ids gerados no servidor, checagem de distância, rate limit |
| Timing injusto com ping alto | servidor mede o tempo, janela com folga |
| Perda de dados | ProfileStore com session lock; testar sair/entrar e dois servidores |
| Números explodirem | princípio D-020 + tabela de retorno antes de cada upgrade |

## 7. Fora do 0.1 (para não esquecer)
Summon, inventário, evolução, Shards/Essence, Rifters coletores (Fase 2), boss, Rift Surge/Anomaly, arte final, sons.
