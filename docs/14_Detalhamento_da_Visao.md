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
| V-01 | **Primeiros 5 minutos:** o que o jogador deve sentir e fazer, minuto a minuto? Existe algum jogo Roblox (ou não) cuja sensação você quer lembrar? | |
| V-02 | **Coleta de orbes:** o jogador precisa encostar em cada um, ou existe um ímã (raio de atração) que puxa os orbes próximos? Como você imagina o tamanho, o brilho e o som? Os orbes têm valores diferentes (pequeno, médio, grande)? | |
| V-03 | **Upgrades:** o painel abre por botão no HUD (como na imagem) ou por uma estação no mundo, ou pelos dois? O que acontece quando um upgrade chega no nível 10? | |
| V-04 | **Combate:** o jogador também ataca (como na imagem) ou só assiste e ajuda nos eventos? Se ataca, com o quê? | |
| V-05 | **Rifters levam dano?** Se sim, o que acontece quando a vida acaba (desmaia e volta, sai da luta, perde algo)? | |
| V-06 | **Drops do inimigo no 0.1:** só Energy, ou já entram outros itens? O que cada ícone da imagem representaria? | |
| V-07 | **Identidade dos lugares:** o hub é uma ilha flutuante, uma vila, ou outra coisa? Verdant Rift é verde e mágica (briefing) ou roxa e corrompida (imagem)? | |
| V-08 | **Pontos 1, 2 e 4 da referência:** aceita billboard agrupado por tipo, Stability Core como janela de timing maior e altar de coleta ao lado do portal? | |

Responda do jeito que for mais natural (texto livre, áudio transcrito, listas). Pode pular perguntas e voltar depois.

## Próximas rodadas (prévia)
Rodada 2: personalidade e animações do Slimey; o inimigo do 0.1; sons e feedback.
Rodada 3: progressão depois do 0.1 (summon, raridades, evolução, segunda dimensão).
