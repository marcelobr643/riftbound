--!strict
--[[
	ClickBoostService
	Clicar num Rifter acelera ele (D-054, D-058, D-061).

	- +5% por clique, teto +100%. Depois de um tempo sem cliques, o bônus decai.
	- Qualquer jogador pode clicar, inclusive visitantes, desde que esteja na
	  mesma dimensão do Rifter e perto dele.
	- Anti-autoclicker: limite de cliques por segundo para cada jogador.
	- O bônus fica no atributo ClickBoost do modelo (0 a 1), para todos verem.
	- Coletores: multiplica a Energy gerada (modificador do EconomyService).
	  Lutadores: o CombatService usa GetBoost para atacar mais rápido (Etapa 8).

	API:
		ClickBoostService:HandleClick(player, uid) --> (ok: boolean, reason: string?)
		ClickBoostService:GetBoost(uid) --> number (0 a 1)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local ClickConfig = require(Shared.Config.ClickConfig)
local RateLimiter = require(Shared.Modules.RateLimiter)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local CreatureService = require(Services.CreatureService)
local EconomyService = require(Services.EconomyService)
local RiftService = require(Services.RiftService)

local ClickBoostService = {
	LoadOrder = 40,
}

type Boost = { value: number, lastClick: number, shown: number }

local boosts: { [string]: Boost } = {}
local clickLimiter = RateLimiter.new(ClickConfig.ClickBurst, ClickConfig.MaxClicksPerSecond)
RateLimiter.bindPlayerCleanup(clickLimiter)

local function round(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

local function publish(uid: string, boost: Boost?)
	local model = CreatureService:GetRifterModel(uid)
	local value = if boost then round(boost.value) else 0
	if boost then
		boost.shown = value
	end
	if model and model:GetAttribute("ClickBoost") ~= value then
		model:SetAttribute("ClickBoost", value)
	end
end

function ClickBoostService:GetBoost(uid: string): number
	local boost = boosts[uid]
	return if boost then boost.value else 0
end

function ClickBoostService:HandleClick(player: Player, uid: any): (boolean, string?)
	if not clickLimiter:allow(player) then
		return false, "RateLimited"
	end
	if typeof(uid) ~= "string" then
		return false, "BadRequest"
	end
	local model = CreatureService:GetRifterModel(uid)
	if model == nil or model.Parent == nil then
		return false, "UnknownRifter"
	end
	local health = model:GetAttribute("Health")
	if typeof(health) ~= "number" or health <= 0 then
		return false, "Dead"
	end
	if RiftService:GetRiftIndex(player) ~= model:GetAttribute("RiftIndex") then
		return false, "WrongDimension"
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil or (root.Position - model:GetPivot().Position).Magnitude > ClickConfig.MaxDistance then
		return false, "TooFar"
	end

	local boost = boosts[uid]
	if boost == nil then
		boost = { value = 0, lastClick = 0, shown = 0 }
		boosts[uid] = boost
	end
	local current = boost :: Boost
	current.value = math.min(current.value + ClickConfig.BoostPerClick, ClickConfig.MaxBoost)
	current.lastClick = os.clock()
	publish(uid, current)
	return true, nil
end

local function decayStep(dt: number)
	local now = os.clock()
	for uid, boost in boosts do
		if CreatureService:GetRifterModel(uid) == nil then
			boosts[uid] = nil -- Rifter saiu do servidor
		elseif now - boost.lastClick > ClickConfig.HoldTime then
			boost.value -= ClickConfig.DecayPerSecond * dt
			if boost.value <= 0 then
				boosts[uid] = nil
				publish(uid, nil)
			elseif round(boost.value) ~= boost.shown then
				publish(uid, boost)
			end
		end
	end
end

function ClickBoostService:Start()
	EconomyService:AddRateModifier(function(_player, model)
		local uid = model:GetAttribute("Uid")
		return 1 + (if typeof(uid) == "string" then self:GetBoost(uid) else 0)
	end)
	-- Modelos recriados (ex.: ovo novo) voltam a mostrar o bônus atual.
	CreatureService:OnSpawned(function(player)
		for _, model in CreatureService:GetRifterModels(player) do
			local uid = model:GetAttribute("Uid")
			if typeof(uid) == "string" and boosts[uid] then
				publish(uid, boosts[uid])
			end
		end
	end)
	Remotes.get("RifterClick").OnServerEvent:Connect(function(player, uid)
		self:HandleClick(player, uid)
	end)
	task.spawn(function()
		while true do
			local dt = task.wait(ClickConfig.UpdateInterval)
			decayStep(dt)
		end
	end)
end

return ClickBoostService
