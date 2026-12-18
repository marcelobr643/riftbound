--!strict
-- Bootstrap do cliente: mesmo padrão do servidor, para os Controllers.
local ControllersFolder = script.Parent:WaitForChild("Controllers")

local controllers = {}
for _, module in ControllersFolder:GetChildren() do
	if module:IsA("ModuleScript") then
		controllers[module.Name] = require(module) :: any
	end
end

for name, controller in controllers do
	if controller.Init then
		controller:Init()
	end
	print(`[Client] Init {name}`)
end

for name, controller in controllers do
	if controller.Start then
		task.spawn(controller.Start, controller)
	end
	print(`[Client] Start {name}`)
end
