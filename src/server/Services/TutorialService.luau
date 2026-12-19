--!strict
--[[
	TutorialService
	Tutorial guiado dos primeiros minutos (Etapa 13; plano 13 §3, D-033).

	- O passo atual fica salvo em TutorialStep (0 = primeiro passo).
	- A cada meio segundo o servidor confere a condição do passo atual; se já
	  foi cumprida, avança (pode pular vários de uma vez para quem já jogou).
	- O cliente recebe o texto e o alvo da seta (TutorialState).

	Condições (na ordem de TutorialConfig):
		OpenEgg      — abriu pelo menos 1 ovo
		EnterPortal  — está na própria dimensão (ou já tem lutador)
		Collect      — tem 25 Energy ou mais (ou já comprou upgrade / tem lutador)
		ClickRifter  — algum coletor dele está com bônus de clique (ou já tem lutador)
		BuyUpgrade   — Energy Generator nível 1+ (ou já tem lutador)
		FighterEgg   — tem um lutador
		Fight        — um inimigo dele foi derrotado nesta sessão (ou já tem minérios)
		Altar        — tem minérios coletados
		Burst        — já fez um Energy Burst

	API:
		TutorialService:GetStep(player) --> número (1 = primeiro; total+1 = terminado)
		TutorialService:SetStep(player, step) -- testes
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local TutorialConfig = require(Shared.Config.TutorialConfig)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local PlotService = require(Services.PlotService)
local RiftService = require(Services.RiftService)
local CreatureService = require(Services.CreatureService)
local CombatService = require(Services.CombatService)
local ClickBoostService = require(Services.ClickBoostService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

type PlayerData = ProfileTemplate.PlayerData

local TutorialService = {
	LoadOrder = 70,
}

local CHECK_INTERVAL = 0.5
local COLLECT_GOAL = 25

local killedThisSession: { [Player]: boolean } = {}
local lastSent: { [Player]: number } = {}

local function hasFighter(data: PlayerData): boolean
	for _, owned in data.Rifters do
		local def = CreatureConfig[owned.Id]
		if def and def.Role == "Fighter" then
			return true
		end
	end
	return false
end

local function oreTotal(data: PlayerData): number
	local total = 0
	for _, amount in data.Ores :: any do
		total += amount
	end
	return total
end

local function anyCollectorBoosted(player: Player): boolean
	for _, model in CreatureService:GetRifterModels(player) do
		local uid = model:GetAttribute("Uid")
		if model:GetAttribute("Role") == "Collector" and typeof(uid) == "string" then
			if ClickBoostService:GetBoost(uid) > 0 then
				return true
			end
		end
	end
	return false
end

local conditions: { [string]: (Player, PlayerData) -> boolean } = {
	OpenEgg = function(_player, data)
		return data.EggsOpened > 0
	end,
	EnterPortal = function(player, data)
		local index = PlotService:GetPlotIndex(player)
		return hasFighter(data) or (index ~= nil and RiftService:GetRiftIndex(player) == index)
	end,
	Collect = function(_player, data)
		return data.Energy >= COLLECT_GOAL or data.Upgrades.EnergyGenerator > 0 or hasFighter(data)
	end,
	ClickRifter = function(player, data)
		return hasFighter(data) or anyCollectorBoosted(player)
	end,
	BuyUpgrade = function(_player, data)
		return data.Upgrades.EnergyGenerator > 0 or hasFighter(data)
	end,
	FighterEgg = function(_player, data)
		return hasFighter(data)
	end,
	Fight = function(player, data)
		return killedThisSession[player] == true or oreTotal(data) > 0
	end,
	Altar = function(_player, data)
		return oreTotal(data) > 0
	end,
	Burst = function(_player, data)
		return data.Unlocks.EnergyBurst == true
	end,
}

function TutorialService:GetStep(player: Player): number
	local data = PlayerDataService:GetData(player)
	return if data then data.TutorialStep + 1 else 1
end

local function push(player: Player, force: boolean)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	local step = data.TutorialStep + 1
	if not force and lastSent[player] == step then
		return
	end
	lastSent[player] = step
	local entry = TutorialConfig[step]
	Remotes.get("TutorialState"):FireClient(player, {
		step = step,
		total = #TutorialConfig,
		text = entry and entry.Text,
		target = entry and entry.Target,
		done = entry == nil,
	})
end

function TutorialService:SetStep(player: Player, step: number)
	local data = PlayerDataService:GetData(player)
	if data then
		data.TutorialStep = math.clamp(math.floor(step) - 1, 0, #TutorialConfig)
		push(player, true)
	end
end

local function check(player: Player)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	-- Avança enquanto o passo atual já estiver cumprido
	while data.TutorialStep < #TutorialConfig do
		local entry = TutorialConfig[data.TutorialStep + 1]
		local condition = conditions[entry.Id]
		if condition and condition(player, data) then
			data.TutorialStep += 1
		else
			break
		end
	end
	push(player, false)
end

function TutorialService:Start()
	CombatService:OnEnemyKilled(function(owner)
		killedThisSession[owner] = true
	end)
	PlayerDataService:OnLoaded(function(player)
		push(player, true)
	end)
	Players.PlayerRemoving:Connect(function(player)
		killedThisSession[player] = nil
		lastSent[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(CHECK_INTERVAL)
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(check, player)
				if not ok then
					warn(`[TutorialService] erro: {err}`)
				end
			end
		end
	end)
end

return TutorialService
