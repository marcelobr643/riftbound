--!strict
--[[
	RifterAnimator — toca as animações do rig (feitas no Blender) nos modelos
	finais dos Rifters (Etapa 15). Só visual, no cliente; nada de mover peças
	por código.

	Gatilhos (atributos que o servidor já usa):
		Idle    — sempre, em loop
		Walk    — enquanto o modelo anda (pivot mudando de lugar)
		Punch   — AttackAt mudou
		Hit     — Health caiu
		Defeat  — DeadUntil definido (segura a última pose até renascer)
		Collect — ProducedAt mudou (no máximo a cada COLLECT_COOLDOWN s)
		Pickup  — PickedAt mudou (carregador pegou orbes, D-075)
		Carry   — em loop enquanto Carrying > 0 (só braços, por cima do Walk/Idle)

	RifterAnimator.attach(model) --> Animated? (nil se o modelo não tem rig/animações)
	RifterAnimator.step(animated)  -- chamar a cada frame (Walk)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureConfig = require(ReplicatedStorage:WaitForChild("Shared").Config.CreatureConfig)

local RifterAnimator = {}

local COLLECT_COOLDOWN = 2.5
local MOVE_EPSILON = 0.02

export type Animated = {
	model: Model,
	tracks: { [string]: AnimationTrack },
	lastPosition: Vector3,
	lastCollect: number,
	lastHealth: number,
	dead: boolean,
}

local PRIORITY: { [string]: Enum.AnimationPriority } = {
	Idle = Enum.AnimationPriority.Idle,
	Walk = Enum.AnimationPriority.Movement,
	Collect = Enum.AnimationPriority.Action,
	Pickup = Enum.AnimationPriority.Action2,
	Carry = Enum.AnimationPriority.Action,
	Punch = Enum.AnimationPriority.Action,
	Hit = Enum.AnimationPriority.Action2,
	Defeat = Enum.AnimationPriority.Action4,
}
local LOOPED = { Idle = true, Walk = true, Carry = true }

local function play(animated: Animated, name: string, fade: number?)
	local track = animated.tracks[name]
	if track then
		track:Play(fade or 0.1)
	end
end

-- Braços segurando a carga enquanto leva orbes (carregadores).
local function updateCarry(animated: Animated)
	local carry = animated.tracks.Carry
	if carry == nil then
		return
	end
	local count = animated.model:GetAttribute("Carrying")
	local carrying = not animated.dead and typeof(count) == "number" and count > 0
	if carrying and not carry.IsPlaying then
		carry:Play(0.2)
	elseif not carrying and carry.IsPlaying then
		carry:Stop(0.2)
	end
end

local function onDeadChanged(animated: Animated)
	local dead = animated.model:GetAttribute("DeadUntil") ~= nil
	if dead == animated.dead then
		return
	end
	animated.dead = dead
	local defeat = animated.tracks.Defeat
	if dead then
		for name, track in animated.tracks do
			if name ~= "Defeat" then
				track:Stop(0.1)
			end
		end
		if defeat then
			defeat:Play(0.05)
			-- Segura a última pose (sentado / poça) até renascer
			local length = if defeat.Length > 0 then defeat.Length else 1
			task.delay(length * 0.97, function()
				if animated.dead and defeat.IsPlaying then
					defeat:AdjustSpeed(0)
				end
			end)
		end
	else
		if defeat then
			defeat:Stop(0.25)
		end
		play(animated, "Idle", 0.25)
		updateCarry(animated)
	end
end

function RifterAnimator.attach(model: Model): Animated?
	local id = model:GetAttribute("RifterId")
	local def = if typeof(id) == "string" then CreatureConfig[id] else nil
	local ids = def and def.Animations
	local controller = model:FindFirstChildOfClass("AnimationController")
	local animator = controller and controller:FindFirstChildOfClass("Animator")
	if ids == nil or animator == nil then
		return nil
	end
	local tracks: { [string]: AnimationTrack } = {}
	for name, assetId in ids do
		local animation = Instance.new("Animation")
		animation.AnimationId = `rbxassetid://{assetId}`
		local ok, track = pcall(function()
			return (animator :: Animator):LoadAnimation(animation)
		end)
		if ok and track then
			track.Priority = PRIORITY[name] or Enum.AnimationPriority.Action
			track.Looped = LOOPED[name] == true
			tracks[name] = track
		else
			warn(`[RifterAnimator] não carregou {name} ({assetId}): {track}`)
		end
	end

	local health = model:GetAttribute("Health")
	local animated: Animated = {
		model = model,
		tracks = tracks,
		lastPosition = model:GetPivot().Position,
		lastCollect = 0,
		lastHealth = if typeof(health) == "number" then health else 0,
		dead = false,
	}

	model:GetAttributeChangedSignal("AttackAt"):Connect(function()
		if not animated.dead then
			play(animated, "Punch", 0.05)
		end
	end)
	model:GetAttributeChangedSignal("Health"):Connect(function()
		local value = model:GetAttribute("Health")
		local now = if typeof(value) == "number" then value else 0
		if now < animated.lastHealth and now > 0 and not animated.dead then
			play(animated, "Hit", 0.05)
		end
		animated.lastHealth = now
	end)
	model:GetAttributeChangedSignal("DeadUntil"):Connect(function()
		onDeadChanged(animated)
	end)
	model:GetAttributeChangedSignal("ProducedAt"):Connect(function()
		if animated.dead or os.clock() - animated.lastCollect < COLLECT_COOLDOWN then
			return
		end
		animated.lastCollect = os.clock()
		play(animated, "Collect", 0.1)
	end)
	model:GetAttributeChangedSignal("Carrying"):Connect(function()
		updateCarry(animated)
	end)
	model:GetAttributeChangedSignal("PickedAt"):Connect(function()
		if not animated.dead then
			play(animated, "Pickup", 0.1)
		end
	end)

	play(animated, "Idle", 0)
	onDeadChanged(animated)
	updateCarry(animated)
	return animated
end

-- Liga/desliga a Walk conforme o modelo anda.
function RifterAnimator.step(animated: Animated)
	local walk = animated.tracks.Walk
	if walk == nil then
		return
	end
	local position = animated.model:GetPivot().Position
	local moved = (position - animated.lastPosition).Magnitude > MOVE_EPSILON
	animated.lastPosition = position
	if moved and not animated.dead then
		if not walk.IsPlaying then
			walk:Play(0.15)
		end
	elseif walk.IsPlaying then
		walk:Stop(0.2)
	end
end

return RifterAnimator
