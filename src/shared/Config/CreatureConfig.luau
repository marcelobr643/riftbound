--!strict
--[[
	CreatureConfig — dados de cada espécie de Rifter. Só dados.
	Status base fixos por Rifter (D-048); números ILUSTRATIVOS (doc 08).

	Role:
		"Collector" — gera Energy em orbes (Slimey)
		"Fighter"   — luta contra inimigos (Ember)
		"Gatherer"  — não produz: anda até os orbes, carrega alguns e leva ao
		              portal da dimensão, onde a Energy vai para o jogador (Pebble, D-075)
	Gatherer (só para Gatherer): MoveSpeed (studs/s) e Capacity (orbes por viagem)
	BaseStats:
		Energy    — Energy por segundo gerada (coletores)
		Power     — dano por ataque
		MaxHealth — vida (Rifters levam dano, D-037)
		AttackInterval — segundos entre ataques
	Passive (Etapa 19, opcional; só vale para Rifters com slot na dimensão):
		TeamEnergyBonus — soma na Energy de todos os coletores do dono (0.1 = +10%)
		ExtraDropChance — chance de sortear os drops de novo em cada inimigo derrotado
	Description — uma linha em inglês para a HUD Rifters.
]]

local RarityConfig = require(script.Parent.RarityConfig)

export type Role = "Collector" | "Fighter" | "Gatherer"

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
	Passive: { TeamEnergyBonus: number?, ExtraDropChance: number? }?,
	Description: string?,
	Gatherer: { MoveSpeed: number, Capacity: number }?,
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
	-- Etapa 19 (doc 15): lógica e placeholder primeiro; arte depois (D-069).
	Frost = {
		Id = "Frost",
		DisplayName = "Frost",
		Rarity = "Rare",
		Role = "Collector", -- Q-25: Frost vira coletor (eficiência de exploração)
		BaseStats = { Energy = 12, Power = 3, MaxHealth = 120, AttackInterval = 1.5 },
		Description = "Calm collector. Makes more Energy than Slimey.",
		PlaceholderColor = Color3.fromRGB(140, 210, 255),
		PlaceholderSize = Vector3.new(3.5, 3.5, 3.5),
	},
	Nyx = {
		Id = "Nyx",
		DisplayName = "Nyx",
		Rarity = "Rare",
		Role = "Fighter",
		BaseStats = { Energy = 0, Power = 30, MaxHealth = 140, AttackInterval = 1 },
		Passive = { ExtraDropChance = 0.25 },
		Description = "Lucky fighter. 25% chance of a second drop.",
		PlaceholderColor = Color3.fromRGB(120, 70, 200),
		PlaceholderSize = Vector3.new(3, 3.6, 3),
	},
	-- 🧠 Nome provisório. Mini golem de pedra que recolhe orbes (Arthur, D-075):
	-- não produz Energy; é bem lento e carrega até 5 orbes por viagem até o portal.
	Pebble = {
		Id = "Pebble",
		DisplayName = "Pebble",
		Rarity = "Common",
		Role = "Gatherer",
		BaseStats = { Energy = 0, Power = 3, MaxHealth = 220, AttackInterval = 1.5 },
		Gatherer = { MoveSpeed = 3, Capacity = 5 },
		Description = "Tiny stone golem. Slowly carries up to 5 orbs to the portal for you.",
		PlaceholderColor = Color3.fromRGB(150, 140, 125),
		PlaceholderSize = Vector3.new(3.6, 3.2, 3.6),
	},
	Solarius = {
		Id = "Solarius",
		DisplayName = "Solarius",
		Rarity = "Epic",
		Role = "Collector",
		BaseStats = { Energy = 15, Power = 4, MaxHealth = 160, AttackInterval = 1.5 },
		Passive = { TeamEnergyBonus = 0.1 },
		Description = "Radiant collector. +10% Energy for all your collectors.",
		PlaceholderColor = Color3.fromRGB(255, 205, 70),
		PlaceholderSize = Vector3.new(4, 4, 4),
	},
}

return CreatureConfig
