--!strict
-- Bootstrap do servidor: cria os Remotes, carrega todos os Services,
-- chama Init() em todos (em ordem de LoadOrder) e depois Start().
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
Remotes.createAll()

local ServicesFolder = script.Parent:WaitForChild("Services")

type Service = {
	LoadOrder: number?,
	Init: ((any) -> ())?,
	Start: ((any) -> ())?,
}

local entries: { { name: string, service: Service } } = {}
for _, module in ServicesFolder:GetChildren() do
	if module:IsA("ModuleScript") then
		table.insert(entries, { name = module.Name, service = require(module) :: any })
	end
end

-- Menor LoadOrder inicia primeiro (padrão 100); empate em ordem alfabética.
table.sort(entries, function(a, b)
	local orderA = a.service.LoadOrder or 100
	local orderB = b.service.LoadOrder or 100
	if orderA ~= orderB then
		return orderA < orderB
	end
	return a.name < b.name
end)

for _, entry in entries do
	local init = entry.service.Init
	if init then
		init(entry.service)
	end
	print(`[Server] Init {entry.name}`)
end

for _, entry in entries do
	local start = entry.service.Start
	if start then
		task.spawn(start, entry.service)
	end
	print(`[Server] Start {entry.name}`)
end
