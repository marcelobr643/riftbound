--!strict
--[[
	TutorialController
	Dica do tutorial e seta para o alvo (Etapa 13; plano 13 §3).

	- Uma linha de dica no topo, embaixo do contador de Energy (UI limpa, D-033).
	- Seta "▼" flutuando acima do alvo no mundo (ovo, portal, Rifter, inimigo,
	  altar) ou brilho no botão da UI (Upgrades).
	- Ao terminar: "Tutorial complete!" e a dica some.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)

local TutorialController = {}

local ARROW_COLOR = Color3.fromRGB(255, 225, 90)

local hintLabel: TextLabel? = nil
local arrow: BillboardGui? = nil
local glow: UIStroke? = nil
local target: string? = nil
local done = false

local function myPlot(): Instance?
	local index = Players.LocalPlayer:GetAttribute("PlotIndex")
	local plots = Workspace:FindFirstChild("Plots")
	if typeof(index) ~= "number" or plots == nil then
		return nil
	end
	return plots:FindFirstChild("Plot_" .. index)
end

local function myDimension(): Instance?
	local index = Players.LocalPlayer:GetAttribute("PlotIndex")
	local dimensions = Workspace:FindFirstChild("Dimensions")
	if typeof(index) ~= "number" or dimensions == nil then
		return nil
	end
	return dimensions:FindFirstChild("VerdantRift_" .. index)
end

local function primary(instance: Instance?): BasePart?
	if instance == nil then
		return nil
	end
	if instance:IsA("BasePart") then
		return instance
	end
	if instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

-- Parte onde a seta fica, conforme o alvo do passo.
local function resolveTarget(name: string?): BasePart?
	if name == "Egg" then
		local plot = myPlot()
		return primary(plot and plot:FindFirstChild("Egg"))
	elseif name == "Portal" then
		local plot = myPlot()
		local portal = plot and plot:FindFirstChild("Portal")
		return primary(portal and portal:FindFirstChild("Gate", true))
	elseif name == "Altar" then
		local plot = myPlot()
		return primary(plot and plot:FindFirstChild("Altar"))
	elseif name == "Collector" or name == "Enemy" then
		local dimension = myDimension()
		local folder = dimension and dimension:FindFirstChild(if name == "Collector" then "Rifters" else "Enemies")
		if folder == nil then
			return nil
		end
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local best: BasePart? = nil
		local bestDistance = math.huge
		for _, model in folder:GetChildren() do
			local part = primary(model)
			local wanted = name == "Enemy" and model:GetAttribute("Dead") ~= true
				or model:GetAttribute("Role") == "Collector"
			if part and wanted then
				local distance = if root then (part.Position - root.Position).Magnitude else 0
				if distance < bestDistance then
					best, bestDistance = part, distance
				end
			end
		end
		return best
	end
	return nil
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Tutorial"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 7
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.Name = "Hint"
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 0, 92)
	label.Size = UDim2.new(0.7, 0, 0, 30)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = ARROW_COLOR
	label.TextStrokeTransparency = 0.2
	label.Text = ""
	label.Visible = false
	label.Parent = gui
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MaxTextSize = 28
	constraint.Parent = label
	local scale = Instance.new("UIScale")
	scale.Parent = label
	hintLabel = label

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TutorialArrow"
	billboard.Size = UDim2.fromOffset(60, 60)
	billboard.AlwaysOnTop = true
	billboard.Enabled = false
	local arrowLabel = Instance.new("TextLabel")
	arrowLabel.Size = UDim2.fromScale(1, 1)
	arrowLabel.BackgroundTransparency = 1
	arrowLabel.Font = Enum.Font.FredokaOne
	arrowLabel.TextScaled = true
	arrowLabel.TextColor3 = ARROW_COLOR
	arrowLabel.TextStrokeTransparency = 0
	arrowLabel.Text = "▼"
	arrowLabel.Parent = billboard
	billboard.Parent = gui
	arrow = billboard
end

local function setGlow(enabled: boolean)
	if enabled then
		local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local menu = gui and gui:FindFirstChild("Upgrades")
		local button = menu and menu:FindFirstChild("MenuButton")
		if button and (glow == nil or glow.Parent ~= button) then
			if glow then
				glow:Destroy()
			end
			local stroke = Instance.new("UIStroke")
			stroke.Name = "TutorialGlow"
			stroke.Color = ARROW_COLOR
			stroke.Thickness = 3
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = button
			glow = stroke
		end
	elseif glow then
		glow:Destroy()
		glow = nil
	end
end

local function update()
	local billboard = arrow
	if billboard == nil then
		return
	end
	if done or target == nil or target == "UpgradesButton" then
		billboard.Enabled = false
		setGlow(not done and target == "UpgradesButton")
		return
	end
	setGlow(false)
	local part = resolveTarget(target)
	if part == nil then
		billboard.Enabled = false
		return
	end
	billboard.Adornee = part
	billboard.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 3 + math.sin(os.clock() * 4) * 0.6, 0)
	billboard.Enabled = true
end

function TutorialController:Start()
	build()
	Remotes.get("TutorialState").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local label = hintLabel :: TextLabel
		local wasDone = done
		done = payload.done == true
		target = if typeof(payload.target) == "string" then payload.target else nil
		if done then
			if not wasDone and label.Visible then
				label.Text = "Tutorial complete! Keep growing your Rifters."
				task.delay(4, function()
					if done then
						label.Visible = false
					end
				end)
			else
				label.Visible = false
			end
		else
			label.Text = if typeof(payload.text) == "string" then payload.text else ""
			label.Visible = label.Text ~= ""
			local scale = label:FindFirstChildOfClass("UIScale") :: UIScale
			scale.Scale = 1.2
			TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
		update()
	end)
	RunService.RenderStepped:Connect(update)
end

return TutorialController
