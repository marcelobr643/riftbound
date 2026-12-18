--!strict
-- Bootstrap do servidor: carrega todos os Services, chama Init() em todos e depois Start().
local ServicesFolder = script.Parent:WaitForChild("Services")

local services = {}
for _, module in ServicesFolder:GetChildren() do
	if module:IsA("ModuleScript") then
		services[module.Name] = require(module) :: any
	end
end

for name, service in services do
	if service.Init then
		service:Init()
	end
	print(`[Server] Init {name}`)
end

for name, service in services do
	if service.Start then
		task.spawn(service.Start, service)
	end
	print(`[Server] Start {name}`)
end
