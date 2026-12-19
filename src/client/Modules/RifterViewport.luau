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

function RifterViewport.fill(viewport: ViewportFrame, def: CreatureConfig.CreatureDef?): PVInstance?
	if def == nil then
		return nil
	end
	local spinner: PVInstance
	local size: Vector3
	local art = RifterArt.getTemplate(def.Id)
	if art then
		local model = art:Clone()
		local boxCFrame, boxSize = RifterArt.visibleBounds(model, model:GetPivot())
		-- Centraliza na origem para girar no lugar
		model.PrimaryPart = nil -- senão o pivot é o da RootPart importada
		model.WorldPivot = boxCFrame
		model:PivotTo(CFrame.new())
		model.Parent = viewport
		spinner = model
		size = boxSize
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
	-- Distância para o maior lado caber na tela com uma margem
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	local radius = size.Magnitude / 2
	local distance = radius / math.tan(math.rad(FIELD_OF_VIEW / 2)) * MARGIN
	-- A frente do modelo é o LookVector (-Z): câmera do lado -Z para ver o rosto
	camera.CFrame = CFrame.lookAt(Vector3.new(0, distance * 0.25, -distance), Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	return spinner
end

return RifterViewport
