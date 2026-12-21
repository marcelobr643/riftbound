--!strict
--[[
	RiftersController
	HUD Rifters (Etapa 12; D-048): lista dos Rifters do jogador com o modelo 3D
	girando (ViewportFrame), raridade, função e status base. Sem upgrade por
	Rifter: os upgrades são globais (D-048).

	- O botão "Rifters" só aparece depois do primeiro Rifter (a UI cresce com o
	  progresso; no começo fica limpa, D-033).
	- O status de cada Rifter vem dos atributos do modelo na dimensão:
	  trabalhando, lutando, bônus do clique ou "Respawn 12s".
	- Modelos são placeholders até a arte final (Etapa 15).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureConfig = require(Shared.Config.CreatureConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local Remotes = require(Shared.Remotes)
local PanelManager = require(script.Parent.Parent.Modules.PanelManager)
local RifterViewport = require(script.Parent.Parent.Modules.RifterViewport)

local RiftersController = {}

local COLORS = {
	panel = Color3.fromRGB(20, 24, 40),
	card = Color3.fromRGB(34, 40, 64),
	viewport = Color3.fromRGB(46, 54, 84),
	text = Color3.fromRGB(240, 244, 255),
	muted = Color3.fromRGB(160, 170, 195),
	ok = Color3.fromRGB(110, 255, 140),
	dead = Color3.fromRGB(255, 120, 120),
}

type Entry = { uid: string, id: string, active: boolean }
type Card = { frame: Frame, status: TextLabel, spinner: PVInstance?, uid: string }

local list: { Entry } = {}
local cards: { Card } = {}
local menuButton: TextButton? = nil
local panel: Frame? = nil
local cardList: ScrollingFrame? = nil
local nextSlotLevel: number? = nil -- nível do próximo slot (vem no RifterList, Etapa 18)

local function corner(parent: Instance, radius: number)
	local ui = Instance.new("UICorner")
	ui.CornerRadius = UDim.new(0, radius)
	ui.Parent = parent
end

local function text(parent: Instance, name: string, value: string, props: { [string]: any }): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = COLORS.text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = value
	for key, item in props do
		(label :: any)[key] = item
	end
	label.Parent = parent
	return label
end

local function findModel(uid: string): Model?
	local dimensions = Workspace:FindFirstChild("Dimensions")
	if dimensions == nil then
		return nil
	end
	for _, dimension in dimensions:GetChildren() do
		local folder = dimension:FindFirstChild("Rifters")
		local model = folder and folder:FindFirstChild(uid)
		if model and model:IsA("Model") then
			return model
		end
	end
	return nil
end

local function statusText(def: CreatureConfig.CreatureDef, uid: string, active: boolean): (string, Color3)
	if not active then
		local more = if nextSlotLevel then ` · more slots at Lv {nextSlotLevel}` else ""
		return `Resting (no free slot){more}`, COLORS.muted
	end
	local model = findModel(uid)
	if model == nil then
		return "In your Rift", COLORS.muted
	end
	local deadUntil = model:GetAttribute("DeadUntil")
	if typeof(deadUntil) == "number" then
		local seconds = math.max(0, math.ceil(deadUntil - Workspace:GetServerTimeNow()))
		return `Knocked out · Respawn {seconds}s`, COLORS.dead
	end
	local boost = model:GetAttribute("ClickBoost")
	local suffix = if typeof(boost) == "number" and boost > 0 then ` · +{math.floor(boost * 100 + 0.5)}% speed` else ""
	local health = model:GetAttribute("Health")
	local hp = if typeof(health) == "number" then ` · HP {math.floor(health)}/{def.BaseStats.MaxHealth}` else ""
	local doing = if def.Role == "Collector"
		then "Collecting"
		elseif def.Role == "Gatherer" then "Carrying orbs"
		else "Fighting"
	local carrying = model:GetAttribute("Carrying")
	if def.Role == "Gatherer" and typeof(carrying) == "number" and def.Gatherer then
		doing ..= ` {carrying}/{def.Gatherer.Capacity}`
	end
	return doing .. hp .. suffix, COLORS.ok
end

local function passiveText(def: CreatureConfig.CreatureDef): string
	local passive = def.Passive
	if passive == nil then
		return ""
	end
	local parts = {}
	if passive.TeamEnergyBonus then
		table.insert(parts, `Team +{math.floor(passive.TeamEnergyBonus * 100 + 0.5)}%`)
	end
	if passive.ExtraDropChance then
		table.insert(parts, `{math.floor(passive.ExtraDropChance * 100 + 0.5)}% extra drop`)
	end
	return if #parts > 0 then " · " .. table.concat(parts, " · ") else ""
end

local function statsText(def: CreatureConfig.CreatureDef): string
	local stats = def.BaseStats
	if def.Role == "Gatherer" and def.Gatherer then
		return `Carries {def.Gatherer.Capacity} orbs · Speed {def.Gatherer.MoveSpeed} · HP {stats.MaxHealth}`
	end
	if def.Role == "Collector" then
		return `Energy {stats.Energy}/s · Power {stats.Power} · HP {stats.MaxHealth}{passiveText(def)}`
	end
	return `Power {stats.Power} · {stats.AttackInterval}s/hit · HP {stats.MaxHealth}{passiveText(def)}`
end

local function buildViewport(parent: Instance, def: CreatureConfig.CreatureDef?): PVInstance?
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Model"
	viewport.Position = UDim2.fromOffset(8, 8)
	viewport.Size = UDim2.fromOffset(84, 84)
	viewport.BackgroundColor3 = COLORS.viewport
	viewport.Ambient = Color3.fromRGB(200, 200, 210)
	viewport.LightDirection = Vector3.new(-1, -1, -1)
	viewport.Parent = parent
	corner(viewport, 10)
	return RifterViewport.fill(viewport, def)
end

local function rebuildCards()
	local container = cardList
	if container == nil then
		return
	end
	for _, card in cards do
		card.frame:Destroy()
	end
	table.clear(cards)
	for order, entry in list do
		local def = CreatureConfig[entry.id]
		local frame = Instance.new("Frame")
		frame.Name = entry.uid
		frame.LayoutOrder = order
		frame.Size = UDim2.new(1, -6, 0, 100)
		frame.BackgroundColor3 = COLORS.card
		frame.Parent = container
		corner(frame, 12)
		local spinner = buildViewport(frame, def)
		local rarity = if def then def.Rarity else "Common"
		local color = (RarityConfig.Colors :: any)[rarity] or COLORS.text
		text(frame, "Name", if def then def.DisplayName else entry.id, {
			Position = UDim2.fromOffset(104, 8),
			Size = UDim2.new(1, -116, 0, 26),
			TextColor3 = color,
		})
		text(frame, "Kind", `{rarity} · {if def then def.Role else "?"}`, {
			Position = UDim2.fromOffset(104, 36),
			Size = UDim2.new(1, -116, 0, 18),
			TextColor3 = COLORS.muted,
		})
		text(frame, "Stats", if def then statsText(def) else "", {
			Position = UDim2.fromOffset(104, 56),
			Size = UDim2.new(1, -116, 0, 16),
		})
		local status = text(frame, "Status", "", {
			Position = UDim2.fromOffset(104, 76),
			Size = UDim2.new(1, -116, 0, 15),
		})
		table.insert(cards, { frame = frame, status = status, spinner = spinner, uid = entry.uid })
	end
end

local function refreshStatus()
	for _, card in cards do
		local entry = nil
		for _, item in list do
			if item.uid == card.uid then
				entry = item
			end
		end
		local def = entry and CreatureConfig[entry.id]
		if def then
			local value, color = statusText(def, card.uid, (entry :: Entry).active)
			card.status.Text = value
			card.status.TextColor3 = color
		end
	end
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Rifters"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local button = Instance.new("TextButton")
	button.Name = "MenuButton"
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, 12, 0.5, 56)
	button.Size = UDim2.fromOffset(140, 46)
	button.BackgroundColor3 = COLORS.panel
	button.BackgroundTransparency = 0.15
	button.Font = Enum.Font.FredokaOne
	button.Text = "Rifters"
	button.TextScaled = true
	button.TextColor3 = COLORS.text
	button.Visible = false
	button.Parent = gui
	corner(button, 12)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = button
	Instance.new("UIScale").Parent = button
	menuButton = button

	local frame = Instance.new("Frame")
	frame.Name = "Panel"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.9, 0.85)
	frame.BackgroundColor3 = COLORS.panel
	frame.BackgroundTransparency = 0.08
	frame.Visible = false
	frame.Parent = gui
	corner(frame, 16)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(460, 420)
	constraint.Parent = frame
	panel = frame

	text(frame, "Title", "Your Rifters", {
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -80, 0, 34),
	})
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -12, 0, 12)
	close.Size = UDim2.fromOffset(34, 34)
	close.BackgroundColor3 = COLORS.card
	close.Font = Enum.Font.FredokaOne
	close.Text = "X"
	close.TextScaled = true
	close.TextColor3 = COLORS.text
	close.Parent = frame
	corner(close, 10)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Cards"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Position = UDim2.fromOffset(18, 58)
	scroll.Size = UDim2.new(1, -36, 1, -72)
	scroll.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
	cardList = scroll

	local function setOpen(open: boolean)
		frame.Visible = open
		if open then
			PanelManager.opened("Rifters")
			refreshStatus()
		end
	end
	PanelManager.register("Rifters", function()
		frame.Visible = false
	end)
	button.Activated:Connect(function()
		setOpen(not frame.Visible)
	end)
	close.Activated:Connect(function()
		setOpen(false)
	end)
