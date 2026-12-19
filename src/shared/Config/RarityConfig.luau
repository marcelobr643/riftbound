--!strict
-- RarityConfig — ordem e cores das raridades (D-064). Cores são RECOMENDAÇÃO (doc 05).
export type Rarity = "Common" | "Rare" | "Epic" | "Rift" | "Singularity" | "Secret"

local RarityConfig = {
	Order = { "Common", "Rare", "Epic", "Rift", "Singularity", "Secret" } :: { Rarity },
	Colors = {
		Common = Color3.fromRGB(230, 230, 235),
		Rare = Color3.fromRGB(60, 160, 255),
		Epic = Color3.fromRGB(170, 80, 255),
		Rift = Color3.fromRGB(60, 255, 200),
		Singularity = Color3.fromRGB(255, 180, 40),
		Secret = Color3.fromRGB(20, 20, 25),
	} :: { [Rarity]: Color3 },
}

-- Posição da raridade na escala (1 = Common).
function RarityConfig.rank(rarity: Rarity): number
	return table.find(RarityConfig.Order, rarity) or 1
end

return RarityConfig
