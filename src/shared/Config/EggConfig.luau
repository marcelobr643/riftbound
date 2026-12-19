--!strict
--[[
	EggConfig — ovos e o que cada um pode dar (D-049, D-050, D-053).
	Ordem = sequência na ilha: quando um ovo "Once" é aberto, o próximo aparece.
	Pool: pesos relativos; o sorteio acontece só no servidor.
]]

export type EggDef = {
	Id: string,
	DisplayName: string,
	Order: number,
	Price: number, -- em Energy
	Once: boolean, -- só pode ser aberto uma vez por jogador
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
}

return EggConfig
