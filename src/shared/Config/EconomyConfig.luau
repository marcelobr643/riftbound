--!strict
--[[
	EconomyConfig — apenas dados. Valores ILUSTRATIVOS (ver docs/08_Economy_Balance_Bible.md).

	Orbes de Energy (D-024, D-028, D-034, D-047):
	- A cada TickInterval, cada Rifter coletor vivo solta 1 orbe com a Energy
	  que gerou nesse tempo (valor depende do Rifter).
	- Até MaxVisibleOrbs por jogador; depois disso o valor soma nos orbes que já
	  existem (estoque sem limite).
	- O cliente puxa o orbe até o jogador (ímã com TweenService) quando ele chega
	  a MagnetRadius, maior que a hitbox.
]]

return {
	TickInterval = 1, -- segundos entre orbes de cada coletor
	MaxVisibleOrbs = 150, -- por jogador (D-028, Arthur: 150)
	RestoreOrbCount = 30, -- orbes recriados ao entrar, com a Energy pendente salva

	-- Onde o orbe cai em volta do Rifter (studs)
	OrbSpawnRadiusMin = 3,
	OrbSpawnRadiusMax = 9, -- com poucos orbes
	OrbSpawnRadiusGrowth = 7, -- raio extra com 150 orbes (até 16 studs)
	OrbHeight = 1.5, -- acima do chão

	-- Visual (cliente). Mesmo tamanho para todos os orbes (D-034)
	OrbSize = 1.2,
	OrbColor = Color3.fromRGB(110, 235, 255),

	-- Coleta
	MagnetRadius = 14, -- raio do ímã no cliente (studs)
	MagnetPullTime = 0.25, -- duração do puxão (s)
	CollectTolerance = 18, -- folga extra no servidor (ping + movimento)
	CollectBatchInterval = 0.15, -- cliente junta ids antes de enviar (s)
	MaxCollectPerRequest = 60,

	StateSyncInterval = 0.25, -- servidor manda saldo ao cliente quando muda (s)

	-- Ganho offline (D-063): 1% da produção, sem limite de tempo.
	-- Vira Energy pendente (orbes em volta dos coletores), como a produção normal (D-017).
	OfflineRate = 0.01,
	OfflineMinSeconds = 60, -- menos que isso não conta
}
