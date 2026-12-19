--!strict
--[[
	OrbLedger
	Contabilidade dos orbes de Energy de UM jogador. Lógica pura, sem Instances,
	para poder ser testada fora do Studio.

	Regras (D-024, D-028, D-047):
	- Cada orbe guarda o valor gerado e o Rifter de origem (source).
	- No máximo `maxOrbs` orbes existem ao mesmo tempo. Com o limite cheio, o valor
	  novo é somado a um orbe que já existe, de preferência do mesmo Rifter
	  (rodízio), então o estoque não tem limite.

	Uso:
		local ledger = OrbLedger.new(150)
		local orb, isNew = ledger:add(5, "uid-do-slimey", posicao)
		local taken = ledger:take(orb.id) --> orbe removido (ou nil)
]]

local OrbLedger = {}
OrbLedger.__index = OrbLedger

export type Orb = {
	id: number,
	value: number,
	source: string,
	position: any, -- Vector3 no jogo; qualquer valor nos testes
}

export type OrbLedger = typeof(setmetatable(
	{} :: {
		maxOrbs: number,
		orbs: { [number]: Orb },
		ids: { number },
		nextId: number,
		cursor: number,
	},
	OrbLedger
))

function OrbLedger.new(maxOrbs: number): OrbLedger
	assert(maxOrbs >= 1, "OrbLedger: maxOrbs deve ser >= 1")
	return setmetatable({
		maxOrbs = maxOrbs,
		orbs = {},
		ids = {},
		nextId = 0,
		cursor = 0,
	}, OrbLedger)
end

-- Adiciona valor. Retorna o orbe afetado e true se ele é novo (false = somado a um existente).
function OrbLedger.add(self: OrbLedger, value: number, source: string, position: any): (Orb, boolean)
	if #self.ids < self.maxOrbs then
		self.nextId += 1
		local orb: Orb = { id = self.nextId, value = value, source = source, position = position }
		self.orbs[orb.id] = orb
		table.insert(self.ids, orb.id)
		return orb, true
	end

	-- Cheio: soma no próximo orbe do mesmo Rifter (rodízio); se não houver, no próximo da fila.
	local count = #self.ids
	local fallbackIndex = self.cursor % count + 1
	for step = 1, count do
		local index = (self.cursor + step - 1) % count + 1
		local orb = self.orbs[self.ids[index]]
		if orb.source == source then
			self.cursor = index
			orb.value += value
			return orb, false
		end
	end
	self.cursor = fallbackIndex
	local orb = self.orbs[self.ids[fallbackIndex]]
	orb.value += value
	return orb, false
end

function OrbLedger.get(self: OrbLedger, id: number): Orb?
	return self.orbs[id]
end

-- Remove e devolve o orbe (coleta). nil se não existe.
function OrbLedger.take(self: OrbLedger, id: number): Orb?
	local orb = self.orbs[id]
	if orb == nil then
		return nil
	end
	self.orbs[id] = nil
	local index = table.find(self.ids, id)
	if index then
		table.remove(self.ids, index)
		if self.cursor >= index then
			self.cursor = math.max(self.cursor - 1, 0)
		end
	end
	return orb
end

function OrbLedger.count(self: OrbLedger): number
	return #self.ids
end

function OrbLedger.total(self: OrbLedger): number
	local sum = 0
	for _, id in self.ids do
		sum += self.orbs[id].value
	end
	return sum
end

function OrbLedger.list(self: OrbLedger): { Orb }
	local result = {}
	for _, id in self.ids do
		table.insert(result, self.orbs[id])
	end
	return result
end

function OrbLedger.clear(self: OrbLedger)
	table.clear(self.orbs)
	table.clear(self.ids)
	self.cursor = 0
end

return OrbLedger
