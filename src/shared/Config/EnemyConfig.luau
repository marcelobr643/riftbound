--!strict
--[[
	EnemyConfig — inimigos da Verdant Rift. Só dados. Números ILUSTRATIVOS.
	Regras: inimigos só surgem depois do primeiro lutador (D-043), atacam só
	Rifters (D-062) e o primeiro lutador é mais forte que eles (D-043).
	Ember (Power 25, 1 ataque/s) mata um Rift Mite (60 HP) em ~3 golpes.

	Drops: preenchidos na Etapa 9 (minérios por raridade, D-045).
]]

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
	},
}

return EnemyConfig
