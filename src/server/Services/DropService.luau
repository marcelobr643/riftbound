--!strict
--[[
	DropService
	Drops dos inimigos e o altar da ilha (Etapa 9; D-019, D-026, D-041, D-045).

	- Cada inimigo derrotado sorteia minérios (EnemyConfig.Drops). Eles vão para
	  RewardStorage (salvo) do dono da dimensão, mesmo com ele fora (D-019).
	- Cada jogador vê só os próprios drops: o estado vai só para o dono
	  (RewardState) e a billboard do altar é desenhada no cliente dele.
	- Coletar: ProximityPrompt no altar da ilha. Só o dono coleta; os minérios
	  passam de RewardStorage para Ores. Armazenamento sem limite (D-026).

	API:
		DropService:Roll(enemyDef) --> { [ore]: number }
		DropService:AddRewards(player, drops)
		DropService:Collect(player) --> { [ore]: number }? (o que foi coletado)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local EnemyConfig = require(Shared.Config.EnemyConfig)
local OreConfig = require(Shared.Config.OreConfig)
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local PlotService = require(Services.PlotService)
local CombatService = require(Services.CombatService)
local UpgradeService = require(Services.UpgradeService)
local CreatureService = require(Services.CreatureService)

local DropService = {
	LoadOrder = 50,
}

local PROMPT_NAME = "CollectPrompt"
local random = Random.new()

function DropService:Roll(def: EnemyConfig.EnemyDef): { [string]: number }
	local drops: { [string]: number } = {}
	for _, entry in def.Drops do
		if random:NextNumber() < entry.Chance then
			drops[entry.Ore] = (drops[entry.Ore] or 0) + random:NextInteger(entry.Min, entry.Max)
		end
	end
	return drops
end

local function pushState(player: Player)
	local data = PlayerDataService:GetData(player)
	if data then
		Remotes.get("RewardState"):FireClient(player, data.RewardStorage)
	end
end

function DropService:AddRewards(player: Player, drops: { [string]: number })
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	local storage = data.RewardStorage :: any
	for ore, amount in drops do
		if storage[ore] ~= nil then
			storage[ore] += amount
		end
	end
	pushState(player)
end

function DropService:Collect(player: Player): { [string]: number }?
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return nil
	end
	local storage = data.RewardStorage :: any
	local ores = data.Ores :: any
	local collected: { [string]: number } = {}
	local any = false
	for _, ore in OreConfig.Order do
		local amount = storage[ore] or 0
		if amount > 0 then
			ores[ore] = (ores[ore] or 0) + amount
			storage[ore] = 0
			collected[ore] = amount
			any = true
		end
	end
	if not any then
		return nil
	end
	pushState(player)
	UpgradeService:PushState(player) -- os cards usam os minérios
	return collected
end

local function describe(drops: { [string]: number }): string
	local parts = {}
	for _, ore in OreConfig.Order do
		local amount = drops[ore]
		if amount then
			table.insert(parts, `+{NumberFormatter.format(amount)} {ore}`)
		end
	end
	return table.concat(parts, "  ")
end

local function setupAltar(index: number)
	local plot = PlotService:GetPlot(index)
	local altar = plot and plot:FindFirstChild("Altar") :: BasePart?
	if plot == nil or altar == nil or altar:FindFirstChild(PROMPT_NAME) then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = "Collect"
	prompt.ObjectText = "Altar"
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = altar
	prompt.Triggered:Connect(function(player)
		-- Só o dono da ilha coleta (o cliente dos outros nem mostra o prompt)
		if PlotService:GetPlotIndex(player) ~= index then
			return
		end
		local collected = DropService:Collect(player)
		if collected then
			Remotes.get("Notify"):FireClient(player, { text = describe(collected), kind = "success" })
		else
			Remotes.get("Notify"):FireClient(player, { text = "Nothing to collect yet.", kind = "info" })
		end
	end)
end

function DropService:Start()
	for index = 1, 6 do
		setupAltar(index)
	end
	PlayerDataService:OnLoaded(function(player)
		pushState(player)
	end)
	CombatService:OnEnemyKilled(function(owner, def, position)
		if owner.Parent ~= Players then
			return
		end
		local drops = self:Roll(def)
		-- Passiva de sorte (Nyx, Etapa 19): chance de sortear os drops de novo.
		local extra = math.min(CreatureService:GetPassiveTotal(owner, "ExtraDropChance"), 1)
		if extra > 0 and random:NextNumber() < extra then
			for ore, amount in self:Roll(def) do
				drops[ore] = (drops[ore] or 0) + amount
			end
		end
		if next(drops) == nil then
			return
		end
		self:AddRewards(owner, drops)
		local rare = false
		for ore in drops do
			if OreConfig.rank(ore) >= OreConfig.rank(OreConfig.RareFrom) then
				rare = true
			end
		end
		Remotes.get("RewardDrop"):FireClient(owner, { position = position, drops = drops, rare = rare })
	end)
end

return DropService
