--!strict
--[[
	LevelController
	Nível do jogador no cliente (Etapa 18; doc 15).

	- Selo no canto de cima à esquerda: "Lv 3", título e barra de XP. Só
	  aparece depois do primeiro XP (a UI cresce com o progresso, D-033).
	- Level up: impact frame forte (D-066) e letreiro "LEVEL UP!" com o título;
	  se liberou slots, avisa "New Rifter slots!".
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local ImpactFrame = require(script.Parent.Parent.Modules.ImpactFrame)
local Sfx = require(script.Parent.Parent.Modules.Sfx)

local LevelController = {}

local COLORS = {
	panel = Color3.fromRGB(20, 24, 40),
	text = Color3.fromRGB(240, 244, 255),
	muted = Color3.fromRGB(160, 170, 195),
	xp = Color3.fromRGB(120, 200, 255),
	gold = Color3.fromRGB(255, 200, 70),
}

local badge: Frame? = nil
local levelLabel: TextLabel? = nil
local titleLabel: TextLabel? = nil
local xpFill: Frame? = nil
local xpLabel: TextLabel? = nil
local banner: TextLabel? = nil
local subBanner: TextLabel? = nil

local function round(parent: Instance, radius: UDim)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
end

local function label(parent: Instance, name: string, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = COLORS.text
	l.TextXAlignment = Enum.TextXAlignment.Left
	for key, value in props do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PlayerLevel"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Name = "Badge"
	frame.Position = UDim2.fromOffset(12, 8)
	frame.Size = UDim2.fromOffset(210, 56)
	frame.BackgroundColor3 = COLORS.panel
	frame.BackgroundTransparency = 0.25
	frame.Visible = false
	frame.Parent = gui
	round(frame, UDim.new(0, 14))
	Instance.new("UIScale").Parent = frame
	badge = frame

	levelLabel = label(frame, "Level", {
		Position = UDim2.fromOffset(10, 6),
		Size = UDim2.fromOffset(60, 26),
		TextColor3 = COLORS.gold,
	})
	titleLabel = label(frame, "Title", {
		Position = UDim2.fromOffset(72, 9),
		Size = UDim2.new(1, -82, 0, 20),
		TextColor3 = COLORS.muted,
	})
	local back = Instance.new("Frame")
	back.Name = "XPBar"
	back.Position = UDim2.fromOffset(10, 36)
	back.Size = UDim2.new(1, -20, 0, 12)
	back.BackgroundColor3 = Color3.fromRGB(46, 54, 84)
	back.Parent = frame
	round(back, UDim.new(1, 0))
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = COLORS.xp
	fill.Parent = back
	round(fill, UDim.new(1, 0))
	xpFill = fill
	xpLabel = label(back, "Value", {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.3,
	})

	banner = label(gui, "LevelUp", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.fromOffset(420, 70),
		Text = "LEVEL UP!",
		TextColor3 = COLORS.gold,
		TextStrokeTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})
	subBanner = label(gui, "LevelUpTitle", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.3, 52),
		Size = UDim2.fromOffset(420, 34),
		TextStrokeTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})
end

local function showLevelUp(level: number, title: string, newSlots: boolean)
	local main = banner :: TextLabel
	local sub = subBanner :: TextLabel
	ImpactFrame.play(nil, "strong", COLORS.gold)
	Sfx.play("LevelUp")
	main.Visible = true
	sub.Visible = true
	sub.Text = if newSlots then `Lv {level} · {title} · New Rifter slots!` else `Lv {level} · {title}`
	main.TextTransparency = 0
	sub.TextTransparency = 0
	main.Size = UDim2.fromOffset(620, 104)
	TweenService:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(420, 70) }):Play()
	task.delay(2.4, function()
		local fade = TweenInfo.new(0.5)
		TweenService:Create(main, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(sub, fade, { TextTransparency = 1 }):Play()
		task.wait(0.5)
		main.Visible = false
		sub.Visible = false
	end)
end

local function onState(payload: any)
	if typeof(payload) ~= "table" or typeof(payload.level) ~= "number" then
		return
	end
	local frame = badge :: Frame
	local xp = if typeof(payload.xp) == "number" then payload.xp else 0
	local xpNext = if typeof(payload.xpNext) == "number" then payload.xpNext else 0
	local wasVisible = frame.Visible
	frame.Visible = payload.level > 1 or xp > 0
	(levelLabel :: TextLabel).Text = `Lv {payload.level}`
	(titleLabel :: TextLabel).Text = if typeof(payload.title) == "string" then payload.title else ""
	local ratio = if xpNext > 0 then math.clamp(xp / xpNext, 0, 1) else 1
	TweenService:Create(xpFill :: Frame, TweenInfo.new(0.25), { Size = UDim2.fromScale(ratio, 1) }):Play();
	(xpLabel :: TextLabel).Text = if xpNext > 0 then `{xp} / {xpNext} XP` else "MAX"
	if frame.Visible and not wasVisible then
		local scale = frame:FindFirstChildOfClass("UIScale") :: UIScale
		scale.Scale = 1.25
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	if typeof(payload.gained) == "number" and payload.gained > 0 then
		showLevelUp(payload.level, (titleLabel :: TextLabel).Text, payload.newSlots == true)
	end
end

function LevelController:Start()
	build()
	Remotes.get("LevelState").OnClientEvent:Connect(onState)
end

return LevelController
