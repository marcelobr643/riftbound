--!strict
--[[
	SurgeController
	Rift Surge no cliente (Etapa 17; doc 15).

	- Desenha o círculo dourado no chão (só para o dono), com um feixe de luz,
	  um disco que cresce com o progresso e um letreiro com barra e tempo.
	- Na primeira vez mostra a dica "Stand in the circle!".
	- Completo: impact frame forte (D-066) e "Energy x2 · 18s" acima da barra
	  de instabilidade. Expirado: o círculo só some, sem penalidade.
	- Quem decide se o jogador está dentro é o servidor; aqui é só visual.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local ImpactFrame = require(script.Parent.Parent.Modules.ImpactFrame)
local Sfx = require(script.Parent.Parent.Modules.Sfx)

local SurgeController = {}

local GOLD = Color3.fromRGB(255, 176, 40)
local GOLD_LIGHT = Color3.fromRGB(255, 236, 160)
local PANEL = Color3.fromRGB(20, 24, 40)

type View = {
	id: string,
	model: Model,
	fill: BasePart,
	ring: BasePart,
	beam: BasePart,
	bar: Frame,
	timer: TextLabel,
	radius: number,
	endsAt: number,
	progress: number,
	shown: number, -- progresso desenhado (suaviza)
}

local view: View? = nil
local buffLabel: TextLabel? = nil
local buffEndsAt = 0
local buffMultiplier = 1

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function part(model: Model, name: string, props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = model
	return p
end

-- Cilindro deitado (o eixo do cilindro no Roblox é X): disco no chão.
local function disk(position: Vector3, height: number): CFrame
	return CFrame.new(position + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
end

local function round(parent: Instance, radius: UDim)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
end

local function clear()
	local current = view
	view = nil
	if current then
		local model = current.model
		for _, child in model:GetDescendants() do
			if child:IsA("BasePart") then
				TweenService:Create(child, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end
		task.delay(0.45, function()
			model:Destroy()
		end)
	end
end

local function build(payload: any)
	clear()
	local position: Vector3 = payload.position
	local radius: number = payload.radius
	local model = Instance.new("Model")
	model.Name = "RiftSurge"

	local ringCFrame = disk(position, 0.3)
	local ring = part(model, "Ring", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.3, radius * 2, radius * 2),
		CFrame = ringCFrame,
		Color = GOLD,
		Material = Enum.Material.SmoothPlastic, -- Neon fica amarelo-limão com a luz verde da caverna
		Transparency = 0.3,
	})
	local fill = part(model, "Fill", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.4, 0.1, 0.1),
		CFrame = disk(position, 0.4),
		Color = GOLD_LIGHT,
		Transparency = 0.25,
	})
	local beam = part(model, "Beam", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(30, radius * 1.6, radius * 1.6),
		CFrame = CFrame.new(position + Vector3.new(0, 15, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = GOLD,
		Transparency = 0.88,
	})
	local light = Instance.new("PointLight")
	light.Color = GOLD
	light.Range = radius * 3
	light.Brightness = 2
	light.Parent = ring

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Label"
	billboard.Size = UDim2.fromOffset(220, 86)
	billboard.StudsOffset = Vector3.new(0, 7, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 140
	billboard.Parent = ring
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 30)
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.Text = "RIFT SURGE"
	title.TextColor3 = GOLD
	title.TextStrokeTransparency = 0.1
	title.Parent = billboard
	local back = Instance.new("Frame")
	back.Position = UDim2.fromOffset(20, 34)
	back.Size = UDim2.new(1, -40, 0, 14)
	back.BackgroundColor3 = PANEL
	back.BackgroundTransparency = 0.2
	back.Parent = billboard
	round(back, UDim.new(1, 0))
	local stroke = Instance.new("UIStroke")
	stroke.Color = GOLD
	stroke.Thickness = 2
	stroke.Parent = back
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(0, 1)
	bar.BackgroundColor3 = GOLD_LIGHT
	bar.Parent = back
	round(bar, UDim.new(1, 0))
	local timer = Instance.new("TextLabel")
	timer.BackgroundTransparency = 1
	timer.Position = UDim2.fromOffset(0, 52)
	timer.Size = UDim2.new(1, 0, 0, 22)
	timer.Font = Enum.Font.FredokaOne
	timer.TextScaled = true
	timer.TextColor3 = Color3.new(1, 1, 1)
	timer.TextStrokeTransparency = 0.2
	timer.Parent = billboard

	model.Parent = Workspace
	view = {
		id = payload.id,
		model = model,
		fill = fill,
		ring = ring,
		beam = beam,
		bar = bar,
		timer = timer,
		radius = radius,
		endsAt = payload.endsAt,
		progress = 0,
		shown = 0,
	}
	if payload.first then
		timer.Text = "Stand in the circle!"
	end

	-- Entrada: o anel cresce do centro
	local full = ring.Size
	ring.Size = Vector3.new(full.X, 0.1, 0.1)
	TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Back), { Size = full }):Play()
