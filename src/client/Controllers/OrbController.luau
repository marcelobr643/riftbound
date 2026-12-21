--!strict
--[[
	OrbController
	Orbes de Energy do jogador local (D-024, D-028, D-034, D-047).

	- O servidor decide quais orbes existem e quanto valem (OrbSpawn/OrbUpdate/
	  OrbClear). Aqui é só o visual e a intenção de coletar.
	- O orbe nasce saltando do Rifter até o chão, depois flutua.
	- Ímã: quando o jogador chega a MagnetRadius (maior que a hitbox), o orbe é
	  puxado até ele com a curva do TweenService e some ao chegar. Os ids vão
	  em lote para o servidor (CollectOrbs).
	- Um único loop move todos os orbes com Workspace:BulkMoveTo (leve com 150).
	- Os orbes só aparecem com o jogador dentro da própria dimensão (InRift igual
	  a PlotIndex); fora dela ficam guardados, sem desenhar nada.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)
local Remotes = require(Shared.Remotes)
local Sfx = require(script.Parent.Parent.Modules.Sfx)

local OrbController = {}

local POP_TIME = 0.45 -- salto do Rifter até o chão
local POP_ARC = 4 -- altura do salto
local BOB_HEIGHT = 0.35
local BOB_SPEED = 2.2
local TAKEN_TIME = 0.35 -- orbe voando até o carregador

type Mode = "pop" | "idle" | "pull" | "taken"
type OrbState = {
	id: number,
	value: number,
	part: BasePart,
	target: Vector3,
	from: Vector3,
	born: number,
	phase: number,
	mode: Mode,
	pullFrom: Vector3,
	pullAt: number,
	takenBy: Model?, -- carregador que pegou o orbe (voa até ele e some)
}

local orbs: { [number]: OrbState } = {}
local pendingIds: { number } = {}
local folder: Folder? = nil

local function isInOwnRift(): boolean
	local player = Players.LocalPlayer
	local inRift = player:GetAttribute("InRift")
	local plotIndex = player:GetAttribute("PlotIndex")
	return typeof(inRift) == "number" and inRift > 0 and inRift == plotIndex
end

local function getFolder(): Folder
	if folder then
		return folder
	end
	local newFolder = Instance.new("Folder")
	newFolder.Name = "ClientOrbs"
	newFolder.Parent = if isInOwnRift() then Workspace else nil
	folder = newFolder
	return newFolder
end

local function updateVisibility()
	getFolder().Parent = if isInOwnRift() then Workspace else nil
end

local function createPart(position: Vector3): BasePart
	local part = Instance.new("Part")
	part.Name = "EnergyOrb"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * EconomyConfig.OrbSize
	part.Material = Enum.Material.Neon
	part.Color = EconomyConfig.OrbColor
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Position = position
	part.Parent = getFolder()
	return part
end

local function removeOrb(id: number)
	local orb = orbs[id]
	if orb then
		orb.part:Destroy()
		orbs[id] = nil
	end
end

local function addOrb(payload: any, instant: boolean)
	if typeof(payload) ~= "table" or typeof(payload.id) ~= "number" or typeof(payload.position) ~= "Vector3" then
		return
	end
	local existing = orbs[payload.id]
	if existing then
		existing.value = payload.value
		return
	end
	local target: Vector3 = payload.position
	local from: Vector3 = if typeof(payload.from) == "Vector3" then payload.from else target
	local now = os.clock()
	orbs[payload.id] = {
		id = payload.id,
		value = if typeof(payload.value) == "number" then payload.value else 0,
		part = createPart(if instant then target else from),
		target = target,
		from = from,
		born = now,
		phase = math.random() * math.pi * 2,
		mode = if instant then "idle" else "pop",
		pullFrom = target,
		pullAt = 0,
		takenBy = nil,
	}
end

local function getRoot(): BasePart?
	local character = Players.LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local parts: { BasePart } = {}
local cframes: { CFrame } = {}

local function step()
	if getFolder().Parent == nil then
		return -- fora da própria dimensão: nada para mover nem coletar
	end
	local now = os.clock()
	local root = getRoot()
	local rootPosition = root and root.Position
	table.clear(parts)
	table.clear(cframes)

	for id, orb in orbs do
		local position: Vector3 = orb.target
		if orb.mode == "taken" then
			local alpha = math.clamp((now - orb.pullAt) / TAKEN_TIME, 0, 1)
			local holder = orb.takenBy
			local to = if holder and holder.Parent then holder:GetPivot().Position else orb.pullFrom
			if alpha >= 1 then
				removeOrb(id) -- não vai para o servidor: o carregador já pegou
				continue
			end
			local eased = TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			position = orb.pullFrom:Lerp(to, eased)
		elseif orb.mode == "pull" then
			local alpha = math.clamp((now - orb.pullAt) / EconomyConfig.MagnetPullTime, 0, 1)
			if alpha >= 1 then
				table.insert(pendingIds, id)
				removeOrb(id)
				Sfx.play("OrbCollect")
				continue
			end
			local eased = TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			position = orb.pullFrom:Lerp(rootPosition or orb.pullFrom, eased)
		else
			if orb.mode == "pop" then
				local alpha = (now - orb.born) / POP_TIME
				if alpha >= 1 then
					orb.mode = "idle"
				else
					local eased = TweenService:GetValue(alpha, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					position = orb.from:Lerp(orb.target, eased) + Vector3.yAxis * (math.sin(alpha * math.pi) * POP_ARC)
				end
			end
			if orb.mode == "idle" then
				position = orb.target + Vector3.yAxis * (math.sin(now * BOB_SPEED + orb.phase) * BOB_HEIGHT)
				if rootPosition and (orb.target - rootPosition).Magnitude <= EconomyConfig.MagnetRadius then
					orb.mode = "pull"
					orb.pullAt = now
					orb.pullFrom = position
				end
			end
		end
		table.insert(parts, orb.part)
		table.insert(cframes, CFrame.new(position))
	end

	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function sendPending()
	while #pendingIds > 0 do
		local chunk = {}
		for _ = 1, math.min(#pendingIds, EconomyConfig.MaxCollectPerRequest) do
			table.insert(chunk, table.remove(pendingIds) :: number)
		end
		Remotes.get("CollectOrbs"):FireServer(chunk)
	end
end

function OrbController:GetOrbCount(): number
	local count = 0
	for _ in orbs do
		count += 1
	end
	return count
end

function OrbController:Start()
	Remotes.get("OrbSpawn").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or typeof(payload.orbs) ~= "table" then
			return
		end
		local instant = payload.instant == true
		for _, orb in payload.orbs do
			addOrb(orb, instant)
		end
	end)
	Remotes.get("OrbUpdate").OnClientEvent:Connect(function(updates: any)
		if typeof(updates) ~= "table" then
			return
		end
		for _, update in updates do
			local orb = typeof(update) == "table" and orbs[update.id]
			if orb and typeof(update.value) == "number" then
				orb.value = update.value
			end
		end
	end)
	Remotes.get("OrbTaken").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or typeof(payload.ids) ~= "table" or typeof(payload.uid) ~= "string" then
			return
		end
		local index = Players.LocalPlayer:GetAttribute("PlotIndex")
		local dimensions = Workspace:FindFirstChild("Dimensions")
		local dimension = dimensions and dimensions:FindFirstChild(`VerdantRift_{index}`)
		local rifters = dimension and dimension:FindFirstChild("Rifters")
		local holder = rifters and rifters:FindFirstChild(payload.uid)
		local now = os.clock()
		for _, id in payload.ids do
			local orb = orbs[id]
			if orb and orb.mode ~= "pull" then
				orb.mode = "taken"
				orb.pullAt = now
				orb.pullFrom = orb.part.Position
				orb.takenBy = if holder and holder:IsA("Model") then holder else nil
			end
		end
	end)
	Remotes.get("OrbClear").OnClientEvent:Connect(function()
		for id in orbs do
			removeOrb(id)
		end
		table.clear(pendingIds)
	end)

	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal("InRift"):Connect(updateVisibility)
	player:GetAttributeChangedSignal("PlotIndex"):Connect(updateVisibility)
	updateVisibility()

	RunService.Heartbeat:Connect(step)
	task.spawn(function()
		while true do
			task.wait(EconomyConfig.CollectBatchInterval)
			sendPending()
		end
	end)
end

return OrbController
