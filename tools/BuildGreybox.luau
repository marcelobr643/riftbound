--[[
	BuildGreybox.luau — gera o mapa greybox do Prototype 0.1 (Etapa 3).

	Como usar: rodar no Studio, em modo Edit (barra de comando ou MCP run_code).
	O script é idempotente: apaga e recria só as pastas que ele mesmo cria
	(Workspace.Plots, Workspace.Hub, Workspace.Dimensions). O Baseplate e o
	SpawnLocation padrão são movidos (não apagados) para ServerStorage.LegacyDefaults.

	Contrato com o código (PlotService/RiftService dependem destes nomes):
	Workspace
	├── Hub (Folder): CentralIsland, Bridge_1..6
	├── Plots (Folder)
	│   └── Plot_1..Plot_6 (Model, atributo PlotIndex)
	│       ├── Island, SpawnPoint, EggSpot, Altar, Sign
	│       └── Portal (Model): Gate (Part, toque = entrar na dimensão), molduras
	└── Dimensions (Folder)
	    └── VerdantRift_1..6 (Model, atributo PlotIndex)
	        ├── Ground, ArrivalPoint, RifterArea, EnemyArea
	        └── ReturnPortal (Model): Gate (toque = voltar à ilha)
]]

local PLOT_COUNT = 6
local RING_RADIUS = 260 -- distância do centro até o centro de cada ilha
local ISLAND_SIZE = 120
local CENTRAL_SIZE = 100
local THICKNESS = 8
local DIMENSION_ORIGIN = Vector3.new(-1000, 0, 3000)
local DIMENSION_SPACING = 400
local DIMENSION_SIZE = 200

local COLORS = {
	Island = Color3.fromRGB(106, 190, 92),
	Central = Color3.fromRGB(150, 150, 160),
	Bridge = Color3.fromRGB(140, 110, 80),
	PortalFrame = Color3.fromRGB(90, 90, 100),
	PortalGate = Color3.fromRGB(150, 70, 255),
	Altar = Color3.fromRGB(80, 200, 255),
	Egg = Color3.fromRGB(255, 230, 150),
	Sign = Color3.fromRGB(120, 90, 60),
	VerdantGround = Color3.fromRGB(60, 200, 110),
	Crystal = Color3.fromRGB(80, 255, 220),
}

-- O mapa flutua: o Baseplate e o SpawnLocation padrão vão para ServerStorage.LegacyDefaults
-- (reversível: basta arrastar de volta para o Workspace).
local ServerStorage = game:GetService("ServerStorage")
for _, name in { "Baseplate", "SpawnLocation" } do
	local item = workspace:FindFirstChild(name)
	if item then
		local legacy = ServerStorage:FindFirstChild("LegacyDefaults") or Instance.new("Folder")
		legacy.Name = "LegacyDefaults"
		legacy.Parent = ServerStorage
		item.Parent = legacy
	end
end

for _, name in { "Plots", "Hub", "Dimensions" } do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local function part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for key, value in props do
		(p :: any)[key] = value
	end
	return p
end

local function marker(name: string, cframe: CFrame, parent: Instance): Part
	return part({
		Name = name,
		Size = Vector3.new(4, 1, 4),
		CFrame = cframe,
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Parent = parent,
	})
end

