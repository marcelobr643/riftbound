# 10 — QA & Testing Log

**Dono de:** casos de teste, resultados, bugs, severidade, reprodução, regressões, validação por plataforma.
**Status:** v0.1 · 2026-12-17 · nenhum teste executado ainda.

> Regra: só registrar "Passou" quando o teste foi executado de fato no Roblox Studio ou no jogo publicado.

## 1. Casos de teste
| ID | Sistema | Passos | Resultado esperado | Plataforma | Resultado | Data | Quem testou |
|---|---|---|---|---|---|---|---|
| TC-001 | (exemplo) Upgrade sem saldo | Abrir UpgradeUI com 0 Energy; clicar comprar | compra recusada, saldo inalterado, feedback de erro | PC Studio | — | — | — |

## 2. Bugs
| ID | Título | Severidade (S1 crítico · S2 alto · S3 médio · S4 baixo) | Passos para reproduzir | Esperado | Obtido | Status | Versão |
|---|---|---|---|---|---|---|---|

## 3. Regressões
Lista de testes a repetir a cada marco: save/load, compra de upgrade, produção, Energy Burst.

## 4. Plataformas
PC (Studio) · PC (cliente) · Mobile (emulador do Studio) · Mobile (aparelho real) · Console (fora de escopo por enquanto).

## Etapa 16 — Teste de jogo (roteiro de 15 min)
Objetivo: ver se o jogador **entende o jogo rápido**, **quer comprar o próximo upgrade** e **acha divertido o Energy Burst** (critério de sucesso, doc 01).

**Como começar do zero sem apagar o seu save:** no Studio, aba Test → Clients and Servers → 1 Player → Start. O jogador "Player1" tem um perfil novo, só de teste. (Seu save continua igual.) Ideal: alguém que nunca viu o jogo joga, e você só observa, sem explicar nada.

| Min | O que deve acontecer | Anotar |
|---|---|---|
| 0–1 | Abre o Starter Egg na ilha (cena no mundo) e o Slimey vai para o portal | Entendeu sozinho que era para abrir o ovo? |
| 1–3 | Entra no portal, coleta orbes de Energy, clica no Slimey | Achou os orbes? Descobriu o clique? |
| 3–5 | Junta 50 Energy e compra o Energy Generator | Quis comprar? Entendeu o custo? |
| 5–7 | Junta 100 Energy e abre o Fighter Egg (Ember) | A abertura empolgou? |
| 7–10 | Inimigos aparecem; Ember luta; jogador soca; drops vão para o altar | Entendeu o combate e o altar? |
| 10–13 | Barra de instabilidade enche; Energy Burst; acerta o anel | Achou divertido? Tentou o Perfect? |
| 13–15 | Compra mais upgrades; Stability Core libera | Quer continuar jogando? |

**3 perguntas no fim (resposta curta):**
1. O que você fazia no jogo? (entendeu rápido?)
2. O que você queria comprar ou abrir em seguida? (quer o próximo upgrade?)
3. O Energy Burst foi divertido? Por quê?

**Também anotar:** onde travou ou ficou perdido, bugs, FPS, textos confusos (o jogo é em inglês).
