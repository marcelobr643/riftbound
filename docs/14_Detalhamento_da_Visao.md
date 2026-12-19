# 14 — Detalhamento da visão (troca de perguntas)

**Objetivo:** transformar a visão do Arthur em descrições exatas antes de implementar, para evitar retrabalho.
**Como funciona:** o Claude faz rodadas curtas de perguntas, priorizando o que será construído primeiro. As respostas do Arthur são registradas aqui e, quando viram regra, vão para o Decision Log (11) e para o documento dono do assunto.

---

## Referência visual v1
Arquivo: `referencias/ref_visual_v1.png` (gerada com ChatGPT; base genérica, não é decisão).

### O que a imagem já acerta
- HUD com Energy grande e Energy/s logo abaixo, no canto superior esquerdo.
- Orbes azuis com raio, número flutuante "+125" ao coletar.
- Painel de Upgrades com 3 cartões (ícone, nível atual → próximo, efeito, preço).
- Portal com placa "Verdant Rift" e ProximityPrompt.
- Energy Burst com anel de timing e texto curto de instrução.

### Diferenças em relação ao que já decidimos (precisam de escolha)
1. **Billboard de drops:** a imagem agrupa por tipo (x2, x1, x3…) e mostra o total (x12). Decidimos "5 primeiros drops + x N". **Sugestão: adotar o modelo da imagem**, agrupado por tipo, que é mais legível.
2. **Stability Core:** na imagem ele aumenta a precisão (janela de timing maior). No plano, ele aumenta o multiplicador do Perfect. **Sugestão: janela maior**, que ajuda o jogador casual e não infla a economia.
3. **Ganho por nível:** a imagem mostra +25% por nível; o plano usa ×1.15. Números ilustrativos, decididos na tabela de retorno.
4. **Coleta no portal:** a imagem mostra um altar de cristal separado com "Collect", e o portal com "Enter". **Sugestão: altar ao lado do portal**, assim cada objeto tem uma ação só.
5. **Jogador atacando:** no painel do Energy Burst o jogador dispara contra o inimigo. Pelo briefing, quem luta são os Rifters (ver P-04 abaixo).
6. **Verdant Rift roxa:** o briefing descreve floresta verde com cristais; a imagem mostra um ambiente roxo e sombrio (ver P-07).
7. **Slimey com barra de vida:** implica que Rifters levam dano (ver P-05).
8. **Hub como vila com moinho** versus "pequena ilha" (ver P-07).
9. **5 tipos de drop** (raio, gema roxa, moeda, gema verde, estrela). O 0.1 só tem Energy (ver P-06).

---

## Rodada 1 — o que vem primeiro (orbes, upgrades, combate)

| ID | Pergunta | Resposta do Arthur |
|---|---|---|
| V-01 | **Primeiros 5 minutos:** o que o jogador deve sentir e fazer, minuto a minuto? Existe algum jogo Roblox (ou não) cuja sensação você quer lembrar? | Prender a atenção com um Rifter inicial bonito e fofo e um mapa muito bem pensado (primeira visão marcante). UI limpa no começo, fica mais completa depois. Levar o jogador a entrar no portal e ver o Rifter lá dentro roubando energia. |
| V-02 | **Coleta de orbes:** o jogador precisa encostar em cada um, ou existe um ímã (raio de atração) que puxa os orbes próximos? Como você imagina o tamanho, o brilho e o som? Os orbes têm valores diferentes (pequeno, médio, grande)? | Raio de coleta maior que a hitbox; orbes próximos são puxados até o jogador com TweenService. Mesmo tamanho; valores diferentes conforme o Rifter. |
| V-03 | **Upgrades:** o painel abre por botão no HUD (como na imagem) ou por uma estação no mundo, ou pelos dois? O que acontece quando um upgrade chega no nível 10? | HUD "Rifters" com o modelo 3D do Rifter e botão Upgrade ao lado. No nível 10 o upgrade trava; a meta é liberar Rifters melhores. Ideia futura: craftar Rifters com outros Rifters e materiais (estilo All Star Tower Defense). |
| V-04 | **Combate:** o jogador também ataca (como na imagem) ou só assiste e ajuda nos eventos? Se ataca, com o quê? | Jogador pode socar com dano base, sem upgrades por enquanto. Combate ativo do jogador fica para o futuro como forma de progredir mais rápido. |
| V-05 | **Rifters levam dano?** Se sim, o que acontece quando a vida acaba (desmaia e volta, sai da luta, perde algo)? | Sim, Rifters levam dano. Morto fica 30 s e renasce. Ideia futura: classes curandeiro, tanque, ataque corpo a corpo, ataque à distância, mago. A primeira dimensão não tem inimigos: só coleta de energia. |
| V-06 | **Drops do inimigo no 0.1:** só Energy, ou já entram outros itens? O que cada ícone da imagem representaria? | Moeda (usada em upgrades) e gema (mais rara, uso a definir). |
| V-07 | **Identidade dos lugares:** o hub é uma ilha flutuante, uma vila, ou outra coisa? Verdant Rift é verde e mágica (briefing) ou roxa e corrompida (imagem)? | Hub é uma ilha. Verdant Rift é verde e mágica. |
| V-08 | **Pontos 1, 2 e 4 da referência:** aceita billboard agrupado por tipo, Stability Core como janela de timing maior e altar de coleta ao lado do portal? | Aceitas as 3: billboard agrupado por tipo, Stability Core = janela de timing maior, altar de coleta ao lado do portal. |

