--!strict
--[[
	SettingsController
	Botões "Sound: On/Off" e "Music: On/Off" no lado direito da tela (Etapa 23).
	A escolha fica salva no perfil (SettingsService → atributos SfxMuted/MusicMuted).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Remotes)

local SettingsController = {}

local function toggleButton(gui: ScreenGui, attribute: string, label: string, offsetY: number)
	local player = Players.LocalPlayer
	local button = Instance.new("TextButton")
	button.Name = attribute
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -12, 0.5, offsetY)
	button.Size = UDim2.fromOffset(120, 36)
	button.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
	button.BackgroundTransparency = 0.15
	button.Font = Enum.Font.FredokaOne
	button.TextScaled = true
	button.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = button
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.Parent = button

	local function refresh()
		local muted = player:GetAttribute(attribute) == true
		button.Text = `{label}: {if muted then "Off" else "On"}`
		button.TextColor3 = if muted then Color3.fromRGB(160, 170, 195) else Color3.fromRGB(240, 244, 255)
	end
	player:GetAttributeChangedSignal(attribute):Connect(refresh)
	refresh()
	button.Activated:Connect(function()
		Remotes.get("SettingToggle"):FireServer(attribute)
	end)
end

function SettingsController:Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Settings"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	toggleButton(gui, "SfxMuted", "Sound", -22)
	toggleButton(gui, "MusicMuted", "Music", 22)
end

return SettingsController
