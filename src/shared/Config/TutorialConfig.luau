--!strict
--[[
	TutorialConfig — roteiro do tutorial (plano 13 §3). Só dados; o jogo é em inglês (D-065).
	Cada passo tem o texto da dica e o alvo da seta:
		"Egg"            — o ovo da ilha do jogador
		"Portal"         — o portal da ilha
		"Collector"      — o primeiro Rifter coletor
		"UpgradesButton" — o botão Upgrades (destaque na UI)
		"Enemy"          — o inimigo mais perto
		"Altar"          — o altar da ilha
		nil              — sem seta
	As condições para avançar ficam no TutorialService.
]]

export type Step = { Id: string, Text: string, Target: string? }

local TutorialConfig: { Step } = {
	{ Id = "OpenEgg", Text = "Open your first egg!", Target = "Egg" },
	{ Id = "EnterPortal", Text = "Follow your Rifter into the portal!", Target = "Portal" },
	{ Id = "Collect", Text = "Get close to the orbs to collect Energy.", Target = "Collector" },
	{ Id = "ClickRifter", Text = "Click your Rifter to make it work faster!", Target = "Collector" },
	{ Id = "BuyUpgrade", Text = "Collect 50 Energy, then buy the Energy Generator.", Target = "UpgradesButton" },
	{ Id = "FighterEgg", Text = "Collect 100 Energy and open the Fighter Egg on your island!", Target = "Egg" },
	{ Id = "Fight", Text = "Enemies! Your fighter attacks them. Click an enemy to punch it!", Target = "Enemy" },
	{ Id = "Altar", Text = "Enemy drops go to your Altar. Go collect them!", Target = "Altar" },
	{ Id = "Burst", Text = "Fill the Rift Instability bar to trigger an Energy Burst!", Target = nil },
}

return TutorialConfig
