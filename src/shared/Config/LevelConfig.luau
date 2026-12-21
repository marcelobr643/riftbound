--!strict
--[[
	LevelConfig — nível do jogador (Etapa 18; doc 15, Q-06, Q-07). Dados e contas puras.
	Números ILUSTRATIVOS.

	- XP de conta por inimigos derrotados e pelos eventos (Energy Burst, Rift Surge).
	- XP para o próximo nível cresce a cada nível (BaseXP × Growth^(nível-1)).
	- Títulos do GDD §5. Slots: quantos Rifters de cada função ficam na
	  dimensão; o nível 5 libera mais um de cada (Q-06). Quem passa do limite
	  descansa (aparece na HUD Rifters, mas não trabalha).
]]

local LevelConfig = {}

LevelConfig.MaxLevel = 30
LevelConfig.BaseXP = 100
LevelConfig.Growth = 1.35

LevelConfig.Rewards = {
	EnemyKill = 10,
	BurstPerfect = 25,
	BurstGood = 15,
	BurstMiss = 5, -- participou
	SurgeComplete = 20,
}

-- Nível mínimo → título
LevelConfig.Titles = {
	{ Level = 1, Title = "Dimensional Beginner" },
	{ Level = 5, Title = "Rift Explorer" },
	{ Level = 10, Title = "Rift Hunter" },
	{ Level = 20, Title = "Dimensional Master" },
	{ Level = 30, Title = "Rift Breaker" },
}

-- Nível mínimo → slots de cada função
LevelConfig.Slots = {
	{ Level = 1, Collector = 1, Fighter = 1, Gatherer = 1 },
	{ Level = 5, Collector = 2, Fighter = 2, Gatherer = 1 },
}

function LevelConfig.xpToNext(level: number): number
	if level >= LevelConfig.MaxLevel then
		return math.huge
	end
	return math.floor(LevelConfig.BaseXP * LevelConfig.Growth ^ (level - 1) + 0.5)
end

function LevelConfig.title(level: number): string
	local title = LevelConfig.Titles[1].Title
	for _, entry in LevelConfig.Titles do
		if level >= entry.Level then
			title = entry.Title
		end
	end
	return title
end

-- Retorna (coletores, lutadores, carregadores).
function LevelConfig.slots(level: number): (number, number, number)
	local collector, fighter, gatherer = 1, 1, 1
	for _, entry in LevelConfig.Slots do
		if level >= entry.Level then
			collector, fighter, gatherer = entry.Collector, entry.Fighter, entry.Gatherer
		end
	end
	return collector, fighter, gatherer
end

-- Próximo nível que libera slot novo (nil se não tem mais).
function LevelConfig.nextSlotLevel(level: number): number?
	for _, entry in LevelConfig.Slots do
		if entry.Level > level then
			return entry.Level
		end
	end
	return nil
end

-- Soma XP e sobe quantos níveis couber. Retorna (nível, xp, níveis ganhos).
function LevelConfig.addXP(level: number, xp: number, amount: number): (number, number, number)
	local gained = 0
	xp += amount
	while level < LevelConfig.MaxLevel and xp >= LevelConfig.xpToNext(level) do
		xp -= LevelConfig.xpToNext(level)
		level += 1
		gained += 1
	end
	if level >= LevelConfig.MaxLevel then
		xp = 0
	end
	return level, xp, gained
end

return LevelConfig
