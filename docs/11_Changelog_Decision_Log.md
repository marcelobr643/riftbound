# 11 — Changelog & Decision Log

**Dono de:** histórico de alterações e registro de decisões aprovadas.

---

## A. Decision Log

### A.1 Decisões já definidas no briefing (base aprovada)
| ID | Decisão | Fonte | Data |
|---|---|---|---|
| D-001 | Jogo Roblox incremental + exploração + combate automático + coleção | briefing §1 | 2026-12-17 |
| D-002 | Desafio por timing/decisões, não por spam de cliques | briefing §2.1 | 2026-12-17 |
| D-003 | Primeira dimensão: Verdant Rift | briefing §2.4 | 2026-12-17 |
| D-004 | Hub compacto com 5 POIs | briefing §2.4 | 2026-12-17 |
| D-005 | Escopo do Prototype 0.1 (Slimey, ilha + portal, produção, 1 inimigo, Energy Burst, 3 upgrades, 1 recompensa) | briefing §2.7 | 2026-12-17 |
| D-006 | Servidor autoritativo; DataStore; config centralizada; um loop por jogador | briefing §2.8 | 2026-12-17 |
| D-007 | Estética anime/cartoon com cel shading | briefing §2.6 | 2026-12-17 |
| D-008 | Evolução em 3 estágios: Basic, Awakened, Ascended | briefing §2.2 | 2026-12-17 |
| D-009 | Validar diversão antes de monetizar; sem vender criaturas desbalanceadas | briefing §2.9 | 2026-12-17 |
| D-010 | Nomes próprios e termos de gameplay em inglês | briefing §3 | 2026-12-17 |
| D-011 | Passiva do Slimey: +15% vale só para o Slimey; +5% de produção por 30 s após participar de um Energy Burst (valores ILUSTRATIVOS) | Q-03, Arthur | 2026-12-17 |
| ~~D-012~~ | ~~Energy entra direto no saldo~~ (substituída por D-017) | Q-04, Arthur | 2026-12-17 |
| D-013 | A equipe produz Energy mesmo com o jogador no hub | Q-05, Arthur | 2026-12-17 |
| D-014 | Verdant Rift fica no mesmo place do hub (área separada no mapa) | Q-10, Arthur | 2026-12-17 |
| D-015 | Persistência com ProfileStore | Q-12, Arthur | 2026-12-17 |
| D-016 | Upgrades do 0.1: (1) ganho de Energy, (2) dano, (3) Stability Core. Ganho e dano crescem exponencialmente por nível; o custo cresce com expoente maior que o ganho | Q-14, Arthur (3º upgrade por recomendação do Claude) | 2026-12-17 |
| D-017 | Energy é coletável. O Auto Collector deixa de existir; no lugar, uma classe de Rifters coletores recolhe Energy e futuros drops | Q-18, Arthur | 2026-12-17 |
| D-018 | O upgrade de dano se chama **Power Core** e entra na lista de lançamento no lugar do Auto Collector | Q-18/Q-19, Arthur | 2026-12-17 |
| D-019 | O combate continua com o jogador fora da dimensão, mas as recompensas ficam acumuladas e só são entregues quando ele entra no portal. Uma BillboardGui pequena no portal mostra as 5 primeiras recompensas e "x N" itens a mais (exibição limitada a 99) | Q-20, Arthur | 2026-12-17 |
| D-020 | Princípio de economia: nenhum upgrade pode se pagar a ponto de financiar o próximo sozinho. O tempo para pagar cada nível deve crescer a cada compra | Q-21, Arthur | 2026-12-17 |
| D-021 | Bônus multiplicam entre categorias diferentes e somam dentro da mesma categoria | Q-22, Arthur | 2026-12-17 |
| D-022 | Slimey tem Power baixo (ILUSTRATIVO: 5) | Arthur | 2026-12-17 |
| D-023 | Código versionado com Rojo + Git em repositório privado no GitHub; mapas, modelos e UI continuam no Studio | Q-13, Arthur | 2026-12-18 |
| D-024 | Coleta por orbes de Energy ao redor dos Rifters, coletados ao encostar. Sem limite de estoque | Q-23, Arthur | 2026-12-18 |
| D-025 | Coleta manual pelo jogador até a Fase 2 (quando entram os Rifters coletores) | Q-24, Arthur | 2026-12-18 |
| D-026 | Recompensas acumuladas no portal: limite só na exibição (99); armazenamento sem limite | Q-26, Arthur | 2026-12-18 |
| D-027 | Energy aparece em orbes ao redor dos Rifters. Recompensas de combate ficam no portal e são coletadas interagindo com ele (ajusta D-019: não é mais ao entrar, é ao interagir); a BillboardGui do portal mostra os drops | Q-27, Arthur | 2026-12-18 |
| D-028 | Até 150 orbes visíveis por jogador; o valor acumulado no servidor não tem limite (o excedente soma nos orbes existentes) | Q-28, Arthur | 2026-12-18 |
| D-029 | Cada etapa entra na main por Pull Request, depois do teste do Arthur | Arthur | 2026-12-18 |
| D-030 | Upgrades (Etapa 4) são feitos antes do mapa, para validar a economia cedo | Arthur | 2026-12-18 |
| D-031 | Portal compartilhado; cada jogador vê só os próprios drops na BillboardGui | Arthur | 2026-12-18 |
| D-032 | ProfileStore baixado do GitHub oficial com versão fixa | Arthur | 2026-12-18 |
| D-033 | Primeiros 5 minutos: Rifter inicial bonito e fofo, mapa de primeira impressão forte, UI limpa no início, jogador guiado ao portal para ver o Rifter roubando energia | V-01, Arthur | 2026-12-18 |
| D-034 | Coleta de orbes com raio maior que a hitbox; orbes puxados até o jogador com TweenService; mesmo tamanho; valor varia por Rifter | V-02, Arthur | 2026-12-18 |
| D-035 | HUD "Rifters" com modelo 3D (ViewportFrame) e botão Upgrade; nível máximo 10 trava o upgrade; a progressão vem de liberar Rifters melhores | V-03, Arthur | 2026-12-18 |
| D-036 | Jogador pode socar com dano base, sem upgrades no 0.1 | V-04, Arthur | 2026-12-18 |
| D-037 | Rifters levam dano; ao morrer ficam 30 s fora e renascem | V-05, Arthur | 2026-12-18 |
| D-038 | A primeira dimensão não tem inimigos: só coleta de energia | V-05, Arthur | 2026-12-18 |
| ~~D-039~~ | (substituída por D-045) Drops do 0.1: moeda (paga upgrades) e gema (mais rara, uso a definir) | V-06, Arthur | 2026-12-18 |
| D-040 | Hub é uma ilha; Verdant Rift é verde e mágica | V-07, Arthur | 2026-12-18 |
| D-041 | Billboard de drops agrupado por tipo com total; Stability Core aumenta a janela de timing; altar de coleta ao lado do portal, portal só para entrar | V-08, Arthur | 2026-12-18 |
| D-042 | Pipeline de arte: referências do Arthur; Rifters no Blender, sempre com rig e animação por rig; mapas em Blender + Studio; estilo cel shading (ver D-069) | Arthur | 2026-12-18 |
| D-043 | Inimigos, barra de instabilidade e Energy Burst só surgem depois que o jogador compra o primeiro Rifter lutador. O primeiro lutador é mais forte que os inimigos iniciais | V-09/V-14, Arthur | 2026-12-18 |
| D-044 | Rifters ficam só nas dimensões (não seguem o jogador no hub). Orbes surgem ao redor do Rifter que gera energia. Substitui a parte visual de D-013 e o pilar 4 do briefing | V-10, Arthur | 2026-12-18 |
| D-045 | Energy é a moeda principal (paga upgrades). Drops dos inimigos: cobre, ferro, ouro, diamante, rubi, nessa ordem de raridade. Substitui D-039 | V-11, Arthur | 2026-12-18 |
| D-046 | Upgrades passam a ser dos Rifters (HUD Rifters). Formato exato depende de V-15 | V-12, Arthur | 2026-12-18 |
| D-047 | Valor do orbe depende do Rifter que o gerou | V-13, Arthur | 2026-12-18 |
| D-048 | Cada Rifter tem status base fixos. Upgrades são globais e percentuais, pagos com Energy e minérios. Substitui D-046 e D-035 (a HUD Rifters mostra os Rifters, mas não tem upgrade por Rifter) | V-15, Arthur | 2026-12-18 |
| D-049 | Rifters são obtidos em ovos (estilo de gênero Pet Simulator / Steal an Egg, com cel shading e designs próprios) | V-16, Arthur | 2026-12-18 |
| D-050 | Onboarding: abre o 1º ovo → Slimey → Slimey vai ao portal e trabalha → tutorial de coleta → compra o 2º ovo → lutador garantido (100%) → inimigos começam a surgir | V-16/V-17, Arthur | 2026-12-18 |
| D-051 | Upgrades globais do 0.1: Energy Generator (início), Power Core (com o lutador), Stability Core (com o Energy Burst). Níveis baixos só Energy; altos também minérios | V-18, Arthur | 2026-12-18 |
| D-052 | Cada jogador tem uma ilha própria (base), ligada por ramificações a uma ilha central. Ovos iniciais na base; depois, ovos também nas dimensões. Substitui o "hub compacto" de D-004 | Arthur | 2026-12-18 |
| D-053 | Slimey gera 5 Energy/s; segundo ovo custa ~100 Energy (ILUSTRATIVO) | V-19, Arthur | 2026-12-18 |
| D-054 | Clicar em um Rifter acelera a coleta (coletores) ou o ataque (lutadores); mais cliques, mais rápido. Limites em V-23 | Arthur | 2026-12-18 |
| D-055 | Primeiro lutador: Ember. Coletores (incluindo Slimey) também levam dano | V-20, Arthur | 2026-12-18 |
| D-056 | Abertura de ovo com tema Rift: a fenda começa na raridade mais comum e sobe, com impact frame a cada troca, até a raridade sorteada; trocas aceleram quanto mais alta a raridade | V-21, Arthur | 2026-12-19 |
| D-057 | 6 jogadores por servidor; cada ilha tem portal e altar próprios; ilha central só conecta as ilhas por enquanto | V-22, Arthur | 2026-12-19 |
| D-058 | Clique em Rifter: +5% de velocidade por clique, teto +100%, decai com o tempo; validado no servidor | V-23, Arthur | 2026-12-19 |
| D-059 | Slimey, Ember, ovo e a ilha do jogador ganham modelo final já no 0.1; o resto em greybox | Arthur | 2026-12-19 |
| D-060 | Raridades provisórias: Common, Rare, Epic, Legendary, Secret (nomes temáticos em discussão, V-24) | Arthur | 2026-12-19 |
| D-061 | Visitantes podem entrar na dimensão de outro jogador e ajudar clicando; o clique em Rifters vale para qualquer jogador (validado no servidor) | Arthur | 2026-12-19 |
| D-062 | Inimigos atacam apenas Rifters | Arthur | 2026-12-19 |
| D-063 | Ganho offline: 1% da produção, sem limite de tempo (fecha Q-09) | Arthur | 2026-12-19 |
| D-064 | Raridades (6, da mais comum à mais rara): Common, Rare, Epic, Rift, Singularity, Secret. Substitui D-060 e fecha Q-01 | V-24, Arthur | 2026-12-19 |
| D-065 | O jogo é feito em inglês (textos e UI); tradução fica para depois | Arthur | 2026-12-19 |
| D-066 | Regra permanente: sempre considerar impact frames em momentos de destaque (abertura de ovo, Energy Burst, golpes fortes, drops raros) | Arthur | 2026-12-19 |
| D-067 | Dimensões são lugares fechados com ambientação própria (céu próprio, ou paredes e teto), sem ver as dimensões dos outros. Aplicar na etapa de arte; greybox atual é só para lógica | Arthur | 2026-12-19 |
| D-068 | Modelos dos Rifters em ReplicatedStorage.RifterArt; animações publicadas no grupo e tocadas pelo rig no cliente | Arthur (aprovou subir) | 2026-12-19 |
| D-069 | Estilo visual só cel shading: sem studs (nem textura nem relevo). Formas chibi em blocos arredondados (o primeiro Ember), com contorno | Arthur | 2026-12-19 |
| D-070 | Lore: os Rifters protegem as dimensões das incursões dos Invasores, que querem destruir todas as dimensões (motivo desconhecido). Invasores têm visual próprio e padronizado, sem seguir o tema da dimensão. Cutscene curta de abertura no futuro (01 §2.1) | Arthur | 2026-12-21 |
| D-071 | Plano do Prototype 0.2 aprovado (doc 15, Etapas 17 a 24). Fecha Q-02: Energy Burst e Rift Surge são os 2 eventos ativos; Anomaly e Boss Breach ficam passivos/automáticos | Arthur | 2026-12-21 |
| D-072 | Nível do jogador: XP de inimigos, Energy Burst e Rift Surge. Slots na dimensão: 1 coletor e 1 lutador; nível 5 libera mais 1 de cada (fecha Q-06 e Q-07) | Arthur | 2026-12-21 |
| D-073 | Novos Rifters: Frost (Rare, coletor), Nyx (Rare, lutadora, drop extra), Solarius (Epic, coletor, +10% na equipe) e Pebble (Common, mini golem de pedra coletor, nome provisório). Fecha Q-25 | Arthur | 2026-12-21 |
| D-074 | Ovo 3: Crystal Egg repetível, 2.500 Energy, preço ×1,25 a cada abertura. Chances: Pebble 50%, Frost 30%, Nyx 15%, Solarius 5% (fecha Q-08 para o 0.2) | Arthur | 2026-12-21 |
| D-075 | Pebble não produz Energy: é carregador. Bem lento, pega até 5 orbes e leva ao portal da dimensão, onde a Energy vai para o jogador. Nova função Gatherer (1 slot por enquanto) | Arthur | 2026-12-21 |

