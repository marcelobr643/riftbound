--!strict
--[[
	UIController
	- Avisos rápidos (toasts) no topo da tela. O servidor manda pelo remote
	  Notify: { text, kind }. kind: "error" (vermelho), "success" (verde) ou "info".
	- Contador de Energy (StateUpdate). Placeholder simples e limpo: a HUD
	  definitiva entra na Etapa 12. No começo a UI mostra só a Energy (plano 13 §3).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local OreConfig = require(Shared.Config.OreConfig)
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local Remotes = require(Shared.Remotes)
local Sfx = require(script.Parent.Parent.Modules.Sfx)

local UIController = {}

local KIND_COLORS = {
	error = Color3.fromRGB(255, 90, 90),
	success = Color3.fromRGB(110, 255, 140),
	info = Color3.fromRGB(255, 255, 255),
}
local TOAST_TIME = 2

local toastLabel: TextLabel? = nil
local toastToken = 0

local function getToastLabel(): TextLabel
	if toastLabel and toastLabel.Parent then
		return toastLabel
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "Toasts"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 10
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, 0.12)
	label.Size = UDim2.fromScale(0.5, 0.05)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextStrokeTransparency = 0
	label.TextTransparency = 1
	label.Parent = gui
	toastLabel = label
	return label
end

function UIController:Toast(text: string, kind: string?)
	local label = getToastLabel()
	toastToken += 1
	local token = toastToken
	label.Text = text
	label.TextColor3 = (KIND_COLORS :: any)[kind or "info"] or KIND_COLORS.info
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0
	-- Textos longos ficam mais tempo na tela
	task.delay(math.max(TOAST_TIME, #text / 16), function()
		if token == toastToken then
			TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

-- Contador de Energy -------------------------------------------------------

local energyLabel: TextLabel? = nil
local rateLabel: TextLabel? = nil
local energyScale: UIScale? = nil
local counterFrame: Frame? = nil
local oresLabel: TextLabel? = nil
local shownEnergy = 0

local function buildEnergyCounter()
	local gui = Instance.new("ScreenGui")
	gui.Name = "HUD"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Name = "EnergyCounter"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 8)
	frame.Size = UDim2.fromOffset(220, 58)
	counterFrame = frame
	frame.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
	frame.BackgroundTransparency = 0.25
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = frame
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	energyScale = scale

	local amount = Instance.new("TextLabel")
	amount.Name = "Amount"
	amount.BackgroundTransparency = 1
	amount.Position = UDim2.fromOffset(10, 4)
	amount.Size = UDim2.new(1, -20, 0, 32)
	amount.Font = Enum.Font.FredokaOne
	amount.TextScaled = true
	amount.TextColor3 = EconomyConfig.OrbColor
	amount.TextStrokeTransparency = 0.4
	amount.Text = "0 Energy"
	amount.Parent = frame
	energyLabel = amount

	local rate = Instance.new("TextLabel")
	rate.Name = "Rate"
	rate.BackgroundTransparency = 1
	rate.Position = UDim2.fromOffset(10, 36)
	rate.Size = UDim2.new(1, -20, 0, 18)
	rate.Font = Enum.Font.FredokaOne
	rate.TextScaled = true
	rate.TextColor3 = Color3.fromRGB(200, 210, 230)
	rate.Text = ""
	rate.Parent = frame
	rateLabel = rate

	-- Minérios (só aparece quando o jogador tem algum)
	local ores = Instance.new("TextLabel")
	ores.Name = "Ores"
	ores.BackgroundTransparency = 1
	ores.Position = UDim2.fromOffset(10, 56)
	ores.Size = UDim2.new(1, -20, 0, 16)
	ores.Font = Enum.Font.FredokaOne
	ores.TextScaled = true
	ores.TextColor3 = Color3.fromRGB(230, 190, 150)
	ores.Text = ""
	ores.Visible = false
	ores.Parent = frame
	oresLabel = ores
end

function UIController:SetEnergy(energy: number, energyPerSecond: number)
	if energyLabel == nil then
		buildEnergyCounter()
	end
	local label = energyLabel :: TextLabel
	label.Text = `{NumberFormatter.format(energy)} Energy`
	local rate = rateLabel :: TextLabel
	rate.Text = if energyPerSecond > 0 then NumberFormatter.formatRate(energyPerSecond) else ""
	-- Pulo curto quando a Energy sobe (coleta)
	if energy > shownEnergy and energyScale then
		energyScale.Scale = 1.12
		TweenService:Create(energyScale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	shownEnergy = energy
end

function UIController:SetOres(ores: { [string]: number })
	if counterFrame == nil then
		buildEnergyCounter()
	end
	local parts = {}
	for _, ore in OreConfig.Order do
		local amount = ores[ore]
		if typeof(amount) == "number" and amount > 0 then
			table.insert(parts, `{NumberFormatter.format(amount)} {ore}`)
		end
	end
	local label = oresLabel :: TextLabel
	label.Text = table.concat(parts, " · ")
	label.Visible = #parts > 0
	local frame = counterFrame :: Frame
	frame.Size = UDim2.fromOffset(220, if #parts > 0 then 78 else 58)
end

function UIController:Start()
	Remotes.get("UpgradeState").OnClientEvent:Connect(function(state: any)
		if typeof(state) == "table" and typeof(state.ores) == "table" then
			self:SetOres(state.ores)
		end
	end)
	Remotes.get("StateUpdate").OnClientEvent:Connect(function(state: any)
		if typeof(state) == "table" and typeof(state.Energy) == "number" then
			local eps = if typeof(state.EnergyPerSecond) == "number" then state.EnergyPerSecond else 0
			self:SetEnergy(state.Energy, eps)
		end
	end)
	Remotes.get("Notify").OnClientEvent:Connect(function(payload: { text: string, kind: string? })
		if typeof(payload) == "table" and typeof(payload.text) == "string" then
			self:Toast(payload.text, payload.kind)
			if payload.kind == "error" then
				Sfx.play("Error")
			end
		end
	end)
end

return UIController
