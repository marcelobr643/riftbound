--!strict
--[[
	SoundConfig — sons do jogo (Etapa 23; doc 15). Só dados.
	Id = asset id do som (0 = ainda sem som: não toca nada). Volume de 0 a 1.
	Pitch: variação aleatória (±) para sons repetidos não cansarem.
	Cooldown: mínimo de segundos entre dois toques do mesmo som.
]]

export type SoundDef = { Id: number, Volume: number, Pitch: number?, Cooldown: number? }

local SoundConfig: { [string]: SoundDef } = {
	-- Energy
	OrbCollect = { Id = 0, Volume = 0.35, Pitch = 0.08, Cooldown = 0.05 },
	Deliver = { Id = 0, Volume = 0.5 }, -- carregador entregou no portal
	RifterClick = { Id = 0, Volume = 0.4, Pitch = 0.1, Cooldown = 0.08 },
	-- Combate
	Punch = { Id = 0, Volume = 0.5, Pitch = 0.08, Cooldown = 0.1 },
	EnemyDefeat = { Id = 0, Volume = 0.5, Pitch = 0.05 },
	RareDrop = { Id = 0, Volume = 0.6 },
	AltarCollect = { Id = 0, Volume = 0.55 },
	-- Eventos
	BurstStart = { Id = 0, Volume = 0.55 },
	BurstPerfect = { Id = 0, Volume = 0.7 },
	BurstGood = { Id = 0, Volume = 0.6 },
	BurstMiss = { Id = 0, Volume = 0.45 },
	SurgeAppear = { Id = 0, Volume = 0.5 },
	SurgeComplete = { Id = 0, Volume = 0.7 },
	-- Ovos
	EggShake = { Id = 0, Volume = 0.5, Pitch = 0.05 },
	EggRarityUp = { Id = 0, Volume = 0.6 }, -- o tom sobe a cada raridade (código)
	EggReveal = { Id = 0, Volume = 0.75 },
	-- Progresso e UI
	UpgradeBuy = { Id = 0, Volume = 0.55 },
	LevelUp = { Id = 0, Volume = 0.75 },
	Error = { Id = 0, Volume = 0.4, Cooldown = 0.3 },
}

-- Músicas em loop (MusicController): ilha/hub e dentro da dimensão.
export type MusicDef = { Id: number, Volume: number }
local Music: { [string]: MusicDef } = {
	Island = { Id = 0, Volume = 0.25 },
	Rift = { Id = 0, Volume = 0.25 },
}

return {
	Sfx = SoundConfig,
	Music = Music,
}
