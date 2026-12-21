--!strict
--[[
	EconomyService
	Energy dos Rifters coletores → orbes → saldo do jogador.
	(D-024, D-028, D-034, D-044, D-047)

	- A cada tick, cada coletor vivo gera Energy (status base × modificadores).
	  Ela vai para PendingEnergy (salva) e vira um orbe em volta do Rifter.
	- Até 150 orbes por jogador; depois o valor soma nos orbes existentes.
	- Os orbes só existem no cliente do dono (OrbSpawn/OrbUpdate/OrbClear).
	- O cliente pede a coleta com os ids (CollectOrbs). O servidor confere se o
	  orbe existe, se o jogador está perto e o limite de pedidos.
	- Produz mesmo com o jogador fora da dimensão (Q-05).

	API:
		EconomyService:GetRifterRate(player, model) --> Energy/s de um Rifter
		EconomyService:GetEnergyPerSecond(player) --> soma dos coletores vivos
		EconomyService:AddRateModifier(fn(player, model, def) -> multiplicador)
		EconomyService:Produce(player, seconds) -- gera a produção (tick e testes)
		EconomyService:GetOrbInfo(player) --> { count, total, pending, energy }?
		EconomyService:PushState(player) -- manda o saldo ao cliente agora
		EconomyService:NearestOrb(player, position) --> Vector3? (carregadores, D-075)
		EconomyService:TakeOrbs(player, uid, position, radius, max) --> número pego
		EconomyService:GetCarried(player, uid) --> (quantidade, valor)
		EconomyService:Deliver(player, uid) --> valor entregue ao saldo
		  Orbes carregados continuam em PendingEnergy até a entrega; se os Rifters
		  forem recriados, o que estava carregado volta como orbes (reconcile).
		EconomyService:AddPending(player, amount) -- soma Energy pendente e cria os orbes (ex.: offline)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local RateLimiter = require(Shared.Modules.RateLimiter)
local Remotes = require(Shared.Remotes)
local Server = ServerScriptService.Server
local OrbLedger = require(Server.Modules.OrbLedger)
local PlayerDataService = require(Server.Services.PlayerDataService)
local CreatureService = require(Server.Services.CreatureService)

type RateModifier = (Player, Model, CreatureConfig.CreatureDef) -> number
type OrbPayload = { id: number, value: number, position: Vector3, from: Vector3? }

local EconomyService = {
	LoadOrder = 30,
}

-- Folga ao comparar PendingEnergy com a soma dos orbes (erro de ponto flutuante).
local EPSILON = 0.01

-- Saldo com no máximo 2 casas, para não mostrar erro de ponto flutuante.
local function roundEnergy(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

local random = Random.new()
local ledgers: { [Player]: OrbLedger.OrbLedger } = {}
type Carry = { count: number, value: number }
local carried: { [Player]: { [string]: Carry } } = {}

local function carriedTotal(player: Player): number
	local sum = 0
	for _, carry in carried[player] or {} do
		sum += carry.value
	end
	return sum
end
local lastState: { [Player]: { Energy: number, EnergyPerSecond: number } } = {}
local rateModifiers: { RateModifier } = {}
-- Rajada de 20 pedidos, 10 por segundo (o cliente manda no máximo ~7/s).
local collectLimiter = RateLimiter.new(20, 10)
RateLimiter.bindPlayerCleanup(collectLimiter)

local function getDefinition(model: Model): CreatureConfig.CreatureDef?
	local rifterId = model:GetAttribute("RifterId")
	if typeof(rifterId) ~= "string" then
		return nil
	end
	return CreatureConfig[rifterId]
end

local function isWorkingCollector(model: Model): boolean
	if model:GetAttribute("Role") ~= "Collector" then
		return false
	end
	local health = model:GetAttribute("Health")
	return typeof(health) == "number" and health > 0
end

local function getCollectors(player: Player): { Model }
	local result = {}
	for _, model in CreatureService:GetRifterModels(player) do
		if model.Parent and isWorkingCollector(model) then
			table.insert(result, model)
		end
	end
	return result
end

function EconomyService:AddRateModifier(modifier: RateModifier)
	table.insert(rateModifiers, modifier)
end

function EconomyService:GetRifterRate(player: Player, model: Model): number
	local def = getDefinition(model)
	if def == nil then
		return 0
	end
	local rate = def.BaseStats.Energy
	for _, modifier in rateModifiers do
		rate *= modifier(player, model, def)
	end
	return rate
end

function EconomyService:GetEnergyPerSecond(player: Player): number
	local total = 0
	for _, model in getCollectors(player) do
		total += self:GetRifterRate(player, model)
	end
	return total
end

-- Base do Rifter. O modelo importado tem uma RootPart invisível bem maior que a
-- malha, então GetBoundingBox fica baixo demais; usa o pivô e a HalfHeight.
local function rifterBase(model: Model): (Vector3, number)
	local pivot = model:GetPivot().Position
	local halfHeight = model:GetAttribute("HalfHeight")
	if typeof(halfHeight) == "number" then
		return pivot, pivot.Y - halfHeight
	end
	local cframe, size = model:GetBoundingBox()
	return cframe.Position, cframe.Position.Y - size.Y / 2
end

-- Altura do chão em (x, z): raio para baixo que só acerta peças com colisão
-- (Rifters, inimigos e áreas não colidem) e ignora os personagens.
local function orbGroundY(x: number, z: number, fromY: number, fallback: number): number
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
	local hit = Workspace:Raycast(Vector3.new(x, fromY + 8, z), Vector3.new(0, -40, 0), params)
	return if hit then hit.Position.Y else fallback
end

-- Ponto aleatório no chão em volta do Rifter. Retorna (posição do orbe, centro do Rifter).
-- O raio cresce com a quantidade de orbes, para 150 não ficarem amontoados.
local function orbPosition(model: Model, orbCount: number): (Vector3, Vector3)
	local fill = math.clamp(orbCount / EconomyConfig.MaxVisibleOrbs, 0, 1)
	local maxRadius = EconomyConfig.OrbSpawnRadiusMax + EconomyConfig.OrbSpawnRadiusGrowth * fill
	local center, baseY = rifterBase(model)
	local angle = random:NextNumber(0, math.pi * 2)
	local radius = random:NextNumber(EconomyConfig.OrbSpawnRadiusMin, maxRadius)
	local x = center.X + math.cos(angle) * radius
	local z = center.Z + math.sin(angle) * radius
	local position = Vector3.new(x, orbGroundY(x, z, baseY, baseY) + EconomyConfig.OrbHeight, z)
	return position, center
end

local function toPayload(orb: OrbLedger.Orb, from: Vector3?): OrbPayload
	return { id = orb.id, value = orb.value, position = orb.position :: Vector3, from = from }
end

-- Junta orbes novos e somados e manda ao cliente em no máximo 2 eventos.
type Batch = { spawned: { OrbPayload }, merged: { [number]: number } }

local function newBatch(): Batch
	return { spawned = {}, merged = {} }
end

local function addToLedger(batch: Batch, ledger: OrbLedger.OrbLedger, value: number, model: Model)
	local uid = model:GetAttribute("Uid")
	local position, center = orbPosition(model, ledger:count())
	local orb, isNew = ledger:add(value, if typeof(uid) == "string" then uid else model.Name, position)
	if isNew then
		table.insert(batch.spawned, toPayload(orb, center))
	else
		batch.merged[orb.id] = orb.value
	end
end

local function flush(player: Player, batch: Batch, instant: boolean)
	-- Um orbe novo que também recebeu soma já vai com o valor final.
	local spawnedIds = {}
	for _, payload in batch.spawned do
		spawnedIds[payload.id] = true
		local merged = batch.merged[payload.id]
		if merged then
			payload.value = merged
		end
	end
	if #batch.spawned > 0 then
		Remotes.get("OrbSpawn"):FireClient(player, { orbs = batch.spawned, instant = instant })
	end
	local updates = {}
	for id, value in batch.merged do
		if not spawnedIds[id] then
			table.insert(updates, { id = id, value = value })
		end
	end
	if #updates > 0 then
		Remotes.get("OrbUpdate"):FireClient(player, updates)
	end
end

function EconomyService:Produce(player: Player, seconds: number)
	local data = PlayerDataService:GetData(player)
	local ledger = ledgers[player]
	if data == nil or ledger == nil or seconds <= 0 then
		return
	end
	-- Um orbe por tick de cada coletor (em testes com muitos segundos, até o limite de orbes).
	local steps = math.clamp(math.floor(seconds / EconomyConfig.TickInterval), 1, EconomyConfig.MaxVisibleOrbs)
	local batch = newBatch()
	for _, model in getCollectors(player) do
		local amount = self:GetRifterRate(player, model) * seconds
		if amount > 0 then
			data.PendingEnergy += amount
			model:SetAttribute("ProducedAt", Workspace:GetServerTimeNow()) -- animação Collect no cliente
			for _ = 1, steps do
				addToLedger(batch, ledger, amount / steps, model)
			end
		end
	end
	flush(player, batch, false)
end

-- Deixa os orbes iguais à PendingEnergy salva: recria orbes ao entrar e limpa
-- se o perfil foi zerado (ex.: DevHooks ResetProfile).
local function reconcile(player: Player)
	local data = PlayerDataService:GetData(player)
	local ledger = ledgers[player]
	if data == nil or ledger == nil then
		return
	end
	local total = ledger:total() + carriedTotal(player)
	if total > data.PendingEnergy + EPSILON then
		carried[player] = nil
		ledger:clear()
		Remotes.get("OrbClear"):FireClient(player)
		total = 0
	end
	local missing = data.PendingEnergy - total
	if missing <= EPSILON then
		return
	end
	local collectors = getCollectors(player)
	if #collectors == 0 then
		return -- tenta de novo quando os Rifters aparecerem (OnSpawned)
	end
	local free = EconomyConfig.MaxVisibleOrbs - ledger:count()
	local count = math.max(math.min(EconomyConfig.RestoreOrbCount, free), 1)
	local batch = newBatch()
	for index = 1, count do
		addToLedger(batch, ledger, missing / count, collectors[(index - 1) % #collectors + 1])
	end
	flush(player, batch, true)
end

function EconomyService:NearestOrb(player: Player, position: Vector3): Vector3?
	local ledger = ledgers[player]
	if ledger == nil then
		return nil
	end
	local best: Vector3? = nil
	local bestDistance = math.huge
	for _, orb in ledger:list() do
		local orbPosition = orb.position :: Vector3
		local distance = (orbPosition - position).Magnitude
		if distance < bestDistance then
			best, bestDistance = orbPosition, distance
		end
	end
	return best
end

function EconomyService:TakeOrbs(player: Player, uid: string, position: Vector3, radius: number, max: number): number
	local ledger = ledgers[player]
	if ledger == nil or max <= 0 then
		return 0
	end
	local near = {}
	for _, orb in ledger:list() do
		local distance = ((orb.position :: Vector3) - position).Magnitude
		if distance <= radius then
			table.insert(near, { orb = orb, distance = distance })
		end
	end
	table.sort(near, function(a, b)
		return a.distance < b.distance
	end)
	local byPlayer = carried[player] or {}
	carried[player] = byPlayer
	local carry = byPlayer[uid] or { count = 0, value = 0 }
	byPlayer[uid] = carry
	local ids = {}
	for index = 1, math.min(#near, max) do
		local orb = near[index].orb
		if ledger:take(orb.id) then
			carry.count += 1
			carry.value += orb.value
			table.insert(ids, orb.id)
		end
	end
	if #ids > 0 then
		Remotes.get("OrbTaken"):FireClient(player, { ids = ids, uid = uid })
	end
	return #ids
end

function EconomyService:GetCarried(player: Player, uid: string): (number, number)
	local carry = carried[player] and carried[player][uid]
	if carry == nil then
		return 0, 0
	end
	return carry.count, carry.value
end

function EconomyService:Deliver(player: Player, uid: string): number
	local data = PlayerDataService:GetData(player)
	local byPlayer = carried[player]
	local carry = byPlayer and byPlayer[uid]
	if data == nil or byPlayer == nil or carry == nil or carry.value <= 0 then
		return 0
	end
	byPlayer[uid] = nil
	data.Energy = roundEnergy(data.Energy + carry.value)
	data.PendingEnergy = math.max(data.PendingEnergy - carry.value, 0)
	EconomyService:PushState(player)
	return carry.value
end

function EconomyService:AddPending(player: Player, amount: number)
	local data = PlayerDataService:GetData(player)
	if data == nil or amount <= 0 then
		return
	end
	data.PendingEnergy += amount
	reconcile(player)
end

function EconomyService:GetOrbInfo(player: Player): { count: number, total: number, pending: number, energy: number }?
	local data = PlayerDataService:GetData(player)
	local ledger = ledgers[player]
	if data == nil or ledger == nil then
		return nil
	end
	return {
		count = ledger:count(),
		total = roundEnergy(ledger:total()),
		pending = roundEnergy(data.PendingEnergy),
		energy = data.Energy,
	}
end

local function pushState(player: Player, force: boolean)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return
	end
	local eps = EconomyService:GetEnergyPerSecond(player)
	local last = lastState[player]
	if not force and last and last.Energy == data.Energy and last.EnergyPerSecond == eps then
		return
	end
	lastState[player] = { Energy = data.Energy, EnergyPerSecond = eps }
	Remotes.get("StateUpdate"):FireClient(player, { Energy = data.Energy, EnergyPerSecond = eps })
end

function EconomyService:PushState(player: Player)
	pushState(player, true)
end

local function onCollect(player: Player, ids: any)
	if not collectLimiter:allow(player) then
		return
	end
	if typeof(ids) ~= "table" then
		return
	end
	local data = PlayerDataService:GetData(player)
	local ledger = ledgers[player]
	if data == nil or ledger == nil then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local maxDistance = EconomyConfig.MagnetRadius + EconomyConfig.CollectTolerance

	local gained = 0
	local rejected: { OrbPayload } = {}
	for index = 1, math.min(#ids, EconomyConfig.MaxCollectPerRequest) do
		local id = ids[index]
		local orb = if typeof(id) == "number" then ledger:get(id) else nil
		if orb then
			if root and ((orb.position :: Vector3) - root.Position).Magnitude <= maxDistance then
				ledger:take(orb.id)
				gained += orb.value
			else
				-- Longe demais: o cliente já apagou o orbe, então mostra de novo.
				table.insert(rejected, toPayload(orb, nil))
			end
		end
	end

	if gained > 0 then
		data.Energy = roundEnergy(data.Energy + gained)
		data.PendingEnergy = math.max(data.PendingEnergy - gained, 0)
		pushState(player, true)
	end
	if #rejected > 0 then
		Remotes.get("OrbSpawn"):FireClient(player, { orbs = rejected, instant = true })
	end
end

local function setupPlayer(player: Player)
	if ledgers[player] then
		return
	end
	ledgers[player] = OrbLedger.new(EconomyConfig.MaxVisibleOrbs)
	local data = PlayerDataService:GetData(player)
	if data then
		data.Energy = roundEnergy(data.Energy) -- limpa erro de ponto flutuante de saves antigos
	end
	reconcile(player)
	pushState(player, true)
end

function EconomyService:Start()
	-- Passiva de equipe (Solarius, Etapa 19): +X% em todos os coletores do dono.
	self:AddRateModifier(function(player)
		return 1 + CreatureService:GetPassiveTotal(player, "TeamEnergyBonus")
	end)
	PlayerDataService:OnLoaded(setupPlayer)
	CreatureService:OnSpawned(function(player)
		if ledgers[player] == nil then
			setupPlayer(player)
		else
			-- Rifters recriados: o que os carregadores levavam volta a ser orbe.
			carried[player] = nil
			reconcile(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		ledgers[player] = nil
		lastState[player] = nil
		carried[player] = nil
	end)
	Remotes.get("CollectOrbs").OnServerEvent:Connect(onCollect)

	-- Produção
	task.spawn(function()
		while true do
			task.wait(EconomyConfig.TickInterval)
			for player in ledgers do
				local ok, err = pcall(self.Produce, self, player, EconomyConfig.TickInterval)
				if not ok then
					warn(`[EconomyService] erro na produção de {player.Name}: {err}`)
				end
			end
		end
	end)

	-- Saldo no cliente (pega também gastos de outros Services, como ovos)
	task.spawn(function()
		while true do
			task.wait(EconomyConfig.StateSyncInterval)
			for player in ledgers do
				pushState(player, false)
			end
		end
	end)
end

return EconomyService
