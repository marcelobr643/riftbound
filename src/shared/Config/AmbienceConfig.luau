--!strict
--[[
	AmbienceConfig — ambientação de cada lugar (D-067). Só dados.
	O cliente aplica no Lighting local quando o jogador entra/sai da dimensão.
	Cada dimensão é um lugar fechado (paredes e teto montados no place); o
	céu/névoa daqui completam o clima. Valores ILUSTRATIVOS.

	Sky: nome de um Sky guardado em ReplicatedStorage.Skies (opcional).
]]

export type Ambience = {
	ClockTime: number,
	Ambient: Color3,
	OutdoorAmbient: Color3,
	Brightness: number,
	FogColor: Color3,
	FogStart: number,
	FogEnd: number,
	AtmosphereDensity: number,
	AtmosphereColor: Color3,
	AtmosphereDecay: Color3,
	Sky: string?,
}

local AmbienceConfig: { [string]: Ambience } = {
	-- Ilhas e hub: o cliente usa o Lighting que o place já tem; este é só o reserva
	Overworld = {
		ClockTime = 14,
		Ambient = Color3.fromRGB(110, 110, 120),
		OutdoorAmbient = Color3.fromRGB(140, 140, 150),
		Brightness = 2,
		FogColor = Color3.fromRGB(190, 220, 255),
		FogStart = 400,
		FogEnd = 2000,
		AtmosphereDensity = 0.3,
		AtmosphereColor = Color3.fromRGB(200, 225, 255),
		AtmosphereDecay = Color3.fromRGB(110, 150, 200),
		Sky = nil,
	},
	-- Verdant Rift: caverna verde fechada, luz de cristais, névoa esverdeada
	VerdantRift = {
		ClockTime = 0,
		Ambient = Color3.fromRGB(70, 120, 90),
		OutdoorAmbient = Color3.fromRGB(60, 110, 80),
		Brightness = 1,
		FogColor = Color3.fromRGB(40, 90, 60),
		FogStart = 40,
		FogEnd = 260,
		AtmosphereDensity = 0.45,
		AtmosphereColor = Color3.fromRGB(90, 200, 130),
		AtmosphereDecay = Color3.fromRGB(30, 80, 50),
		Sky = "VerdantRift",
	},
}

return AmbienceConfig
