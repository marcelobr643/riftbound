# 01 — Project Bible

**Dono de:** identidade, visão, pilares, público, fantasia, objetivos, limites de escopo.
**Status do documento:** v0.1 (rascunho para aprovação) · 2026-12-17

Legenda: **[DEFINIDO]** veio do briefing como decisão · **[PROPOSTA]** do briefing, precisa validação · **[RECOMENDAÇÃO]** sugestão nova do Claude · **[ABERTO]** sem resposta ainda.

## 1. Identidade
- **Nome:** RIFTBOUND [DEFINIDO]
- **Slogan:** "Build creatures. Break dimensions. Become legendary." [DEFINIDO]
- **Plataforma:** Roblox (Roblox Studio / Luau) [DEFINIDO]
- **Idioma do jogo:** inglês; tradução depois [DEFINIDO, D-065]
- **Gêneros:** incremental + exploração + combate automático + coleção [DEFINIDO]

## 2. Conceito
O jogador é um explorador dimensional que encontra um núcleo capaz de criar criaturas chamadas **Rifters**. Os Rifters exploram fendas dimensionais, produzem recursos, combatem ameaças e desbloqueiam novas possibilidades. [DEFINIDO]

## 2.1 Lore (referência, não é instrução) [Arthur, 2026-12-21]
Só para dar uma noção do mundo; nada aqui obriga o design.
- Nós somos os **Rifters**. O objetivo é proteger as dimensões das **incursões** que estão acontecendo.
- As incursões são feitas pelos **Invasores** (nome provisório). Eles querem destruir todas as dimensões, por um motivo ainda desconhecido.
- Os Invasores têm um visual próprio e padronizado. O modelo deles **não** segue o tema da dimensão onde aparecem (D-070).
- Futuro: uma cutscene curta na primeira entrada no jogo, explicando essa lore (ver 12).
- 🧠 Ainda em aberto: o nome dos Invasores, o visual padrão deles e o motivo da destruição. O Arthur ainda vai pensar.

## 3. Fantasia do jogador [DEFINIDO]
- Criar e colecionar Rifters com personalidade, atributos, elementos e raridades.
- Enviar equipes para dimensões que geram recursos automaticamente.
- Combater criaturas hostis e descobrir materiais raros.
- Evoluir os Rifters e o núcleo dimensional.
- Desbloquear dimensões progressivamente mais poderosas.

## 4. Pilares de design
1. **Não é um simulador de cliques.** O desafio vem de timing, decisões e combinações, não de spam de cliques. [DEFINIDO]
2. **Idle satisfatório, ativo recompensado.** A equipe trabalha sozinha; quem participa dos eventos ganha mais. [DEFINIDO]
3. **Três perfis atendidos:** casual (deixa rodar), ativo (eventos), estratégico (combinações). [DEFINIDO]
4. **Criaturas presentes no mundo.** Rifters acompanham o jogador no hub e aparecem lutando/explorando nas dimensões. [DEFINIDO]
5. **Escopo pequeno e polido.** Hub compacto, uma dimensão bem feita antes de várias. [DEFINIDO]

## 5. Público-alvo
- [ABERTO] Faixa etária e perfil não foram definidos no briefing. Recomendação: público Roblox geral (9–16 anos), sessões curtas, mobile relevante. Precisa de aprovação.

## 6. Objetivos
- **Curto prazo:** Prototype 0.1 jogável que prove o loop (ver 09).
- **Critério de sucesso do protótipo:** o jogador entende o jogo rápido, quer comprar o próximo upgrade e acha divertido participar do evento. [DEFINIDO]
- **Lançamento:** escopo da seção 7 abaixo.

## 7. Limites de escopo
### Prototype 0.1 [DEFINIDO]
1 criatura (Slimey) · 1 pequena ilha + 1 portal · produção automática de Energy · 1 inimigo com combate automático · 1 evento (Energy Burst) · 3 upgrades compráveis · 1 recompensa por derrotar o inimigo.

### Escopo de lançamento [DEFINIDO, com conflitos — ver 11]
1 hub · 1 dimensão (Verdant Rift) · 6 criaturas · 3 raridades* · 3 inimigos comuns · 1 boss · 5 upgrades · 2 estágios adicionais de evolução · 3 recursos · 2 tipos de eventos ativos* · 1 sistema de progressão.

\* Conflitos sinalizados: a tabela de criaturas usa 4 raridades; o Dimensional Overload descreve 4 eventos. Ver Decision Log, Q-01 e Q-02.

### Fora de escopo até segunda ordem
Monetização, multiplayer cooperativo, dimensões além de Verdant Rift, trading. Ideias ficam no artefato 12.

## 8. Princípios de trabalho
Planejar → validar → executar → testar → documentar. Uma fonte oficial por assunto. Nenhuma decisão muda em silêncio.