### A.2 Questões abertas (precisam da aprovação do Arthur)
| ID | Questão | Recomendação do Claude | Bloqueia | Status |
|---|---|---|---|---|
| Q-01 | **Conflito:** escopo de lançamento diz 3 raridades, a tabela de criaturas tem 4 (Common, Rare, Epic, Legendary). | Manter as 4 e corrigir o escopo; Voidling Legendary dá um objetivo de longo prazo. | Fase 2 | DECIDIDO (D-064) |
| Q-02 | **Conflito:** "2 tipos de eventos ativos" no lançamento vs. 4 eventos no Dimensional Overload. Quais 2? | Energy Burst + Rift Surge como ativos; Anomaly e Boss Breach como eventos passivos/automáticos. | Fase 1 | FECHADA (D-071) |
| Q-03 | Passiva do Slimey: "+15% de energia" vale para ele ou para a equipe? Duração do +5% após Energy Burst? | +15% só para o Slimey; +5% por 30 s. | P-04 | DECIDIDO (D-011) |
| Q-04 | A Energy entra direto no saldo ou precisa ser coletada (existe Auto Collector)? | 0.1: entra direto. Coleta manual só se trouxer decisão interessante; senão, trocar Auto Collector por outro upgrade. | P-04, P-10 | DECIDIDO (D-012) |
| Q-05 | **Conflito:** Rifters seguem o jogador no hub, mas também exploram a dimensão. A produção acontece só com o jogador dentro da dimensão? | A equipe produz sempre (é idle); visualmente aparece seguindo no hub e lutando quando o jogador está na dimensão. | P-06, P-07 | DECIDIDO (D-013) |
| Q-06 | Slots de equipe: vêm do nível do jogador (nível 5 = 2º slot), do upgrade Rift Capacity, ou dos dois? | Nível libera o slot, Rift Capacity aumenta o máximo além disso. | Fase 2 | FECHADA (D-072) |
| Q-07 | Como o jogador ganha nível de conta (XP de quê)? Essence é XP de Rifter. | XP de conta por inimigos derrotados e stages concluídos. | Fase 2 | FECHADA (D-072) |
| Q-08 | Summon: moeda, custo e probabilidades por raridade. | Energy no início; probabilidades definidas na Fase 2. | Fase 2 | FECHADA no 0.2 (D-074) |
| Q-09 | Ganho offline: limite de horas e eficiência. | 8 h a 50%. | P-14 | DECIDIDO (D-063) |
| Q-10 | Dimensão no mesmo place ou place separado? | Mesmo place no 0.1. | P-05 | DECIDIDO (D-014) |
| Q-11 | Técnica de cel shading. | Testar 3 técnicas no Slimey antes da Fase 3. | Fase 3 | ABERTO |
| Q-12 | Persistência: ProfileStore ou wrapper próprio de DataStore? | ProfileStore. | P-03 | DECIDIDO (D-015) |
| Q-13 | Código só no Studio ou Rojo + Git? | Rojo + Git se você topar instalar; senão Studio com entrega de scripts por caminho. | P-01 | DECIDIDO (D-023) |
| Q-14 | Quais 3 upgrades no Prototype 0.1? | Energy Generator, Stability Core, Luck Core. | P-10 | DECIDIDO (D-016) |
| Q-15 | "Multiplayer" na Fase 4 significa o quê? Servidores Roblox já são multijogador. | Definir antes da Fase 2 (co-op no boss? só hub compartilhado?). | Fase 4 | ABERTO |
| Q-16 | Público-alvo e plataforma principal (PC ou mobile primeiro). | Público Roblox geral; UI responsiva desde o 0.1. | P-13 | ABERTO |
| Q-17 | Leaderboard compara o quê? | Energy total produzida ou maior stage. | Fase 2 | ABERTO |

