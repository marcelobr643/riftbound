--!strict
--[[
	UIController
	Por enquanto: avisos rápidos (toasts) no topo da tela.
	O servidor manda avisos pelo remote Notify: { text, kind }.
	kind: "error" (vermelho), "success" (verde) ou "info" (branco).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Remotes)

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
	task.delay(TOAST_TIME, function()
		if token == toastToken then
			TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

function UIController:Start()
	Remotes.get("Notify").OnClientEvent:Connect(function(payload: { text: string, kind: string? })
		if typeof(payload) == "table" and typeof(payload.text) == "string" then
			self:Toast(payload.text, payload.kind)
		end
	end)
end

return UIController
