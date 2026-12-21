--!strict
--[[
	EggConfig — ovos e o que cada um pode dar (D-049, D-050, D-053).
	Ordem = sequência na ilha: quando um ovo "Once" é aberto, o próximo aparece.
	Pool: pesos relativos; o sorteio acontece só no servidor.
	PriceGrowth (opcional): o preço sobe a cada abertura (Price × PriceGrowth^aberturas),
	regra do Arthur: preço cresce exponencialmente.
	Ovos repetíveis (Once = false) mostram as chances acima do ovo.
]]

export type EggDef = {
	Id: string,
	DisplayName: string,
	Order: number,
	Price: number, -- em Energy
	Once: boolean, -- só pode ser aberto uma vez por jogador
	PriceGrowth: number?,
	PlaceholderColor: Color3?,
	Pool: { { RifterId: string, Weight: number } },
}

local EggConfig: { [string]: EggDef } = {
	StarterEgg = {
		Id = "StarterEgg",
		DisplayName = "Starter Egg",
		Order = 1,
		Price = 0,
		Once = true,
		Pool = { { RifterId = "Slimey", Weight = 1 } },
	},
	FighterEgg = {
		Id = "FighterEgg",
		DisplayName = "Fighter Egg",
		Order = 2,
		Price = 100,
		Once = true,
		Pool = { { RifterId = "Ember", Weight = 1 } }, -- 100% lutador (D-050)
	},
	-- Etapa 20 (doc 15). Números ILUSTRATIVOS.
	CrystalEgg = {
		Id = "CrystalEgg",
		DisplayName = "Crystal Egg",
		Order = 3,
		Price = 2500,
		PriceGrowth = 1.25,
		Once = false,
		PlaceholderColor = Color3.fromRGB(150, 225, 255),
		Pool = {
			{ RifterId = "Pebble", Weight = 50 },
			{ RifterId = "Frost", Weight = 30 },
			{ RifterId = "Nyx", Weight = 15 },
			{ RifterId = "Solarius", Weight = 5 },
		},
	},
}

return EggConfig
