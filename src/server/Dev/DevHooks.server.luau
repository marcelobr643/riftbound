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
		"GetOrbs", userId                 --> JSON { count, total, pending, energy }
		"Produce", userId, seconds        --> simula N segundos de produção (gera orbes)
		"BuyUpgrade", userId, upgradeId   --> { ok, reason } pela mesma validação do botão Buy
		"SetOre", userId, ore, amount     --> define minérios (ex.: "Copper", 50)
		"SetUpgrade", userId, id, level   --> define o nível de um upgrade (sem custo)
		"SetUnlock", userId, key, bool    --> marca Unlocks (ex.: "EnergyBurst", true)
		"GoToCollectors", userId          --> leva o personagem até o 1º Rifter coletor (testa o ímã)
		"ClickCollector", userId, times   --> N cliques seguidos no 1º coletor, pela mesma validação
		                                      do RifterClick; JSON { ok, reasons, boost, eps }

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
local EconomyService = require(Services.EconomyService)
local ClickBoostService = require(Services.ClickBoostService)
local UpgradeService = require(Services.UpgradeService)
local PlotService = require(Services.PlotService)
local RiftService = require(Services.RiftService)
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
		EconomyService:PushState(player)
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
	GetOrbs = function(player)
		return HttpService:JSONEncode(EconomyService:GetOrbInfo(player))
	end,
	GoToCollectors = function(player)
		local character = player.Character
		local index = PlotService:GetPlotIndex(player)
		assert(character and index, "personagem ou ilha não carregados")
		for _, model in CreatureService:GetRifterModels(player) do
			if model:GetAttribute("Role") == "Collector" then
				RiftService:SendToRift(player, index)
				local pivot = model:GetPivot()
				character:PivotTo(CFrame.new(pivot.Position + Vector3.new(4, 3, 0)))
				return "ok"
			end
		end
		return "sem coletores"
	end,
	ClickCollector = function(player, times)
		assert(typeof(times) == "number" and times >= 1, "times deve ser número >= 1")
		local target: Model? = nil
		for _, model in CreatureService:GetRifterModels(player) do
			if model:GetAttribute("Role") == "Collector" then
				target = model
				break
			end
		end
		assert(target, "sem coletores")
		local uid = target:GetAttribute("Uid") :: string
		local okCount = 0
		local reasons: { [string]: number } = {}
		for _ = 1, times do
			local ok, reason = ClickBoostService:HandleClick(player, uid)
			if ok then
				okCount += 1
			else
				local key = reason or "?"
				reasons[key] = (reasons[key] or 0) + 1
			end
		end
		return HttpService:JSONEncode({
			ok = okCount,
			reasons = reasons,
			boost = ClickBoostService:GetBoost(uid),
			eps = EconomyService:GetEnergyPerSecond(player),
		})
	end,
	BuyUpgrade = function(player, upgradeId)
		local ok, reason = UpgradeService:TryBuy(player, upgradeId)
		return { ok = ok, reason = reason, level = UpgradeService:GetLevel(player, upgradeId) }
	end,
	SetOre = function(player, ore, amount)
		local data = PlayerDataService:GetData(player) :: any
		assert(data and data.Ores[ore] ~= nil, "minério desconhecido")
		assert(typeof(amount) == "number", "amount deve ser número")
		data.Ores[ore] = amount
		UpgradeService:PushState(player)
		return amount
	end,
	SetUpgrade = function(player, upgradeId, level)
		local data = PlayerDataService:GetData(player) :: any
		assert(data and data.Upgrades[upgradeId] ~= nil, "upgrade desconhecido")
		assert(typeof(level) == "number" and level >= 0, "level deve ser número >= 0")
		data.Upgrades[upgradeId] = level
		UpgradeService:PushState(player)
		return level
	end,
	SetUnlock = function(player, key, value)
		local data = PlayerDataService:GetData(player)
		assert(data and typeof(key) == "string", "key deve ser string")
		data.Unlocks[key] = if value == false then nil else true
		UpgradeService:PushState(player)
		return data.Unlocks[key] == true
	end,
	Produce = function(player, seconds)
		assert(typeof(seconds) == "number" and seconds > 0, "seconds deve ser número > 0")
		EconomyService:Produce(player, seconds)
		return HttpService:JSONEncode(EconomyService:GetOrbInfo(player))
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
