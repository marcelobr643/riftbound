--!strict
--[[
	CombatConfig — combate na dimensão. Só dados.
	Aprovados: soco com dano base sem upgrades (D-036); Rifter morto fica 30 s
	fora e renasce (D-037). O resto é ILUSTRATIVO.
]]

return {
	TickInterval = 0.1, -- passo da IA e do movimento (s)

	-- Inimigos por jogador (dimensão do dono)
	EnemyKind = "RiftMite",
	MaxEnemies = 3,
	SpawnInterval = 5, -- s entre surgimentos enquanto houver vaga
	FirstSpawnDelay = 4, -- s depois de ganhar o primeiro lutador

	-- Rifters
	RifterRespawnTime = 30, -- D-037
	FighterMoveSpeed = 14,
	FighterAttackRange = 5,
	FighterLeash = 45, -- lutador não persegue além disso da EnemyArea

	-- Soco do jogador (D-036)
	PunchDamage = 10,
	PunchRange = 10, -- studs
	PunchTolerance = 6, -- folga no servidor
	PunchCooldown = 0.35,
}
