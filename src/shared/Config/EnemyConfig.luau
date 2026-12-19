--!strict
--[[
	EnemyConfig — inimigos da Verdant Rift. Só dados. Números ILUSTRATIVOS.
	Regras: inimigos só surgem depois do primeiro lutador (D-043), atacam só
	Rifters (D-062) e o primeiro lutador é mais forte que eles (D-043).
	Ember (Power 25, 1 ataque/s) mata um Rift Mite (60 HP) em ~3 golpes.

	Drops: cada linha é sorteada sozinha (Chance de 0 a 1, quantidade Min..Max).
	Os minérios vão para o altar da ilha do dono (D-041, D-045).
]]

export type DropEntry = { Ore: string, Chance: number, Min: number, Max: number }

export type EnemyDef = {
	Id: string,
	DisplayName: string,
	MaxHealth: number,
	Damage: number, -- por ataque, só em Rifters
	AttackInterval: number,
	AttackRange: number,
	MoveSpeed: number, -- studs por segundo
	PlaceholderColor: Color3,
	PlaceholderSize: Vector3,
	Drops: { DropEntry },
}

local EnemyConfig: { [string]: EnemyDef } = {
	-- 🧠 Nome provisório do inimigo 1
	RiftMite = {
		Id = "RiftMite",
		DisplayName = "Rift Mite",
		MaxHealth = 60,
		Damage = 4,
		AttackInterval = 2,
		AttackRange = 4.5,
		MoveSpeed = 7,
		PlaceholderColor = Color3.fromRGB(150, 70, 210),
		PlaceholderSize = Vector3.new(3, 2.5, 3),
		Drops = {
			{ Ore = "Copper", Chance = 0.7, Min = 1, Max = 2 },
			{ Ore = "Iron", Chance = 0.22, Min = 1, Max = 1 },
			{ Ore = "Gold", Chance = 0.06, Min = 1, Max = 1 },
			{ Ore = "Diamond", Chance = 0.015, Min = 1, Max = 1 },
			{ Ore = "Ruby", Chance = 0.003, Min = 1, Max = 1 },
		},
	},
}

return EnemyConfig
