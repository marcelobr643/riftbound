--!strict
--[[
	GathererController
	Mostra a carga dos Rifters carregadores (D-075): bolinhas acima da cabeça,
	cheias para cada orbe que ele leva ("●●●○○"). Só na dimensão do jogador.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Sfx = require(script.Parent.Parent.Modules.Sfx)

local GathererController = {}

local ORB_COLOR = Color3.fromRGB(110, 235, 255)
local CAPACITY = 5 -- só para desenhar; o limite real fica no servidor (CreatureConfig)
local lastCount: { [Model]: number } = {}

local function label(model: Model): TextLabel?
	local base = model.PrimaryPart
	if base == nil then
		return nil
	end
	local billboard = base:FindFirstChild("Carry") :: BillboardGui?
	if billboard == nil then
		local gui = Instance.new("BillboardGui")
		gui.Name = "Carry"
		gui.Size = UDim2.fromOffset(130, 26)
		gui.StudsOffset = Vector3.new(0, ((model:GetAttribute("HalfHeight") :: number?) or 1.5) + 0.8, 0)
		gui.MaxDistance = 80
		gui.AlwaysOnTop = true -- não some atrás dos orbes
		gui.LightInfluence = 0 -- não apaga na caverna escura
		gui.Parent = base
		local text = Instance.new("TextLabel")
		text.Name = "Dots"
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.TextColor3 = ORB_COLOR
		text.TextStrokeTransparency = 0
		text.TextStrokeColor3 = Color3.fromRGB(10, 30, 50)
		text.Parent = gui
		billboard = gui
	end
	return (billboard :: BillboardGui):FindFirstChild("Dots") :: TextLabel?
end

local function refresh()
	local index = Players.LocalPlayer:GetAttribute("PlotIndex")
	local dimensions = Workspace:FindFirstChild("Dimensions")
	local dimension = dimensions and dimensions:FindFirstChild(`VerdantRift_{index}`)
	local rifters = dimension and dimension:FindFirstChild("Rifters")
	if rifters == nil then
		return
	end
	for model in lastCount do
		if model.Parent == nil then
			lastCount[model] = nil
		end
	end
	for _, model in rifters:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("Role") == "Gatherer" then
			local dots = label(model)
			local count = model:GetAttribute("Carrying")
			if dots then
				local n = if typeof(count) == "number" then math.clamp(count, 0, CAPACITY) else 0
				dots.Text = string.rep("●", n) .. string.rep("○", CAPACITY - n)
				if n == 0 and (lastCount[model] or 0) > 0 then
					Sfx.play("Deliver") -- entregou no portal
				end
				lastCount[model] = n
			end
		end
	end
end

function GathererController:Start()
	task.spawn(function()
		while true do
			task.wait(0.25)
			local ok, err = pcall(refresh)
			if not ok then
				warn(`[GathererController] {err}`)
			end
		end
	end)
end

return GathererController
