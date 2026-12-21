--!strict
--[[
	PlayerLevelService
	Nível do jogador (Etapa 18; doc 15, Q-06, Q-07).

	- XP de conta: inimigo derrotado (do dono, mesmo com ele fora), Energy Burst
	  (pela nota) e Rift Surge completo. Valores em LevelConfig.Rewards.
	- Subir de nível pode liberar slots (LevelConfig.slots): aí os Rifters são
	  recolocados na dimensão (CreatureService:SpawnAll).
	- Manda LevelState ao entrar e a cada ganho; no level up vai "gained".

	API:
		PlayerLevelService:AddXP(player, amount, reason?)
		PlayerLevelService:SetLevel(player, level) -- testes
		PlayerLevelService:GetInfo(player) --> { level, xp, xpNext, title, collectorSlots, fighterSlots }?
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local LevelConfig = require(ReplicatedStorage.Shared.Config.LevelConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local CreatureService = require(Services.CreatureService)
local CombatService = require(Services.CombatService)
local EventService = require(Services.EventService)
local SurgeService = require(Services.SurgeService)

local PlayerLevelService = {
	LoadOrder = 58,
}

function PlayerLevelService:GetInfo(player: Player)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return nil
	end
	local level = data.Level or 1
	local collectorSlots, fighterSlots = LevelConfig.slots(level)
	local xpNext = LevelConfig.xpToNext(level)
	return {
		level = level,
		xp = math.floor(data.XP or 0),
		xpNext = if xpNext == math.huge then 0 else xpNext,
		title = LevelConfig.title(level),
		collectorSlots = collectorSlots,
		fighterSlots = fighterSlots,
		nextSlotLevel = LevelConfig.nextSlotLevel(level),
	}
end

local function push(player: Player, gained: number?, newSlots: boolean?)
	local info = PlayerLevelService:GetInfo(player) :: any
	if info == nil then
		return
	end
	info.gained = gained
	info.newSlots = newSlots
	Remotes.get("LevelState"):FireClient(player, info)
end

local function applyLevel(player: Player, oldLevel: number, newLevel: number)
	local c1, f1, g1 = LevelConfig.slots(oldLevel)
	local c2, f2, g2 = LevelConfig.slots(newLevel)
	local newSlots = c2 ~= c1 or f2 ~= f1 or g2 ~= g1
	if newSlots then
		CreatureService:SpawnAll(player)
	end
	push(player, if newLevel > oldLevel then newLevel - oldLevel else nil, newSlots and newLevel > oldLevel)
end

function PlayerLevelService:AddXP(player: Player, amount: number, _reason: string?)
	local data = PlayerDataService:GetData(player)
	if data == nil or amount <= 0 then
		return
	end
	local oldLevel = data.Level or 1
	local level, xp = LevelConfig.addXP(oldLevel, data.XP or 0, amount)
	data.Level = level
	data.XP = xp
	if level ~= oldLevel then
		applyLevel(player, oldLevel, level)
	else
		push(player)
	end
end

function PlayerLevelService:SetLevel(player: Player, level: number)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	local oldLevel = data.Level or 1
	data.Level = math.clamp(math.floor(level), 1, LevelConfig.MaxLevel)
	data.XP = 0
	applyLevel(player, oldLevel, data.Level)
end

local BURST_REWARD: { [string]: number } = {
	Perfect = LevelConfig.Rewards.BurstPerfect,
	Good = LevelConfig.Rewards.BurstGood,
	Miss = LevelConfig.Rewards.BurstMiss,
}

function PlayerLevelService:Start()
	PlayerDataService:OnLoaded(function(player)
		push(player)
	end)
	CombatService:OnEnemyKilled(function(owner)
		if owner.Parent == Players then
			self:AddXP(owner, LevelConfig.Rewards.EnemyKill, "EnemyKill")
		end
	end)
	EventService:OnBurstFinished(function(player, grade)
		self:AddXP(player, BURST_REWARD[grade] or 0, "Burst")
	end)
	SurgeService:OnCompleted(function(player)
		self:AddXP(player, LevelConfig.Rewards.SurgeComplete, "Surge")
	end)
end

return PlayerLevelService
