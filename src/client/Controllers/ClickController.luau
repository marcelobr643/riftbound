--!strict
--[[
	ClickController
	Clique (ou toque) nos Rifters (D-054, D-058, D-061).

	- Raycast da câmera no ponto clicado. Se acertar um Rifter, manda o Uid ao
	  servidor (RifterClick), que valida e aplica o bônus.
	- Retorno visual na hora, só neste cliente: o Rifter dá um pulinho e sobe um
	  "+5%". O servidor manda o bônus real pelo atributo ClickBoost do modelo.
	- Todo Rifter com bônus mostra "+35% speed" abaixo do nome; no teto, "MAX".
	- Limite local de cliques por segundo (o servidor também limita).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClickConfig = require(Shared.Config.ClickConfig)
local Remotes = require(Shared.Remotes)

local ClickController = {}

local RAY_LENGTH = 500
local BOUNCE_SCALE = 1.12
local BOUNCE_TIME = 0.08
local MAX_COLOR = Color3.fromRGB(255, 215, 80)
local BOOST_COLOR = Color3.fromRGB(255, 255, 255)

local lastClicks: { number } = {}
local bouncing: { [Model]: boolean } = {}
local boostTags: { [Model]: BillboardGui } = {}

local function findRifter(instance: Instance?): Model?
	local current = instance
	while current and current ~= Workspace do
		if current:IsA("Model") and current:GetAttribute("Uid") ~= nil and current:GetAttribute("RifterId") ~= nil then
			return current
		end
		current = current.Parent
	end
	return nil
end

local function allowLocalClick(): boolean
	local now = os.clock()
	while lastClicks[1] and now - lastClicks[1] > 1 do
		table.remove(lastClicks, 1)
	end
	if #lastClicks >= ClickConfig.MaxClicksPerSecond then
		return false
	end
	table.insert(lastClicks, now)
	return true
end

-- Pulinho: aumenta e volta o tamanho do modelo (só neste cliente).
local function bounce(model: Model)
	if bouncing[model] then
		return
	end
	bouncing[model] = true
	local value = Instance.new("NumberValue")
	value.Value = 1
	local connection = value.Changed:Connect(function(scale)
		if model.Parent then
			model:ScaleTo(scale)
		end
	end)
	local up = TweenService:Create(value, TweenInfo.new(BOUNCE_TIME, Enum.EasingStyle.Quad), { Value = BOUNCE_SCALE })
	local down = TweenService:Create(value, TweenInfo.new(BOUNCE_TIME * 1.5, Enum.EasingStyle.Back), { Value = 1 })
	up.Completed:Once(function()
		down:Play()
	end)
	down.Completed:Once(function()
		connection:Disconnect()
		value:Destroy()
		if model.Parent then
			model:ScaleTo(1)
		end
		bouncing[model] = nil
	end)
	up:Play()
end

-- "+5%" subindo e sumindo acima do Rifter.
local function floatingText(model: Model)
	local adornee = model.PrimaryPart
	if adornee == nil then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(80, 30)
	gui.StudsOffset = Vector3.new(math.random(-15, 15) / 10, adornee.Size.Y / 2 + 1, 0)
	gui.AlwaysOnTop = true
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = BOOST_COLOR
	label.TextStrokeTransparency = 0.3
	label.Text = `+{math.floor(ClickConfig.BoostPerClick * 100 + 0.5)}%`
	label.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local info = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(gui, info, { StudsOffset = gui.StudsOffset + Vector3.new(0, 2.5, 0) }):Play()
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.65, function()
		gui:Destroy()
	end)
end

-- Etiqueta de bônus abaixo do nome, lendo o atributo ClickBoost.
local function updateBoostTag(model: Model)
	local boost = model:GetAttribute("ClickBoost")
	local value = if typeof(boost) == "number" then boost else 0
	local tag = boostTags[model]
	if value <= 0 then
		if tag then
			tag:Destroy()
			boostTags[model] = nil
		end
		return
	end
	local adornee = model.PrimaryPart
	if adornee == nil then
		return
	end
	if tag == nil then
		local gui = Instance.new("BillboardGui")
		gui.Name = "BoostTag"
		gui.Size = UDim2.fromOffset(140, 26)
		gui.StudsOffset = Vector3.new(0, adornee.Size.Y / 2 + 0.6, 0)
		gui.MaxDistance = 80
		gui.Adornee = adornee
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextStrokeTransparency = 0.3
		label.Parent = gui
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		boostTags[model] = gui
		tag = gui
		model.Destroying:Once(function()
			gui:Destroy()
			boostTags[model] = nil
		end)
	end
	local label = (tag :: BillboardGui):FindFirstChild("Label") :: TextLabel
	local isMax = value >= ClickConfig.MaxBoost - 1e-6
	label.Text = if isMax then "MAX speed!" else `+{math.floor(value * 100 + 0.5)}% speed`
	label.TextColor3 = if isMax then MAX_COLOR else BOOST_COLOR
end

local function watchModel(model: Model)
	if not model:IsA("Model") or model:GetAttribute("Uid") == nil then
		return
	end
	model:GetAttributeChangedSignal("ClickBoost"):Connect(function()
		updateBoostTag(model)
	end)
	updateBoostTag(model)
end

local function watchDimensions()
	local dimensions = Workspace:WaitForChild("Dimensions")
	local function watchRiftersFolder(folder: Instance)
		for _, child in folder:GetChildren() do
			watchModel(child :: Model)
		end
		folder.ChildAdded:Connect(function(child)
			watchModel(child :: Model)
		end)
	end
	local function watchDimension(dimension: Instance)
		local rifters = dimension:FindFirstChild("Rifters")
		if rifters then
			watchRiftersFolder(rifters)
		end
		dimension.ChildAdded:Connect(function(child)
			if child.Name == "Rifters" then
				watchRiftersFolder(child)
			end
		end)
	end
	for _, dimension in dimensions:GetChildren() do
		watchDimension(dimension)
	end
	dimensions.ChildAdded:Connect(watchDimension)
end

local function onPointer(screenPosition: Vector2)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local ray = camera:ScreenPointToRay(screenPosition.X, screenPosition.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local character = Players.LocalPlayer.Character
	params.FilterDescendantsInstances = if character then { character } else {}
	local result = Workspace:Raycast(ray.Origin, ray.Direction * RAY_LENGTH, params)
	local model = findRifter(result and result.Instance)
	if model == nil or not allowLocalClick() then
		return
	end
	Remotes.get("RifterClick"):FireServer(model:GetAttribute("Uid"))
	bounce(model)
	floatingText(model)
end

function ClickController:Start()
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			onPointer(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)
	task.spawn(watchDimensions)
end

return ClickController
