--!strict
--[[
	PanelManager — só um painel grande aberto por vez (Upgrades, Rifters...).
		PanelManager.register(name, close: () -> ())
		PanelManager.opened(name) -- fecha os outros
]]

local PanelManager = {}

local closers: { [string]: () -> () } = {}

function PanelManager.register(name: string, close: () -> ())
	closers[name] = close
end

function PanelManager.opened(name: string)
	for other, close in closers do
		if other ~= name then
			close()
		end
	end
end

return PanelManager
