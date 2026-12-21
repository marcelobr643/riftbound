--!strict
--[[
	MusicController
	Música em loop (Etapa 23): uma na ilha/hub e outra dentro da dimensão,
	trocando com fade quando o atributo InRift muda. Respeita MusicMuted.
	Ids em SoundConfig.Music (0 = sem música ainda).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Music = require(ReplicatedStorage:WaitForChild("Shared").Config.SoundConfig).Music

local MusicController = {}

local FADE = 1.2
local tracks: { [string]: Sound } = {}

local function getTrack(name: string): Sound?
	local def = Music[name]
	if def == nil or def.Id == 0 then
		return nil
	end
	local sound = tracks[name]
	if sound == nil then
		local s = Instance.new("Sound")
		s.Name = `Music_{name}`
		s.SoundId = `rbxassetid://{def.Id}`
		s.Looped = true
		s.Volume = 0
		s.Parent = SoundService
		tracks[name] = s
		sound = s
	end
	return sound
end

local function refresh()
	local player = Players.LocalPlayer
	local inRift = player:GetAttribute("InRift")
	local wanted = if typeof(inRift) == "number" and inRift > 0 then "Rift" else "Island"
	local muted = player:GetAttribute("MusicMuted") == true
	for name in Music do
		local sound = getTrack(name)
		if sound then
			local target = if not muted and name == wanted then Music[name].Volume else 0
			if target > 0 and not sound.IsPlaying then
				sound:Play()
			end
			local tween = TweenService:Create(sound, TweenInfo.new(FADE), { Volume = target })
			tween:Play()
			if target == 0 then
				tween.Completed:Once(function()
					if sound.Volume == 0 then
						sound:Pause()
					end
				end)
			end
		end
	end
end

function MusicController:Start()
	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal("InRift"):Connect(refresh)
	player:GetAttributeChangedSignal("MusicMuted"):Connect(refresh)
	refresh()
end

return MusicController
