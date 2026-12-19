--!strict
--[[
	RifterArt — modelos finais dos Rifters (Etapa 15).

	Os modelos vêm do Blender (rig + animações pelo rig) e ficam no place em
	ReplicatedStorage.RifterArt.<Id> (fora do Rojo). Se o modelo não existir,
	quem chama usa o placeholder.

	Ovos usam o mesmo caminho em ReplicatedStorage.EggArt.<EggId> (folderName "EggArt").

	RifterArt.getTemplate(id, folderName?) --> Model?
	RifterArt.build(id, folderName?) --> (Model?, Vector3?)  clone pronto + tamanho
		- todas as peças ancoradas e sem colisão
		- cria a peça "Hitbox" (invisível, do tamanho do modelo, no centro) e a
		  usa como PrimaryPart: barras, nomes e cliques continuam funcionando
		  como no placeholder (pivot no centro, frente = LookVector)
		- garante AnimationController + Animator
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RifterArt = {}

function RifterArt.getTemplate(id: string, folderName: string?): Model?
	local folder = ReplicatedStorage:FindFirstChild(folderName or "RifterArt")
	local template = folder and folder:FindFirstChild(id)
	if template and template:IsA("Model") then
		return template
	end
	return nil
end

-- Caixa só das peças visíveis (ignora a RootPart do importador, que é invisível e
-- bem maior que a malha). Retorna (CFrame do centro com a rotação de `frame`, tamanho).
function RifterArt.visibleBounds(model: Model, frame: CFrame): (CFrame, Vector3)
	local minV = Vector3.new(math.huge, math.huge, math.huge)
	local maxV = -minV
	local found = false
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 and part.Name ~= "Hitbox" then
			found = true
			local half = part.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local world = part.CFrame * Vector3.new(half.X * sx, half.Y * sy, half.Z * sz)
						local localPoint = frame:PointToObjectSpace(world)
						minV = minV:Min(localPoint)
						maxV = maxV:Max(localPoint)
					end
				end
			end
		end
	end
	if not found then
		local boxCFrame, size = model:GetBoundingBox()
		return boxCFrame, size
	end
	local center = frame * ((minV + maxV) / 2)
	return CFrame.new(center) * frame.Rotation, maxV - minV
end

function RifterArt.build(id: string, folderName: string?): (Model?, Vector3?)
	local template = RifterArt.getTemplate(id, folderName)
	if template == nil then
		return nil, nil
	end
	local model = template:Clone()
	local pivot = model:GetPivot()
	local boxCFrame, size = RifterArt.visibleBounds(model, pivot)

	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
		end
	end

	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Transparency = 1
	hitbox.Anchored = true
	hitbox.CanCollide = false
	hitbox.CanTouch = false
	hitbox.CanQuery = true -- cliques e socos
	hitbox.Size = size
	hitbox.CFrame = boxCFrame
	hitbox.Parent = model
	model.PrimaryPart = hitbox

	local controller = model:FindFirstChildOfClass("AnimationController")
	if controller == nil then
		local newController = Instance.new("AnimationController")
		newController.Parent = model
		controller = newController
	end
	local animationController = controller :: AnimationController
	if animationController:FindFirstChildOfClass("Animator") == nil then
		Instance.new("Animator").Parent = animationController
	end
	return model, size
end

return RifterArt