-- Portal: duas colunas + topo + Gate (neon, sem colisão). `cframe` olha para onde o jogador sai.
local function portal(name: string, cframe: CFrame, parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = name
	local width, height, depth = 12, 16, 2
	part({
		Name = "PillarLeft",
		Size = Vector3.new(2, height, 3),
		CFrame = cframe * CFrame.new(-width / 2 - 1, height / 2, 0),
		Color = COLORS.PortalFrame,
		Material = Enum.Material.Slate,
		Parent = model,
	})
	part({
		Name = "PillarRight",
		Size = Vector3.new(2, height, 3),
		CFrame = cframe * CFrame.new(width / 2 + 1, height / 2, 0),
		Color = COLORS.PortalFrame,
		Material = Enum.Material.Slate,
		Parent = model,
	})
	part({
		Name = "Top",
		Size = Vector3.new(width + 4, 2, 3),
		CFrame = cframe * CFrame.new(0, height + 1, 0),
		Color = COLORS.PortalFrame,
		Material = Enum.Material.Slate,
		Parent = model,
	})
	local gate = part({
		Name = "Gate",
		Size = Vector3.new(width, height, depth),
		CFrame = cframe * CFrame.new(0, height / 2, 0),
		Color = COLORS.PortalGate,
		Material = Enum.Material.Neon,
		Transparency = 0.35,
		CanCollide = false,
		Parent = model,
	})
	model.PrimaryPart = gate
	model.Parent = parent
	return model
end

-- Hub central
local hub = Instance.new("Folder")
hub.Name = "Hub"
hub.Parent = workspace
part({
	Name = "CentralIsland",
	Size = Vector3.new(CENTRAL_SIZE, THICKNESS, CENTRAL_SIZE),
	CFrame = CFrame.new(0, -THICKNESS / 2, 0),
	Color = COLORS.Central,
	Material = Enum.Material.Cobblestone,
	Parent = hub,
})

local plots = Instance.new("Folder")
plots.Name = "Plots"
plots.Parent = workspace

local dimensions = Instance.new("Folder")
dimensions.Name = "Dimensions"
dimensions.Parent = workspace

for index = 1, PLOT_COUNT do
	local angle = math.rad((index - 1) * (360 / PLOT_COUNT))
	local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
	local center = direction * RING_RADIUS
	-- Orientação da ilha: "frente" (LookVector) aponta para fora do centro.
	local islandCFrame = CFrame.lookAt(center, center + direction)

	-- Ponte do centro até a ilha
	local innerEdge = CENTRAL_SIZE / 2
	local outerEdge = RING_RADIUS - ISLAND_SIZE / 2
	local bridgeLength = outerEdge - innerEdge + 4
	local bridgeMid = direction * ((innerEdge + outerEdge) / 2)
	part({
		Name = "Bridge_" .. index,
		Size = Vector3.new(12, 2, bridgeLength),
		CFrame = CFrame.lookAt(bridgeMid + Vector3.new(0, -1, 0), bridgeMid + Vector3.new(0, -1, 0) + direction),
		Color = COLORS.Bridge,
		Material = Enum.Material.WoodPlanks,
		Parent = hub,
	})

	-- Ilha do jogador
	local plot = Instance.new("Model")
	plot.Name = "Plot_" .. index
	plot:SetAttribute("PlotIndex", index)
	local island = part({
		Name = "Island",
		Size = Vector3.new(ISLAND_SIZE, THICKNESS, ISLAND_SIZE),
		CFrame = islandCFrame * CFrame.new(0, -THICKNESS / 2, 0),
		Color = COLORS.Island,
		Material = Enum.Material.Grass,
		Parent = plot,
	})
	plot.PrimaryPart = island
	-- Spawn no centro da ilha, olhando para o portal (fora)
	marker("SpawnPoint", islandCFrame * CFrame.new(0, 3, 0), plot)
	-- Portal no lado de fora da ilha, de frente para o centro
	portal("Portal", islandCFrame * CFrame.new(0, 0, -40) * CFrame.Angles(0, math.pi, 0), plot)
	-- Altar ao lado do portal (D-041)
	part({
		Name = "Altar",
		Size = Vector3.new(6, 4, 6),
		CFrame = islandCFrame * CFrame.new(18, 2, -36),
		Color = COLORS.Altar,
		Material = Enum.Material.Neon,
		Parent = plot,
	})
	-- Lugar do ovo, entre o spawn e a ponte
	part({
		Name = "EggSpot",
		Size = Vector3.new(8, 1, 8),
		CFrame = islandCFrame * CFrame.new(0, 0.5, 20),
		Color = COLORS.Egg,
		Material = Enum.Material.SmoothPlastic,
		Parent = plot,
	})
	-- Placa com o nome do dono, perto da ponte
	part({
		Name = "Sign",
		Size = Vector3.new(1, 8, 1),
		CFrame = islandCFrame * CFrame.new(10, 4, ISLAND_SIZE / 2 - 6),
		Color = COLORS.Sign,
		Material = Enum.Material.Wood,
		Parent = plot,
	})
	plot.Parent = plots

	-- Dimensão Verdant Rift deste jogador
	local origin = DIMENSION_ORIGIN + Vector3.new((index - 1) * DIMENSION_SPACING, 0, 0)
	local dimension = Instance.new("Model")
	dimension.Name = "VerdantRift_" .. index
	dimension:SetAttribute("PlotIndex", index)
	local ground = part({
		Name = "Ground",
		Size = Vector3.new(DIMENSION_SIZE, THICKNESS, DIMENSION_SIZE),
		CFrame = CFrame.new(origin + Vector3.new(0, -THICKNESS / 2, 0)),
		Color = COLORS.VerdantGround,
		Material = Enum.Material.Grass,
		Parent = dimension,
	})
	dimension.PrimaryPart = ground
	local dimCFrame = CFrame.new(origin) -- frente = -Z
	portal("ReturnPortal", dimCFrame * CFrame.new(0, 0, 90), dimension)
	marker("ArrivalPoint", dimCFrame * CFrame.new(0, 3, 70), dimension)
	local rifterArea = marker("RifterArea", dimCFrame * CFrame.new(0, 0.5, 20), dimension)
	rifterArea.Size = Vector3.new(50, 1, 50)
	local enemyArea = marker("EnemyArea", dimCFrame * CFrame.new(0, 0.5, -40), dimension)
	enemyArea.Size = Vector3.new(60, 1, 40)
	-- Alguns cristais decorativos
	for c = 1, 6 do
		local a = math.rad(c * 60)
		part({
			Name = "Crystal",
			Size = Vector3.new(3, 8 + (c % 3) * 4, 3),
			CFrame = dimCFrame * CFrame.new(math.cos(a) * 80, 4, math.sin(a) * 80) * CFrame.Angles(0, a, math.rad(10)),
			Color = COLORS.Crystal,
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = dimension,
		})
	end
	dimension.Parent = dimensions
end

print("[BuildGreybox] pronto: 6 ilhas, hub central, 6 pontes, 6 dimensões")