Responda do jeito que for mais natural (texto livre, áudio transcrito, listas). Pode pular perguntas e voltar depois.

### Direção de arte (Arthur, rodada 1)
- Arthur traz imagens de referência para cada Rifter. Referência do Slimey: `referencias/ref_slimey_v1.gif` (domo verde, contorno preto grosso, rosto simples "•ω•", brilho especular).
- Rifters sempre modelados no **Blender**, sempre com **rig**, animados por rig (nunca mexendo partes por código).
- Mapas: Blender + build do próprio Studio.
- Estilo: **cel shading**, misturado com o estilo **studs** (textura de bloquinhos do Roblox).

## Rodada 2 — conflitos abertos pelas respostas
| ID | Pergunta | Resposta do Arthur |
|---|---|---|
| V-09 | 🧠 A primeira dimensão não tem inimigos. Onde fica o combate do 0.1 (inimigo, drops de moeda e gema, recompensas no portal)? Opções: (a) uma segunda área de Verdant Rift, liberada depois de um tempo; (b) o 0.1 não tem combate; (c) uma segunda dimensão. Recomendo (a). | Inimigos surgem depois que o jogador compra o primeiro Rifter lutador. |
| V-10 | 🧠 Onde os orbes aparecem: na dimensão, onde o Rifter "rouba energia", ou ao redor do Rifter que segue o jogador no hub? O Rifter está nos dois lugares ao mesmo tempo? | Orbes aparecem ao redor do Rifter que rouba energia. Rifters ficam só nas dimensões. Futuro: Rifters acessório que seguem o jogador, ou montarias. |
| V-11 | 🧠 A moeda paga os upgrades. Então para que serve a Energy? | Energy é a moeda. Drops viram minérios: cobre, ferro, ouro, diamante, rubi (do mais comum ao mais raro). |
| V-12 | 🧠 Os upgrades agora são de cada Rifter (HUD Rifters). Energy Generator, Power Core e Stability Core continuam existindo como upgrades do núcleo, ou viram os upgrades do Rifter? | Viram upgrades dos Rifters. Arthur pediu a opinião do Claude sobre buffs por Rifter + upgrade global (ver V-15). |
| V-13 | "Valores diferentes de acordo com quem os coletou": quis dizer de acordo com o Rifter que **gerou** o orbe? | Sim, de acordo com o Rifter que gerou o orbe. |
| V-14 | O Energy Burst e a barra de instabilidade existem na primeira dimensão (sem inimigos)? | Barra e Energy Burst passam a existir quando os inimigos surgem. O primeiro Rifter lutador deve ser mais forte que os inimigos: progressão inicial rápida que fica mais difícil com o tempo. |

## Rodada 3
| ID | Pergunta | Resposta do Arthur |
|---|---|---|
| V-15 | 🧠 Recomendação do Claude: no 0.1, só upgrades por Rifter (nível 1–10 na HUD Rifters, pagos com Energy). Upgrades globais (incluindo Stability Core) voltam depois, pagos com minérios, o que dá uso aos minérios. Aprova? | Não exatamente: cada Rifter tem status base (melhorias futuras por mutações, máquinas de eficiência etc.). Upgrades são globais e percentuais, pagos com Energy e minérios. Menos poluído e mais fácil de entender. |
| V-16 | 🧠 Como o jogador consegue o primeiro Rifter lutador no 0.1? Recomendação: compra fixa com Energy (sem sorteio), num ponto do hub. Qual Rifter: Ember? | Rifters vêm de ovos (estilo Pet Simulator / Steal an Egg, com o toque cel shading). O segundo ovo comprado dá 100% um lutador. |
| V-17 | O jogador entra no jogo já com o Slimey trabalhando dentro de Verdant Rift? | O jogador começa abrindo um ovo que dá o Slimey; o Slimey vai até o portal e começa a trabalhar; o jogo ensina a coletar Energy e depois a comprar o próximo ovo (lutador). |

