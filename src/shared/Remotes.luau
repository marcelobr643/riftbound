--!strict
--[[
	Remotes
	Lista única de todos os RemoteEvents do jogo. O servidor cria a pasta
	ReplicatedStorage.Remotes e os eventos; o cliente só espera por eles.
	Assim ninguém precisa criar Remotes à mão no Studio.

	Uso (servidor ou cliente):
		local Remotes = require(ReplicatedStorage.Shared.Remotes)
		Remotes.get("CollectOrbs").OnServerEvent:Connect(...)

	Regra: o cliente só envia INTENÇÕES (ids, "cliquei"), nunca valores.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

-- Nome -> descrição (direção e argumentos esperados). Adicione aqui antes de usar.
Remotes.Definitions = {
	-- Servidor -> cliente
	StateUpdate = "S->C: { Energy, EnergyPerSecond } saldo atual",
	EggHatched = "S->C: { eggId, rifterId, rarity }",
	Notify = "S->C: { text, kind } aviso rápido na tela",
	OrbSpawn = "S->C: { orbs = { { id, value, position, from? } }, instant: boolean? } orbes novos",
	OrbUpdate = "S->C: { { id, value } } orbes que receberam valor somado (limite cheio)",
	OrbClear = "S->C: apaga todos os orbes do cliente",
	OrbTaken = "S->C: { ids, uid } orbes pegos por um carregador (voam até ele e somem)",
	RewardState = "S->C: { [ore] = quantidade } guardada no altar do jogador",
	RewardDrop = "S->C: { position, drops = { [ore] = n }, rare: boolean } drop de um inimigo",
	InstabilityUpdate = "S->C: { value, visible, burst = { multiplier, endsAt }? } barra de instabilidade",
	EventStart = "S->C: { id, startAt, perfectAt, endAt, perfectWindow, goodWindow, first } Energy Burst",
	EventResult = "S->C: { id, grade, multiplier, endsAt } resultado do Energy Burst",
	TutorialState = "S->C: { step, total, text?, target?, done } passo atual do tutorial",
	RifterList = "S->C: { { uid, id, active, slotLevel? } } Rifters do jogador (HUD Rifters; active = false descansa sem slot)",
	UpgradeState = "S->C: { menu, upgrades = { [id] = { level, unlocked } }, ores }",
	LevelState = "S->C: { level, xp, xpNext, title, collectorSlots, fighterSlots, nextSlotLevel?, gained?, newSlots? }",
	SurgeStart = "S->C: { id, position, radius, holdTime, endsAt, first } círculo do Rift Surge",
	SurgeProgress = "S->C: { id, progress } de 0 a 1",
	SurgeEnd = "S->C: { id, result = Complete|Expired, multiplier, endsAt } fim do Rift Surge",
	-- Cliente -> servidor
	CollectOrbs = "C->S: { number } ids dos orbes puxados pelo ímã",
	RifterClick = "C->S: uid: string do Rifter clicado (qualquer jogador, D-061)",
	UpgradeRequest = "C->S: upgradeId: string (compra 1 nível)",
	PunchRequest = "C->S: enemyId: string",
	EventInteraction = "C->S: { id, t } toque no Energy Burst (t = GetServerTimeNow do cliente)",
	EggRequest = "C->S: eggId: string",
	SettingToggle = "C->S: name: string (liga/desliga uma preferência, ex.: SfxMuted)",
} :: { [string]: string }

local FOLDER_NAME = "Remotes"
local CLIENT_TIMEOUT = 30

local function getFolder(): Folder
	if RunService:IsServer() then
		local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if folder == nil then
			folder = Instance.new("Folder")
			folder.Name = FOLDER_NAME
			folder.Parent = ReplicatedStorage
		end
		return folder :: Folder
	end
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME, CLIENT_TIMEOUT)
	assert(folder, "Remotes: pasta ReplicatedStorage.Remotes não apareceu")
	return folder :: Folder
end

-- Servidor: cria todos os RemoteEvents de uma vez. Chamado pelo ServerMain no início.
function Remotes.createAll()
	assert(RunService:IsServer(), "Remotes.createAll só pode rodar no servidor")
	local folder = getFolder()
	for name in Remotes.Definitions do
		if folder:FindFirstChild(name) == nil then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
end

function Remotes.get(name: string): RemoteEvent
	assert(Remotes.Definitions[name], `Remotes: "{name}" não está em Remotes.Definitions`)
	local folder = getFolder()
	if RunService:IsServer() then
		local remote = folder:FindFirstChild(name)
		if remote == nil then
			Remotes.createAll()
			remote = folder:FindFirstChild(name)
		end
		return remote :: RemoteEvent
	end
	local remote = folder:WaitForChild(name, CLIENT_TIMEOUT)
	assert(remote, `Remotes: "{name}" não apareceu no cliente`)
	return remote :: RemoteEvent
end

return Remotes
