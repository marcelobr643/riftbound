# 07 — Technical Architecture Bible

**Dono de:** estrutura Roblox, serviços, módulos, remotes, dados, autoridade servidor/cliente, padrões e convenções.
**Status:** v0.1 · 2026-12-17

## 1. Princípios [DEFINIDO]
- Servidor autoritativo: produção, combate, moedas, invocações e upgrades validados no servidor.
- DataStoreService para recursos, criaturas, upgrades e progresso.
- RemoteEvents com validação de parâmetros e rate limiting.
- Configuração centralizada (criaturas, custos, raridades, multiplicadores).
- Um único loop de produção por jogador (ou um loop global), nunca um loop por criatura.
- Cliente cuida de UI, animação e efeitos, sem autoridade sobre recompensas.
- Não salvar a cada segundo. Ganho offline calculado a partir do último timestamp, com limite.

## 2. Estrutura do Explorer [PROPOSTA do briefing]
```
ReplicatedStorage
├── Remotes
│   ├── UpgradeRequest
│   ├── SummonRequest
│   ├── EquipCreature
│   └── EventInteraction
├── Shared
│   ├── Config
│   │   ├── CreatureConfig
│   │   ├── UpgradeConfig
│   │   ├── RiftConfig
│   │   └── EconomyConfig
│   └── Modules
│       ├── NumberFormatter
│       └── RateLimiter        (substitui Utility, Etapa 1)
ServerScriptService
└── Services
    ├── PlayerDataService
    ├── EconomyService
    ├── CreatureService
    ├── RiftService
    ├── CombatService
    ├── UpgradeService
    └── EventService
StarterPlayer/StarterPlayerScripts
└── Controllers
    ├── UIController
    ├── CreatureController
    └── EventController
StarterGui
├── MainHUD
├── CreatureInventory
├── UpgradeUI
└── SummonUI
```

## 3. Ajustes recomendados [RECOMENDAÇÃO, aguardam aprovação]
1. **Remotes faltando:** não há remote para entrar/sair da dimensão nem para o cliente receber o estado (saldo, EPS, barra). Proposta: `RiftTravelRequest` (RemoteEvent, cliente→servidor) e `StateUpdate` (RemoteEvent, servidor→cliente). Alternativa para valores simples: Attributes no Player, que replicam sozinhos.
2. **Bootstrap:** um único `Script` em ServerScriptService (`ServerMain`) que exige e inicializa os Services em ordem; um `LocalScript` (`ClientMain`) que faz o mesmo com os Controllers. Evita ordem de execução imprevisível.
3. **Persistência [DEFINIDO, D-015]:** usar o módulo **ProfileStore** (comunidade, sucessor do ProfileService) em vez de DataStoreService cru, pela proteção contra perda de dados e sessões duplicadas. Se preferir zero dependências externas, escrevemos um wrapper próprio com `UpdateAsync`, retry e session lock. Q-12.
4. **Remotes criados por código [DEFINIDO, Etapa 1]:** `ReplicatedStorage.Shared.Remotes` lista todos os RemoteEvents; o `ServerMain` cria a pasta `ReplicatedStorage.Remotes` antes de iniciar os Services. Para um remote novo, adicione o nome em `Remotes.Definitions`.
6. **Ordem dos Services [DEFINIDO, Etapa 1]:** cada Service pode ter `LoadOrder` (número, padrão 100); menor inicia primeiro.
5. **Ferramentas:** Rojo + Git para versionar scripts fora do Studio. Opcional, mas recomendado se você quiser que eu entregue código em repositório. Q-13.

## 4. Escopo técnico do Prototype 0.1
Services: PlayerDataService, EconomyService, UpgradeService, CombatService, EventService, RiftService (mínimo).
Dimensão no mesmo place (D-014): RiftService só move o personagem e marca `InRift` no jogador.
Fora do 0.1: CreatureService completo (só Slimey fixo), SummonRequest, EquipCreature.
Remotes: UpgradeRequest, EventInteraction, RiftTravelRequest*, StateUpdate* (*se aprovados).

## 5. Modelo de dados [DEFINIDO, Etapa 2]
Fonte oficial: `src/server/Data/ProfileTemplate.luau` (tipos e valores iniciais).
- ProfileStore 1.0.3 em `src/server/Packages/ProfileStore.luau`, fixado no commit 45c9847 do repositório oficial (licença em `third_party/`). Não editar; atualizar copiando do oficial.
- DataStore `RiftboundPlayerData`, chave `Player_<UserId>`, session lock, autosave ~5 min, save ao sair.
- Campos: Version, Energy, PendingEnergy, Ores, RewardStorage, Upgrades, Rifters, EggsOpened, TutorialStep, LastOnline.
- Outros Services usam `PlayerDataService:GetData / WaitForData / OnLoaded / OnReleasing`.
- Números: `number` (double) basta até ~1e15 com precisão; rever se passar disso.

## 6. Segurança de Remotes
- Checar tipos e limites de todo argumento.
- Rate limit por jogador e por remote (ex.: token bucket simples no Utility).
- O cliente nunca envia valores de recompensa, só intenções ("quero comprar X", "toquei agora").
- Energy Burst: o servidor registra o tempo de abertura e calcula a zona com folga para latência.

## 7. Convenções
- PascalCase para módulos e Instances; camelCase para variáveis locais.
- `--!strict` nos módulos novos quando viável.
- Cada Service expõe `Init()` e `Start()`.
- Configs só com dados, sem lógica.
