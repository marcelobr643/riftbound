--!strict
-- Autoteste da Etapa 2. Roda só no Studio: mostra o estado do DataStore e
-- quantas sessões o perfil já teve. Dar Play duas vezes: o número deve subir
-- se o DataStore estiver acessível ("Access").
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

if not RunService:IsStudio() then
	return
end

local PlayerDataService = require(ServerScriptService.Server.Services.PlayerDataService)

PlayerDataService:OnLoaded(function(player, data)
	local profile = PlayerDataService:GetProfile(player)
	local sessions = if profile then profile.SessionLoadCount else "?"
	print(
		`[DataTest] {player.Name}: DataStoreState={PlayerDataService:GetDataStoreState()}, `
			.. `SessionLoadCount={sessions}, Energy={data.Energy}, Version={data.Version}, `
			.. `TutorialStep={data.TutorialStep}, Rifters={#data.Rifters}`
	)
end)
