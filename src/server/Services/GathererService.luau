--!strict
--[[
	GathererService
	Rifters carregadores (Role "Gatherer", D-075; o primeiro é o Pebble).

	- Não produzem Energy. Andam devagar até o orbe mais perto, pegam orbes
	  até a capacidade e levam ao ReturnPortal da dimensão. Ao chegar, a Energy
	  vai para o saldo do jogador (EconomyService:Deliver).
	- Sem orbes no chão: entregam o que têm; sem nada, voltam para o lugar.
	- Derrotados (DeadUntil) param e continuam com a carga quando voltam.
	- Atributo "Carrying" no modelo (quantos orbes leva) para o cliente mostrar;
	  "PickedAt" quando pega orbes (animação Pickup).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local CreatureConfig = require(ReplicatedStorage.Shared.Config.CreatureConfig)
local Services = ServerScriptService.Server.Services
local PlotService = require(Services.PlotService)
local RiftService = require(Services.RiftService)
local CreatureService = require(Services.CreatureService)
local EconomyService = require(Services.EconomyService)

local GathererService = {
	LoadOrder = 52,
}

local STEP = 0.1
local PICK_RADIUS = 2.5 -- studs do orbe para pegar
local DELIVER_DISTANCE = 4.5 -- studs do portal para entregar
local PICKUP_PAUSE = 1.2 -- s parado enquanto a animação Pickup toca

local pausedUntil: { [Model]: number } = {}

local homes: { [Model]: CFrame } = {}

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Anda no plano (mantém a altura, como os lutadores). Retorna a distância que falta.
local function moveToward(model: Model, target: Vector3, speed: number, stopAt: number): number
	local position = model:GetPivot().Position
	local offset = flat(target - position)
	local distance = offset.Magnitude
	if distance <= stopAt or distance < 1e-3 then
		return distance
	end
	local direction = offset / distance
	local step = math.min(speed * STEP, distance - stopAt)
	local newPosition = position + direction * step
	model:PivotTo(CFrame.lookAt(newPosition, newPosition + direction))
	return distance - step
end

local function portalPosition(player: Player): Vector3?
	local index = PlotService:GetPlotIndex(player)
	local dimension = index and RiftService:GetDimension(index)
	local portal = dimension and dimension:FindFirstChild("ReturnPortal")
	local gate = portal and portal:FindFirstChild("Gate")
	if gate and gate:IsA("BasePart") then
		return gate.Position
	end
	return nil
end

local function stepGatherer(player: Player, model: Model, def: CreatureConfig.CreatureDef)
	local spec = def.Gatherer
	if spec == nil or model.Parent == nil or model:GetAttribute("DeadUntil") ~= nil then
		return
	end
	if homes[model] == nil then
		homes[model] = model:GetPivot()
	end
	if os.clock() < (pausedUntil[model] or 0) then
		return -- abaixado pegando o orbe
	end
	local uid = model:GetAttribute("Uid") :: string
	local count = EconomyService:GetCarried(player, uid)
	local position = model:GetPivot().Position
	local base = position - Vector3.new(0, (model:GetAttribute("HalfHeight") :: number?) or 1, 0)

	local nearest = if count < spec.Capacity then EconomyService:NearestOrb(player, base) else nil
	if nearest then
		local left = moveToward(model, nearest, spec.MoveSpeed, PICK_RADIUS * 0.6)
		if left <= PICK_RADIUS then
			local newBase = model:GetPivot().Position
				- Vector3.new(0, (model:GetAttribute("HalfHeight") :: number?) or 1, 0)
			local taken = EconomyService:TakeOrbs(player, uid, newBase, PICK_RADIUS + 1.5, spec.Capacity - count)
			if taken > 0 then
				count += taken
				model:SetAttribute("PickedAt", Workspace:GetServerTimeNow()) -- animação Pickup no cliente
				pausedUntil[model] = os.clock() + PICKUP_PAUSE
			end
		end
	elseif count > 0 then
		local portal = portalPosition(player)
		if portal then
			local left = moveToward(model, portal, spec.MoveSpeed, DELIVER_DISTANCE)
			if left <= DELIVER_DISTANCE + 0.05 then
				EconomyService:Deliver(player, uid)
				count = 0
			end
		end
	else
		local home = homes[model]
		if home then
			moveToward(model, home.Position, spec.MoveSpeed, 0.5)
		end
	end
	if model:GetAttribute("Carrying") ~= count then
		model:SetAttribute("Carrying", count)
	end
end

function GathererService:Start()
	task.spawn(function()
		while true do
			task.wait(STEP)
			for model in homes do
				if model.Parent == nil then
					homes[model] = nil
					pausedUntil[model] = nil
				end
			end
			for _, player in Players:GetPlayers() do
				for _, model in CreatureService:GetRifterModels(player) do
					if model:GetAttribute("Role") == "Gatherer" then
						local def = CreatureConfig[model:GetAttribute("RifterId") :: string]
						if def then
							local ok, err = pcall(stepGatherer, player, model, def)
							if not ok then
								warn(`[GathererService] erro: {err}`)
							end
						end
					end
				end
			end
		end
	end)
end

return GathererService
