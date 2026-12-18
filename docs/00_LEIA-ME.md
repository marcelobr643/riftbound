# RIFTBOUND — Organização do Projeto (proposta para revisão)

**Data:** 2026-12-17 · **Status:** aguardando aprovação do Arthur · nenhum código foi escrito.

## 1. Entendimento da visão
RIFTBOUND é um incremental para Roblox em que Rifters (criaturas colecionáveis) exploram fendas dimensionais, produzem recursos e lutam sozinhos. O diferencial é o **Dimensional Overload**: uma barra de instabilidade abre eventos de timing e decisão que premiam quem joga ativamente, sem punir quem deixa rodar. O primeiro marco é o **Prototype 0.1**, pequeno e jogável: Slimey, uma ilha com portal, Energy automática, um inimigo, o Energy Burst, 3 upgrades e uma recompensa. Só depois de validar a diversão desse núcleo o escopo cresce.

## 2. Estrutura criada (`riftbound/docs/`)
| Arquivo | Domínio (fonte oficial de…) | Consultar quando |
|---|---|---|
| 00_Project_Instructions.md | regras permanentes | colar nas configurações do Project |
| 00_LEIA-ME.md | este índice, áreas de trabalho, modelos | início de cada thread |
| 01_Project_Bible.md | visão, pilares, escopo | decisões de escopo ou direção |
| 02_Game_Design_Document.md | regras de gameplay | qualquer sistema de jogo |
| 03_Creature_Design_Bible.md | dados e identidade dos Rifters | criaturas, modelagem de criatura |
| 04_World_Environment_Bible.md | hub, dimensões, inimigos, boss | mapas, level design |
| 05_Art_Direction_Modeling_Bible.md | estilo, pipeline Blender, VFX | qualquer asset |
| 06_UI_UX_HUD_Bible.md | interface | telas, HUD, mobile |
| 07_Technical_Architecture_Bible.md | estrutura Roblox, dados, remotes | qualquer código |
| 08_Economy_Balance_Bible.md | números e fórmulas | custos, recompensas, balanceamento |
| 09_Development_Roadmap_Task_Board.md | tarefas e status | sempre que começar/terminar tarefa |
| 10_QA_Testing_Log.md | testes e bugs | depois de cada implementação |
| 11_Changelog_Decision_Log.md | decisões e histórico | antes de mudar algo; ao aprovar algo |
| 12_Ideas_Future_Expansion.md | ideias fora de escopo | quando surgir ideia nova |
| 13_Plano_Construcao_Prototype_0.1.md | plano técnico do 0.1 por etapa | antes de cada etapa do 0.1 |
| 14_Detalhamento_da_Visao.md | perguntas e respostas sobre a visão; referência visual | antes de desenhar qualquer sistema ou tela |

**Como consultar (economia de contexto):** cada thread lê as Project Instructions + 09 + 11 + só os artefatos do seu domínio. Ex.: programação = 07 + 08 + seção relevante do 02. Os arquivos ficam na pasta compartilhada do projeto, então todas as threads acessam a mesma versão; não é preciso subir cópias.

**Convenção de status em todos os docs:** DEFINIDO (do briefing ou aprovado pelo Arthur) · PROPOSTA (do briefing, a validar) · RECOMENDAÇÃO (do Claude) · ILUSTRATIVO (número não balanceado) · ABERTO (sem resposta).
**Destaques:** **negrito** = ponto aberto para discussão · 🧠 = precisa de opinião humana.

## 3. Áreas de trabalho (threads)
Abrir conforme a necessidade. Começar com **Project Management**; **Programming & Systems** quando o plano do 0.1 estiver aprovado.

| Área | Foco | Artefatos principais |
|---|---|---|
| Project Management | prioridades, roadmap, decisões, escopo | 01, 09, 11 |
| Game Design | loop, eventos, combate, progressão | 02, 03, 04 |
| Creatures & Modeling | Rifters, Blender, rigs, animação, VFX | 03, 05 |
| Programming & Systems | Luau, serviços, remotes, save | 07, 08, 02 |
| UI/UX | HUD, menus, mobile | 06 |
| Economy & Balance | custos, curvas, recompensas | 08 |
| QA & Testing | planos de teste, bugs | 10, 09 |

### Prompt para abrir uma thread
```
Esta conversa será dedicada à área: [NOME DA ÁREA].
Antes de começar, leia riftbound/docs/00_Project_Instructions.md, 09, 11 e os artefatos da área (ver 00_LEIA-ME).
Siga o método 4D. Não altere decisões aprovadas em silêncio e não implemente nada que dependa de questão ABERTA.
Tarefa atual: [TAREFA, RESULTADO ESPERADO, RESTRIÇÕES]
Confirme objetivo, documentos e plano; se estiver bem definido, avance.
```

### Prompt para tarefa técnica (Roblox Studio / Luau)
```
TAREFA: [ID do Roadmap + nome]
OBJETIVO: [o que precisa funcionar]
Consulte 07 e os docs do sistema. Liste dependências, Instances a criar no Explorer e scripts novos/alterados com caminho exato.
Explique o fluxo cliente-servidor e riscos. Entregue código completo, passos de teste no Studio e resultados esperados.
Não declare nada testado sem execução real.
```

## 4. Modelo de relatório de conclusão
```
1. O que foi desenvolvido ou decidido
2. Decisões tomadas / aguardando aprovação
3. Scripts, módulos, objetos e documentos criados/alterados (com caminhos)
4. Como funciona e dependências
5. Testes realizados, resultados, testes pendentes
6. Bugs, limitações, riscos
7. Artefatos a atualizar e o texto exato a registrar
8. Status no Roadmap (concluído / parcial / só planejado)
9. Próximo passo recomendado
```

## 5. Primeiro plano de trabalho
1. Arthur revisa esta estrutura (S-01).
2. ~~Arthur responde Q-03, Q-04, Q-05, Q-10, Q-12, Q-14~~ Feito em 2026-12-17 (D-011…D-016). Novas questões Q-18…Q-22 no Decision Log.
3. Arthur cola `00_Project_Instructions.md` nas configurações do Project.
4. Definir fluxo de código (Q-13: Studio puro ou Rojo + Git).
5. Começar P-01 (estrutura do Explorer) na área Programming & Systems e seguir a ordem do Roadmap (09).

## 6. Inconsistências encontradas no briefing
1. 3 raridades no escopo vs. 4 na tabela de criaturas (Q-01).
2. "2 eventos ativos" vs. 4 eventos descritos (Q-02).
3. Rifters seguem o jogador no hub e ao mesmo tempo exploram a dimensão (Q-05).
4. Auto Collector existe, mas não está definido se há coleta manual (Q-04).
5. Segundo slot vem do nível 5 do jogador e também do upgrade Rift Capacity (Q-06).
6. Nível do jogador sem fonte de XP definida (Q-07).
7. Estrutura técnica não tem remote para viajar à dimensão nem para sincronizar estado (ver 07 §3).
8. "Multiplayer" na Fase 4 sem definição (Q-15).
9. Mobile só na Fase 4, mas a UI precisa nascer responsiva (06 §5).
10. Cel shading não é nativo no Roblox (05 §1, Q-11).
11. A numeração da seção 12 do guia começa em 6 (só formatação).
