--!strict
-- Autoteste da Etapa 1. Roda só no Studio e imprime o resultado no Output.
-- Não roda em servidores publicados.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	return
end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NumberFormatter = require(Shared.Modules.NumberFormatter)
local RateLimiter = require(Shared.Modules.RateLimiter)
local Remotes = require(Shared.Remotes)

local passed, failed = 0, 0
local function check(label: string, got: any, expected: any)
	if got == expected then
		passed += 1
	else
		failed += 1
		warn(`[SelfTest] FALHOU {label}: obtido {tostring(got)}, esperado {tostring(expected)}`)
	end
end

-- NumberFormatter
check("format 999.9", NumberFormatter.format(999.9), "999")
check("format 1234", NumberFormatter.format(1234), "1.23K")
check("format 12500", NumberFormatter.format(12500), "12.5K")
check("format 125000", NumberFormatter.format(125000), "125K")
check("format 1.5e6", NumberFormatter.format(1.5e6), "1.5M")
check("format 1e15", NumberFormatter.format(1e15), "1Qa")
check("formatRate 125", NumberFormatter.formatRate(125), "+125/s")

-- RateLimiter (relógio falso)
local now = 0
local limiter = RateLimiter.new(3, 1, function()
	return now
end)
check("limiter 1", limiter:allow("p"), true)
check("limiter 2", limiter:allow("p"), true)
check("limiter 3", limiter:allow("p"), true)
check("limiter bloqueia 4", limiter:allow("p"), false)
now = 1
check("limiter recarrega", limiter:allow("p"), true)

-- Remotes (criados pelo ServerMain; espera até 5 s porque os scripts rodam em paralelo)
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 5)
check("pasta Remotes", remotesFolder ~= nil, true)
if remotesFolder then
	for name in Remotes.Definitions do
		local remote = remotesFolder:WaitForChild(name, 5)
		check(`remote {name}`, remote ~= nil and remote:IsA("RemoteEvent"), true)
	end
end

if failed == 0 then
	print(`[SelfTest] PASS {passed}/{passed}`)
else
	warn(`[SelfTest] {failed} falha(s), {passed} ok`)
end
