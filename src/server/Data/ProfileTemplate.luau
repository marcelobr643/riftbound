--!strict
--[[
	ProfileTemplate
	Formato dos dados salvos de cada jogador. Campos novos adicionados aqui
	aparecem automaticamente em perfis antigos (Profile:Reconcile()).

	Regras do ProfileStore: só números, strings, booleanos e tabelas
	(sem Instances, Vector3, funções, tabelas mistas ou com buracos).
	Ao mudar o formato de um campo existente, aumente Version e trate a migração
	em PlayerDataService.migrate().
]]

export type OreCounts = {
	Copper: number,
	Iron: number,
	Gold: number,
	Diamond: number,
	Ruby: number,
}

export type OwnedRifter = {
	Uid: string, -- id único desta cópia (HttpService:GenerateGUID)
	Id: string, -- id da espécie em CreatureConfig (ex.: "Slimey")
}

export type PlayerData = {
	Version: number,
	Energy: number,
	PendingEnergy: number, -- gerada e ainda não coletada (orbes), sem limite (D-028)
	Ores: OreCounts,
	RewardStorage: OreCounts, -- drops guardados no altar (D-026, D-045)
	Upgrades: {
		EnergyGenerator: number,
		PowerCore: number,
		StabilityCore: number,
	},
	Rifters: { OwnedRifter },
	EggsOpened: number,
	OpenedEggs: { [string]: number }, -- quantas vezes cada ovo foi aberto
	TutorialStep: number,
	Unlocks: { [string]: boolean }, -- marcos já liberados (ex.: UpgradesMenu, EnergyBurst)
	LastOnline: number, -- os.time() da última saída, para o ganho offline (D-063)
	Level: number, -- nível do jogador (Etapa 18)
	XP: number, -- XP dentro do nível atual
	Settings: { SfxMuted: boolean, MusicMuted: boolean }, -- preferências do jogador (Etapa 23)
}

local function emptyOres(): OreCounts
	return { Copper = 0, Iron = 0, Gold = 0, Diamond = 0, Ruby = 0 }
end

local ProfileTemplate: PlayerData = {
	Version = 1,
	Energy = 0,
	PendingEnergy = 0,
	Ores = emptyOres(),
	RewardStorage = emptyOres(),
	Upgrades = {
		EnergyGenerator = 0,
		PowerCore = 0,
		StabilityCore = 0,
	},
	Rifters = {},
	EggsOpened = 0,
	OpenedEggs = {},
	TutorialStep = 0,
	Unlocks = {},
	LastOnline = 0,
	Level = 1,
	XP = 0,
	Settings = { SfxMuted = false, MusicMuted = false },
}

return ProfileTemplate
