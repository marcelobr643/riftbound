--!strict
--[[
	EggController
	Abertura de ovo com tema Rift (Etapa 11; D-056, D-066).

	Uma fenda dimensional se abre atrás do ovo. Ela começa na raridade mais
	comum e sobe uma raridade por vez até a do Rifter sorteado, com impact
	frame em cada troca. Quanto mais alta a raridade, mais rápidas as trocas.
	Depois a casca racha e o Rifter aparece com nome e raridade.

	- Primeiro ovo (StarterEgg): versão no mundo. A câmera chega perto do ovo
	  da ilha, a fenda abre atrás dele e o Rifter pula para fora e corre até o
	  portal (plano 13 §3, passos 2 e 3).
	- Outros ovos: versão na tela, rápida; toque para pular depois da revelação.
	Os modelos são placeholders até a arte final (Etapa 15).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureConfig = require(Shared.Config.CreatureConfig)
local EggConfig = require(Shared.Config.EggConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local Remotes = require(Shared.Remotes)
local ImpactFrame = require(script.Parent.Parent.Modules.ImpactFrame)
local Sfx = require(script.Parent.Parent.Modules.Sfx)
local RifterAnimator = require(script.Parent.Parent.Modules.RifterAnimator)
local RifterArt = require(Shared.Modules.RifterArt)
local RifterViewport = require(script.Parent.Parent.Modules.RifterViewport)

local EggController = {}

local EGG_COLOR = Color3.fromRGB(255, 240, 200)
local FIRST_STEP_TIME = 0.75 -- duração da primeira raridade
local STEP_SPEEDUP = 0.72 -- cada troca seguinte dura 72% da anterior

type HatchInfo = { eggId: string, rifterId: string, rarity: string, rarityRank: number }

local playing = false
local queue: { HatchInfo } = {}

local function rarityColor(rarity: string): Color3
	return (RarityConfig.Colors :: any)[rarity] or Color3.new(1, 1, 1)
end

-- Durações de cada degrau da fenda, do Common até a raridade sorteada.
local function stepTimes(rank: number): { number }
	local times = {}
	local duration = FIRST_STEP_TIME
	for _ = 1, math.max(rank, 1) do
		table.insert(times, duration)
		duration *= STEP_SPEEDUP
	end
	return times
end

local function tween(instance: Instance, time: number, goal: { [string]: any }, style: Enum.EasingStyle?): Tween
	local t = TweenService:Create(instance, TweenInfo.new(time, style or Enum.EasingStyle.Quad), goal)
	t:Play()
	return t
end

local function placeholderRifter(rifterId: string): Part
	local def = CreatureConfig[rifterId]
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Material = Enum.Material.SmoothPlastic
	if def then
		part.Shape = if def.Role == "Fighter" then Enum.PartType.Block else Enum.PartType.Ball
		part.Size = def.PlaceholderSize
		part.Color = def.PlaceholderColor
	else
		part.Size = Vector3.new(3, 3, 3)
	end
	return part
end

-- Rifter da revelação: modelo final com rig (toca a Idle) se existir; senão placeholder.
local function revealModel(rifterId: string): Model
	local art = RifterArt.build(rifterId)
	if art then
		art:SetAttribute("RifterId", rifterId)
		RifterAnimator.attach(art)
		return art
	end
	local model = Instance.new("Model")
	local part = placeholderRifter(rifterId)
	part.Parent = model
	model.PrimaryPart = part
	return model
end

-- Ovo da cena: modelo final (EggArt) se existir; senão placeholder.
-- Cor do ovo provisório (sem modelo final em EggArt).
local function eggColor(eggId: string?): Color3
	local def = if eggId then EggConfig[eggId] else nil
	return (def and def.PlaceholderColor) or EGG_COLOR
end

local function sceneEgg(eggId: string): Model
	local art = RifterArt.build(eggId, "EggArt")
	if art then
		art.Name = "SceneEgg"
		return art
	end
	local model = Instance.new("Model")
	model.Name = "SceneEgg"
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(5, 5, 5)
	part.Color = eggColor(eggId)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Parent = model
	model.PrimaryPart = part
	return model
end

-- Escala o modelo inteiro (ScaleTo) com tween.
local function tweenScale(model: Model, from: number, to: number, time: number, style: Enum.EasingStyle?)
	local value = Instance.new("NumberValue")
	value.Value = from
	value.Changed:Connect(function(scale)
		if model.Parent then
			model:ScaleTo(math.max(scale, 0.01))
		end
	end)
	local t = tween(value, time, { Value = to }, style)
	t.Completed:Once(function()
		value:Destroy()
	end)
end

local function displayName(rifterId: string): string
	local def = CreatureConfig[rifterId]
	return if def then def.DisplayName else rifterId
end

-- Texto grande no centro da tela (nome da raridade em cada troca, e a revelação)
local screenGui: ScreenGui? = nil
local function getScreen(): ScreenGui
	if screenGui and screenGui.Parent then
		return screenGui
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "EggHatch"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	screenGui = gui
	return gui
end

local function bigText(parent: Instance, text: string, color: Color3, y: number, height: number): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(0.8, height)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	-- Cores muito escuras (Secret) viram texto claro com contorno na cor, para ler no fundo escuro
	local luminance = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	if luminance < 0.3 then
		label.TextColor3 = Color3.fromRGB(240, 240, 245)
		label.TextStrokeColor3 = Color3.fromRGB(120, 60, 200)
	else
		label.TextColor3 = color
	end
	label.TextStrokeTransparency = 0.1
	label.Text = text
	label.Parent = parent
	local scale = Instance.new("UIScale")
	scale.Parent = label
	return label
end

local function popText(label: TextLabel)
	local scale = label:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = 1.5
	tween(scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- Versão no mundo (primeiro ovo) -------------------------------------------

local function findOwnEggSpot(): BasePart?
	local index = Players.LocalPlayer:GetAttribute("PlotIndex")
	local plots = Workspace:FindFirstChild("Plots")
	local plot = plots and typeof(index) == "number" and plots:FindFirstChild("Plot_" .. index)
	return plot and plot:FindFirstChild("EggSpot") :: BasePart?
end

local function findOwnPortal(): BasePart?
	local index = Players.LocalPlayer:GetAttribute("PlotIndex")
	local plots = Workspace:FindFirstChild("Plots")
	local plot = plots and typeof(index) == "number" and plots:FindFirstChild("Plot_" .. index)
	local portal = plot and plot:FindFirstChild("Portal")
	return portal and portal:FindFirstChild("Gate", true) :: BasePart?
end

-- Esconde (só aqui) o ovo real da ilha durante a cena, porque o servidor já pôs o próximo.
local function hideRealEgg(hidden: boolean)
	local spot = findOwnEggSpot()
	local plot = spot and spot.Parent
	local egg = plot and plot:FindFirstChild("Egg")
	if egg == nil then
		return
	end
	local parts: { Instance } = egg:GetDescendants()
	table.insert(parts, egg)
	for _, part in parts do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
	local prompt = egg:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Enabled = not hidden
	end
end

local savedMovement: { walk: number, jump: number }? = nil

-- Trava o movimento durante a cena. Usa o PlayerModule se existir; senão, zera a
-- velocidade do Humanoid (nunca espera sem limite: o place pode não ter PlayerModule).
local function setControls(enabled: boolean)
	local playerScripts = Players.LocalPlayer:FindFirstChildOfClass("PlayerScripts")
	local moduleScript = playerScripts and playerScripts:FindFirstChild("PlayerModule")
	if moduleScript and moduleScript:IsA("ModuleScript") then
		local ok = pcall(function()
			local controls = (require(moduleScript) :: any):GetControls()
			if enabled then
				controls:Enable()
			else
				controls:Disable()
			end
		end)
		if ok then
			return
		end
	end
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return
	end
	if not enabled then
		if savedMovement == nil then
			savedMovement = { walk = humanoid.WalkSpeed, jump = humanoid.JumpHeight }
		end
		humanoid.WalkSpeed = 0
		humanoid.JumpHeight = 0
	else
		local saved = savedMovement
		if saved then
			humanoid.WalkSpeed = saved.walk
			humanoid.JumpHeight = saved.jump
			savedMovement = nil
		end
	end
end

local function playWorld(info: HatchInfo, spot: BasePart)
	local camera = Workspace.CurrentCamera
	local eggCFrame = spot.CFrame * CFrame.new(0, 3.5, 0)
	local folder = Instance.new("Folder")
	folder.Name = "HatchScene"
	folder.Parent = Workspace

	hideRealEgg(true)
	setControls(false)
	local egg = sceneEgg(info.eggId)
	egg:PivotTo(eggCFrame)
	egg.Parent = folder

	-- Câmera chega perto, olhando o ovo de frente (do lado do spawn)
	local previousType = camera.CameraType
	camera.CameraType = Enum.CameraType.Scriptable
	local look = (camera.CFrame.Position - eggCFrame.Position) * Vector3.new(1, 0, 1)
	local direction = if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, 1)
	local cameraGoal = CFrame.lookAt(eggCFrame.Position + direction * 14 + Vector3.new(0, 3, 0), eggCFrame.Position)
	tween(camera, 0.7, { CFrame = cameraGoal }, Enum.EasingStyle.Sine)
	task.wait(0.8)

	-- Fenda atrás do ovo (do ponto de vista da câmera)
	local rift = Instance.new("Part")
	rift.Name = "Rift"
	rift.Material = Enum.Material.Neon
	rift.Anchored = true
	rift.CanCollide = false
	rift.CanQuery = false
	rift.Size = Vector3.new(0.4, 0.5, 0.3)
	rift.CFrame = CFrame.lookAt(eggCFrame.Position - direction * 3, eggCFrame.Position)
		* CFrame.Angles(0, 0, math.rad(12))
	rift.Parent = folder

	local gui = getScreen()
	local ranks = RarityConfig.Order :: { string }
	for step, duration in stepTimes(info.rarityRank) do
		local rarity = ranks[step]
		local color = rarityColor(rarity)
		rift.Color = color
		tween(rift, duration * 0.5, { Size = Vector3.new(1 + step * 0.6, 6 + step * 2.5, 0.3) }, Enum.EasingStyle.Back)
		ImpactFrame.play(egg, "strong", color)
		Sfx.play("EggRarityUp", (step - 1) * 0.08)
		hideRealEgg(true) -- o próximo ovo pode chegar do servidor no meio da cena
		local label = bigText(gui, string.upper(rarity), color, 0.2, 0.08)
		popText(label)
		-- ovo treme
		Sfx.play("EggShake")
		for _ = 1, 3 do
			egg:PivotTo(eggCFrame * CFrame.Angles(0, 0, math.rad(math.random(-10, 10))))
			task.wait(duration / 4)
		end
		egg:PivotTo(eggCFrame)
		task.wait(duration / 4)
		label:Destroy()
	end

	-- Casca racha: ovo some, Rifter aparece
	local color = rarityColor(info.rarity)
	ImpactFrame.play(egg, "strong", color)
	Sfx.play("EggReveal")
	tweenScale(egg, 1, 0.05, 0.15)
	local rifter = revealModel(info.rifterId)
	-- De frente para a câmera
	rifter:PivotTo(CFrame.lookAt(eggCFrame.Position, eggCFrame.Position + direction))
	rifter:ScaleTo(0.2)
	rifter.Parent = folder
	tweenScale(rifter, 0.2, 1, 0.35, Enum.EasingStyle.Back)
	tween(rift, 0.6, { Size = Vector3.new(0.2, 0.2, 0.2) })
	local nameLabel = bigText(gui, `{displayName(info.rifterId)}!`, color, 0.2, 0.1)
	local rarityLabel = bigText(gui, info.rarity, color, 0.29, 0.05)
	popText(nameLabel)
	task.wait(1.6)

	-- O Rifter pula até o portal e entra (ele vive na dimensão, D-044)
	local portal = findOwnPortal()
	if portal then
		local from = rifter:GetPivot().Position
		local to = Vector3.new(portal.Position.X, from.Y, portal.Position.Z)
		local start = os.clock()
		local travel = math.clamp((to - from).Magnitude / 22, 1, 2.5)
		tween(camera, travel, {
			CFrame = CFrame.lookAt(camera.CFrame.Position + Vector3.new(0, 4, 0), (from + to) / 2),
		}, Enum.EasingStyle.Sine)
		while os.clock() - start < travel do
			local alpha = (os.clock() - start) / travel
			local hop = math.abs(math.sin(alpha * math.pi * 5)) * 2.5
			local position = from:Lerp(to, alpha) + Vector3.new(0, hop, 0)
			rifter:PivotTo(CFrame.lookAt(position, to + Vector3.new(0, hop, 0)))
			RunService.RenderStepped:Wait()
		end
		ImpactFrame.play(rifter, "light")
		tweenScale(rifter, 1, 0.1, 0.2)
		task.wait(0.25)
	end

	nameLabel:Destroy()
	rarityLabel:Destroy()
	folder:Destroy()
	camera.CameraType = previousType
	hideRealEgg(false)
	setControls(true)
end

-- Versão na tela (ovos seguintes) ------------------------------------------

local function playScreen(info: HatchInfo)
	local gui = getScreen()
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 1
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.Parent = gui
	tween(backdrop, 0.25, { BackgroundTransparency = 0.35 })

	-- Fenda (faixa de luz inclinada atrás do ovo)
	local rift = Instance.new("Frame")
	rift.Name = "Rift"
	rift.AnchorPoint = Vector2.new(0.5, 0.5)
	rift.Position = UDim2.fromScale(0.5, 0.5)
	rift.Size = UDim2.fromOffset(6, 20)
	rift.Rotation = 12
	rift.BorderSizePixel = 0
	rift.Parent = backdrop
	local riftCorner = Instance.new("UICorner")
	riftCorner.CornerRadius = UDim.new(1, 0)
	riftCorner.Parent = rift
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = rift

	-- Ovo: modelo final num ViewportFrame; sem modelo, oval claro em 2D
	local eggTemplate = RifterArt.getTemplate(info.eggId, "EggArt")
	local egg: GuiObject
	if eggTemplate then
		local viewport = Instance.new("ViewportFrame")
		viewport.BackgroundTransparency = 1
		viewport.Ambient = Color3.fromRGB(200, 200, 210)
		viewport.LightDirection = Vector3.new(-1, -1, -1)
		RifterViewport.fillTemplate(viewport, eggTemplate)
		egg = viewport
	else
		local frame = Instance.new("Frame")
		frame.BackgroundColor3 = eggColor(info.eggId)
		frame.BorderSizePixel = 0
		local eggCorner = Instance.new("UICorner")
		eggCorner.CornerRadius = UDim.new(0.5, 0)
		eggCorner.Parent = frame
		egg = frame
	end
	egg.Name = "Egg"
	egg.AnchorPoint = Vector2.new(0.5, 0.5)
	egg.Position = UDim2.fromScale(0.5, 0.52)
	egg.Size = if eggTemplate then UDim2.fromOffset(190, 190) else UDim2.fromOffset(120, 150)
	egg.Parent = backdrop
	local eggScale = Instance.new("UIScale")
	eggScale.Parent = egg
	eggScale.Scale = 0.2
	tween(eggScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	task.wait(0.35)

	local ranks = RarityConfig.Order :: { string }
	for step, duration in stepTimes(info.rarityRank) do
		local rarity = ranks[step]
		local color = rarityColor(rarity)
		rift.BackgroundColor3 = color
		tween(rift, duration * 0.5, { Size = UDim2.fromOffset(18 + step * 10, 160 + step * 70) }, Enum.EasingStyle.Back)
		ImpactFrame.play(nil, "strong", color)
		Sfx.play("EggRarityUp", (step - 1) * 0.08)
		Sfx.play("EggShake")
		local label = bigText(backdrop, string.upper(rarity), color, 0.18, 0.08)
		popText(label)
		for _ = 1, 3 do
			egg.Rotation = math.random(-12, 12)
			task.wait(duration / 4)
		end
		egg.Rotation = 0
		task.wait(duration / 4)
		label:Destroy()
	end

	-- Revelação
	local color = rarityColor(info.rarity)
	ImpactFrame.play(nil, "strong", color)
	Sfx.play("EggReveal")
	tween(eggScale, 0.15, { Scale = 0 })
	local def = CreatureConfig[info.rifterId]
	local reveal = Instance.new("ViewportFrame")
	reveal.AnchorPoint = Vector2.new(0.5, 0.5)
	reveal.Position = UDim2.fromScale(0.5, 0.52)
	reveal.Size = UDim2.fromOffset(220, 220)
	reveal.BackgroundTransparency = 1
	reveal.Ambient = Color3.fromRGB(200, 200, 210)
	reveal.LightDirection = Vector3.new(-1, -1, -1)
	reveal.Parent = backdrop
	local spinner = RifterViewport.fill(reveal, def)
	if spinner then
		task.spawn(function()
			while reveal.Parent do
				spinner:PivotTo(CFrame.Angles(0, math.sin(os.clock() * 1.5) * 0.5, 0))
				RunService.RenderStepped:Wait()
			end
		end)
	end
	local revealScale = Instance.new("UIScale")
	revealScale.Scale = 0.2
	revealScale.Parent = reveal
	tween(revealScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	local nameLabel = bigText(backdrop, `{displayName(info.rifterId)}!`, color, 0.18, 0.1)
	bigText(backdrop, info.rarity, color, 0.27, 0.05)
	bigText(backdrop, "Tap to continue", Color3.fromRGB(220, 220, 230), 0.82, 0.04)
	popText(nameLabel)

	-- Fecha com toque ou sozinho
	local closed = false
	backdrop.Activated:Connect(function()
		closed = true
	end)
	local start = os.clock()
	while not closed and os.clock() - start < 3 do
		task.wait(0.05)
	end
	tween(backdrop, 0.2, { BackgroundTransparency = 1 })
	backdrop:Destroy()
end

local function play(info: HatchInfo)
	local spot = if info.eggId == "StarterEgg" then findOwnEggSpot() else nil
	local ok, err = pcall(function()
		if spot then
			playWorld(info, spot)
		else
			playScreen(info)
		end
	end)
	if not ok then
		warn(`[EggController] abertura falhou: {err}`)
		local camera = Workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Custom
		hideRealEgg(false)
		setControls(true)
		local scene = Workspace:FindFirstChild("HatchScene")
		if scene then
			scene:Destroy()
		end
	end
end

function EggController:IsPlaying(): boolean
	return playing
end

function EggController:Start()
	Remotes.get("EggHatched").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or typeof(payload.rifterId) ~= "string" then
			return
		end
		table.insert(queue, {
			eggId = tostring(payload.eggId),
			rifterId = payload.rifterId,
			rarity = tostring(payload.rarity),
			rarityRank = if typeof(payload.rarityRank) == "number" then payload.rarityRank else 1,
		})
		if playing then
			return
		end
		playing = true
		task.spawn(function()
			while #queue > 0 do
				play(table.remove(queue, 1) :: HatchInfo)
			end
			playing = false
		end)
	end)
end

return EggController
