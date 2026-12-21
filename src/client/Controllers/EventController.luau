--!strict
--[[
	EventController
	Barra de instabilidade e Energy Burst no cliente (Etapa 10).

	- Barra pequena embaixo, só depois do primeiro lutador (o servidor diz
	  quando mostrar). Durante o buff mostra "Energy x3 · 7s".
	- Energy Burst: um anel encolhe até o anel-alvo. Tocar/clicar/Espaço
	  quando eles se encontram. Os horários vêm do relógio do servidor
	  (GetServerTimeNow), então o anel fica igual ao que o servidor espera.
	- Na primeira vez aparece a instrução de uma linha (plano 13 §3, passo 10).
	- Resultado: PERFECT / GOOD / MISS. Perfect tem impact frame forte (D-066).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local ImpactFrame = require(script.Parent.Parent.Modules.ImpactFrame)
local Sfx = require(script.Parent.Parent.Modules.Sfx)

local EventController = {}

local TARGET_SIZE = 140 -- px do anel-alvo
local START_SCALE = 3 -- o anel começa 3× maior
local COLORS = {
	panel = Color3.fromRGB(20, 24, 40),
	bar = Color3.fromRGB(190, 90, 255),
	target = Color3.fromRGB(255, 255, 255),
	ring = Color3.fromRGB(190, 90, 255),
	perfect = Color3.fromRGB(255, 215, 80),
	good = Color3.fromRGB(110, 255, 140),
	miss = Color3.fromRGB(200, 200, 210),
}

type Event = {
	id: string,
	startAt: number,
	perfectAt: number,
	endAt: number,
	perfectWindow: number,
	goodWindow: number,
}

local barFrame: Frame? = nil
local barFill: Frame? = nil
local barLabel: TextLabel? = nil
local overlay: TextButton? = nil
local ring: Frame? = nil
local target: Frame? = nil
local hint: TextLabel? = nil
local resultLabel: TextLabel? = nil

local current: Event? = nil
local submitted = false
local buffEndsAt = 0
local buffMultiplier = 1
local barValue = 0

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function circle(parent: Instance, name: string, color: Color3, thickness: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(TARGET_SIZE, TARGET_SIZE)
	frame.BackgroundTransparency = 1
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Parent = frame
	return frame
end

local function build()
	local screen = Instance.new("ScreenGui")
	screen.Name = "EnergyBurst"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 8
	screen.IgnoreGuiInset = true
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	-- Barra de instabilidade
	local frame = Instance.new("Frame")
	frame.Name = "Instability"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -18)
	frame.Size = UDim2.fromOffset(260, 34)
	frame.BackgroundColor3 = COLORS.panel
	frame.BackgroundTransparency = 0.25
	frame.Visible = false
	frame.Parent = screen
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Position = UDim2.fromOffset(8, 22)
	back.Size = UDim2.new(1, -16, 0, 6)
	back.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
	back.BorderSizePixel = 0
	back.Parent = frame
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = COLORS.bar
	fill.BorderSizePixel = 0
	fill.Parent = back
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(8, 3)
	label.Size = UDim2.new(1, -16, 0, 16)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = "Rift Instability"
	label.Parent = frame
	barFrame, barFill, barLabel = frame, fill, label

	-- Overlay do Energy Burst (botão invisível na tela toda captura o toque)
	local button = Instance.new("TextButton")
	button.Name = "Overlay"
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.6
	button.Text = ""
	button.AutoButtonColor = false
	button.Visible = false
	button.Parent = screen
	overlay = button
	target = circle(button, "Target", COLORS.target, 6)
	ring = circle(button, "Ring", COLORS.ring, 5)
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.25)
	title.Size = UDim2.fromScale(0.6, 0.08)
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = COLORS.ring
	title.TextStrokeTransparency = 0.2
	title.Text = "ENERGY BURST!"
	title.Parent = button
	local hintLabel = Instance.new("TextLabel")
	hintLabel.Name = "Hint"
	hintLabel.BackgroundTransparency = 1
	hintLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	hintLabel.Position = UDim2.fromScale(0.5, 0.75)
	hintLabel.Size = UDim2.fromScale(0.7, 0.05)
	hintLabel.Font = Enum.Font.FredokaOne
	hintLabel.TextScaled = true
	hintLabel.TextColor3 = Color3.new(1, 1, 1)
	hintLabel.TextStrokeTransparency = 0.3
	hintLabel.Text = "Tap when the rings meet!"
	hintLabel.Parent = button
	hint = hintLabel

	local result = Instance.new("TextLabel")
	result.Name = "Result"
	result.BackgroundTransparency = 1
	result.AnchorPoint = Vector2.new(0.5, 0.5)
	result.Position = UDim2.fromScale(0.5, 0.4)
	result.Size = UDim2.fromScale(0.6, 0.12)
	result.Font = Enum.Font.FredokaOne
	result.TextScaled = true
	result.TextTransparency = 1
	result.TextStrokeTransparency = 1
	result.Parent = screen
	local resultScale = Instance.new("UIScale")
	resultScale.Parent = result
	resultLabel = result
end

local function submit()
	local event = current
	if event == nil or submitted or serverNow() < event.startAt then
		return
	end
	submitted = true
	Remotes.get("EventInteraction"):FireServer({ id = event.id, t = serverNow() })
end

local function showResult(grade: string, multiplier: number)
	local label = resultLabel :: TextLabel
	local color = if grade == "Perfect" then COLORS.perfect elseif grade == "Good" then COLORS.good else COLORS.miss
	label.TextColor3 = color
	label.Text = if multiplier > 1 then `{string.upper(grade)}! Energy x{multiplier}` else "MISS"
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0.1
	local scale = label:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = 1.4
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if grade == "Perfect" then
		ImpactFrame.play(nil, "strong")
		Sfx.play("BurstPerfect")
	elseif grade == "Good" then
		ImpactFrame.play(nil, "light")
		Sfx.play("BurstGood")
	else
		Sfx.play("BurstMiss")
	end
	task.delay(1.4, function()
		TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)
end

local function renderFrame()
	-- Anel encolhendo
	local event = current
	if event and overlay and ring and target then
		local t = serverNow()
		local total = event.perfectAt - event.startAt
		local progress = (t - event.startAt) / total -- 0 no início, 1 no Perfect
		local scale = if progress < 0 then START_SCALE else START_SCALE - (START_SCALE - 1) * progress
		scale = math.max(scale, 0.4)
		ring.Size = UDim2.fromOffset(TARGET_SIZE * scale, TARGET_SIZE * scale)
		ring.Visible = progress >= 0 and not submitted
		local near = math.abs(t - event.perfectAt) <= event.goodWindow
		local stroke = target:FindFirstChildOfClass("UIStroke") :: UIStroke
		stroke.Color = if near then COLORS.perfect else COLORS.target
	end
	-- Texto da barra durante o buff
	if barLabel and barFill then
		local left = buffEndsAt - serverNow()
		if left > 0 and buffMultiplier > 1 then
			barLabel.Text = `Energy x{buffMultiplier} · {math.ceil(left)}s`
			barFill.BackgroundColor3 = COLORS.perfect
		else
			barLabel.Text = `Rift Instability {barValue}%`
			barFill.BackgroundColor3 = COLORS.bar
		end
	end
end

function EventController:IsActive(): boolean
	return current ~= nil
end

function EventController:Start()
	build()

	Remotes.get("InstabilityUpdate").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local frame = barFrame :: Frame
		local wasVisible = frame.Visible
		frame.Visible = payload.visible == true
		barValue = if typeof(payload.value) == "number" then payload.value else 0
		if typeof(payload.burst) == "table" and typeof(payload.burst.endsAt) == "number" then
			buffEndsAt = payload.burst.endsAt
			buffMultiplier = payload.burst.multiplier
		end
		local ratio = math.clamp(barValue / 100, 0, 1)
		TweenService:Create(barFill :: Frame, TweenInfo.new(0.2), { Size = UDim2.fromScale(ratio, 1) }):Play()
		if frame.Visible and not wasVisible then
			frame.Size = UDim2.fromOffset(0, 34)
			TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(260, 34) })
				:Play()
		end
	end)

	Remotes.get("EventStart").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or typeof(payload.id) ~= "string" then
			return
		end
		Sfx.play("BurstStart")
		current = {
			id = payload.id,
			startAt = payload.startAt,
			perfectAt = payload.perfectAt,
			endAt = payload.endAt,
			perfectWindow = payload.perfectWindow,
			goodWindow = payload.goodWindow,
		}
		submitted = false
		local button = overlay :: TextButton
		button.Visible = true
		local hintLabel = hint :: TextLabel
		hintLabel.Visible = payload.first == true
	end)

	Remotes.get("EventResult").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		current = nil
		local overlayButton = overlay :: TextButton
		overlayButton.Visible = false
		buffEndsAt = if typeof(payload.endsAt) == "number" then payload.endsAt else 0
		buffMultiplier = if typeof(payload.multiplier) == "number" then payload.multiplier else 1
		showResult(
			tostring(payload.grade),
			if typeof(payload.gradeMultiplier) == "number" then payload.gradeMultiplier else buffMultiplier
		)
	end)

	local overlayButton = overlay :: TextButton
	overlayButton.Activated:Connect(submit)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if current and not gameProcessed and input.KeyCode == Enum.KeyCode.Space then
			submit()
		end
	end)
	RunService.RenderStepped:Connect(renderFrame)
end

return EventController
