local filnavn = arg[1]
if not filnavn then
	error("Bruk: lua solve.lua input.txt")
end

local naboer = {}

local function legg_til_tunnel(fra, til)
	if not naboer[fra] then
		naboer[fra] = {}
	end
	table.insert(naboer[fra], til)
end

for linje in io.lines(filnavn) do
	if linje:match("%S") then
		local rom1, rom2 = linje:match("^%s*([^%s-]+)%-([^%s-]+)%s*$")
		if not rom1 then
			error("Ugyldig tunnellinje: " .. linje)
		end
		legg_til_tunnel(rom1, rom2)
		legg_til_tunnel(rom2, rom1)
	end
end

local avstand = { HIET = 0 }
local ko = { "HIET" }
local neste = 1

while neste <= #ko do
	local rom = ko[neste]
	neste = neste + 1

	for _, nabo in ipairs(naboer[rom] or {}) do
		if avstand[nabo] == nil then
			avstand[nabo] = avstand[rom] + 1
			table.insert(ko, nabo)
		end
	end
end

local korteste_vei = avstand.GJEMMESTEDET
if korteste_vei == nil then
	error("GJEMMESTEDET kan ikke nas fra HIET")
end

print(string.format("%d %d", korteste_vei, #ko - 1))
