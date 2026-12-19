--!strict
--[[
	ClickConfig — clique nos Rifters (D-054, D-058, D-061). Só dados.
	Valores ILUSTRATIVOS, exceto os aprovados: +5% por clique e teto de +100%.

	Cada clique soma BoostPerClick na velocidade do Rifter (coletor gera mais
	Energy; lutador ataca mais rápido, Etapa 8). Depois de HoldTime sem cliques,
	o bônus cai DecayPerSecond por segundo até zerar.
]]

return {
	BoostPerClick = 0.05, -- +5% por clique (D-058)
	MaxBoost = 1, -- teto +100% (D-058)
	HoldTime = 1.5, -- segundos sem cair depois do último clique
	DecayPerSecond = 0.2, -- -20% por segundo (de +100% a 0 em 5 s)

	-- Anti-autoclicker, por jogador que clica
	MaxClicksPerSecond = 10,
	ClickBurst = 12,
	MaxDistance = 120, -- studs entre o jogador e o Rifter

	UpdateInterval = 0.2, -- frequência do decaimento e do atributo ClickBoost
}
