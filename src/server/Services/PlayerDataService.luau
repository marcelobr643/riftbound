--!strict
--[[
	PlayerDataService
	Carrega e salva os dados de cada jogador com ProfileStore (D-015, D-032).

	- Carrega ao entrar, com session lock (o mesmo jogador não pode ter os dados
	  abertos em dois servidores ao mesmo tempo).
	- ProfileStore salva sozinho a cada ~5 min, ao sair e quando o servidor fecha.
	- Sem acesso a DataStore (Studio sem "API Services"), o ProfileStore usa um
	  armazenamento temporário: o jogo funciona, mas nada persiste.

	API para outros Services:
		PlayerDataService:GetData(player) --> PlayerData? (nil se ainda não carregou)
		PlayerDataService:WaitForData(player, timeout?) --> PlayerData?
		PlayerDataService:OnLoaded(callback(player, data)) --> desconectar()
		PlayerDataService:OnReleasing(callback(player, data))  -- antes do último save
]]

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.Server.Packages.ProfileStore)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

type PlayerData = ProfileTemplate.PlayerData

local STORE_NAME = "RiftboundPlayerData"
local KEY_PREFIX = "Player_"
local CURRENT_VERSION = 1

local PlayerDataService = {
	LoadOrder = 1, -- outros Services dependem dos dados
}

local store = ProfileStore.New(STORE_NAME, ProfileTemplate)
local profiles: { [Player]: any } = {}
local loadedCallbacks: { (Player, PlayerData) -> () } = {}
local releasingCallbacks: { (Player, PlayerData) -> () } = {}

-- Migrações futuras: quando ProfileTemplate.Version subir, converta aqui.
local function migrate(data: PlayerData)
	if data.Version < CURRENT_VERSION then
		data.Version = CURRENT_VERSION
	end
end

local function runCallbacks(list: { (Player, PlayerData) -> () }, player: Player, data: PlayerData)
	for _, callback in list do
		task.spawn(callback, player, data)
	end
end

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(KEY_PREFIX .. player.UserId, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		-- Falha ao carregar (ou o jogador saiu durante o carregamento).
		if player.Parent == Players then
			player:Kick("We couldn't load your data. Please rejoin in a moment.")
		end
		return
	end

	profile:AddUserId(player.UserId) -- GDPR
	profile:Reconcile() -- completa campos novos do template

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		if player.Parent == Players then
			player:Kick("Your data was loaded on another server. Please rejoin.")
		end
	end)

	if player.Parent ~= Players then
		-- Saiu enquanto carregava.
		profile:EndSession()
		return
	end

	local data = profile.Data :: PlayerData
	migrate(data)
	profiles[player] = profile
	player:SetAttribute("DataLoaded", true)
	runCallbacks(loadedCallbacks, player, data)
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile == nil then
		return
	end
	local data = profile.Data :: PlayerData
	data.LastOnline = os.time()
	for _, callback in releasingCallbacks do
		-- Síncrono: tudo que precisa ir para o save acontece antes de EndSession.
		local ok, err = pcall(callback, player, data)
		if not ok then
			warn(`[PlayerDataService] erro em OnReleasing: {err}`)
		end
	end
	profiles[player] = nil
	profile:EndSession()
end

function PlayerDataService:GetData(player: Player): PlayerData?
	local profile = profiles[player]
	if profile == nil or not profile:IsActive() then
		return nil
	end
	return profile.Data :: PlayerData
end

function PlayerDataService:GetProfile(player: Player): any
	return profiles[player]
end

function PlayerDataService:WaitForData(player: Player, timeout: number?): PlayerData?
	local limit = os.clock() + (timeout or 30)
	while player.Parent == Players and os.clock() < limit do
		local data = self:GetData(player)
		if data then
			return data
		end
		task.wait(0.1)
	end
	return nil
end

function PlayerDataService:OnLoaded(callback: (Player, PlayerData) -> ()): () -> ()
	table.insert(loadedCallbacks, callback)
	-- Também chama para quem já carregou antes da inscrição.
	for player, profile in profiles do
		task.spawn(callback, player, profile.Data :: PlayerData)
	end
	return function()
		local index = table.find(loadedCallbacks, callback)
		if index then
			table.remove(loadedCallbacks, index)
		end
	end
end

function PlayerDataService:OnReleasing(callback: (Player, PlayerData) -> ())
	table.insert(releasingCallbacks, callback)
end

function PlayerDataService:GetDataStoreState(): string
	return ProfileStore.DataStoreState
end

function PlayerDataService:Init()
	ProfileStore.OnError:Connect(function(message, storeName, key)
		warn(`[PlayerDataService] ProfileStore erro ({storeName}/{key}): {message}`)
	end)
end

function PlayerDataService:Start()
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return PlayerDataService
