# RIFTBOUND

Jogo Roblox: incremental + exploração + combate automático + coleção de Rifters.
Documentação do projeto: `docs/` (comece por `00_LEIA-ME.md`).

## Ferramentas
Instaladas via [Rokit](https://github.com/rojo-rbx/rokit) (`rokit.toml`): Rojo 7.8.0, selene 0.33.0, StyLua 2.7.0.

## Fluxo de trabalho
1. `rokit install` (uma vez, na pasta do repositório)
2. `rojo serve`
3. No Roblox Studio, abra o place do jogo → aba Plugins → Rojo → **Connect**.
4. Edite o código **só nos arquivos** de `src/` (o Rojo sobrescreve scripts alterados no Studio).
5. Mapas, modelos e UI ficam no place (Studio). Salve o place fora do repositório ou ele será ignorado pelo `.gitignore`.

## Estrutura (Rojo → Explorer)
| Arquivo | No Studio |
|---|---|
| `src/shared/` | `ReplicatedStorage.Shared` |
| `src/server/` | `ServerScriptService.Server` |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client` |

Remotes são criados por código no servidor (decisão pendente em docs/07 §3.4).
