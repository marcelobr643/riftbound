--!strict
--[[
	PlotService
	Distribui as 6 ilhas entre os jogadores (D-052, D-057) e faz o personagem
	nascer na própria ilha.

	Mapa: Workspace.Plots.Plot_1..6 (gerado por tools/BuildGreybox.luau).
	Atributos:
		Player.PlotIndex   -> número da ilha do jogador
		Plot_N.OwnerUserId -> UserId do dono (0 = livre)

	API:
		PlotService:GetPlotIndex(player) --> number?
		PlotService:GetPlot(index) --> Model?
		PlotService:GetSpawnCFrame(index) --> CFrame?
]]

local Players = game:GetService("Players")

local PlotService = {
	LoadOrder = 2,
}

local PLOT_COUNT = 6
local SPAWN_HEIGHT = 3

local owners: { [number]: Player } = {}
local plotsFolder: Folder? = nil

local function getPlotsFolder(): Folder?
	if plotsFolder and plotsFolder.Parent then
		return plotsFolder
	end
	plotsFolder = workspace:FindFirstChild("Plots") :: Folder?
	return plotsFolder
end

function PlotService:GetPlot(index: number): Model?
	local folder = getPlotsFolder()
	if folder == nil then
		return nil
	end
	return folder:FindFirstChild("Plot_" .. index) :: Model?
end

function PlotService:GetPlotIndex(player: Player): number?
	local value = player:GetAttribute("PlotIndex")
	return if typeof(value) == "number" then value else nil
end

function PlotService:GetSpawnCFrame(index: number): CFrame?
	local plot = self:GetPlot(index)
	local spawnPoint = plot and plot:FindFirstChild("SpawnPoint") :: BasePart?
	if spawnPoint == nil then
		return nil
	end
	return spawnPoint.CFrame + Vector3.new(0, SPAWN_HEIGHT, 0)
end

local function updateSign(index: number, player: Player?)
	local plot = PlotService:GetPlot(index)
	local sign = plot and plot:FindFirstChild("Sign") :: BasePart?
	if sign == nil then
		return
	end
	local billboard = sign:FindFirstChild("OwnerBillboard") :: BillboardGui?
	if billboard == nil then
		local newBillboard = Instance.new("BillboardGui")
		newBillboard.Name = "OwnerBillboard"
		newBillboard.Size = UDim2.fromOffset(220, 50)
		newBillboard.StudsOffset = Vector3.new(0, 6, 0)
		newBillboard.AlwaysOnTop = false
		newBillboard.MaxDistance = 150
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.3
		label.Parent = newBillboard
		newBillboard.Parent = sign
		billboard = newBillboard
	end
	local label = (billboard :: BillboardGui):FindFirstChild("Label") :: TextLabel
	label.Text = if player then `{player.DisplayName}'s Island` else "Free Island"
end

local function moveToPlot(player: Player, character: Model)
	local index = PlotService:GetPlotIndex(player)
	local cframe = index and PlotService:GetSpawnCFrame(index)
	if cframe == nil then
		return
	end
	-- Espera o personagem estar no mundo antes de mover.
	if character.PrimaryPart == nil then
		character:WaitForChild("HumanoidRootPart", 5)
	end
	-- StreamingEnabled: pede ao cliente para carregar a área antes de mover.
	pcall(function()
		player:RequestStreamAroundAsync(cframe.Position, 5)
	end)
	character:PivotTo(cframe)
end

local function assignPlot(player: Player)
	for index = 1, PLOT_COUNT do
		if owners[index] == nil and PlotService:GetPlot(index) then
			owners[index] = player
			player:SetAttribute("PlotIndex", index)
			local plot = PlotService:GetPlot(index) :: Model
			plot:SetAttribute("OwnerUserId", player.UserId)
			updateSign(index, player)
			return
		end
	end
	warn(`[PlotService] sem ilha livre para {player.Name}`)
end

local function releasePlot(player: Player)
	local index = PlotService:GetPlotIndex(player)
	if index == nil or owners[index] ~= player then
		return
	end
	owners[index] = nil
	local plot = PlotService:GetPlot(index)
	if plot then
		plot:SetAttribute("OwnerUserId", 0)
	end
	updateSign(index, nil)
end

local function onPlayerAdded(player: Player)
	assignPlot(player)
	player.CharacterAdded:Connect(function(character)
		moveToPlot(player, character)
	end)
	if player.Character then
		moveToPlot(player, player.Character)
	end
end

function PlotService:Init()
	if getPlotsFolder() == nil then
		warn("[PlotService] Workspace.Plots não existe. Rode tools/BuildGreybox.luau no Studio.")
	end
	for index = 1, PLOT_COUNT do
		local plot = self:GetPlot(index)
		if plot then
			plot:SetAttribute("OwnerUserId", 0)
			updateSign(index, nil)
		end
	end
end

function PlotService:Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(releasePlot)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return PlotService
