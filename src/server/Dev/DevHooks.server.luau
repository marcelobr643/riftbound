--!strict
--[[
	DevHooks — ganchos de teste, SÓ no Studio.
	Cria ServerStorage.DevHooks (BindableFunction). Ferramentas de teste (MCP)
	chamam: ServerStorage.DevHooks:Invoke(command, userId, ...).

	Comandos:
		"GetData", userId                 --> JSON do perfil
		"SetEnergy", userId, amount       --> novo saldo
		"TryOpenEgg", userId, eggId       --> { ok, reason }
		"ResetProfile", userId            --> volta o perfil ao template (apaga progresso!)
		"Respawn", userId                 --> recria os Rifters na dimensão

	Em servidores publicados este script não faz nada.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

if not RunService:IsStudio() then
	return
end

local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local EggService = require(Services.EggService)
local CreatureService = require(Services.CreatureService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

local function deepCopy(value: any): any
	if typeof(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, item in value do
		copy[key] = deepCopy(item)
	end
	return copy
end

local commands: { [string]: (Player, ...any) -> any } = {
	GetData = function(player)
		return HttpService:JSONEncode(PlayerDataService:GetData(player))
	end,
	SetEnergy = function(player, amount)
		local data = PlayerDataService:GetData(player)
		assert(data, "dados não carregados")
		assert(typeof(amount) == "number", "amount deve ser número")
		data.Energy = amount
		return data.Energy
	end,
	TryOpenEgg = function(player, eggId)
		local ok, reason = EggService:TryOpen(player, eggId)
		return { ok = ok, reason = reason }
	end,
	ResetProfile = function(player)
		local data = PlayerDataService:GetData(player) :: any
		assert(data, "dados não carregados")
		for key in data do
			data[key] = nil
		end
		for key, value in ProfileTemplate :: any do
			data[key] = deepCopy(value)
		end
		CreatureService:SpawnAll(player)
		EggService:RefreshForPlayer(player)
		return "reset"
	end,
	Respawn = function(player)
		CreatureService:SpawnAll(player)
		return "ok"
	end,
}

local hook = Instance.new("BindableFunction")
hook.Name = "DevHooks"
hook.OnInvoke = function(command: string, userId: number, ...: any)
	local player = Players:GetPlayerByUserId(userId)
	assert(player, `jogador {userId} não está no servidor`)
	local handler = commands[command]
	assert(handler, `comando desconhecido: {command}`)
	return handler(player, ...)
end
hook.Parent = ServerStorage
print("[DevHooks] prontos em ServerStorage.DevHooks (só no Studio)")
