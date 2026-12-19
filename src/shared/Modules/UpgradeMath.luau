--!strict
--[[
	UpgradeMath — contas dos upgrades, iguais no servidor e no cliente.
	Lê UpgradeConfig; não guarda estado.

	UpgradeMath.getCost(def, level) --> { Energy: number, Ores: { [ore]: number } }
		custo para ir do nível `level` para `level + 1`
	UpgradeMath.getEffect(def, level) --> número do efeito no nível (ex.: 1.32)
	UpgradeMath.formatEffect(def, level) --> "x1.32" ou "+20%"
]]

local UpgradeConfig = require(script.Parent.Parent.Config.UpgradeConfig)

local UpgradeMath = {}

export type Cost = { Energy: number, Ores: { [string]: number } }

function UpgradeMath.getCost(def: UpgradeConfig.UpgradeDef, level: number): Cost
	local ores: { [string]: number } = {}
	local target = level + 1
	for _, entry in def.OreCosts do
		if target >= entry.FromLevel then
			ores[entry.Ore] = math.ceil(entry.Base * entry.Growth ^ (target - entry.FromLevel))
		end
	end
	return {
		Energy = math.floor(def.BaseCost * def.CostGrowth ^ level + 0.5),
		Ores = ores,
	}
end

function UpgradeMath.getEffect(def: UpgradeConfig.UpgradeDef, level: number): number
	if def.EffectType == "Linear" then
		return 1 + (def.EffectPerLevel or 0) * level
	end
	return (def.EffectGrowth or 1) ^ level
end

function UpgradeMath.formatEffect(def: UpgradeConfig.UpgradeDef, level: number): string
	local value = UpgradeMath.getEffect(def, level)
	if def.EffectType == "Linear" then
		return `+{math.floor((value - 1) * 100 + 0.5)}%`
	end
	return string.format("x%.2f", value)
end

-- Lista ordenada pelo campo Order.
function UpgradeMath.sorted(): { UpgradeConfig.UpgradeDef }
	local list = {}
	for _, def in UpgradeConfig do
		table.insert(list, def)
	end
	table.sort(list, function(a, b)
		return a.Order < b.Order
	end)
	return list
end

return UpgradeMath
