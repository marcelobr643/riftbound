--!strict
--[[
	SettingsController
	Botão de som no lado direito da tela (Etapa 23): "Sound: On" / "Sound: Off".
	A escolha fica salva no perfil (SettingsService → atributo SfxMuted).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Remotes)

local SettingsController = {}

function SettingsController:Start()
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "Settings"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")

	local button = Instance.new("TextButton")
	button.Name = "SoundToggle"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -12, 0.5, 0)
	button.Size = UDim2.fromOffset(120, 36)
	button.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
	button.BackgroundTransparency = 0.15
	button.Font = Enum.Font.FredokaOne
	button.TextScaled = true
	button.TextColor3 = Color3.fromRGB(240, 244, 255)
	button.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = button
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.Parent = button

	local function refresh()
		local muted = player:GetAttribute("SfxMuted") == true
		button.Text = if muted then "Sound: Off" else "Sound: On"
		button.TextColor3 = if muted then Color3.fromRGB(160, 170, 195) else Color3.fromRGB(240, 244, 255)
	end
	player:GetAttributeChangedSignal("SfxMuted"):Connect(refresh)
	refresh()
	button.Activated:Connect(function()
		Remotes.get("SettingToggle"):FireServer("SfxMuted")
	end)
end

return SettingsController
