--!strict
--[[
	ModelFx — efeitos visuais locais em modelos (só neste cliente).
		ModelFx.bounce(model, scale?)          -- pulinho: aumenta e volta
		ModelFx.floatingText(model, text, color) -- texto que sobe e some
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ModelFx = {}

local BOUNCE_TIME = 0.08
local bouncing: { [Model]: boolean } = {}

function ModelFx.bounce(model: Model, scale: number?)
	if bouncing[model] or model.Parent == nil then
		return
	end
	bouncing[model] = true
	local value = Instance.new("NumberValue")
	value.Value = 1
	local connection = value.Changed:Connect(function(current)
		if model.Parent then
			model:ScaleTo(current)
		end
	end)
	local up = TweenService:Create(value, TweenInfo.new(BOUNCE_TIME, Enum.EasingStyle.Quad), { Value = scale or 1.12 })
	local down = TweenService:Create(value, TweenInfo.new(BOUNCE_TIME * 1.5, Enum.EasingStyle.Back), { Value = 1 })
	up.Completed:Once(function()
		down:Play()
	end)
	down.Completed:Once(function()
		connection:Disconnect()
		value:Destroy()
		if model.Parent then
			model:ScaleTo(1)
		end
		bouncing[model] = nil
	end)
	up:Play()
end

function ModelFx.floatingText(model: Model, text: string, color: Color3)
	local adornee = model.PrimaryPart
	if adornee == nil then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(80, 30)
	gui.StudsOffset = Vector3.new(math.random(-15, 15) / 10, adornee.Size.Y / 2 + 1, 0)
	gui.AlwaysOnTop = true
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local info = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(gui, info, { StudsOffset = gui.StudsOffset + Vector3.new(0, 2.5, 0) }):Play()
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.65, function()
		gui:Destroy()
	end)
end

return ModelFx
