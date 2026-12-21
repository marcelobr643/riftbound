--!strict
--[[
	CreatureService
	Coloca os Rifters do jogador na dimensão dele (D-044: Rifters ficam só nas
	dimensões). Usa o modelo final (RifterArt) quando existe no place; senão, placeholder.

	Onde ficam: Workspace.Dimensions.VerdantRift_N.Rifters.<Uid>
	Atributos de cada modelo: Uid, RifterId, OwnerUserId, RiftIndex, Role, Health, MaxHealth.
	Coletores e carregadores ficam na RifterArea; lutadores na borda da EnemyArea.
	Slots (Etapa 18): o nível do jogador limita quantos de cada função ficam na
	dimensão (LevelConfig.slots). Os de raridade maior entram primeiro; os outros
	descansam (aparecem na HUD Rifters com active = false).

	API:
		CreatureService:GetRifterModels(player) --> { Model }
		CreatureService:GetRifterModel(uid) --> Model?
		CreatureService:GetDefinition(rifterId) --> CreatureDef?
		CreatureService:GetPassiveTotal(player, key) --> soma da passiva nos Rifters com slot
		CreatureService:OnSpawned(callback(player)) -- depois que os modelos são (re)criados
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local CreatureConfig = require(ReplicatedStorage.Shared.Config.CreatureConfig)
local LevelConfig = require(ReplicatedStorage.Shared.Config.LevelConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local RarityConfig = require(ReplicatedStorage.Shared.Config.RarityConfig)
local RifterArt = require(ReplicatedStorage.Shared.Modules.RifterArt)
local PlayerDataService = require(ServerScriptService.Server.Services.PlayerDataService)
local PlotService = require(ServerScriptService.Server.Services.PlotService)
local RiftService = require(ServerScriptService.Server.Services.RiftService)
local EggService = require(ServerScriptService.Server.Services.EggService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

type OwnedRifter = ProfileTemplate.OwnedRifter

local CreatureService = {
	LoadOrder = 20,
}

local modelsByUid: { [string]: Model } = {}
local modelsByPlayer: { [Player]: { Model } } = {}
local spawnedCallbacks: { (Player) -> () } = {}

function CreatureService:OnSpawned(callback: (Player) -> ())
	table.insert(spawnedCallbacks, callback)
end

function CreatureService:GetDefinition(rifterId: string): CreatureConfig.CreatureDef?
	return CreatureConfig[rifterId]
end

function CreatureService:GetRifterModel(uid: string): Model?
	return modelsByUid[uid]
end

function CreatureService:GetRifterModels(player: Player): { Model }
	return modelsByPlayer[player] or {}
end

-- Soma de uma passiva entre os Rifters com slot na dimensão (Etapa 19).
-- Rifter derrotado (esperando voltar) não conta, como na produção.
function CreatureService:GetPassiveTotal(player: Player, key: "TeamEnergyBonus" | "ExtraDropChance"): number
	local total = 0
	for _, model in modelsByPlayer[player] or {} do
		if model:GetAttribute("DeadUntil") ~= nil then
			continue
		end
		local def = CreatureConfig[model:GetAttribute("RifterId") :: string]
		local passive = def and def.Passive
		local value = passive and (passive :: any)[key]
		if typeof(value) == "number" then
			total += value
		end
	end
	return total
end

local function getRiftersFolder(index: number): Folder?
	local dimension = RiftService:GetDimension(index)
	if dimension == nil then
		return nil
	end
	local folder = dimension:FindFirstChild("Rifters")
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = "Rifters"
		folder.Parent = dimension
	end
	return folder :: Folder
end

-- Altura do chão embaixo da área (raio para baixo, ignorando a própria área e
-- os modelos). Sem chão, usa a base da peça da área.
local function groundY(area: BasePart, x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { area }
	if area.Parent then
		for _, name in { "Rifters", "Enemies" } do
			local folder = area.Parent:FindFirstChild(name)
			if folder then
				table.insert(ignore, folder)
			end
		end
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local origin = Vector3.new(x, area.Position.Y + area.Size.Y / 2 + 10, z)
	local hit = Workspace:Raycast(origin, Vector3.new(0, -60, 0), params)
	return if hit then hit.Position.Y else area.Position.Y - area.Size.Y / 2
end

-- Posição em volta de uma área, espalhando os Rifters em círculo, com a base no chão.
local function slotCFrame(area: BasePart, slot: number, total: number, height: number): CFrame
	local radius = math.min(area.Size.X, area.Size.Z) * 0.3
	local angle = (slot / math.max(total, 1)) * math.pi * 2
	local offset = if total <= 1
		then Vector3.zero
		else Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
	local x = area.Position.X + offset.X
	local z = area.Position.Z + offset.Z
	return CFrame.new(x, groundY(area, x, z) + height, z)
end

-- Modelo final (Etapa 15) se existir no place; senão o placeholder.
-- Retorna o modelo e a peça que serve de base (PrimaryPart) com o tamanho.
local function buildBody(def: CreatureConfig.CreatureDef): (Model, BasePart, Vector3)
	local art, size = RifterArt.build(def.Id)
	if art and size and art.PrimaryPart then
		return art, art.PrimaryPart, size
	end
	local model = Instance.new("Model")
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Shape = if def.Role == "Fighter" then Enum.PartType.Block else Enum.PartType.Ball
	body.Size = def.PlaceholderSize
	body.Color = def.PlaceholderColor
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.Parent = model
	model.PrimaryPart = body
	return model, body, def.PlaceholderSize
end

local function buildRifter(def: CreatureConfig.CreatureDef, owned: OwnedRifter, ownerId: number): Model
	local model, body, size = buildBody(def)
	model.Name = owned.Uid

	-- Nome + raridade acima do Rifter
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NameTag"
	billboard.Size = UDim2.fromOffset(160, 40)
	billboard.StudsOffset = Vector3.new(0, size.Y / 2 + 2, 0)
	billboard.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = def.DisplayName
	label.TextColor3 = RarityConfig.Colors[def.Rarity] or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Parent = billboard
	billboard.Parent = body

	model:SetAttribute("HalfHeight", size.Y / 2)
	model:SetAttribute("Uid", owned.Uid)
	model:SetAttribute("RifterId", def.Id)
	model:SetAttribute("OwnerUserId", ownerId)
	model:SetAttribute("Role", def.Role)
	model:SetAttribute("MaxHealth", def.BaseStats.MaxHealth)
	model:SetAttribute("Health", def.BaseStats.MaxHealth)
	return model
end

local function despawnAll(player: Player)
	local list = modelsByPlayer[player]
	if list == nil then
		return
	end
	for _, model in list do
		local uid = model:GetAttribute("Uid")
		if typeof(uid) == "string" then
			modelsByUid[uid] = nil
		end
		model:Destroy()
	end
	modelsByPlayer[player] = nil
end

-- Recria todos os Rifters do jogador na dimensão dele, reposicionando por função.
function CreatureService:SpawnAll(player: Player)
	despawnAll(player)
	local data = PlayerDataService:GetData(player)
	local index = PlotService:GetPlotIndex(player)
	if data == nil or index == nil then
		return
	end
	local folder = getRiftersFolder(index)
	local dimension = RiftService:GetDimension(index)
	if folder == nil or dimension == nil then
		return
	end
	local rifterArea = dimension:FindFirstChild("RifterArea") :: BasePart?
	local enemyArea = dimension:FindFirstChild("EnemyArea") :: BasePart?

	local collectors: { OwnedRifter } = {}
	local fighters: { OwnedRifter } = {}
	local gatherers: { OwnedRifter } = {}
	for _, owned in data.Rifters do
		local def = CreatureConfig[owned.Id]
		if def == nil then
			warn(`[CreatureService] Rifter desconhecido "{owned.Id}" no perfil de {player.Name}`)
		elseif def.Role == "Fighter" then
			table.insert(fighters, owned)
		elseif def.Role == "Gatherer" then
			table.insert(gatherers, owned)
		else
			table.insert(collectors, owned)
		end
	end

	-- Slots pelo nível: raridade maior primeiro; empate, quem veio antes.
	local collectorSlots, fighterSlots, gathererSlots = LevelConfig.slots(data.Level or 1)
	local order: { [OwnedRifter]: number } = {}
	for i, owned in data.Rifters do
		order[owned] = i
	end
	local active: { [string]: boolean } = {}
	local function pick(group: { OwnedRifter }, slots: number): { OwnedRifter }
		table.sort(group, function(a, b)
			local ra = RarityConfig.rank(CreatureConfig[a.Id].Rarity)
			local rb = RarityConfig.rank(CreatureConfig[b.Id].Rarity)
			if ra ~= rb then
				return ra > rb
			end
			return order[a] < order[b]
		end)
		local chosen = {}
		for i = 1, math.min(slots, #group) do
			table.insert(chosen, group[i])
			active[group[i].Uid] = true
		end
		return chosen
	end
	collectors = pick(collectors, collectorSlots)
	fighters = pick(fighters, fighterSlots)
	gatherers = pick(gatherers, gathererSlots)

	local list: { Model } = {}
	local function place(group: { OwnedRifter }, area: BasePart?)
		for slot, owned in group do
			local def = CreatureConfig[owned.Id]
			local model = buildRifter(def, owned, player.UserId)
			model:SetAttribute("RiftIndex", index)
			if area then
				model:PivotTo(slotCFrame(area, slot, #group, (model:GetAttribute("HalfHeight") :: number?) or 1))
			end
			model.Parent = folder
			modelsByUid[owned.Uid] = model
			table.insert(list, model)
		end
	end
	place(collectors, rifterArea)
	place(fighters, enemyArea)
	place(gatherers, rifterArea)
	modelsByPlayer[player] = list

	-- Lista para a HUD Rifters do cliente
	local slotLevel = LevelConfig.nextSlotLevel(data.Level or 1)
	local summary = {}
	for _, owned in data.Rifters do
		table.insert(
			summary,
			{ uid = owned.Uid, id = owned.Id, active = active[owned.Uid] == true, slotLevel = slotLevel }
		)
	end
	Remotes.get("RifterList"):FireClient(player, summary)
	for _, callback in spawnedCallbacks do
		task.spawn(callback, player)
	end
end

function CreatureService:Start()
	PlayerDataService:OnLoaded(function(player)
		self:SpawnAll(player)
	end)
	EggService:OnHatched(function(player)
		self:SpawnAll(player)
	end)
	Players.PlayerRemoving:Connect(despawnAll)
end

return CreatureService
