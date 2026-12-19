--!strict
--[[
	NumberFormatter
	Formata números grandes para exibição no HUD (ex.: 1234 -> "1.23K").

	- Abaixo de 1000: inteiro (arredondado para baixo), ex.: 999.9 -> "999".
	- A partir de 1000: 3 dígitos significativos + sufixo, zeros à direita removidos.
	  1234 -> "1.23K" · 12500 -> "12.5K" · 125000 -> "125K" · 1e6 -> "1M"
	- Arredonda para baixo, para nunca mostrar mais do que o jogador tem.
	- Acima do último sufixo, usa notação científica ("1.23e36").

	Uso:
		NumberFormatter.format(1234)      --> "1.23K"
		NumberFormatter.formatRate(125)   --> "+125/s"
		NumberFormatter.formatRate(5.75)  --> "+5.75/s" (abaixo de 100 mostra as casas)
]]

local NumberFormatter = {}

NumberFormatter.Suffixes = {
	"K", -- 1e3
	"M", -- 1e6
	"B", -- 1e9
	"T", -- 1e12
	"Qa", -- 1e15
	"Qi", -- 1e18
	"Sx", -- 1e21
	"Sp", -- 1e24
	"Oc", -- 1e27
	"No", -- 1e30
	"Dc", -- 1e33
}

-- Corta (não arredonda) para `decimals` casas e remove zeros à direita.
local function truncate(value: number, decimals: number): string
	local factor = 10 ^ decimals
	-- O pequeno epsilon corrige erros de ponto flutuante (ex.: 1.23 * 100 = 122.99999).
	local cut = math.floor(value * factor + 1e-9) / factor
	local text = string.format("%." .. decimals .. "f", cut)
	if decimals > 0 then
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
	end
	return text
end

function NumberFormatter.format(value: number): string
	if value ~= value then
		return "0" -- NaN
	end
	if value == math.huge then
		return "∞"
	end
	if value == -math.huge then
		return "-∞"
	end

	local sign = if value < 0 then "-" else ""
	local absolute = math.abs(value)

	if absolute < 1000 then
		return sign .. tostring(math.floor(absolute))
	end

	local tier = math.floor(math.log10(absolute) / 3)
	-- Corrige erro de log10 em potências exatas (ex.: log10(1e15) = 14.999...).
	if 10 ^ ((tier + 1) * 3) <= absolute then
		tier += 1
	elseif 10 ^ (tier * 3) > absolute then
		tier -= 1
	end

	if tier > #NumberFormatter.Suffixes then
		local exponent = math.floor(math.log10(absolute))
		local mantissa = absolute / 10 ^ exponent
		return sign .. truncate(mantissa, 2) .. "e" .. exponent
	end

	local scaled = absolute / 10 ^ (tier * 3)
	local decimals = if scaled >= 100 then 0 elseif scaled >= 10 then 1 else 2
	local text = truncate(scaled, decimals)

	-- Ex.: 999.999K truncado vira "999"; nunca passa de 999 por causa do floor.
	return sign .. text .. NumberFormatter.Suffixes[tier]
end

function NumberFormatter.formatRate(perSecond: number): string
	local sign = if perSecond >= 0 then "+" else "-"
	local absolute = math.abs(perSecond)
	-- Taxas pequenas mostram as casas (5.75/s), senão um upgrade de +15% some da tela.
	if absolute < 100 and absolute ~= math.floor(absolute) then
		return sign .. truncate(absolute, if absolute >= 10 then 1 else 2) .. "/s"
	end
	return sign .. NumberFormatter.format(absolute) .. "/s"
end

return NumberFormatter
