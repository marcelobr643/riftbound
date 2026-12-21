--!strict
-- Autoteste das partes puras (Etapas 1, 5 e 7). Roda só no Studio e imprime o resultado no Output.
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
local UpgradeConfig = require(Shared.Config.UpgradeConfig)
local UpgradeMath = require(Shared.Modules.UpgradeMath)
local LevelConfig = require(Shared.Config.LevelConfig)
local OrbLedger = require(game:GetService("ServerScriptService").Server.Modules.OrbLedger)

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
check("formatRate 5.75", NumberFormatter.formatRate(5.75), "+5.75/s")
check("formatRate 11.56", NumberFormatter.formatRate(11.56), "+11.5/s")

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

-- OrbLedger (limite de orbes e soma no rodízio)
local ledger = OrbLedger.new(2)
local _, firstNew = ledger:add(5, "slimey", Vector3.zero)
ledger:add(5, "other", Vector3.zero)
local merged, mergedNew = ledger:add(5, "slimey", Vector3.zero)
check("orb novo", firstNew, true)
check("orb cheio soma", mergedNew, false)
check("orb soma no mesmo Rifter", merged.source, "slimey")
check("orb total", ledger:total(), 15)
check("orb coleta", ledger:take(merged.id) ~= nil and ledger:count(), 1)
check("orb coleta repetida", ledger:take(merged.id), nil)

-- UpgradeMath (custos e efeitos ILUSTRATIVOS, docs/08 §3.2)
check("upgrade custo nv1", UpgradeMath.getCost(UpgradeConfig.EnergyGenerator, 0).Energy, 50)
check("upgrade custo nv6 cobre", UpgradeMath.getCost(UpgradeConfig.EnergyGenerator, 5).Ores.Copper, 5)
check("upgrade sem minério nv5", UpgradeMath.getCost(UpgradeConfig.EnergyGenerator, 4).Ores.Copper, nil)
check("upgrade efeito nv2", UpgradeMath.formatEffect(UpgradeConfig.EnergyGenerator, 2), "x1.32")
check("upgrade linear nv3", UpgradeMath.formatEffect(UpgradeConfig.StabilityCore, 3), "+30%")

-- LevelConfig (nível do jogador, Etapa 18; números ILUSTRATIVOS)
check("nivel xp nv1", LevelConfig.xpToNext(1), 100)
check("nivel xp nv2", LevelConfig.xpToNext(2), 135)
local lv, xpLeft, gained = LevelConfig.addXP(1, 90, 20)
check("nivel sobe 1 e sobra", `{lv}/{xpLeft}/{gained}`, "2/10/1")
check("nivel titulo 5", LevelConfig.title(5), "Rift Explorer")
check("nivel slots nv4", select(1, LevelConfig.slots(4)), 1)
check("nivel slots nv5", select(1, LevelConfig.slots(5)), 2)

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