end

local function buildBuffLabel()
	local gui = Instance.new("ScreenGui")
	gui.Name = "RiftSurge"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 7
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.Name = "Buff"
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.new(0.5, 0, 1, -76)
	label.Size = UDim2.fromOffset(220, 30)
	label.BackgroundColor3 = PANEL
	label.BackgroundTransparency = 0.15
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = GOLD
	label.Visible = false
	label.Parent = gui
	round(label, UDim.new(0, 10))
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.Parent = label
	buffLabel = label
end

local function onEnd(payload: any)
	local current = view
	if current == nil or current.id ~= payload.id then
		return
	end
	if payload.result == "Complete" then
		current.bar.Size = UDim2.fromScale(1, 1)
		ImpactFrame.play(current.ring, "strong", GOLD)
		Sfx.play("SurgeComplete")
		buffMultiplier = if typeof(payload.multiplier) == "number" then payload.multiplier else 1
		buffEndsAt = if typeof(payload.endsAt) == "number" then payload.endsAt else 0
	end
	clear()
end

function SurgeController:Start()
	buildBuffLabel()
	Remotes.get("SurgeStart").OnClientEvent:Connect(function(payload: any)
		if
			typeof(payload) == "table"
			and typeof(payload.id) == "string"
			and typeof(payload.position) == "Vector3"
			and typeof(payload.radius) == "number"
			and typeof(payload.endsAt) == "number"
		then
			build(payload)
			Sfx.play("SurgeAppear")
		end
	end)
	Remotes.get("SurgeProgress").OnClientEvent:Connect(function(payload: any)
		local current = view
		if
			current
			and typeof(payload) == "table"
			and payload.id == current.id
			and typeof(payload.progress) == "number"
		then
			current.progress = math.clamp(payload.progress, 0, 1)
		end
	end)
	Remotes.get("SurgeEnd").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) == "table" then
			onEnd(payload)
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		local current = view
		if current then
			current.shown += (current.progress - current.shown) * math.min(1, dt * 12)
			local diameter = math.max(0.1, current.radius * 2 * current.shown)
			local fill = current.fill
			fill.Size = Vector3.new(fill.Size.X, diameter, diameter)
			current.bar.Size = UDim2.fromScale(current.shown, 1)
			local pulse = 0.5 + 0.5 * math.sin(os.clock() * 4)
			current.ring.Transparency = 0.2 + 0.2 * pulse
			current.beam.Transparency = 0.84 + 0.08 * pulse
			local left = math.max(0, math.ceil(current.endsAt - serverNow()))
			if current.timer.Text ~= "Stand in the circle!" or current.shown > 0.02 then
				current.timer.Text = `{left}s`
			end
		end
		local label = buffLabel
		if label then
			local left = buffEndsAt - serverNow()
			label.Visible = left > 0 and buffMultiplier > 1
			if label.Visible then
				label.Text = `Surge · Energy x{buffMultiplier} · {math.ceil(left)}s`
			end
		end
	end)
end

return SurgeController
