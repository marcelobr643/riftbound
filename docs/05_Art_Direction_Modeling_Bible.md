# 05 — Art Direction & Modeling Bible

**Dono de:** estilo visual, paleta, materiais, proporções, modelagem, rigging, VFX, animação, consistência de assets.
**Status:** v0.1 · 2026-12-17

## 1. Estilo [DEFINIDO]
- Anime/cartoon com **Cel Shading**.
- Cores neon indicam raridade.
- Feedback visual forte: números grandes animados, animações curtas de recompensa.

### Risco técnico [RECOMENDAÇÃO]
O Roblox não aceita shaders customizados, então cel shading "de verdade" não existe. Formas práticas de aproximar:
1. Texturas com sombra pintada (hand-painted) e cores chapadas.
2. Contorno com `Highlight` (OutlineTransparency) ou mesh invertida (técnica "inverted hull" feita no Blender).
3. Iluminação do place ajustada (`Lighting.Technology`, `Ambient`, `OutdoorAmbient`) para reduzir gradientes.
Recomendo testar as três no Slimey e no inimigo do 0.1 antes de decidir. Decisão pendente: Q-11.

## 1.1 Pipeline e estilo definidos pelo Arthur [DEFINIDO, D-042]
- Referências visuais vêm do Arthur (`docs/referencias/`).
- Rifters: sempre no **Blender**, sempre com **rig** (armature), animações feitas no rig e importadas; nada de mover partes por código.
- Mapas: Blender + peças do Studio.
- Estilo: **cel shading** (D-069). Cores chapadas com 2–3 tons pintados na textura e contorno escuro por inverted hull. Modelagem low-poly angular: planos retos, arestas duras e flat shading, com placas pontudas (espinhos, tufos, garras) em vez de formas arredondadas. Referências do Arthur: dragão low-poly vermelho/creme e tigre-dentes-de-sabre esqueleto (2026-12-19).
- Blender 5.3 instalado no PC do Arthur.

## 1.2 Impact frames [DEFINIDO, D-066]
Regra permanente: todo momento de destaque deve ser avaliado para receber impact frame (flash de alto contraste, silhueta, pausa curta de 2–4 frames, câmera tremendo). Exemplos: cada troca de raridade na abertura de ovo, acerto Perfect no Energy Burst, golpe final em inimigo, drop raro.

## 2. Paleta
- Raridades [D-064; cores são RECOMENDAÇÃO]: Common = branco/cinza · Rare = azul neon · Epic = roxo neon · Rift = ciano/verde dimensional · Singularity = dourado/laranja · Secret = preto com brilho arco-íris.
- Verdant Rift: verdes saturados, cristais em ciano/azul (ligam com o cristal do Rift Guardian).

## 3. Pipeline Blender → Roblox [RECOMENDAÇÃO]
- Escala: 1 unidade Blender = 1 stud no export FBX (ajustar escala de export e conferir no Studio).
- Triângulos alvo: criaturas comuns 1–3 mil tris; boss até ~10 mil. Valores de partida, revisar com testes no mobile.
- Rig: esqueleto simples por criatura; Awakened/Ascended reaproveitam esqueleto do Basic. [DEFINIDO: reutilizar]
- Animações: feitas no Blender e importadas, ou no Animation Editor do Studio. Escolha por criatura.
- Nomes: `RB_<Tipo>_<Nome>_<Estágio>` (ex.: `RB_Creature_Slimey_Basic`).

## 4. Animações mínimas por Rifter
idle · follow · attack · special/evento · evolve (fora do 0.1).

## 5. VFX e feedback
- Energy Burst: anel/pulso, flash na zona Perfect, números flutuantes.
- Recompensa: popup curto (< 1 s) com ícone e número.

## 6. Assets do Prototype 0.1
Slimey (Basic) · inimigo 1 · ilha pequena · portal · área de Verdant Rift reduzida · ícones de Energy · VFX do Energy Burst. Placeholders (peças básicas do Studio) são aceitos até a Fase 3. [RECOMENDAÇÃO]
