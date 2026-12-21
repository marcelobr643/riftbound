--!strict
--[[
	Sfx — toca os sons do SoundConfig no cliente (Etapa 23).

		Sfx.play(name, pitchOffset?) -- pitchOffset soma no PlaybackSpeed (ex.: raridade)

	- Sons com Id 0 não tocam (ainda sem som escolhido).
	- Respeita o atributo "SfxMuted" do jogador (salvo no perfil; botão no canto).
	- Um Sound por nome em SoundService, reaproveitado com PlayOnRemove desligado.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared").Config.SoundConfig).Sfx

local Sfx = {}

local lastPlayed: { [string]: number } = {}
local random = Random.new()
local folder: Folder? = nil

local function getFolder(): Folder
	if folder and folder.Parent then
		return folder
	end
	local f = Instance.new("Folder")
	f.Name = "RiftboundSfx"
	f.Parent = SoundService
	folder = f
	return f
end

function Sfx.isMuted(): boolean
	return Players.LocalPlayer:GetAttribute("SfxMuted") == true
end

function Sfx.play(name: string, pitchOffset: number?)
	local def = SoundConfig[name]
	if def == nil or def.Id == 0 or Sfx.isMuted() then
		return
	end
	local now = os.clock()
	if def.Cooldown and now - (lastPlayed[name] or 0) < def.Cooldown then
		return
	end
	lastPlayed[name] = now
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = `rbxassetid://{def.Id}`
	sound.Volume = def.Volume
	local spread = def.Pitch or 0
	sound.PlaybackSpeed = 1 + (pitchOffset or 0) + random:NextNumber(-spread, spread)
	sound.Parent = getFolder()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	task.delay(10, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

return Sfx
