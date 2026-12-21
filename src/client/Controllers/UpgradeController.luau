--!strict
--[[
	UpgradeController
	Botão "Upgrades" e painel com os cards dos 3 upgrades globais (Etapa 7).
	Visual simples e limpo; a HUD definitiva entra na Etapa 12.

	- O botão só aparece quando o servidor libera o menu (50 Energy pela 1ª vez).
	- Cada card mostra nível, efeito atual → próximo, custo (Energy e minérios)
	  e o botão Buy. Upgrades travados aparecem apagados com a dica de liberação.
	- O servidor valida a compra. Compra boa: o card pulsa. Falha: o card treme
	  (o aviso com o motivo vem pelo Notify).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UpgradeConfig = require(Shared.Config.UpgradeConfig)
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local UpgradeMath = require(Shared.Modules.UpgradeMath)
local Remotes = require(Shared.Remotes)
local Sfx = require(script.Parent.Parent.Modules.Sfx)
local PanelManager = require(script.Parent.Parent.Modules.PanelManager)

local UpgradeController = {}

local COLORS = {
	panel = Color3.fromRGB(20, 24, 40),
	card = Color3.fromRGB(34, 40, 64),
	text = Color3.fromRGB(240, 244, 255),
	muted = Color3.fromRGB(160, 170, 195),
	buy = Color3.fromRGB(70, 200, 110),
	disabled = Color3.fromRGB(80, 86, 105),
	max = Color3.fromRGB(255, 205, 70),
}
local ORE_ORDER = { "Copper", "Iron", "Gold", "Diamond", "Ruby" }

type UpgradeEntry = { level: number, unlocked: boolean }
type Card = {
	frame: Frame,
	scale: UIScale,
	level: TextLabel,
	effect: TextLabel,
	cost: TextLabel,
	buy: TextButton,
}

local state = {
	menu = false,
	upgrades = {} :: { [string]: UpgradeEntry },
	ores = {} :: { [string]: number },
	energy = 0,
}
local cards: { [string]: Card } = {}
local menuButton: TextButton? = nil
local panel: Frame? = nil

local function corner(parent: Instance, radius: number)
	local ui = Instance.new("UICorner")
	ui.CornerRadius = UDim.new(0, radius)
	ui.Parent = parent
end

local function label(parent: Instance, name: string, props: { [string]: any }): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.FredokaOne
	text.TextColor3 = COLORS.text
	text.TextScaled = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	for key, value in props do
		(text :: any)[key] = value
	end
	text.Parent = parent
	return text
end

local function pulse(scale: UIScale, size: number)
	scale.Scale = size
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function shake(frame: Frame)
	local origin = frame.Position
	task.spawn(function()
		for _, offset in { 8, -8, 5, -5, 0 } do
			frame.Position = origin + UDim2.fromOffset(offset, 0)
			task.wait(0.04)
		end
		frame.Position = origin
	end)
end

local function buildCard(def: UpgradeConfig.UpgradeDef, parent: Instance): Card
	local frame = Instance.new("Frame")
	frame.Name = def.Id
	frame.LayoutOrder = def.Order
	frame.Size = UDim2.new(1, -6, 0, 96)
	frame.BackgroundColor3 = COLORS.card
	frame.Parent = parent
	corner(frame, 12)
	local scale = Instance.new("UIScale")
	scale.Parent = frame

	label(frame, "Title", {
		Text = def.DisplayName,
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(0.6, -12, 0, 24),
	})
	local level = label(frame, "Level", {
		Position = UDim2.new(0.6, 0, 0, 8),
		Size = UDim2.new(0.4, -12, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = COLORS.muted,
	})
	local effect = label(frame, "Effect", {
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -124, 0, 22),
	})
	local cost = label(frame, "Cost", {
		Position = UDim2.fromOffset(12, 64),
		Size = UDim2.new(1, -124, 0, 20),
		TextColor3 = COLORS.muted,
	})

	local buy = Instance.new("TextButton")
	buy.Name = "Buy"
	buy.AnchorPoint = Vector2.new(1, 1)
	buy.Position = UDim2.new(1, -12, 1, -12)
	buy.Size = UDim2.fromOffset(96, 40)
	buy.Font = Enum.Font.FredokaOne
	buy.TextScaled = true
	buy.TextColor3 = COLORS.text
	buy.AutoButtonColor = true
	buy.Parent = frame
	corner(buy, 10)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.Parent = buy
	buy.Activated:Connect(function()
		-- Sem Energy o pedido vai mesmo assim: o servidor responde o motivo e o card treme.
		local entry = state.upgrades[def.Id]
		if entry and entry.unlocked and entry.level < def.MaxLevel then
			Remotes.get("UpgradeRequest"):FireServer(def.Id)
		end
	end)

	return { frame = frame, scale = scale, level = level, effect = effect, cost = cost, buy = buy }
end

local function costText(cost: UpgradeMath.Cost): (string, boolean)
	local parts = { `{NumberFormatter.format(cost.Energy)} Energy` }
	local affordable = state.energy >= cost.Energy
	for _, ore in ORE_ORDER do
		local need = cost.Ores[ore]
		if need then
			table.insert(parts, `{NumberFormatter.format(need)} {ore}`)
			if (state.ores[ore] or 0) < need then
				affordable = false
			end
		end
	end
	return table.concat(parts, " + "), affordable
end

local function refreshCard(def: UpgradeConfig.UpgradeDef)
	local card = cards[def.Id]
	if card == nil then
		return
	end
	local entry = state.upgrades[def.Id] or { level = 0, unlocked = false }
	local level = entry.level
	card.level.Text = `Lv {level}/{def.MaxLevel}`

	if not entry.unlocked then
		card.frame.BackgroundTransparency = 0.5
		card.effect.Text = def.Description
		card.cost.Text = def.LockedHint
		card.buy.Text = "Locked"
		card.buy.BackgroundColor3 = COLORS.disabled
		card.buy.Active = false
		return
	end
	card.frame.BackgroundTransparency = 0
	if level >= def.MaxLevel then
		card.effect.Text = `{def.EffectLabel} {UpgradeMath.formatEffect(def, level)}`
		card.cost.Text = def.Description
		card.buy.Text = "MAX"
		card.buy.BackgroundColor3 = COLORS.max
		card.buy.Active = false
		return
	end
	card.effect.Text =
		`{def.EffectLabel} {UpgradeMath.formatEffect(def, level)} → {UpgradeMath.formatEffect(def, level + 1)}`
	local text, affordable = costText(UpgradeMath.getCost(def, level))
	card.cost.Text = text
	card.buy.Text = "Buy"
	card.buy.BackgroundColor3 = if affordable then COLORS.buy else COLORS.disabled
	card.buy.Active = true
end

local function refreshAll()
	if menuButton then
		local wasVisible = menuButton.Visible
		menuButton.Visible = state.menu
		if state.menu and not wasVisible then
			pulse(menuButton:FindFirstChildOfClass("UIScale") :: UIScale, 0.2)
		end
	end
	for _, def in UpgradeMath.sorted() do
		refreshCard(def)
	end
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Upgrades"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local button = Instance.new("TextButton")
	button.Name = "MenuButton"
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, 12, 0.5, 0)
	button.Size = UDim2.fromOffset(140, 46)
	button.BackgroundColor3 = COLORS.panel
	button.BackgroundTransparency = 0.15
	button.Font = Enum.Font.FredokaOne
	button.Text = "Upgrades"
	button.TextScaled = true
	button.TextColor3 = COLORS.text
	button.Visible = false
	button.Parent = gui
	corner(button, 12)
	Instance.new("UIScale").Parent = button
	local buttonPadding = Instance.new("UIPadding")
	buttonPadding.PaddingTop = UDim.new(0, 8)
	buttonPadding.PaddingBottom = UDim.new(0, 8)
	buttonPadding.Parent = button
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
	constraint.MaxSize = Vector2.new(440, 400)
	constraint.Parent = frame
	local panelScale = Instance.new("UIScale")
	panelScale.Parent = frame
	panel = frame

	label(frame, "Title", {
		Text = "Upgrades",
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

	local list = Instance.new("ScrollingFrame")
	list.Name = "Cards"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.Position = UDim2.fromOffset(18, 58)
	list.Size = UDim2.new(1, -36, 1, -72)
	list.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	for _, def in UpgradeMath.sorted() do
		cards[def.Id] = buildCard(def, list)
	end

	local function setOpen(open: boolean)
		frame.Visible = open
		if open then
			PanelManager.opened("Upgrades")
			refreshAll()
			pulse(panelScale, 0.9)
		end
	end
	PanelManager.register("Upgrades", function()
		frame.Visible = false
	end)
	button.Activated:Connect(function()
		setOpen(not frame.Visible)
	end)
	close.Activated:Connect(function()
		setOpen(false)
	end)
end

function UpgradeController:IsOpen(): boolean
	return panel ~= nil and (panel :: Frame).Visible
end

function UpgradeController:Start()
	build()

	Remotes.get("UpgradeState").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or typeof(payload.upgrades) ~= "table" then
			return
		end
		-- Nível subiu: pulso no card.
		for id, entry in payload.upgrades do
			local old = state.upgrades[id]
			local card = cards[id]
			if old and card and typeof(entry) == "table" and entry.level > old.level then
				pulse(card.scale, 1.06)
			end
		end
		state.menu = payload.menu == true
		state.upgrades = payload.upgrades
		state.ores = if typeof(payload.ores) == "table" then payload.ores else {}
		refreshAll()
	end)
	Remotes.get("StateUpdate").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) == "table" and typeof(payload.Energy) == "number" then
			state.energy = payload.Energy
			refreshAll()
		end
	end)
	Remotes.get("Notify").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) == "table" and payload.kind == "success" and typeof(payload.upgradeId) == "string" then
			Sfx.play("UpgradeBuy")
		end
		if typeof(payload) == "table" and payload.kind == "error" and typeof(payload.upgradeId) == "string" then
			local card = cards[payload.upgradeId]
			if card then
				shake(card.frame)
			end
		end
	end)
end

return UpgradeController
