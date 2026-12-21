--!strict
--[[
	AltarController
	Altar da ilha do jogador local (Etapa 9; D-019, D-026, D-041).

	- Billboard só no altar da própria ilha, só para o dono: uma linha por
	  minério guardado (na cor dele) e o total. Exibição limitada a 99 ("99+").
	- Esconde o prompt "Collect" dos altares dos outros jogadores.
	- Drop de inimigo: "+1 Copper" subindo no lugar onde o inimigo caiu. Drop
	  raro (Gold ou melhor): aviso na tela e impact frame leve (D-066).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local OreConfig = require(Shared.Config.OreConfig)
local Remotes = require(Shared.Remotes)
local ImpactFrame = require(script.Parent.Parent.Modules.ImpactFrame)
local Sfx = require(script.Parent.Parent.Modules.Sfx)
local UIController = require(script.Parent.UIController)

local AltarController = {}

local NEAR_DISTANCE = 120
local PROMPT_NAME = "CollectPrompt"

local storage: { [string]: number } = {}
local billboard: BillboardGui? = nil
local rows: Frame? = nil

local function capText(amount: number): string
	return if amount > OreConfig.DisplayCap then `{OreConfig.DisplayCap}+` else tostring(amount)
end

local function myPlot(): Instance?
	local index = Players.LocalPlayer:GetAttribute("PlotIndex")
	local plots = Workspace:FindFirstChild("Plots")
	if typeof(index) ~= "number" or plots == nil then
		return nil
	end
	return plots:FindFirstChild("Plot_" .. index)
end

-- Só o prompt do próprio altar fica ativo neste cliente.
local function updatePrompts()
	local plots = Workspace:FindFirstChild("Plots")
	if plots == nil then
		return
	end
	local mine = myPlot()
	for _, plot in plots:GetChildren() do
		local altar = plot:FindFirstChild("Altar")
		local prompt = altar and altar:FindFirstChild(PROMPT_NAME)
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Enabled = plot == mine
		end
	end
end

local function makeLabel(parent: Instance, text: string, color: Color3, order: number, height: number)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, height)
	label.LayoutOrder = order
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = parent
end

local function render()
	local plot = myPlot()
	local altar = plot and plot:FindFirstChild("Altar") :: BasePart?
	if altar == nil then
		return
	end
	if billboard == nil or billboard.Parent == nil or billboard.Adornee ~= altar then
		if billboard then
			billboard:Destroy()
		end
		local gui = Instance.new("BillboardGui")
		gui.Name = "AltarRewards"
		gui.Size = UDim2.fromOffset(170, 150)
		gui.StudsOffset = Vector3.new(0, altar.Size.Y / 2 + 4, 0)
		gui.MaxDistance = 120
		gui.Adornee = altar
		local frame = Instance.new("Frame")
		frame.Name = "Rows"
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromScale(1, 1)
		frame.Parent = gui
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		layout.Parent = frame
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		billboard = gui
		rows = frame
	end
	local frame = rows :: Frame
	for _, child in frame:GetChildren() do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	makeLabel(frame, "Altar", Color3.new(1, 1, 1), 0, 26)
	local total = 0
	for order, ore in OreConfig.Order do
		local amount = storage[ore] or 0
		if amount > 0 then
			total += amount
			makeLabel(frame, `{ore} x{capText(amount)}`, OreConfig.Colors[ore], order, 20)
		end
	end
	if total > 0 then
		makeLabel(frame, `Total {capText(total)}`, Color3.fromRGB(220, 225, 240), 99, 18)
	else
		makeLabel(frame, "Defeat enemies to fill it", Color3.fromRGB(190, 195, 210), 99, 16)
	end
end

local function floatAt(position: Vector3, text: string, color: Color3)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root == nil or (root.Position - position).Magnitude > NEAR_DISTANCE then
		return
	end
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.Position = position + Vector3.new(0, 2, 0)
	anchor.Parent = Workspace
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 28)
	gui.AlwaysOnTop = true
	gui.Adornee = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = gui
	gui.Parent = anchor
	local info = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(gui, info, { StudsOffset = Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.05, function()
		anchor:Destroy()
	end)
end

local function onDrop(payload: any)
	if typeof(payload) ~= "table" or typeof(payload.drops) ~= "table" then
		return
	end
	local position = if typeof(payload.position) == "Vector3" then payload.position else nil
	local best: string? = nil
	for _, ore in OreConfig.Order do
		local amount = payload.drops[ore]
		if typeof(amount) == "number" then
			best = ore
			if position then
				floatAt(position, `+{amount} {ore}`, OreConfig.Colors[ore])
			end
		end
	end
	if payload.rare == true and best then
		UIController:Toast(`Rare drop: {best}! It's waiting at your Altar.`, "success")
		ImpactFrame.play(nil, "light")
		Sfx.play("RareDrop")
	end
end

function AltarController:Start()
	Remotes.get("RewardState").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local before = 0
		for _, amount in storage do
			before += amount
		end
		storage = {}
		local after = 0
		for _, ore in OreConfig.Order do
			local amount = payload[ore]
			storage[ore] = if typeof(amount) == "number" then amount else 0
			after += storage[ore]
		end
		if before > 0 and after == 0 then
			Sfx.play("AltarCollect") -- recolheu o altar
		end
		render()
	end)
	Remotes.get("RewardDrop").OnClientEvent:Connect(onDrop)

	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal("PlotIndex"):Connect(function()
		updatePrompts()
		render()
	end)
	task.spawn(function()
		local plots = Workspace:WaitForChild("Plots")
		-- Prompts são criados pelo servidor; confere de novo quando algo chega.
		plots.DescendantAdded:Connect(function(child)
			if child.Name == PROMPT_NAME or child.Name == "Altar" then
				task.defer(updatePrompts)
				if child.Name == "Altar" then
					task.defer(render)
				end
			end
		end)
		updatePrompts()
		render()
	end)
end

return AltarController
