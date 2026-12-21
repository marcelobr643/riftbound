--!strict
--[[
	SurgeConfig — Rift Surge (Etapa 17; doc 15, Q-02: segundo evento ativo). Só dados.
	Números ILUSTRATIVOS.

	- Um círculo aparece no chão perto dos coletores, na dimensão do dono.
	- Ficar dentro dele HoldTime segundos (somados; fora dele o progresso cai
	  devagar) dá Energy ×Multiplier por BuffDuration segundos.
	- Ignorar não tem penalidade: o círculo some em Lifetime segundos.
	- Só depois do primeiro Energy Burst (Unlocks.EnergyBurst), com pelo menos
	  um coletor, com o dono na própria dimensão e sem Energy Burst na tela.
]]

return {
	FirstDelay = 45, -- s depois de ficar disponível até o primeiro Surge
	IntervalMin = 90, -- s entre um Surge e o próximo (sorteado entre min e max)
	IntervalMax = 150,
	ReturnDelay = 15, -- s de espera ao voltar para a dimensão, se o horário já passou

	Lifetime = 20, -- s que o círculo fica no chão
	HoldTime = 3, -- s dentro do círculo para completar
	DecayPerSecond = 0.5, -- s de progresso perdidos por segundo fora do círculo
	Radius = 6, -- studs
	MaxHeight = 8, -- studs acima/abaixo do círculo que ainda contam como dentro

	DistanceMin = 6, -- studs do centro da RifterArea
	DistanceMax = 14,

	Multiplier = 2, -- Energy ×2
	BuffDuration = 20, -- s
}