Referências de ovos: `referencias/ref_ovos_light_angel.png`, `referencias/ref_ovos_cosmic.png` (ovos em blocos/studs com tema, criatura correspondente). Usadas como referência de gênero e estilo; os designs do RIFTBOUND serão originais.

## Rodada 4
| ID | Pergunta | Resposta do Arthur |
|---|---|---|
| V-18 | 🧠 Upgrades globais do 0.1: Energy Generator (desde o início), Power Core (aparece com o lutador), Stability Core (aparece com o Energy Burst). Níveis baixos só com Energy; níveis altos pedem minérios. Aprova? | Sim, só esses três por agora. |
| V-19 | 🧠 O ovo: onde fica no hub, quanto custa o segundo ovo, e como é a abertura (animação curta tipo Pet Simulator)? | Segundo ovo custa ~100 Energy (com o Slimey gerando 5/s). A abertura deve ser muito interessante: discutir a fundo; base é o ovo na tela, mas pode ser algo físico no mundo. |
| V-20 | 🧠 Quem é o primeiro lutador (Ember?) e o Slimey também apanha dos inimigos ou fica protegido? | Ember é o primeiro lutador. Slimey e todos os coletores também apanham. |

Outras respostas da rodada 4:
- Cada jogador tem a própria ilha (base), ligada por ramificações a uma ilha principal no centro. Os ovos iniciais ficam na base do jogador; com a progressão, ovos também aparecem nas dimensões.
- Clicar no Rifter acelera: coletores coletam mais rápido, lutadores atacam mais rápido. Quanto mais cliques, mais rápido. Efeito visual de "pegar fogo" fica para depois.

## Abertura do ovo — ideias para discutir
1. **Clássica na tela:** tela escurece, ovo no centro treme 3 vezes, rachaduras brilham na cor da raridade, estoura em partículas, o Rifter gira com nome e raridade.
2. **Física no mundo:** o ovo fica na base; o jogador clica nele e cada clique abre uma rachadura (usa a mesma interação de clique dos Rifters); na eclosão, o Rifter pula para fora e corre até o portal.
3. **Tema Rift (recomendada como assinatura):** o ovo flutua, uma fenda dimensional se abre atrás dele, energia da fenda racha a casca, e o Rifter atravessa a fenda. Raridades maiores abrem fendas maiores e mudam de cor (o jogador "sente" a raridade antes de ver).
4. **Híbrido (recomendado):** primeiro ovo no mundo, cinematográfico (câmera aproxima, câmera lenta no estouro), porque faz parte do tutorial; ovos seguintes na tela, rápidos e puláveis, com o tema Rift. Abertura múltipla no futuro.

## Rodada 5
| ID | Pergunta | Resposta do Arthur |
|---|---|---|
| V-21 | 🧠 Qual direção de abertura de ovo (1–4) ou mistura? | Tema Rift. A fenda começa pequena e comum; com impact frames, muda de raridade em raridade até chegar na do Rifter sorteado (ex.: comum → rara → … → secreta). Quanto mais longe, mais rápidas as trocas. |
| V-22 | 🧠 Ilhas: quantos jogadores por servidor (define quantas ilhas)? Cada ilha tem o próprio portal e altar de coleta? O que existe na ilha central? | 6 jogadores por servidor. Cada ilha tem o próprio altar e portal. A ilha central só conecta as ilhas para visitar outros jogadores; conteúdo lá fica para o futuro. |
| V-23 | **Clique nos Rifters vs. pilar "não é simulador de cliques":** recomendação: cada clique dá um pouco de velocidade que decai sozinha, com teto (ex.: até +100%), validado no servidor contra autoclicker. Assim ajuda quem é ativo sem virar obrigação. Aprova? | Sim: +5% por clique, teto de +100%, decai com o tempo. |

## Rodada 6
| ID | Pergunta | Resposta do Arthur |
|---|---|---|
| V-24 | 🧠 Nomes temáticos de raridade (proposta do Claude, ligados ao tema de fendas): **Spark** (comum) → **Fracture** (rara) → **Breach** (épica) → **Rift** (lendária) → **Singularity** (secreta). Na abertura, a fenda "evolui" por esses nomes. | Common, Rare, Epic, Rift, Singularity, Secret (D-064). |

## Próximas rodadas (prévia)
Rodada 2: personalidade e animações do Slimey; o inimigo do 0.1; sons e feedback.
Rodada 3: progressão depois do 0.1 (summon, raridades, evolução, segunda dimensão).
