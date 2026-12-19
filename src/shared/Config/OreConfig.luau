--!strict
--[[
	OreConfig — minérios que os inimigos soltam (D-045), do mais comum ao mais raro.
	Só dados. Cores provisórias até a arte final.
]]

export type Ore = "Copper" | "Iron" | "Gold" | "Diamond" | "Ruby"

local OreConfig = {
	Order = { "Copper", "Iron", "Gold", "Diamond", "Ruby" } :: { Ore },
	Colors = {
		Copper = Color3.fromRGB(214, 130, 70),
		Iron = Color3.fromRGB(185, 190, 200),
		Gold = Color3.fromRGB(255, 205, 60),
		Diamond = Color3.fromRGB(120, 230, 255),
		Ruby = Color3.fromRGB(235, 50, 90),
	} :: { [string]: Color3 },
	-- A partir de qual minério o drop conta como raro (aviso + impact frame, D-066)
	RareFrom = "Gold" :: Ore,
	DisplayCap = 99, -- billboard mostra no máximo 99 por linha e "99+" (D-019, D-026)
}

function OreConfig.rank(ore: string): number
	return table.find(OreConfig.Order :: { string }, ore) or 0
end

return OreConfig
