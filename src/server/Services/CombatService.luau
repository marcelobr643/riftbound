--!strict
--[[
	CombatService
	Inimigos e combate na dimensão de cada jogador (Etapa 8).

	- Inimigos só surgem depois que o jogador tem o primeiro lutador (D-043), na
	  EnemyArea da dimensão dele. Até MaxEnemies ao mesmo tempo.
	- Inimigos atacam só Rifters (D-062), inclusive coletores (D-055): vão até o
	  Rifter vivo mais perto e batem.
	- Lutadores vão até o inimigo mais perto e atacam. Intervalo de ataque cai
	  com o clique (ClickBoost, D-054) e o dano sobe com o Power Core (D-048).
	- Rifter com vida 0 fica 30 s fora e renasce no lugar dele (D-037). Coletor
	  morto não gera Energy (o EconomyService confere a vida).
	- O jogador pode socar inimigos (D-036): dano base, alcance e cooldown
	  validados no servidor. Vale também para visitantes na mesma dimensão.
	- O combate continua com o jogador fora da dimensão (D-019).

	Atributos para o cliente (efeitos):
		Inimigo: Uid, EnemyId, Health, MaxHealth, RiftIndex, OwnerUserId,
		         AttackAt, Dead, KilledBy (UserId de quem deu o soco final; 0 = Rifter)
		Rifter:  Health, AttackAt, DeadUntil (horário do servidor, GetServerTimeNow)

	API:
		CombatService:IsActive(player) --> boolean (já tem lutador)
		CombatService:HandlePunch(player, enemyUid) --> (ok, reason?)
		CombatService:OnEnemyKilled(callback(owner, def, position, killer: Player?))
		CombatService:GetEnemyCount(player) --> number
		CombatService:DamageRifter(model, amount)
		CombatService:GetEnemyInfo(player) --> { { uid, health, position } } (testes)
		CombatService:ForceSpawn(player) -- surge um inimigo agora, se houver vaga (testes)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local CombatConfig = require(Shared.Config.CombatConfig)
local CreatureConfig = require(Shared.Config.CreatureConfig)
local EnemyConfig = require(Shared.Config.EnemyConfig)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local PlotService = require(Services.PlotService)
local RiftService = require(Services.RiftService)
local CreatureService = require(Services.CreatureService)
local ClickBoostService = require(Services.ClickBoostService)
local UpgradeService = require(Services.UpgradeService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

type EnemyDef = EnemyConfig.EnemyDef

type EnemyState = {
	uid: string,
	def: EnemyDef,
	model: Model,
	owner: Player,
	riftIndex: number,
	health: number,
	lastAttack: number,
}

type RifterState = {
	lastAttack: number,
	deadUntil: number?,
	home: CFrame?,
}

local CombatService = {
	LoadOrder = 45,
}

local enemiesByOwner: { [Player]: { [string]: EnemyState } } = {}
local enemiesByUid: { [string]: EnemyState } = {}
local nextSpawn: { [Player]: number } = {}
local rifterStates: { [string]: RifterState } = {}
local lastPunch: { [Player]: number } = {}
local killedCallbacks: { (Player, EnemyDef, Vector3, Player?) -> () } = {}
local enemyCounter = 0
local random = Random.new()

local function hasFighter(data: ProfileTemplate.PlayerData): boolean
	for _, owned in data.Rifters do
		local def = CreatureConfig[owned.Id]
		if def and def.Role == "Fighter" then
			return true
		end
	end
	return false
end

function CombatService:IsActive(player: Player): boolean
	local data = PlayerDataService:GetData(player)
	return data ~= nil and hasFighter(data)
end

function CombatService:OnEnemyKilled(callback: (Player, EnemyDef, Vector3, Player?) -> ())
	table.insert(killedCallbacks, callback)
end

function CombatService:GetEnemyCount(player: Player): number
	local count = 0
	for _ in enemiesByOwner[player] or {} do
		count += 1
	end
	return count
end

local function getRifterState(uid: string): RifterState
	local state = rifterStates[uid]
	if state == nil then
		state = { lastAttack = 0, deadUntil = nil, home = nil }
		rifterStates[uid] = state
	end
	return state :: RifterState
end

local function isAlive(model: Model): boolean
	local health = model:GetAttribute("Health")
	return typeof(health) == "number" and health > 0
end

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- Anda em linha reta no chão até ficar a `stopAt` studs do alvo. Mantém a altura.
local function moveToward(model: Model, target: Vector3, speed: number, dt: number, stopAt: number)
	local position = model:GetPivot().Position
	local offset = flat(target - position)
	local distance = offset.Magnitude
	if distance <= stopAt or distance < 1e-3 then
		return
	end
	local direction = offset / distance
	local step = math.min(speed * dt, distance - stopAt)
	local newPosition = position + direction * step
	model:PivotTo(CFrame.lookAt(newPosition, newPosition + direction))
end

local function setVisible(model: Model, visible: boolean)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local base = part:GetAttribute("BaseTransparency")
			if base == nil then
				base = part.Transparency
				part:SetAttribute("BaseTransparency", base)
			end
			part.Transparency = if visible then base :: number else math.max(base :: number, 0.75)
		end
	end
end

-- Rifters -------------------------------------------------------------------

local function killRifter(model: Model, state: RifterState)
	state.deadUntil = os.clock() + CombatConfig.RifterRespawnTime
	model:SetAttribute("Health", 0)
	model:SetAttribute("DeadUntil", Workspace:GetServerTimeNow() + CombatConfig.RifterRespawnTime)
	setVisible(model, false)
end

local function reviveRifter(model: Model, state: RifterState)
	state.deadUntil = nil
	model:SetAttribute("Health", model:GetAttribute("MaxHealth"))
	model:SetAttribute("DeadUntil", nil)
	setVisible(model, true)
	if state.home then
		model:PivotTo(state.home)
	end
end

function CombatService:DamageRifter(model: Model, amount: number)
	local uid = model:GetAttribute("Uid")
	if typeof(uid) ~= "string" or not isAlive(model) then
		return
	end
	local health = (model:GetAttribute("Health") :: number) - amount
	if health <= 0 then
		killRifter(model, getRifterState(uid))
	else
		model:SetAttribute("Health", math.floor(health * 10 + 0.5) / 10)
	end
end

-- Inimigos ------------------------------------------------------------------

local function getEnemiesFolder(dimension: Model): Folder
	local folder = dimension:FindFirstChild("Enemies")
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = "Enemies"
		folder.Parent = dimension
	end
	return folder :: Folder
end

local function buildEnemyModel(def: EnemyDef, uid: string): Model
	local model = Instance.new("Model")
	model.Name = uid
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = def.PlaceholderSize
	body.Color = def.PlaceholderColor
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.Parent = model
	model.PrimaryPart = body

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NameTag"
	billboard.Size = UDim2.fromOffset(140, 30)
	billboard.StudsOffset = Vector3.new(0, def.PlaceholderSize.Y / 2 + 2.2, 0)
	billboard.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = def.DisplayName
	label.TextColor3 = Color3.fromRGB(255, 120, 120)
	label.TextStrokeTransparency = 0.2
	label.Parent = billboard
	billboard.Parent = body

	model:SetAttribute("Uid", uid)
	model:SetAttribute("EnemyId", def.Id)
	model:SetAttribute("MaxHealth", def.MaxHealth)
	model:SetAttribute("Health", def.MaxHealth)
	return model
end

local function spawnEnemy(player: Player, index: number)
	local dimension = RiftService:GetDimension(index)
	local area = dimension and dimension:FindFirstChild("EnemyArea") :: BasePart?
	local def = EnemyConfig[CombatConfig.EnemyKind]
	if dimension == nil or area == nil or def == nil then
		return
	end
	enemyCounter += 1
	local uid = `E{enemyCounter}`
	local model = buildEnemyModel(def, uid)
	model:SetAttribute("RiftIndex", index)
	model:SetAttribute("OwnerUserId", player.UserId)
	local margin = 4
	local x = random:NextNumber(-area.Size.X / 2 + margin, area.Size.X / 2 - margin)
	local z = random:NextNumber(-area.Size.Z / 2 + margin, area.Size.Z / 2 - margin)
	local y = area.Position.Y + area.Size.Y / 2 + def.PlaceholderSize.Y / 2
	model:PivotTo(CFrame.new(area.Position.X + x, y, area.Position.Z + z))
	model.Parent = getEnemiesFolder(dimension)

	local state: EnemyState = {
		uid = uid,
		def = def,
		model = model,
		owner = player,
		riftIndex = index,
		health = def.MaxHealth,
		lastAttack = os.clock(),
	}
	enemiesByUid[uid] = state
	local list = enemiesByOwner[player] or {}
	list[uid] = state
	enemiesByOwner[player] = list
end

local function killEnemy(enemy: EnemyState, killer: Player?)
	enemiesByUid[enemy.uid] = nil
	local list = enemiesByOwner[enemy.owner]
	if list then
		list[enemy.uid] = nil
	end
	local position = enemy.model:GetPivot().Position
	enemy.model:SetAttribute("KilledBy", if killer then killer.UserId else 0)
	enemy.model:SetAttribute("Health", 0)
	enemy.model:SetAttribute("Dead", true)
	for _, callback in killedCallbacks do
		task.spawn(callback, enemy.owner, enemy.def, position, killer)
	end
	local model = enemy.model
	task.delay(0.5, function()
		model:Destroy()
	end)
end

local function damageEnemy(enemy: EnemyState, amount: number, killer: Player?)
	if enemiesByUid[enemy.uid] == nil then
		return -- já morreu neste passo
	end
	enemy.health -= amount
	if enemy.health <= 0 then
		killEnemy(enemy, killer)
	else
		enemy.model:SetAttribute("Health", math.floor(enemy.health * 10 + 0.5) / 10)
	end
end

local function despawnEnemies(player: Player)
	for uid, enemy in enemiesByOwner[player] or {} do
		enemiesByUid[uid] = nil
		enemy.model:Destroy()
	end
	enemiesByOwner[player] = nil
	nextSpawn[player] = nil
end

function CombatService:GetEnemyInfo(player: Player): { { uid: string, health: number, position: Vector3 } }
	local result = {}
	for uid, enemy in enemiesByOwner[player] or {} do
		table.insert(result, { uid = uid, health = enemy.health, position = enemy.model:GetPivot().Position })
	end
	return result
end

function CombatService:ForceSpawn(player: Player)
	local index = PlotService:GetPlotIndex(player)
	if index and self:IsActive(player) and self:GetEnemyCount(player) < CombatConfig.MaxEnemies then
		spawnEnemy(player, index)
	end
end

-- Passo da IA ---------------------------------------------------------------

local function nearest<T>(from: Vector3, list: { T }, getPosition: (T) -> Vector3): (T?, number)
	local best: T? = nil
	local bestDistance = math.huge
	for _, item in list do
		local distance = flat(getPosition(item) - from).Magnitude
		if distance < bestDistance then
			best = item
			bestDistance = distance
		end
	end
	return best, bestDistance
end

local function modelPosition(model: Model): Vector3
	return model:GetPivot().Position
end

local function enemyPosition(enemy: EnemyState): Vector3
	return enemy.model:GetPivot().Position
end

local function stepPlayer(player: Player, dt: number, now: number)
	local data = PlayerDataService:GetData(player)
	local index = PlotService:GetPlotIndex(player)
	if data == nil or index == nil then
		return
	end

	-- Rifters: renascimento e listas de vivos
	local alive: { Model } = {}
	local fighters: { Model } = {}
	for _, model in CreatureService:GetRifterModels(player) do
		local uid = model:GetAttribute("Uid")
		if typeof(uid) == "string" and model.Parent then
			local state = getRifterState(uid)
			if state.deadUntil and now >= state.deadUntil then
				reviveRifter(model, state)
			end
			if isAlive(model) then
				table.insert(alive, model)
				if model:GetAttribute("Role") == "Fighter" then
					table.insert(fighters, model)
				end
			end
		end
	end

	-- Surgimento (só com lutador, D-043)
	if not hasFighter(data) then
		if enemiesByOwner[player] then
			despawnEnemies(player)
		end
		return
	end
	if nextSpawn[player] == nil then
		nextSpawn[player] = now + CombatConfig.FirstSpawnDelay
	end
	if CombatService:GetEnemyCount(player) < CombatConfig.MaxEnemies and now >= (nextSpawn[player] :: number) then
		spawnEnemy(player, index)
		nextSpawn[player] = now + CombatConfig.SpawnInterval
	end

	-- Inimigos: vão até o Rifter vivo mais perto e batem (D-062)
	local enemyList: { EnemyState } = {}
	for _, enemy in enemiesByOwner[player] or {} do
		table.insert(enemyList, enemy)
		local target, distance = nearest(enemyPosition(enemy), alive, modelPosition)
		if target then
			if distance > enemy.def.AttackRange then
				moveToward(enemy.model, modelPosition(target), enemy.def.MoveSpeed, dt, enemy.def.AttackRange * 0.8)
			elseif now - enemy.lastAttack >= enemy.def.AttackInterval then
				enemy.lastAttack = now
				enemy.model:SetAttribute("AttackAt", Workspace:GetServerTimeNow())
				CombatService:DamageRifter(target, enemy.def.Damage)
			end
		end
	end

	-- Lutadores: vão até o inimigo mais perto e atacam
	local dimension = RiftService:GetDimension(index)
	local enemyArea = dimension and dimension:FindFirstChild("EnemyArea") :: BasePart?
	local powerMultiplier = UpgradeService:GetEffect(player, "PowerCore")
	for _, model in fighters do
		local uid = model:GetAttribute("Uid") :: string
		local state = getRifterState(uid)
		local def = CreatureConfig[model:GetAttribute("RifterId") :: string]
		if state.home == nil then
			state.home = model:GetPivot()
		end
		local position = modelPosition(model)
		local target, distance = nearest(position, enemyList, enemyPosition)
		if target and enemiesByUid[target.uid] and def then
			local targetPosition = enemyPosition(target)
			local tooFar = enemyArea ~= nil
				and flat(targetPosition - enemyArea.Position).Magnitude
					> CombatConfig.FighterLeash + enemyArea.Size.Magnitude / 2
			if distance > CombatConfig.FighterAttackRange and not tooFar then
				moveToward(
					model,
					targetPosition,
					CombatConfig.FighterMoveSpeed,
					dt,
					CombatConfig.FighterAttackRange * 0.8
				)
			elseif distance <= CombatConfig.FighterAttackRange then
				local interval = def.BaseStats.AttackInterval / (1 + ClickBoostService:GetBoost(uid))
				if now - state.lastAttack >= interval then
					state.lastAttack = now
					model:SetAttribute("AttackAt", Workspace:GetServerTimeNow())
					damageEnemy(target, def.BaseStats.Power * powerMultiplier, nil)
				end
			end
		elseif state.home then
			moveToward(model, state.home.Position, CombatConfig.FighterMoveSpeed, dt, 0.5)
		end
	end
end

-- Soco ----------------------------------------------------------------------

function CombatService:HandlePunch(player: Player, enemyUid: any): (boolean, string?)
	local now = os.clock()
	if now - (lastPunch[player] or 0) < CombatConfig.PunchCooldown then
		return false, "Cooldown"
	end
	if typeof(enemyUid) ~= "string" then
		return false, "BadRequest"
	end
	local enemy = enemiesByUid[enemyUid]
	if enemy == nil then
		return false, "UnknownEnemy"
	end
	if RiftService:GetRiftIndex(player) ~= enemy.riftIndex then
		return false, "WrongDimension"
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil then
		return false, "NoCharacter"
	end
	local distance = (root.Position - enemyPosition(enemy)).Magnitude
	if distance > CombatConfig.PunchRange + CombatConfig.PunchTolerance then
		return false, "TooFar"
	end
	lastPunch[player] = now
	damageEnemy(enemy, CombatConfig.PunchDamage, player)
	return true, nil
end

-- Início --------------------------------------------------------------------

function CombatService:Start()
	-- Modelos recriados (ex.: ovo novo): guarda a posição de casa e mantém quem está morto.
	CreatureService:OnSpawned(function(player)
		local now = os.clock()
		for _, model in CreatureService:GetRifterModels(player) do
			local uid = model:GetAttribute("Uid")
			if typeof(uid) == "string" then
				local state = getRifterState(uid)
				state.home = model:GetPivot()
				if state.deadUntil and state.deadUntil > now then
					model:SetAttribute("Health", 0)
					model:SetAttribute("DeadUntil", Workspace:GetServerTimeNow() + ((state.deadUntil :: number) - now))
					setVisible(model, false)
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		despawnEnemies(player)
		lastPunch[player] = nil
		local data = PlayerDataService:GetData(player)
		if data then
			for _, owned in data.Rifters do
				rifterStates[owned.Uid] = nil
			end
		end
	end)

	Remotes.get("PunchRequest").OnServerEvent:Connect(function(player, enemyUid)
		self:HandlePunch(player, enemyUid)
	end)

	task.spawn(function()
		while true do
			local dt = task.wait(CombatConfig.TickInterval)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(stepPlayer, player, dt, now)
				if not ok then
					warn(`[CombatService] erro no combate de {player.Name}: {err}`)
				end
			end
		end
	end)
end

return CombatService
