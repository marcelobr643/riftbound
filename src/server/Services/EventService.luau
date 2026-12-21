--!strict
--[[
	EventService
	Barra de instabilidade e Energy Burst (Etapa 10; D-041, D-043, Q-20).

	- A barra só existe com combate ativo (primeiro lutador, D-043) e só enche
	  com o dono dentro da própria dimensão: aos poucos e a cada inimigo derrotado.
	- Cheia: começa um Energy Burst. O servidor manda os horários (relógio do
	  servidor); o cliente mostra o anel e manda o toque com o horário dele.
	- Nota: Perfect / Good / Miss pela distância até o momento certo. A janela
	  cresce com o Stability Core. Resultado: Energy ×3 / ×1.5 / ×1 por 10 s.
	- O primeiro Energy Burst marca Unlocks.EnergyBurst (libera o Stability Core).

	API:
		EventService:GetBurstMultiplier(player) --> número (1 sem buff)
		EventService:AddInstability(player, amount)
		EventService:StartBurst(player) --> boolean (testes)
		EventService:Submit(player, id, t) --> (grade?, reason?)
		EventService:GetInfo(player) --> { instability, eventActive, multiplier, buffLeft }
		EventService:GetActiveEvent(player) --> { id, startAt, perfectAt, endAt, ... }? (testes)
		EventService:OnBurstFinished(callback(player, grade)) -- Perfect | Good | Miss
		EventService:AddBlocker(fn(player) -> boolean) -- outro evento na tela segura o Burst
		  (a barra fica cheia e o Burst começa quando o bloqueio acaba)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BurstConfig = require(Shared.Config.BurstConfig)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local PlotService = require(Services.PlotService)
local RiftService = require(Services.RiftService)
local CombatService = require(Services.CombatService)
local EconomyService = require(Services.EconomyService)
local UpgradeService = require(Services.UpgradeService)

local EventService = {
	LoadOrder = 55,
}

local STEP = 0.2

type ActiveEvent = {
	id: string,
	startAt: number,
	perfectAt: number,
	endAt: number,
	perfectWindow: number,
	goodWindow: number,
}

type State = {
	instability: number,
	event: ActiveEvent?,
	multiplier: number,
	buffEndsAt: number, -- horário do servidor
	lastSent: string,
}

local states: { [Player]: State } = {}
local eventCounter = 0
local blockers: { (Player) -> boolean } = {}
local finishedCallbacks: { (Player, string) -> () } = {}

function EventService:OnBurstFinished(callback: (Player, string) -> ())
	table.insert(finishedCallbacks, callback)
end

function EventService:AddBlocker(blocker: (Player) -> boolean)
	table.insert(blockers, blocker)
end

local function isBlocked(player: Player): boolean
	for _, blocker in blockers do
		if blocker(player) then
			return true
		end
	end
	return false
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function getState(player: Player): State
	local state = states[player]
	if state == nil then
		state = { instability = 0, event = nil, multiplier = 1, buffEndsAt = 0, lastSent = "" }
		states[player] = state
	end
	return state :: State
end

local function isInOwnRift(player: Player): boolean
	local index = PlotService:GetPlotIndex(player)
	return index ~= nil and RiftService:GetRiftIndex(player) == index
end

function EventService:GetBurstMultiplier(player: Player): number
	local state = states[player]
	if state and now() < state.buffEndsAt then
		return state.multiplier
	end
	return 1
end

function EventService:GetInfo(player: Player)
	local state = getState(player)
	return {
		instability = math.floor(state.instability * 10) / 10,
		eventActive = state.event ~= nil,
		multiplier = self:GetBurstMultiplier(player),
		buffLeft = math.max(0, math.floor((state.buffEndsAt - now()) * 10) / 10),
	}
end

function EventService:GetActiveEvent(player: Player): ActiveEvent?
	local state = states[player]
	return state and state.event
end

local function pushState(player: Player, force: boolean)
	local state = getState(player)
	local visible = CombatService:IsActive(player)
	local burst = nil
	if now() < state.buffEndsAt and state.multiplier > 1 then
		burst = { multiplier = state.multiplier, endsAt = state.buffEndsAt }
	end
	local value = math.floor(state.instability)
	local key = `{visible}|{value}|{burst and burst.endsAt or 0}`
	if not force and key == state.lastSent then
		return
	end
	state.lastSent = key
	Remotes.get("InstabilityUpdate"):FireClient(player, { value = value, visible = visible, burst = burst })
end

function EventService:StartBurst(player: Player): boolean
	local state = getState(player)
	if state.event then
		return false
	end
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return false
	end
	eventCounter += 1
	local scale = UpgradeService:GetEffect(player, "StabilityCore") -- 1 + 10% por nível
	local startAt = now() + BurstConfig.StartDelay
	local event: ActiveEvent = {
		id = `B{eventCounter}`,
		startAt = startAt,
		perfectAt = startAt + BurstConfig.RingTime,
		endAt = startAt + BurstConfig.RingTime + BurstConfig.GraceAfter,
		perfectWindow = BurstConfig.PerfectWindow * scale,
		goodWindow = BurstConfig.GoodWindow * scale,
	}
	state.event = event
	Remotes.get("EventStart"):FireClient(player, {
		id = event.id,
		startAt = event.startAt,
		perfectAt = event.perfectAt,
		endAt = event.endAt,
		perfectWindow = event.perfectWindow,
		goodWindow = event.goodWindow,
		first = data.Unlocks.EnergyBurst ~= true,
	})
	return true
end

local function finish(player: Player, state: State, grade: string)
	local event = state.event
	if event == nil then
		return
	end
	state.event = nil
	state.instability = 0
	local multiplier = (BurstConfig.Multipliers :: any)[grade] or 1
	-- Um resultado pior não apaga um buff melhor que ainda está ativo
	local keepActive = now() < state.buffEndsAt and state.multiplier > multiplier
	if not keepActive then
		state.multiplier = multiplier
		state.buffEndsAt = if multiplier > 1 then now() + BurstConfig.BuffDuration else 0
	end

	local data = PlayerDataService:GetData(player)
	if data and not data.Unlocks.EnergyBurst then
		data.Unlocks.EnergyBurst = true -- libera o Stability Core (D-051)
		UpgradeService:PushState(player)
	end
	Remotes.get("EventResult"):FireClient(player, {
		id = event.id,
		grade = grade,
		gradeMultiplier = multiplier, -- o que este Burst deu
		multiplier = if now() < state.buffEndsAt then state.multiplier else 1, -- buff ativo
		endsAt = state.buffEndsAt,
	})
	pushState(player, true)
	EconomyService:PushState(player) -- Energy/s com o buff
	for _, callback in finishedCallbacks do
		task.spawn(callback, player, grade)
	end
end

local function grade(event: ActiveEvent, t: number): string
	local delta = math.abs(t - event.perfectAt)
	if delta <= event.perfectWindow then
		return "Perfect"
	elseif delta <= event.goodWindow then
		return "Good"
	end
	return "Miss"
end

function EventService:Submit(player: Player, id: any, t: any): (string?, string?)
	local state = states[player]
	local event = state and state.event
	if state == nil or event == nil then
		return nil, "NoEvent"
	end
	if id ~= event.id then
		return nil, "WrongEvent"
	end
	local received = now()
	-- Usa o horário do toque do cliente se ele for plausível; senão, a chegada.
	local tapTime = if typeof(t) == "number" and math.abs(t - received) <= BurstConfig.MaxClockSkew then t else received
	if tapTime < event.startAt then
		return nil, "TooEarly"
	end
	local result = grade(event, tapTime)
	finish(player, state :: State, result)
	return result, nil
end

function EventService:AddInstability(player: Player, amount: number)
	local state = getState(player)
	if state.event then
		return
	end
	state.instability = math.clamp(state.instability + amount, 0, BurstConfig.Max)
	if state.instability >= BurstConfig.Max and not isBlocked(player) then
		self:StartBurst(player)
	end
end

local function step(player: Player)
	local state = getState(player)
	local event = state.event
	if event and now() > event.endAt then
		finish(player, state, "Miss") -- não tocou a tempo
	end
	if CombatService:IsActive(player) and isInOwnRift(player) and state.event == nil then
		-- Também começa o Burst que ficou esperando um bloqueio (ex.: Rift Surge) acabar.
		EventService:AddInstability(player, BurstConfig.PassivePerSecond * STEP)
	end
	pushState(player, false)
end

function EventService:Start()
	EconomyService:AddRateModifier(function(player)
		return self:GetBurstMultiplier(player)
	end)
	CombatService:OnEnemyKilled(function(owner)
		if owner.Parent == Players and CombatService:IsActive(owner) and isInOwnRift(owner) then
			self:AddInstability(owner, BurstConfig.KillBonus)
		end
	end)
	PlayerDataService:OnLoaded(function(player)
		pushState(player, true)
	end)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	Remotes.get("EventInteraction").OnServerEvent:Connect(function(player, payload)
		if typeof(payload) == "table" then
			self:Submit(player, payload.id, payload.t)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			for _, player in Players:GetPlayers() do
				if PlayerDataService:GetData(player) then
					local ok, err = pcall(step, player)
					if not ok then
						warn(`[EventService] erro: {err}`)
					end
				end
			end
		end
	end)
end

return EventService
