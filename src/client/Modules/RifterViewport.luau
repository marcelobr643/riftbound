--!strict
--[[
	RifterViewport — põe o Rifter (modelo final ou placeholder) dentro de um
	ViewportFrame, centralizado e enquadrado pela câmera. Usado pelos cards do
	HUD Rifters e pela revelação do ovo na tela.

	RifterViewport.fill(viewport, def) --> PVInstance? (gire com :PivotTo)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureConfig = require(Shared.Config.CreatureConfig)
local RifterArt = require(Shared.Modules.RifterArt)

local RifterViewport = {}

local FIELD_OF_VIEW = 30
local MARGIN = 1.15

-- Câmera que enquadra um modelo de tamanho `size` centralizado na origem.
local function frame(viewport: ViewportFrame, size: Vector3)
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	local radius = size.Magnitude / 2
	local distance = radius / math.tan(math.rad(FIELD_OF_VIEW / 2)) * MARGIN
	-- A frente do modelo é o LookVector (-Z): câmera do lado -Z para ver o rosto
	camera.CFrame = CFrame.lookAt(Vector3.new(0, distance * 0.25, -distance), Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

-- Clona um modelo (ex.: ovo de EggArt), centraliza e enquadra.
function RifterViewport.fillTemplate(viewport: ViewportFrame, template: Model): PVInstance
	local model = template:Clone()
	local boxCFrame, boxSize = RifterArt.visibleBounds(model, model:GetPivot())
	-- Centraliza na origem para girar no lugar (o pivot da RootPart importada não serve)
	model.PrimaryPart = nil
	model.WorldPivot = boxCFrame
	model:PivotTo(CFrame.new())
	model.Parent = viewport
	frame(viewport, boxSize)
	return model
end

function RifterViewport.fill(viewport: ViewportFrame, def: CreatureConfig.CreatureDef?): PVInstance?
	if def == nil then
		return nil
	end
	local spinner: PVInstance
	local size: Vector3
	local art = RifterArt.getTemplate(def.Id)
	if art then
		spinner = RifterViewport.fillTemplate(viewport, art)
		return spinner
	else
		local part = Instance.new("Part")
		part.Anchored = true
		part.Shape = if def.Role == "Collector" then Enum.PartType.Ball else Enum.PartType.Block
		part.Size = def.PlaceholderSize
		part.Color = def.PlaceholderColor
		part.Material = Enum.Material.SmoothPlastic
		part.CFrame = CFrame.new()
		part.Parent = viewport
		spinner = part
		size = def.PlaceholderSize
	end
	frame(viewport, size)
	return spinner
end

return RifterViewport