### A.2.1 Novas questões geradas pelas decisões (Q-18 em diante)
Convenção: **negrito** = ponto aberto para discussão · 🧠 = precisa de opinião humana.

| ID | Questão | Recomendação do Claude | Bloqueia | Status |
|---|---|---|---|---|
| Q-18 | 🧠 **Com D-012, o Auto Collector perde o sentido. Trocar ele pelo upgrade de dano na lista dos 5 upgrades de lançamento?** | Sim: lançamento fica Energy Generator, Power Core, Rift Capacity, Luck Core, Stability Core. | Fase 1 | DECIDIDO (D-017/D-018) |
| Q-19 | 🧠 **Nome do upgrade de dano.** | "Power Core" (combina com Luck Core e Stability Core e com o atributo Power). | P-10 (nome provisório ok) | DECIDIDO (D-018) |
| Q-20 | 🧠 **Com D-013, o combate também dá recompensa com o jogador no hub?** | Não. Energy passiva em qualquer lugar; recompensas de combate e o Energy Burst só com o jogador na dimensão. Dá motivo para entrar no portal. | P-06, P-08 | DECIDIDO (D-019) |
| Q-21 | **Curvas dos upgrades: ganho ×1.15 por nível e custo ×1.45 por nível como ponto de partida.** | Testar no 0.1 e ajustar (ver 08 §3.1). | P-10 | DECIDIDO (D-020) |
| Q-22 | **Os bônus de upgrades se multiplicam entre si ou somam?** | Multiplicam entre categorias diferentes, somam dentro da mesma categoria. Evita explosão de números cedo. | P-04 | DECIDIDO (D-021) |

