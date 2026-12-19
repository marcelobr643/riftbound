--!strict
--[[
	BurstConfig — barra de instabilidade e Energy Burst (Etapa 10; D-041, D-043). Só dados.
	Números ILUSTRATIVOS (doc 08 §4: Perfect ×3, Good ×1.5, Miss ×1 por 10 s).

	- A barra só existe depois do primeiro lutador (D-043) e só enche com o dono
	  dentro da própria dimensão (Q-20/D-019).
	- Cheia: começa o Energy Burst. Um anel encolhe até o anel-alvo; o jogador
	  toca quando eles se encontram. O Stability Core alarga a janela (D-041).
]]

return {
	PassivePerSecond = 2, -- % por segundo na dimensão
	KillBonus = 8, -- % por inimigo derrotado
	Max = 100,

	RingTime = 1.6, -- s até o anel chegar no alvo (momento Perfect)
	GraceAfter = 0.45, -- s depois do Perfect até contar como Miss sem toque
	StartDelay = 0.6, -- s entre o aviso e o anel começar (sincronia)
	PerfectWindow = 0.07, -- ± s (× efeito do Stability Core)
	GoodWindow = 0.18, -- ± s (× efeito do Stability Core)
	MaxClockSkew = 0.6, -- s aceitos entre o horário do toque e a chegada no servidor

	Multipliers = { Perfect = 3, Good = 1.5, Miss = 1 },
	BuffDuration = 10, -- s de Energy multiplicada
}
