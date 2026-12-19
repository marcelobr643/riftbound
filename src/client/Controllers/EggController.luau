--!strict
--[[
	EggController
	Por enquanto só mostra "You hatched <Rifter>!" na cor da raridade.
	A cinemática da fenda Rift (D-056) entra na Etapa 11 e substitui isto.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureConfig = require(Shared.Config.CreatureConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local Remotes = require(Shared.Remotes)

local EggController = {}

local DISPLAY_TIME = 3

local label: TextLabel? = nil

local function getLabel(): TextLabel
	if label and label.Parent then
		return label
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "HatchNotice"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = playerGui
	local newLabel = Instance.new("TextLabel")
	newLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	newLabel.Position = UDim2.fromScale(0.5, 0.3)
	newLabel.Size = UDim2.fromScale(0.6, 0.1)
	newLabel.BackgroundTransparency = 1
	newLabel.Font = Enum.Font.FredokaOne
	newLabel.TextScaled = true
	newLabel.TextStrokeTransparency = 0
	newLabel.TextTransparency = 1
	newLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	newLabel.Parent = gui
	label = newLabel
	return newLabel
end

local function showHatch(info: { rifterId: string, rarity: string })
	local def = CreatureConfig[info.rifterId]
	local name = if def then def.DisplayName else info.rifterId
	local text = getLabel()
	text.Text = `You hatched {name}! ({info.rarity})`
	text.TextColor3 = (RarityConfig.Colors :: any)[info.rarity] or Color3.new(1, 1, 1)
	text.TextTransparency = 0
	text.TextStrokeTransparency = 0
	task.delay(DISPLAY_TIME, function()
		TweenService:Create(text, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)
end

function EggController:Start()
	Remotes.get("EggHatched").OnClientEvent:Connect(showHatch)
end

return EggController