| Q-23 | 🧠 **Como a coleta de Energy funciona no mundo?** | Rifters produtores soltam orbes de Energy ao redor deles; o jogador coleta encostando (raio de coleta generoso). A Energy fica num "estoque" com limite, para a coleta não virar obrigação a cada segundo. | P-04 | DECIDIDO (D-024) |
| Q-24 | 🧠 **No 0.1 só existe o Slimey (produtor). A coleta é manual pelo jogador até existir um Rifter coletor?** | Sim. O primeiro coletor entra na Fase 2 e passa a ser um dos 6 Rifters ou um 7º (afeta escopo). | P-04, Fase 2 | DECIDIDO (D-025) |
| Q-25 | **Qual Rifter vira coletor?** Os 6 do briefing já têm papéis. | Frost (eficiência de exploração) é o mais próximo; ou criar um novo Rifter Common coletor. | Fase 2 | FECHADA (D-073) |
| Q-26 | **O acúmulo de recompensas no portal tem limite de armazenamento, ou o 99 é só da exibição?** | Exibição limitada a 99; armazenamento limitado por tempo (ex.: 2 h de combate), igual ao limite offline, para quem entra com frequência ser recompensado. | P-08, P-09 | DECIDIDO (D-026) |
| Q-27 | **A Energy produzida também acumula no portal (como as recompensas) ou só ao redor dos Rifters?** | Separado: Energy ao redor dos Rifters (coleta), drops de combate no portal. Mantém duas razões diferentes para se mover. | P-04 | DECIDIDO (D-027) |

