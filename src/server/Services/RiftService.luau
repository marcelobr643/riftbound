--!strict
--[[
	RiftService
	Viagem entre a ilha e a dimensão (D-014: mesmo place).

	- Encostar no Gate do Portal de uma ilha leva à VerdantRift daquela ilha.
	  Qualquer jogador pode entrar, inclusive visitantes (D-061).
	- Encostar no Gate do ReturnPortal da dimensão leva de volta à ilha dona dela.
	- Atributo Player.InRift = índice da dimensão em que o jogador está (0 = fora).

	API:
		RiftService:GetRiftIndex(player) --> number (0 = fora)
		RiftService:GetDimension(index) --> Model?
		RiftService:SendToRift(player, index)
		RiftService:SendToIsland(player, index)
]]

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotService = require(ServerScriptService.Server.Services.PlotService)

local RiftService = {
	LoadOrder = 3,
}

local PLOT_COUNT = 6
local TRAVEL_COOLDOWN = 1.5 -- segundos entre viagens, evita ir e voltar sem querer
local ARRIVAL_HEIGHT = 3

local lastTravel: { [Player]: number } = {}

function RiftService:GetDimension(index: number): Model?
	local folder = workspace:FindFirstChild("Dimensions")
	return folder and folder:FindFirstChild("VerdantRift_" .. index) :: Model?
end

function RiftService:GetRiftIndex(player: Player): number
	local value = player:GetAttribute("InRift")
	return if typeof(value) == "number" then value else 0
end

local function teleport(player: Player, cframe: CFrame): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character == nil or humanoid == nil or humanoid.Health <= 0 then
		return false
	end
	local now = os.clock()
	if now - (lastTravel[player] or 0) < TRAVEL_COOLDOWN then
		return false
	end
	lastTravel[player] = now
	pcall(function()
		player:RequestStreamAroundAsync(cframe.Position, 5)
	end)
	character:PivotTo(cframe)
	return true
end

function RiftService:SendToRift(player: Player, index: number)
	local dimension = self:GetDimension(index)
	local arrival = dimension and dimension:FindFirstChild("ArrivalPoint") :: BasePart?
	if arrival == nil then
		return
	end
	if teleport(player, arrival.CFrame + Vector3.new(0, ARRIVAL_HEIGHT, 0)) then
		player:SetAttribute("InRift", index)
	end
end

function RiftService:SendToIsland(player: Player, index: number)
	local cframe = PlotService:GetSpawnCFrame(index)
	if cframe == nil then
		return
	end
	if teleport(player, cframe) then
		player:SetAttribute("InRift", 0)
	end
end

-- Liga o toque de um Gate a uma ação. Só reage a personagens de jogadores vivos.
local function bindGate(gate: BasePart, onPlayer: (Player) -> ())
	gate.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if player then
			onPlayer(player)
		end
	end)
end

function RiftService:Init()
	for index = 1, PLOT_COUNT do
		local plot = PlotService:GetPlot(index)
		local portal = plot and plot:FindFirstChild("Portal")
		local gate = portal and portal:FindFirstChild("Gate") :: BasePart?
		if gate then
			bindGate(gate, function(player)
				self:SendToRift(player, index)
			end)
		else
			warn(`[RiftService] Plot_{index}.Portal.Gate não encontrado`)
		end

		local dimension = self:GetDimension(index)
		local returnPortal = dimension and dimension:FindFirstChild("ReturnPortal")
		local returnGate = returnPortal and returnPortal:FindFirstChild("Gate") :: BasePart?
		if returnGate then
			bindGate(returnGate, function(player)
				self:SendToIsland(player, index)
			end)
		else
			warn(`[RiftService] VerdantRift_{index}.ReturnPortal.Gate não encontrado`)
		end
	end
end

function RiftService:Start()
	Players.PlayerAdded:Connect(function(player)
		player:SetAttribute("InRift", 0)
		player.CharacterAdded:Connect(function()
			-- Ao renascer, o personagem volta para a ilha (PlotService), então sai da dimensão.
			player:SetAttribute("InRift", 0)
		end)
	end)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("InRift", 0)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastTravel[player] = nil
	end)
end

return RiftService
