--!strict
--[[
	EggService
	Ovos na ilha do jogador (D-049, D-050).

	- No EggSpot de cada ilha aparece o próximo ovo disponível para o dono
	  (StarterEgg grátis → FighterEgg por 100 Energy → nada, por enquanto).
	- Abrir: ProximityPrompt no ovo. Só o dono da ilha pode abrir.
	- O servidor valida preço e ordem, sorteia o Rifter, salva e avisa o
	  cliente (EggHatched) para a animação.

	API:
		EggService:TryOpen(player, eggId) --> (ok: boolean, reason: string?)
		EggService:GetNextEgg(data) --> EggDef?
		EggService:OnHatched(callback(player, ownedRifter))
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local EggConfig = require(Shared.Config.EggConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local RifterArt = require(Shared.Modules.RifterArt)
local Remotes = require(Shared.Remotes)
local PlayerDataService = require(ServerScriptService.Server.Services.PlayerDataService)
local PlotService = require(ServerScriptService.Server.Services.PlotService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

type PlayerData = ProfileTemplate.PlayerData
type EggDef = EggConfig.EggDef

local EggService = {
	LoadOrder = 10,
}

local EGG_MODEL_NAME = "Egg"
local OPEN_COOLDOWN = 1 -- segundos

local random = Random.new()
local hatchedCallbacks: { (Player, ProfileTemplate.OwnedRifter) -> () } = {}
local lastOpen: { [Player]: number } = {}

local sortedEggs: { EggDef } = {}
for _, egg in EggConfig do
	table.insert(sortedEggs, egg)
end
table.sort(sortedEggs, function(a, b)
	return a.Order < b.Order
end)

-- Preço atual do ovo para este jogador (sobe a cada abertura com PriceGrowth).
function EggService:GetPrice(data: PlayerData, egg: EggDef): number
	local opened = data.OpenedEggs[egg.Id] or 0
	return math.floor(egg.Price * (egg.PriceGrowth or 1) ^ opened + 0.5)
end

function EggService:GetNextEgg(data: PlayerData): EggDef?
	for _, egg in sortedEggs do
		local opened = data.OpenedEggs[egg.Id] or 0
		if not (egg.Once and opened > 0) then
			return egg
		end
	end
	return nil
end

local function roll(egg: EggDef): string
	local total = 0
	for _, entry in egg.Pool do
		total += entry.Weight
	end
	local pick = random:NextNumber() * total
	for _, entry in egg.Pool do
		pick -= entry.Weight
		if pick <= 0 then
			return entry.RifterId
		end
	end
	return egg.Pool[#egg.Pool].RifterId
end

local refreshEggSpot: (index: number) -> ()

function EggService:TryOpen(player: Player, eggId: string): (boolean, string?)
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return false, "DataNotLoaded"
	end
	local egg = EggConfig[eggId]
	if egg == nil then
		return false, "UnknownEgg"
	end
	local nextEgg = self:GetNextEgg(data)
	if nextEgg == nil or nextEgg.Id ~= eggId then
		return false, "NotAvailable"
	end
	local now = os.clock()
	if now - (lastOpen[player] or 0) < OPEN_COOLDOWN then
		return false, "Cooldown"
	end
	local price = self:GetPrice(data, egg)
	if data.Energy < price then
		return false, "NotEnoughEnergy"
	end

	lastOpen[player] = now
	data.Energy -= price
	local rifterId = roll(egg)
	local owned = { Uid = HttpService:GenerateGUID(false), Id = rifterId }
	table.insert(data.Rifters, owned)
	data.EggsOpened += 1
	data.OpenedEggs[egg.Id] = (data.OpenedEggs[egg.Id] or 0) + 1

	local def = CreatureConfig[rifterId]
	Remotes.get("EggHatched"):FireClient(player, {
		eggId = egg.Id,
		rifterId = rifterId,
		rarity = def and def.Rarity or "Common",
		rarityRank = def and RarityConfig.rank(def.Rarity) or 1,
	})

	for _, callback in hatchedCallbacks do
		task.spawn(callback, player, owned)
	end

	local plotIndex = PlotService:GetPlotIndex(player)
	if plotIndex then
		refreshEggSpot(plotIndex)
	end
	return true, nil
end

function EggService:OnHatched(callback: (Player, ProfileTemplate.OwnedRifter) -> ())
	table.insert(hatchedCallbacks, callback)
end

-- Mostra no EggSpot o próximo ovo do dono da ilha (modelo final se existir).
refreshEggSpot = function(index: number)
	local plot = PlotService:GetPlot(index)
	local spot = plot and plot:FindFirstChild("EggSpot") :: BasePart?
	if plot == nil or spot == nil then
		return
	end
	local old = plot:FindFirstChild(EGG_MODEL_NAME)
	if old then
		old:Destroy()
	end

	local ownerId = plot:GetAttribute("OwnerUserId")
	local owner = if typeof(ownerId) == "number" and ownerId ~= 0 then Players:GetPlayerByUserId(ownerId) else nil
	local data = owner and PlayerDataService:GetData(owner)
	local egg = data and EggService:GetNextEgg(data)
	if egg == nil then
		return
	end

	-- Modelo final do ovo (ReplicatedStorage.EggArt.<Id>) ou placeholder
	local eggModel: Instance
	local promptParent: BasePart
	local art, artSize = RifterArt.build(egg.Id, "EggArt")
	if art and artSize and art.PrimaryPart then
		art.Name = EGG_MODEL_NAME
		art:PivotTo(spot.CFrame * CFrame.new(0, spot.Size.Y / 2 + artSize.Y / 2, 0))
		art:SetAttribute("EggId", egg.Id)
		eggModel = art
		promptParent = art.PrimaryPart
	else
		local eggPart = Instance.new("Part")
		eggPart.Name = EGG_MODEL_NAME
		eggPart.Shape = Enum.PartType.Ball
		eggPart.Size = Vector3.new(5, 6, 5)
		eggPart.Anchored = true
		eggPart.CanCollide = false
		eggPart.Material = Enum.Material.SmoothPlastic
		eggPart.Color = egg.PlaceholderColor or Color3.fromRGB(255, 240, 200)
		eggPart.CFrame = spot.CFrame * CFrame.new(0, 3.5, 0)
		eggPart:SetAttribute("EggId", egg.Id)
		eggModel = eggPart
		promptParent = eggPart
	end

	local price = if data then EggService:GetPrice(data, egg) else egg.Price
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = if price > 0 then `Open ({NumberFormatter.format(price)} Energy)` else "Open (Free)"
	prompt.ObjectText = egg.DisplayName
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = promptParent
	prompt.Triggered:Connect(function(player)
		-- Só o dono da ilha abre os ovos dela.
		if PlotService:GetPlotIndex(player) ~= index then
			return
		end
		local ok, reason = EggService:TryOpen(player, egg.Id)
		if not ok and reason == "NotEnoughEnergy" then
			Remotes.get("Notify"):FireClient(player, {
				text = `Not enough Energy! You need {NumberFormatter.format(price)}.`,
				kind = "error",
			})
		end
	end)
	if not egg.Once then
		local total = 0
		for _, entry in egg.Pool do
			total += entry.Weight
		end
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "Odds"
		billboard.Size = UDim2.fromOffset(170, 22 * #egg.Pool)
		billboard.StudsOffset = Vector3.new(0, 5.5, 0)
		billboard.MaxDistance = 40
		billboard.Parent = promptParent
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = billboard
		for order, entry in egg.Pool do
			local def = CreatureConfig[entry.RifterId]
			local line = Instance.new("TextLabel")
			line.LayoutOrder = order
			line.Size = UDim2.new(1, 0, 0, 22)
			line.BackgroundTransparency = 1
			line.Font = Enum.Font.FredokaOne
			line.TextScaled = true
			line.TextStrokeTransparency = 0.2
			line.Text = `{if def then def.DisplayName else entry.RifterId} {math.floor(
				entry.Weight / total * 1000 + 0.5
			) / 10}%`
			line.TextColor3 = if def
				then (RarityConfig.Colors :: any)[def.Rarity] or Color3.new(1, 1, 1)
				else Color3.new(1, 1, 1)
			line.Parent = billboard
		end
	end
	eggModel.Parent = plot
end

function EggService:RefreshForPlayer(player: Player)
	local index = PlotService:GetPlotIndex(player)
	if index then
		refreshEggSpot(index)
	end
end

function EggService:Start()
	PlayerDataService:OnLoaded(function(player)
		self:RefreshForPlayer(player)
	end)
	-- Quando o dono sai, a ilha fica livre: limpa o ovo.
	Players.PlayerRemoving:Connect(function(player)
		lastOpen[player] = nil
		local index = PlotService:GetPlotIndex(player)
		if index then
			task.defer(refreshEggSpot, index)
		end
	end)
end

return EggService