| Q-28 | **Sem limite de estoque, quantos orbes podem existir no mundo ao mesmo tempo?** Milhares de Parts pesam no servidor e no celular. | Técnico, sem mudar o design: o valor fica guardado no servidor sem limite, e o mundo mostra no máximo ~20 orbes por jogador; cada orbe "carrega" o valor acumulado proporcional. Orbes são criados pelo cliente. | P-04 | DECIDIDO (D-028) |

### A.3 Modelo de registro de decisão
```
ID: D-0XX
Data:
Decisão:
Motivo:
Alternativas consideradas:
Impacto (artefatos/sistemas afetados):
Aprovado por: Arthur
```

---

## B. Changelog

### Modelo
```
## [versão] — AAAA-MM-DD
### Adicionado
### Alterado
### Corrigido
### Removido
```

## [0.1-dev] — 2026-12-19
### Adicionado (Etapa 15)
- Slimey e Ember com modelo final do Blender (cel shading, contorno, sem studs), rig e animações pelo rig (Idle, Collect, Walk, Punch, Hit, Defeat), no jogo, no HUD Rifters e na abertura de ovo (PR #16).
### Corrigido nos testes (Etapas 8 a 14)
- Número de dano inteiro aparece sem casa decimal ("-4").
- Um Energy Burst pior (Miss) não apaga mais um buff melhor que ainda está ativo.
- A cena do StarterEgg no mundo travava quando o place não tem PlayerModule; agora trava o movimento pelo Humanoid.
- Texto de raridades escuras (Secret) ficou claro com contorno roxo.
### Adicionado
- Etapa 1 (PR #1): NumberFormatter, RateLimiter, Remotes criados pelo servidor, bootstrap de Services/Controllers, SelfTest.
- Etapa 2 (PR #2): save com ProfileStore 1.0.3 (session lock, Reconcile).
- Etapa 3 (PR #3): mapa greybox (6 ilhas, ilha central, pontes, 6 VerdantRift), PlotService e RiftService.
- Etapa 4 (PR #4): ovos (Starter grátis → Slimey; Fighter 100 Energy → Ember), CreatureService, aviso "Not enough Energy", DevHooks de teste (só no Studio).
- Etapa 5 (PR #5): produção de Energy por coletor, orbes (até 150, soma nos existentes), ímã com curva do TweenService, coleta validada no servidor, PendingEnergy salva e orbes recriados ao entrar, contador de Energy provisório. Orbes só aparecem para o dono, dentro da própria dimensão.
- Etapa 6 (PR #6): clique nos Rifters (+5% por clique, teto +100%, decai depois de 1,5 s), qualquer jogador na mesma dimensão, anti-autoclicker (10/s).
- Etapa 7 (PR #7): upgrades globais Energy Generator, Power Core e Stability Core com liberação aos poucos, custo em Energy e minérios nos níveis altos, painel com cards. Tabela de retorno em 08 §3.2.
- Etapas 8 a 14 (PRs #8 a #14, testadas no Studio e no main): combate com Rift Mite, soco e morte de 30 s; drops de minérios no altar; instabilidade e Energy Burst; abertura de ovo Rift com impact frames; ganho offline; HUD Rifters; tutorial.

## [docs 0.1] — 2026-12-17
### Adicionado
- 2026-12-21: D-070 (lore dos Invasores) em 01 §2.1; D-071 (plano 0.2, Q-02 fechada); D-072 (nível do jogador, Q-06/Q-07 fechadas); D-073 (novos Rifters, Q-25 fechada); D-074 (Crystal Egg); D-075 (Pebble carregador); doc 15.
- 2026-12-19: D-064 a D-066.
- 2026-12-19: D-059 a D-063.
- 2026-12-19: D-056 a D-058 (rodada 5); plano 13 v2.
- 2026-12-18: D-051 a D-055 (rodada 4); ideias de abertura de ovo.
- 2026-12-18: D-048 a D-050 (rodada 3); referências de ovos.
- 2026-12-18: D-043 a D-047 (rodada 2); D-039 substituída.
- 2026-12-18: D-033 a D-042 (rodada 1 de detalhamento); referência do Slimey.
- 2026-12-18: D-029 a D-032; plano 13 reordenado e enxuto; referência visual em docs/referencias.
- 2026-12-18: D-027, D-028; plano de construção (13).
- 2026-12-18: D-023 a D-026; Q-28.
- Decisões D-017 a D-022; novas questões Q-23 a Q-27.
### Alterado
- D-012 substituída por D-017 (Energy volta a ser coletável).
### Adicionado (anterior)
- Decisões D-011 a D-016 (respostas do Arthur a Q-03, Q-04, Q-05, Q-10, Q-12, Q-14) e novas questões Q-18 a Q-22.
- Convenção: **negrito** = discussão, 🧠 = opinião humana.
- Estrutura inicial dos 12 artefatos, Project Instructions e guia de organização (a partir do Guia Mestre).
