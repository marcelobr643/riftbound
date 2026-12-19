--!strict
--[[
	OfflineService
	Ganho offline (Etapa 14; D-063): 1% da produção, sem limite de tempo.

	- Ao entrar, conta o tempo desde a última saída (LastOnline) e calcula a
	  produção base dos coletores (status base × Energy Generator; sem clique
	  nem Energy Burst).
	- A Energy vira pendente (orbes em volta dos coletores, D-017) e o jogador
	  recebe um aviso de boas-vindas.
	- LastOnline passa a ser "agora" logo depois, para não contar duas vezes se
	  o servidor cair.

	API:
		OfflineService:Compute(data, seconds) --> Energy offline
		OfflineService:Grant(player, seconds, delay?) --> Energy dada (também usado nos testes)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local CreatureConfig = require(Shared.Config.CreatureConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local UpgradeConfig = require(Shared.Config.UpgradeConfig)
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local UpgradeMath = require(Shared.Modules.UpgradeMath)
local Remotes = require(Shared.Remotes)
local Services = ServerScriptService.Server.Services
local PlayerDataService = require(Services.PlayerDataService)
local EconomyService = require(Services.EconomyService)
local ProfileTemplate = require(ServerScriptService.Server.Data.ProfileTemplate)

local OfflineService = {
	LoadOrder = 60,
}

local WELCOME_DELAY = 4 -- s, para o aviso não brigar com o carregamento

function OfflineService:Compute(data: ProfileTemplate.PlayerData, seconds: number): number
	if seconds < EconomyConfig.OfflineMinSeconds then
		return 0
	end
	local base = 0
	for _, owned in data.Rifters do
		local def = CreatureConfig[owned.Id]
		if def and def.Role == "Collector" then
			base += def.BaseStats.Energy
		end
	end
	local generator = UpgradeMath.getEffect(UpgradeConfig.EnergyGenerator, data.Upgrades.EnergyGenerator or 0)
	return base * generator * seconds * EconomyConfig.OfflineRate
end

local function formatDuration(seconds: number): string
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	if hours > 0 then
		return `{hours}h {minutes}m`
	end
	return `{math.max(minutes, 1)}m`
end

-- Dá o ganho de `seconds` offline e avisa o jogador. Retorna a Energy dada.
function OfflineService:Grant(player: Player, seconds: number, delay: number?): number
	local data = PlayerDataService:GetData(player)
	if data == nil then
		return 0
	end
	local amount = self:Compute(data, seconds)
	if amount < 1 then
		return 0
	end
	EconomyService:AddPending(player, amount)
	local text = `Welcome back! Your Rifters made {NumberFormatter.format(amount)} Energy in {formatDuration(seconds)}.`
		.. " Collect it in your Rift!"
	task.delay(delay or 0, function()
		if player.Parent then
			Remotes.get("Notify"):FireClient(player, { text = text, kind = "success" })
		end
	end)
	return amount
end

function OfflineService:Start()
	PlayerDataService:OnLoaded(function(player, data)
		local last = data.LastOnline
		local now = os.time()
		data.LastOnline = now
		if last > 0 then
			self:Grant(player, now - last, WELCOME_DELAY)
		end
	end)
end

return OfflineService
