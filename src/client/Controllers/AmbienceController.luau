--!strict
--[[
	AmbienceController — troca a ambientação local ao entrar/sair da dimensão
	(D-067): Lighting, névoa, Atmosphere e Sky. Só no cliente; cada jogador vê o
	clima do lugar onde está.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AmbienceConfig = require(Shared.Config.AmbienceConfig)

local AmbienceController = {}

local FADE = TweenInfo.new(0.8, Enum.EasingStyle.Sine)
local SKY_NAME = "AmbienceSky"

local function getAtmosphere(): Atmosphere
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere == nil then
		local created = Instance.new("Atmosphere")
		created.Parent = Lighting
		return created
	end
	return atmosphere
end

-- O Sky original do place (se houver) volta quando o preset não tem Sky próprio.
local originalSkies: { Sky } = {}

local function setSky(name: string?)
	local current = Lighting:FindFirstChild(SKY_NAME)
	if current then
		current:Destroy()
	end
	local skies = ReplicatedStorage:FindFirstChild("Skies")
	local template = if name and skies then skies:FindFirstChild(name) else nil
	for _, sky in originalSkies do
		sky.Parent = if template then nil else Lighting
	end
	if template and template:IsA("Sky") then
		local sky = template:Clone()
		sky.Name = SKY_NAME
		sky.Parent = Lighting
	end
end

local function apply(preset: AmbienceConfig.Ambience)
	TweenService:Create(Lighting, FADE, {
		ClockTime = preset.ClockTime,
		Ambient = preset.Ambient,
		OutdoorAmbient = preset.OutdoorAmbient,
		Brightness = preset.Brightness,
		FogColor = preset.FogColor,
		FogStart = preset.FogStart,
		FogEnd = preset.FogEnd,
	}):Play()
	TweenService:Create(getAtmosphere(), FADE, {
		Density = preset.AtmosphereDensity,
		Color = preset.AtmosphereColor,
		Decay = preset.AtmosphereDecay,
	}):Play()
	setSky(preset.Sky)
end

-- Clima da ilha = o que o place já tem (não sobrescreve o Lighting do mapa).
local overworld: AmbienceConfig.Ambience? = nil

local function snapshot(): AmbienceConfig.Ambience
	local atmosphere = getAtmosphere()
	return {
		ClockTime = Lighting.ClockTime,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
		FogColor = Lighting.FogColor,
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		AtmosphereDensity = atmosphere.Density,
		AtmosphereColor = atmosphere.Color,
		AtmosphereDecay = atmosphere.Decay,
		Sky = nil,
	}
end

local function refresh()
	local inRift = Players.LocalPlayer:GetAttribute("InRift")
	local inside = typeof(inRift) == "number" and inRift > 0
	apply(if inside then AmbienceConfig.VerdantRift else (overworld or AmbienceConfig.Overworld))
end

function AmbienceController:Start()
	for _, child in Lighting:GetChildren() do
		if child:IsA("Sky") then
			table.insert(originalSkies, child)
		end
	end
	overworld = snapshot()
	Players.LocalPlayer:GetAttributeChangedSignal("InRift"):Connect(refresh)
	refresh()
end

return AmbienceController
