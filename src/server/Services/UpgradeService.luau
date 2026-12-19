--!strict
--[[
	UpgradeService
	Upgrades globais do 0.1: Energy Generator, Power Core, Stability Core
	(D-018, D-020, D-021, D-048, D-051). Contas em Shared.Modules.UpgradeMath.

	- Liberação aos poucos: Energy Generator desde o começo; Power Core depois do
	  primeiro lutador; Stability Core depois do primeiro Energy Burst (Etapa 10).
	- O botão Upgrades aparece quando o jogador junta 50 Energy pela primeira vez
	  (plano 13 §3, passo 6) e fica salvo em Unlocks.UpgradesMenu.
	- Compra: o servidor confere liberação, nível máximo, Energy e minérios.
	- Energy Generator multiplica a produção (modificador do EconomyService).
	  Power Core e Stability Core são lidos pelo combate e pelo Energy Burst.

	API:
		UpgradeService:TryBuy(player, upgradeId) --> (ok, reason?)
		UpgradeService:GetLevel(player, upgradeId) --> number
		UpgradeService:GetEffect(player, upgradeId) --> número do efeito (ex.: 1.32)
		UpgradeService:IsUnlocked(player, upgradeId) --> boolean
		UpgradeService:PushState(player)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local UpgradeConfig = require(Shared.Config.UpgradeConfig)
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local RateLimiter = require(Shared.Modules.RateLimiter)
local UpgradeMath = require(Shared.Modules.UpgradeMath)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local EconomyService = require(Services.EconomyService)
local EggService = require(Services.EggService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

type PlayerData = ProfileTemplate.PlayerData

local UpgradeService = {
	LoadOrder = 35,
}

local MENU_UNLOCK_ENERGY = 50
local CHECK_INTERVAL = 0.5

local buyLimiter = RateLimiter.new(6, 4)
RateLimiter.bindPlayerCleanup(buyLimiter)
local lastSent: { [Player]: string } = {}

local function getLevel(data: PlayerData, upgradeId: string): number
	return (data.Upgrades :: any)[upgradeId] or 0
end

local function hasFighter(data: PlayerData): boolean
	for _, owned in data.Rifters do
		local def = CreatureConfig[owned.Id]
		if def and def.Role == "Fighter" then
			return true
		end
	end
	return false
end

local function isUnlocked(data: PlayerData, def: UpgradeConfig.UpgradeDef): boolean
	if def.Unlock == "Start" then
		return true
	elseif def.Unlock == "FirstFighter" then
		return hasFighter(data)
	elseif def.Unlock == "EnergyBurst" then
		return data.Unlocks.EnergyBurst == true
	end
	return false
end

function UpgradeService:GetLevel(player: Player, upgradeId: string): number
	local data = PlayerDataService:GetData(player)
	return if data then getLevel(data, upgradeId) else 0
end

function UpgradeService:GetEffect(player: Player, upgradeId: string): number
	local def = UpgradeConfig[upgradeId]
	if def == nil then
		return 1
	end
	return UpgradeMath.getEffect(def, self:GetLevel(player, upgradeId))
end

function UpgradeService:IsUnlocked(player: Player, upgradeId: string): boolean
	local data = PlayerDataService:GetData(player)
	local def = UpgradeConfig[upgradeId]
	return data ~= nil and def ~= nil and isUnlocked(data, def)
end

-- Estado para o cliente: o menu, e nível/liberação de cada upgrade.
local function buildState(data: PlayerData)
	local upgrades = {}
	for _, def in UpgradeMath.sorted() do
		upgrades[def.Id] = { level = getLevel(data, def.Id), unlocked = isUnlocked(data, def) }
	end
	return {
		menu = data.Unlocks.UpgradesMenu == true,
		upgrades = upgrades,
		ores = data.Ores,
	}
end

local function pushState(player: Player, force: boolean)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	local state = buildState(data)
	-- Compara pelo JSON para só mandar quando algo mudou.
	local key = game:GetService("HttpService"):JSONEncode(state)
	if not force and lastSent[player] == key then
		return
	end
	lastSent[player] = key
	Remotes.get("UpgradeState"):FireClient(player, state)
end

function UpgradeService:PushState(player: Player)
	pushState(player, true)
end

local ORE_NAMES = { "Copper", "Iron", "Gold", "Diamond", "Ruby" }

function UpgradeService:TryBuy(player: Player, upgradeId: any): (boolean, string?)
	if not buyLimiter:allow(player) then
		return false, "RateLimited"
	end
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return false, "DataNotLoaded"
	end
	local def = if typeof(upgradeId) == "string" then UpgradeConfig[upgradeId] else nil
	if def == nil then
		return false, "UnknownUpgrade"
	end
	if not isUnlocked(data, def) then
		return false, "Locked"
	end
	local level = getLevel(data, def.Id)
	if level >= def.MaxLevel then
		return false, "MaxLevel"
	end
	local cost = UpgradeMath.getCost(def, level)
	if data.Energy < cost.Energy then
		return false, "NotEnoughEnergy"
	end
	for _, ore in ORE_NAMES do
		local need = cost.Ores[ore]
		if need and ((data.Ores :: any)[ore] or 0) < need then
			return false, `NotEnough{ore}`
		end
	end

	data.Energy -= cost.Energy
	for ore, need in cost.Ores do
		(data.Ores :: any)[ore] -= need
	end
	(data.Upgrades :: any)[def.Id] = level + 1
	EconomyService:PushState(player)
	pushState(player, true)
	return true, nil
end

local FAIL_TEXT: { [string]: string } = {
	NotEnoughEnergy = "Not enough Energy!",
	Locked = "This upgrade is locked.",
	MaxLevel = "Already at max level!",
}

local function onRequest(player: Player, upgradeId: any)
	local ok, reason = UpgradeService:TryBuy(player, upgradeId)
	local def = if typeof(upgradeId) == "string" then UpgradeConfig[upgradeId] else nil
	if ok and def then
		local level = UpgradeService:GetLevel(player, def.Id)
		Remotes.get("Notify"):FireClient(player, {
			text = `{def.DisplayName} Lv {level}! {def.EffectLabel} {UpgradeMath.formatEffect(def, level)}`,
			kind = "success",
		})
	elseif reason and reason ~= "RateLimited" then
		local text = FAIL_TEXT[reason]
		local ore = string.match(reason, "^NotEnough(%a+)$")
		if text == nil and ore then
			text = `Not enough {ore}!`
		end
		if text then
			Remotes.get("Notify"):FireClient(player, { text = text, kind = "error", upgradeId = upgradeId })
		end
	end
end

-- Libera o botão Upgrades na primeira vez que o jogador junta 50 Energy.
local function checkMenuUnlock(player: Player)
	local data = PlayerDataService:GetData(player)
	if data and not data.Unlocks.UpgradesMenu and data.Energy >= MENU_UNLOCK_ENERGY then
		data.Unlocks.UpgradesMenu = true
	end
end

function UpgradeService:Start()
	EconomyService:AddRateModifier(function(player)
		return self:GetEffect(player, "EnergyGenerator")
	end)
	PlayerDataService:OnLoaded(function(player)
		pushState(player, true)
	end)
	EggService:OnHatched(function(player)
		pushState(player, false) -- o primeiro lutador libera o Power Core
	end)
	Players.PlayerRemoving:Connect(function(player)
		lastSent[player] = nil
	end)
	Remotes.get("UpgradeRequest").OnServerEvent:Connect(onRequest)

	task.spawn(function()
		while true do
			task.wait(CHECK_INTERVAL)
			for _, player in Players:GetPlayers() do
				checkMenuUnlock(player)
				pushState(player, false)
			end
		end
	end)
end

-- Evita aviso de variável não usada quando o formatter não é chamado aqui.
local _ = NumberFormatter

return UpgradeService
