--!strict
--[[
	SurgeService
	Rift Surge (Etapa 17; doc 15): segundo evento ativo do Dimensional Overload.

	- De tempos em tempos um círculo aparece no chão perto dos coletores, na
	  dimensão do dono. O servidor guarda o centro; o cliente só desenha.
	- O servidor mede se o personagem está dentro. HoldTime segundos dentro
	  (fora, o progresso cai devagar) completam o Surge: Energy ×2 por 20 s.
	- Ignorar não penaliza: o círculo some sozinho (D: evento expira sem penalidade).
	- Só depois do primeiro Energy Burst, com coletor, com o dono na própria
	  dimensão e sem Energy Burst na tela (os dois eventos não se sobrepõem).

	API:
		SurgeService:GetMultiplier(player) --> número (1 sem buff)
		SurgeService:StartSurge(player, force?) --> boolean
		SurgeService:OnCompleted(callback(player))
		SurgeService:GetInfo(player) --> { active, progress, multiplier, buffLeft, nextIn, position? }
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local SurgeConfig = require(ReplicatedStorage.Shared.Config.SurgeConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local PlotService = require(Services.PlotService)
local RiftService = require(Services.RiftService)
local CreatureService = require(Services.CreatureService)
local EconomyService = require(Services.EconomyService)
local EventService = require(Services.EventService)

local SurgeService = {
	LoadOrder = 56,
}

local STEP = 0.2

type Surge = {
	id: string,
	position: Vector3,
	endsAt: number,
	progress: number, -- segundos dentro do círculo
	lastSent: number,
}

type State = {
	surge: Surge?,
	nextAt: number?, -- horário do servidor do próximo Surge (nil = ainda não disponível)
	multiplier: number,
	buffEndsAt: number,
}

local states: { [Player]: State } = {}
local random = Random.new()
local completedCallbacks: { (Player) -> () } = {}

function SurgeService:OnCompleted(callback: (Player) -> ())
	table.insert(completedCallbacks, callback)
end
local counter = 0

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function getState(player: Player): State
	local state = states[player]
	if state == nil then
		state = { surge = nil, nextAt = nil, multiplier = 1, buffEndsAt = 0 }
		states[player] = state
	end
	return state :: State
end

local function ownDimension(player: Player): Model?
	local index = PlotService:GetPlotIndex(player)
	if index == nil or RiftService:GetRiftIndex(player) ~= index then
		return nil
	end
	return RiftService:GetDimension(index)
end

local function hasCollector(player: Player): boolean
	for _, model in CreatureService:GetRifterModels(player) do
		if model:GetAttribute("Role") == "Collector" then
			return true
		end
	end
	return false
end

-- Pode aparecer um Surge agora? (sem contar o horário)
local function eligible(player: Player): boolean
	local data = PlayerDataService:GetData(player)
	return data ~= nil
		and data.Unlocks.EnergyBurst == true
		and ownDimension(player) ~= nil
		and hasCollector(player)
		and EventService:GetActiveEvent(player) == nil
end

local function groundY(x: number, z: number, fromY: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(Vector3.new(x, fromY + 10, z), Vector3.new(0, -50, 0), params)
	return if hit then hit.Position.Y else fromY
end

local function pickPosition(dimension: Model): Vector3?
	local area = dimension:FindFirstChild("RifterArea")
	if area == nil or not area:IsA("BasePart") then
		return nil
	end
	local angle = random:NextNumber(0, math.pi * 2)
	local distance = random:NextNumber(SurgeConfig.DistanceMin, SurgeConfig.DistanceMax)
	local x = area.Position.X + math.cos(angle) * distance
	local z = area.Position.Z + math.sin(angle) * distance
	local baseY = area.Position.Y - area.Size.Y / 2
	return Vector3.new(x, groundY(x, z, baseY), z)
end

local function scheduleNext(state: State, delay: number?)
	state.nextAt = now() + (delay or random:NextNumber(SurgeConfig.IntervalMin, SurgeConfig.IntervalMax))
end

function SurgeService:GetMultiplier(player: Player): number
	local state = states[player]
	if state and now() < state.buffEndsAt then
		return state.multiplier
	end
	return 1
end

function SurgeService:GetInfo(player: Player)
	local state = getState(player)
	local surge = state.surge
	return {
		active = surge ~= nil,
		progress = if surge then math.floor(surge.progress / SurgeConfig.HoldTime * 100) / 100 else 0,
		multiplier = self:GetMultiplier(player),
		buffLeft = math.max(0, math.floor((state.buffEndsAt - now()) * 10) / 10),
		nextIn = if state.nextAt then math.max(0, math.floor(state.nextAt - now())) else nil,
		position = if surge then surge.position else nil,
	}
end

-- force = true ignora o horário (testes); as outras condições continuam valendo.
function SurgeService:StartSurge(player: Player, force: boolean?): boolean
	local state = getState(player)
	if state.surge or not eligible(player) then
		return false
	end
	if not force and (state.nextAt == nil or now() < state.nextAt) then
		return false
	end
	local dimension = ownDimension(player)
	local position = dimension and pickPosition(dimension)
	if position == nil then
		return false
	end
	local data = PlayerDataService:GetData(player)
	counter += 1
	local surge: Surge = {
		id = `S{counter}`,
		position = position,
		endsAt = now() + SurgeConfig.Lifetime,
		progress = 0,
		lastSent = 0,
	}
	state.surge = surge
	state.nextAt = nil
	Remotes.get("SurgeStart"):FireClient(player, {
		id = surge.id,
		position = position,
		radius = SurgeConfig.Radius,
		holdTime = SurgeConfig.HoldTime,
		endsAt = surge.endsAt,
		first = data ~= nil and data.Unlocks.RiftSurge ~= true,
	})
	return true
end

local function finish(player: Player, state: State, result: "Complete" | "Expired")
	local surge = state.surge
	if surge == nil then
		return
	end
	state.surge = nil
	scheduleNext(state)
	if result == "Complete" then
		state.multiplier = SurgeConfig.Multiplier
		state.buffEndsAt = now() + SurgeConfig.BuffDuration
		local data = PlayerDataService:GetData(player)
		if data then
			data.Unlocks.RiftSurge = true
		end
	end
	Remotes.get("SurgeEnd"):FireClient(player, {
		id = surge.id,
		result = result,
		multiplier = SurgeService:GetMultiplier(player),
		endsAt = state.buffEndsAt,
	})
	EconomyService:PushState(player) -- Energy/s com o buff
	if result == "Complete" then
		for _, callback in completedCallbacks do
			task.spawn(callback, player)
		end
	end
end

local function isInside(player: Player, surge: Surge): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil then
		return false
	end
	local offset = root.Position - surge.position
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= SurgeConfig.Radius
		and math.abs(offset.Y) <= SurgeConfig.MaxHeight
end

local function step(player: Player)
	local state = getState(player)
	local surge = state.surge
	if surge then
		if ownDimension(player) ~= nil and isInside(player, surge) then
			surge.progress += STEP
		else
			surge.progress = math.max(0, surge.progress - SurgeConfig.DecayPerSecond * STEP)
		end
		local progress = math.clamp(surge.progress / SurgeConfig.HoldTime, 0, 1)
		if progress >= 1 then
			finish(player, state, "Complete")
		elseif now() > surge.endsAt then
			finish(player, state, "Expired")
		elseif math.abs(progress - surge.lastSent) >= 0.05 or (progress == 0 and surge.lastSent ~= 0) then
			surge.lastSent = progress
			Remotes.get("SurgeProgress"):FireClient(player, { id = surge.id, progress = progress })
		end
		return
	end
	if not eligible(player) then
		-- Fora da dimensão (ou ainda bloqueado): ao voltar, espera um pouco.
		if state.nextAt and state.nextAt < now() + SurgeConfig.ReturnDelay then
			state.nextAt = now() + SurgeConfig.ReturnDelay
		end
		return
	end
	if state.nextAt == nil then
		scheduleNext(state, SurgeConfig.FirstDelay)
	elseif now() >= state.nextAt then
		SurgeService:StartSurge(player)
	end
end

function SurgeService:Start()
	-- Com o círculo no chão, o Energy Burst espera (os dois não se sobrepõem).
	EventService:AddBlocker(function(player)
		local state = states[player]
		return state ~= nil and state.surge ~= nil
	end)
	EconomyService:AddRateModifier(function(player)
		return self:GetMultiplier(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			for _, player in Players:GetPlayers() do
				if PlayerDataService:GetData(player) then
					local ok, err = pcall(step, player)
					if not ok then
						warn(`[SurgeService] erro: {err}`)
					end
				end
			end
		end
	end)
end

return SurgeService
