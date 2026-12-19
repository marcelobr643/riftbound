--!strict
--[[
	UpgradeConfig — upgrades globais do 0.1 (D-018, D-020, D-021, D-048, D-051). Só dados.
	Números ILUSTRATIVOS (tabela de retorno em docs/08 §3.2).

	Custo do nível seguinte (indo do nível L para L+1):
		Energy = BaseCost × CostGrowth^L
		Minérios: cada entrada de OreCosts vale a partir de FromLevel (nível comprado),
		quantidade = Base × Growth^(nível comprado − FromLevel), arredondada para cima.
	Efeito no nível L:
		"Multiplier": EffectGrowth^L (ex.: ×1.15 por nível)
		"Linear": 1 + EffectPerLevel × L (ex.: janela do Energy Burst +10% por nível)

	Unlock: quando o upgrade aparece (D-051).
		"Start"        — desde o começo (Energy Generator)
		"FirstFighter" — depois do primeiro Rifter lutador (Power Core)
		"EnergyBurst"  — depois do primeiro Energy Burst (Stability Core, Etapa 10)
]]

export type OreCost = { Ore: string, FromLevel: number, Base: number, Growth: number }

export type UpgradeDef = {
	Id: string,
	Order: number,
	DisplayName: string,
	Description: string, -- texto do card (inglês, D-065)
	EffectLabel: string, -- o que o número do efeito mede
	MaxLevel: number,
	BaseCost: number,
	CostGrowth: number,
	EffectType: "Multiplier" | "Linear",
	EffectGrowth: number?, -- para Multiplier
	EffectPerLevel: number?, -- para Linear
	OreCosts: { OreCost },
	Unlock: "Start" | "FirstFighter" | "EnergyBurst",
	LockedHint: string,
}

local UpgradeConfig: { [string]: UpgradeDef } = {
	EnergyGenerator = {
		Id = "EnergyGenerator",
		Order = 1,
		DisplayName = "Energy Generator",
		Description = "Your Rifters generate more Energy.",
		EffectLabel = "Energy",
		MaxLevel = 10,
		BaseCost = 50,
		CostGrowth = 1.45,
		EffectType = "Multiplier",
		EffectGrowth = 1.15,
		OreCosts = {
			{ Ore = "Copper", FromLevel = 6, Base = 5, Growth = 1.6 },
			{ Ore = "Iron", FromLevel = 9, Base = 3, Growth = 1.6 },
		},
		Unlock = "Start",
		LockedHint = "",
	},
	PowerCore = {
		Id = "PowerCore",
		Order = 2,
		DisplayName = "Power Core",
		Description = "Your Rifters deal more damage.",
		EffectLabel = "Damage",
		MaxLevel = 10,
		BaseCost = 75,
		CostGrowth = 1.45,
		EffectType = "Multiplier",
		EffectGrowth = 1.15,
		OreCosts = {
			{ Ore = "Copper", FromLevel = 5, Base = 6, Growth = 1.6 },
			{ Ore = "Iron", FromLevel = 8, Base = 3, Growth = 1.6 },
		},
		Unlock = "FirstFighter",
		LockedHint = "Unlocks with your first Fighter",
	},
	StabilityCore = {
		Id = "StabilityCore",
		Order = 3,
		DisplayName = "Stability Core",
		Description = "Wider timing window in Energy Bursts.",
		EffectLabel = "Window",
		MaxLevel = 10,
		BaseCost = 200,
		CostGrowth = 1.6,
		EffectType = "Linear",
		EffectPerLevel = 0.1,
		OreCosts = {
			{ Ore = "Copper", FromLevel = 4, Base = 8, Growth = 1.6 },
			{ Ore = "Gold", FromLevel = 8, Base = 2, Growth = 1.6 },
		},
		Unlock = "EnergyBurst",
		LockedHint = "Unlocks after your first Energy Burst",
	},
}

return UpgradeConfig
