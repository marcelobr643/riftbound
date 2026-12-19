--!strict
--[[
	CreatureConfig — dados de cada espécie de Rifter. Só dados.
	Status base fixos por Rifter (D-048); números ILUSTRATIVOS (doc 08).

	Role:
		"Collector" — gera Energy em orbes (Slimey)
		"Fighter"   — luta contra inimigos (Ember)
	BaseStats:
		Energy    — Energy por segundo gerada (coletores)
		Power     — dano por ataque
		MaxHealth — vida (Rifters levam dano, D-037)
		AttackInterval — segundos entre ataques
]]

local RarityConfig = require(script.Parent.RarityConfig)

export type Role = "Collector" | "Fighter"

export type CreatureDef = {
	Id: string,
	DisplayName: string,
	Rarity: RarityConfig.Rarity,
	Role: Role,
	BaseStats: {
		Energy: number,
		Power: number,
		MaxHealth: number,
		AttackInterval: number,
	},
	-- Arte final (Etapa 15): modelo em ReplicatedStorage.RifterArt.<Id> e
	-- animações publicadas (asset ids). Sem modelo, usa o placeholder.
	Animations: { [string]: number }?,
	-- Placeholder (enquanto o modelo final não existe no place)
	PlaceholderColor: Color3,
	PlaceholderSize: Vector3,
}

local CreatureConfig: { [string]: CreatureDef } = {
	Slimey = {
		Id = "Slimey",
		DisplayName = "Slimey",
		Rarity = "Common",
		Role = "Collector",
		BaseStats = { Energy = 5, Power = 2, MaxHealth = 100, AttackInterval = 1.5 },
		Animations = {
			Idle = 80963750303579,
			Collect = 88002938599703,
			Hit = 81186141369743,
			Defeat = 118834768160739,
		},
		PlaceholderColor = Color3.fromRGB(80, 220, 120),
		PlaceholderSize = Vector3.new(4, 3, 4),
	},
	Ember = {
		Id = "Ember",
		DisplayName = "Ember",
		Rarity = "Common",
		Role = "Fighter",
		-- Mais forte que os inimigos iniciais (D-043)
		BaseStats = { Energy = 0, Power = 25, MaxHealth = 150, AttackInterval = 1 },
		Animations = {
			Idle = 72031580491852,
			Walk = 86618974009542,
			Punch = 103546810065338,
			Hit = 140131055556433,
			Defeat = 99661699257778,
		},
		PlaceholderColor = Color3.fromRGB(255, 120, 40),
		PlaceholderSize = Vector3.new(3, 4, 3),
	},
}

return CreatureConfig