end

function RiftersController:Start()
	build()
	Remotes.get("RifterList").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local newList: { Entry } = {}
		nextSlotLevel = nil
		for _, item in payload do
			if typeof(item) == "table" and typeof(item.uid) == "string" and typeof(item.id) == "string" then
				table.insert(newList, { uid = item.uid, id = item.id, active = item.active ~= false })
				if typeof(item.slotLevel) == "number" then
					nextSlotLevel = item.slotLevel
				end
			end
		end
		local grew = #newList > #list
		list = newList
		rebuildCards()
		local button = menuButton :: TextButton
		local wasVisible = button.Visible
		button.Visible = #list > 0
		if button.Visible and (grew or not wasVisible) then
			local scale = button:FindFirstChildOfClass("UIScale") :: UIScale
			scale.Scale = 1.25
			TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end)
	-- Modelos girando e status ao vivo enquanto o painel está aberto
	local elapsed = 0
	RunService.RenderStepped:Connect(function(dt)
		if panel == nil or not (panel :: Frame).Visible then
			return
		end
		for _, card in cards do
			if card.spinner then
				card.spinner:PivotTo(CFrame.Angles(0, os.clock() * 1.2, 0))
			end
		end
		elapsed += dt
		if elapsed >= 0.5 then
			elapsed = 0
			refreshStatus()
		end
	end)
end

return RiftersController
