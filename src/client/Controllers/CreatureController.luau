--!strict
--[[
	CreatureController
	Efeitos locais de Rifters e inimigos na dimensão (Etapa 8). Só visual;
	o servidor decide vida, dano e morte pelos atributos dos modelos.

	- Barra de vida acima de cada modelo (inimigos sempre; Rifters só quando
	  feridos ou mortos).
	- Número de dano subindo quando a vida cai.
	- Pulinho de ataque quando o atributo AttackAt muda.
	- Rifter morto: "Respawn 23s" contando (DeadUntil, horário do servidor).
	- Inimigo derrotado: some encolhendo, com impact frame (D-066). Forte se o
	  golpe final foi deste jogador; leve se ele está perto.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Client = script.Parent.Parent
local ImpactFrame = require(Client.Modules.ImpactFrame)
local Sfx = require(Client.Modules.Sfx)
local ModelFx = require(Client.Modules.ModelFx)
local RifterAnimator = require(Client.Modules.RifterAnimator)

local CreatureController = {}

local BAR_WIDTH = 70
local NEAR_DISTANCE = 70
local COLORS = {
	barBack = Color3.fromRGB(25, 25, 35),
	rifter = Color3.fromRGB(90, 230, 120),
	enemy = Color3.fromRGB(240, 80, 80),
	dead = Color3.fromRGB(150, 150, 160),
	damageEnemy = Color3.fromRGB(255, 240, 120),
	damageRifter = Color3.fromRGB(255, 130, 90),
}

type Watched = {
	model: Model,
	isEnemy: boolean,
	gui: BillboardGui?,
	fill: Frame?,
	status: TextLabel?,
	lastHealth: number,
	animated: RifterAnimator.Animated?,
}

local watched: { [Model]: Watched } = {}

local function getNumber(model: Model, name: string): number?
	local value = model:GetAttribute(name)
	return if typeof(value) == "number" then value else nil
end

local function ensureGui(entry: Watched): (BillboardGui?, Frame?, TextLabel?)
	if entry.gui and entry.gui.Parent then
		return entry.gui, entry.fill, entry.status
	end
	local adornee = entry.model.PrimaryPart
	if adornee == nil then
		return nil, nil, nil
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "HealthBar"
	gui.Size = UDim2.fromOffset(BAR_WIDTH, 22)
	gui.StudsOffset = Vector3.new(0, adornee.Size.Y / 2 + 1, 0)
	gui.MaxDistance = 80
	gui.Adornee = adornee
	local back = Instance.new("Frame")
	back.Name = "Back"
	back.AnchorPoint = Vector2.new(0.5, 1)
	back.Position = UDim2.fromScale(0.5, 1)
	back.Size = UDim2.new(1, 0, 0, 8)
	back.BackgroundColor3 = COLORS.barBack
	back.BorderSizePixel = 0
	back.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = back
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = if entry.isEnemy then COLORS.enemy else COLORS.rifter
	fill.BorderSizePixel = 0
	fill.Parent = back
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill
	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Size = UDim2.new(1, 40, 0, 14)
	status.Position = UDim2.fromOffset(-20, -2)
	status.Font = Enum.Font.FredokaOne
	status.TextScaled = true
	status.TextColor3 = Color3.new(1, 1, 1)
	status.TextStrokeTransparency = 0.3
	status.Text = ""
	status.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	entry.gui = gui
	entry.fill = fill
	entry.status = status
	return gui, fill, status
end

local function refresh(entry: Watched)
	local model = entry.model
	local health = getNumber(model, "Health") or 0
	local maxHealth = getNumber(model, "MaxHealth") or 1
	local deadUntil = getNumber(model, "DeadUntil")
	local showBar = entry.isEnemy or health < maxHealth or deadUntil ~= nil
	if not showBar then
		if entry.gui then
			entry.gui.Enabled = false
		end
		return
	end
	local gui, fill, status = ensureGui(entry)
	if gui == nil or fill == nil or status == nil then
		return
	end
	gui.Enabled = true
	local ratio = math.clamp(health / maxHealth, 0, 1)
	TweenService:Create(fill, TweenInfo.new(0.12), { Size = UDim2.fromScale(ratio, 1) }):Play()
	if deadUntil then
		local seconds = math.max(0, math.ceil(deadUntil - Workspace:GetServerTimeNow()))
		status.Text = `Respawn {seconds}s`
		fill.BackgroundColor3 = COLORS.dead
	else
		status.Text = ""
		fill.BackgroundColor3 = if entry.isEnemy then COLORS.enemy else COLORS.rifter
	end
end

local function onHealthChanged(entry: Watched)
	local health = getNumber(entry.model, "Health") or 0
	local lost = entry.lastHealth - health
	entry.lastHealth = health
	if lost > 0.05 then
		local rounded = math.floor(lost * 10 + 0.5) / 10
		local text = if lost >= 10 or rounded % 1 == 0
			then tostring(math.floor(lost + 0.5))
			else string.format("%.1f", rounded)
		ModelFx.floatingText(entry.model, `-{text}`, if entry.isEnemy then COLORS.damageEnemy else COLORS.damageRifter)
	end
	refresh(entry)
end

local function isNear(model: Model): boolean
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root ~= nil and (root.Position - model:GetPivot().Position).Magnitude <= NEAR_DISTANCE
end

local function onEnemyDead(entry: Watched)
	local model = entry.model
	local killedBy = getNumber(model, "KilledBy")
	if killedBy == Players.LocalPlayer.UserId then
		ImpactFrame.play(model, "strong")
		Sfx.play("EnemyDefeat")
	elseif isNear(model) then
		ImpactFrame.play(model, "light")
		Sfx.play("EnemyDefeat")
	end
	-- Encolhe e some (o servidor destrói o modelo logo depois)
	local value = Instance.new("NumberValue")
	value.Value = 1
	value.Changed:Connect(function(scale)
		if model.Parent then
			model:ScaleTo(math.max(scale, 0.05))
		end
	end)
	local tween = TweenService:Create(value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Value = 0.05,
	})
	tween.Completed:Once(function()
		value:Destroy()
	end)
	task.delay(4 / 60, function()
		tween:Play() -- pequena pausa antes de sumir (hit-stop)
	end)
	if entry.gui then
		entry.gui.Enabled = false
	end
end

local function watch(model: Instance, isEnemy: boolean)
	if not model:IsA("Model") or watched[model] then
		return
	end
	local entry: Watched = {
		model = model,
		isEnemy = isEnemy,
		gui = nil,
		fill = nil,
		status = nil,
		lastHealth = getNumber(model, "Health") or 0,
		animated = if isEnemy then nil else RifterAnimator.attach(model),
	}
	watched[model] = entry
	model:GetAttributeChangedSignal("Health"):Connect(function()
		onHealthChanged(entry)
	end)
	model:GetAttributeChangedSignal("DeadUntil"):Connect(function()
		refresh(entry)
	end)
	if entry.animated == nil then
		-- Placeholder sem rig: pulinho de ataque
		model:GetAttributeChangedSignal("AttackAt"):Connect(function()
			ModelFx.bounce(model, 1.15)
		end)
	end
	if isEnemy then
		model:GetAttributeChangedSignal("Dead"):Connect(function()
			if model:GetAttribute("Dead") == true then
				onEnemyDead(entry)
			end
		end)
	end
	model.Destroying:Once(function()
		if entry.gui then
			entry.gui:Destroy()
		end
		watched[model] = nil
	end)
	refresh(entry)
end

local function watchFolder(folder: Instance, isEnemy: boolean)
	for _, child in folder:GetChildren() do
		watch(child, isEnemy)
	end
	folder.ChildAdded:Connect(function(child)
		watch(child, isEnemy)
	end)
end

local function watchDimension(dimension: Instance)
	local function onChild(child: Instance)
		if child.Name == "Rifters" then
			watchFolder(child, false)
		elseif child.Name == "Enemies" then
			watchFolder(child, true)
		end
	end
	for _, child in dimension:GetChildren() do
		onChild(child)
	end
	dimension.ChildAdded:Connect(onChild)
end

function CreatureController:Start()
	-- Walk dos Rifters com rig
	RunService.Heartbeat:Connect(function()
		for _, entry in watched do
			local animated = entry.animated
			if animated then
				RifterAnimator.step(animated)
			end
		end
	end)
	task.spawn(function()
		local dimensions = Workspace:WaitForChild("Dimensions")
		for _, dimension in dimensions:GetChildren() do
			watchDimension(dimension)
		end
		dimensions.ChildAdded:Connect(watchDimension)
	end)
	-- Contagem do renascimento e barras que não tinham PrimaryPart (streaming)
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, entry in watched do
				if entry.model:GetAttribute("DeadUntil") ~= nil or (entry.isEnemy and entry.gui == nil) then
					refresh(entry)
				end
			end
		end
	end)
end

return CreatureController
