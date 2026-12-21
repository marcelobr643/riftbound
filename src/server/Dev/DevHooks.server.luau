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
		"CombatInfo", userId              --> JSON { active, enemies, rifters }
		"SpawnEnemy", userId              --> surge um inimigo agora (se houver vaga)
		"GoToEnemy", userId               --> leva o personagem para perto do 1º inimigo
		"Punch", userId                   --> soca o inimigo mais perto pela mesma validação
		"DamageRifter", userId, rifterId, amount --> tira vida do 1º Rifter da espécie (ex.: "Slimey")
		"GetRewards", userId              --> JSON { storage (altar), ores (coletados) }
		"AddReward", userId, ore, amount  --> põe minério no altar (como um drop)
		"CollectAltar", userId            --> coleta o altar (mesma função do prompt)
		"RollDrops", userId, times        --> sorteia N drops do Rift Mite sem guardar (confere as chances)
		"PreviewHatch", userId, rifterId, rarity, eggId --> só a animação de abertura no cliente
		                                      (não muda o perfil), ex.: "Ember", "Secret", "FighterEgg"
		"SetTutorialStep", userId, step   --> volta/avança o tutorial (1 = primeiro passo)
		"SimulateOffline", userId, seconds --> dá o ganho offline de N segundos (1%), como ao voltar
		"BurstInfo", userId               --> JSON { instability, eventActive, multiplier, buffLeft, eps }
		"AddInstability", userId, amount  --> soma % na barra (100 = começa o Energy Burst)
		"StartBurst", userId              --> começa um Energy Burst agora
		"SetOpenedEgg", userId, eggId, n  --> TESTE: quantas vezes o ovo foi aberto (desfaz aberturas de teste)
		"GrantRifter", userId, rifterId   --> TESTE: põe um Rifter no perfil sem abrir ovo; retorna o uid
		"RemoveRifter", userId, uid       --> TESTE: tira esse Rifter do perfil (desfaz o GrantRifter)
		"LevelInfo", userId               --> JSON { level, xp, xpNext, title, collectorSlots, fighterSlots }
		"AddXP", userId, amount           --> soma XP de conta (pode subir de nível)
		"SetLevel", userId, level         --> muda o nível (XP volta a 0; recoloca Rifters se mudar slots)
		"SurgeInfo", userId               --> JSON { active, progress, multiplier, buffLeft, nextIn, eps }
		"StartSurge", userId              --> começa um Rift Surge agora (precisa das condições normais)
		"GoToSurge", userId               --> põe o personagem no centro do círculo do Rift Surge
		"SubmitBurst", userId, offset     --> espera e toca em perfectAt + offset s
		                                      (0 = Perfect, 0.12 = Good, 0.4 = Miss); { grade, reason }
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
local CombatService = require(Services.CombatService)
local DropService = require(Services.DropService)
local EventService = require(Services.EventService)
local SurgeService = require(Services.SurgeService)
local PlayerLevelService = require(Services.PlayerLevelService)
local OfflineService = require(Services.OfflineService)
local TutorialService = require(Services.TutorialService)
local EnemyConfig = require(game:GetService("ReplicatedStorage").Shared.Config.EnemyConfig)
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
	CombatInfo = function(player)
		local enemies = {}
		for _, info in CombatService:GetEnemyInfo(player) do
			table.insert(enemies, {
				uid = info.uid,
				health = info.health,
				x = math.floor(info.position.X),
				z = math.floor(info.position.Z),
			})
		end
		local rifters = {}
		for _, model in CreatureService:GetRifterModels(player) do
			local pivot = model:GetPivot().Position
			table.insert(rifters, {
				id = model:GetAttribute("RifterId"),
				health = model:GetAttribute("Health"),
				deadUntil = model:GetAttribute("DeadUntil"),
				x = math.floor(pivot.X),
				z = math.floor(pivot.Z),
			})
		end
		return HttpService:JSONEncode({ active = CombatService:IsActive(player), enemies = enemies, rifters = rifters })
	end,
	SpawnEnemy = function(player)
		CombatService:ForceSpawn(player)
		return CombatService:GetEnemyCount(player)
	end,
	GoToEnemy = function(player)
		local character = player.Character
		local index = PlotService:GetPlotIndex(player)
		assert(character and index, "personagem ou ilha não carregados")
		local first = CombatService:GetEnemyInfo(player)[1]
		if first == nil then
			return "sem inimigos"
		end
		RiftService:SendToRift(player, index)
		character:PivotTo(CFrame.new(first.position + Vector3.new(4, 3, 0)))
		return "ok"
	end,
	Punch = function(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		assert(root, "personagem não carregado")
		local best, bestDistance = nil, math.huge
		for _, info in CombatService:GetEnemyInfo(player) do
			local distance = (info.position - root.Position).Magnitude
			if distance < bestDistance then
				best, bestDistance = info, distance
			end
		end
		if best == nil then
			return { ok = false, reason = "NoEnemy" }
		end
		local ok, reason = CombatService:HandlePunch(player, best.uid)
		return { ok = ok, reason = reason, distance = bestDistance }
	end,
	DamageRifter = function(player, rifterId, amount)
		for _, model in CreatureService:GetRifterModels(player) do
			if model:GetAttribute("RifterId") == rifterId then
				CombatService:DamageRifter(model, amount)
				return model:GetAttribute("Health")
			end
		end
		return "não achei"
	end,
	GetRewards = function(player)
		local data = PlayerDataService:GetData(player)
		assert(data, "dados não carregados")
		return HttpService:JSONEncode({ storage = data.RewardStorage, ores = data.Ores })
	end,
	AddReward = function(player, ore, amount)
		assert(typeof(ore) == "string" and typeof(amount) == "number", "ore string, amount número")
		DropService:AddRewards(player, { [ore] = amount })
		return "ok"
	end,
	CollectAltar = function(player)
		return HttpService:JSONEncode(DropService:Collect(player) or {})
	end,
	RollDrops = function(_player, times)
		assert(typeof(times) == "number" and times >= 1, "times deve ser número >= 1")
		local totals: { [string]: number } = {}
		local kills = { withDrop = 0 }
		for _ = 1, times do
			local drops = DropService:Roll(EnemyConfig.RiftMite)
			if next(drops) then
				kills.withDrop += 1
			end
			for ore, amount in drops do
				totals[ore] = (totals[ore] or 0) + amount
			end
		end
		return HttpService:JSONEncode({ times = times, withDrop = kills.withDrop, totals = totals })
	end,
	PreviewHatch = function(player, rifterId, rarity, eggId)
		local RarityConfig = require(game:GetService("ReplicatedStorage").Shared.Config.RarityConfig)
		game:GetService("ReplicatedStorage").Remotes.EggHatched:FireClient(player, {
			eggId = eggId or "FighterEgg",
			rifterId = rifterId,
			rarity = rarity,
			rarityRank = RarityConfig.rank(rarity),
		})
		return "ok"
	end,
	SetTutorialStep = function(player, step)
		assert(typeof(step) == "number", "step deve ser número")
		TutorialService:SetStep(player, step)
		return TutorialService:GetStep(player)
	end,
	SimulateOffline = function(player, seconds)
		assert(typeof(seconds) == "number" and seconds > 0, "seconds deve ser número > 0")
		return OfflineService:Grant(player, seconds, 0)
	end,
	BurstInfo = function(player)
		local info = EventService:GetInfo(player) :: any
		info.eps = EconomyService:GetEnergyPerSecond(player)
		return HttpService:JSONEncode(info)
	end,
	AddInstability = function(player, amount)
		assert(typeof(amount) == "number", "amount deve ser número")
		EventService:AddInstability(player, amount)
		return HttpService:JSONEncode(EventService:GetInfo(player))
	end,
	StartBurst = function(player)
		return EventService:StartBurst(player)
	end,
	SubmitBurst = function(player, offset)
		assert(typeof(offset) == "number", "offset deve ser número")
		local event = EventService:GetActiveEvent(player)
		if event == nil then
			return HttpService:JSONEncode({ reason = "NoEvent" })
		end
		local tapAt = event.perfectAt + offset
		local wait = tapAt - workspace:GetServerTimeNow()
		if wait > 0 then
			task.wait(wait)
		end
		local grade, reason = EventService:Submit(player, event.id, workspace:GetServerTimeNow())
		return HttpService:JSONEncode({ grade = grade, reason = reason, info = EventService:GetInfo(player) })
	end,
	SetOpenedEgg = function(player, eggId, n)
		local data = PlayerDataService:GetData(player)
		assert(data and typeof(eggId) == "string" and typeof(n) == "number", "eggId string, n número")
		local delta = math.floor(n) - (data.OpenedEggs[eggId] or 0)
		data.OpenedEggs[eggId] = if n > 0 then math.floor(n) else nil
		data.EggsOpened = math.max(0, data.EggsOpened + delta)
		EggService:RefreshForPlayer(player)
		return HttpService:JSONEncode(data.OpenedEggs)
	end,
	GrantRifter = function(player, rifterId)
		local data = PlayerDataService:GetData(player)
		assert(data and typeof(rifterId) == "string", "rifterId deve ser string")
		local uid = HttpService:GenerateGUID(false)
		table.insert(data.Rifters, { Uid = uid, Id = rifterId })
		CreatureService:SpawnAll(player)
		return uid
	end,
	RemoveRifter = function(player, uid)
		local data = PlayerDataService:GetData(player)
		assert(data and typeof(uid) == "string", "uid deve ser string")
		for i, owned in data.Rifters do
			if owned.Uid == uid then
				table.remove(data.Rifters, i)
				CreatureService:SpawnAll(player)
				return true
			end
		end
		return false
	end,
	LevelInfo = function(player)
		return HttpService:JSONEncode(PlayerLevelService:GetInfo(player))
	end,
	AddXP = function(player, amount)
		assert(typeof(amount) == "number" and amount > 0, "amount deve ser número > 0")
		PlayerLevelService:AddXP(player, amount, "Dev")
		return HttpService:JSONEncode(PlayerLevelService:GetInfo(player))
	end,
	SetLevel = function(player, level)
		assert(typeof(level) == "number", "level deve ser número")
		PlayerLevelService:SetLevel(player, level)
		return HttpService:JSONEncode(PlayerLevelService:GetInfo(player))
	end,
	SurgeInfo = function(player)
		local info = SurgeService:GetInfo(player) :: any
		info.eps = EconomyService:GetEnergyPerSecond(player)
		info.position = if info.position then tostring(info.position) else nil
		return HttpService:JSONEncode(info)
	end,
	StartSurge = function(player)
		return SurgeService:StartSurge(player, true)
	end,
	GoToSurge = function(player)
		local info = SurgeService:GetInfo(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if info.position == nil or root == nil then
			return false
		end
		root.CFrame = CFrame.new(info.position + Vector3.new(0, 3, 0))
		return true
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
