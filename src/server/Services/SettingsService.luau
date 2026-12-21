--!strict
--[[
	SettingsService
	Preferências do jogador salvas no perfil (Etapa 23): SfxMuted e MusicMuted.
	Cada valor vira atributo do jogador para o cliente ler na hora.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local RateLimiter = require(ReplicatedStorage.Shared.Modules.RateLimiter)
local PlayerDataService = require(ServerScriptService.Server.Services.PlayerDataService)

local SettingsService = {
	LoadOrder = 5,
}

local TOGGLES: { [string]: boolean } = { SfxMuted = true, MusicMuted = true }
local limiter = RateLimiter.new(5, 5)
RateLimiter.bindPlayerCleanup(limiter)

local function apply(player: Player)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	for name in TOGGLES do
		player:SetAttribute(name, (data.Settings :: any)[name] == true)
	end
end

function SettingsService:Start()
	PlayerDataService:OnLoaded(function(player)
		apply(player)
	end)
	Remotes.get("SettingToggle").OnServerEvent:Connect(function(player, name: any)
		if typeof(name) ~= "string" or not TOGGLES[name] or not limiter:allow(player) then
			return
		end
		local data = PlayerDataService:GetData(player)
		if data == nil then
			return
		end
		local settings = data.Settings :: any
		settings[name] = not (settings[name] == true)
		apply(player)
	end)
	for _, player in Players:GetPlayers() do
		apply(player)
	end
end

return SettingsService
