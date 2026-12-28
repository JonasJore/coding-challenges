local filnavn = arg[1]
assert(filnavn, "Bruk: lua solve.lua input.txt")

local fil = assert(io.open(filnavn, "r"))
local kryptert = fil:read("*a")
fil:close()

local alfabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local nokkelord = "BASILISK"
local brukt = {}
local chifferalfabet = ""

-- Legg til bokstavene i nokkelordet og alfabetet, uten gjentakelser.
local bokstaver = nokkelord .. alfabet
for i = 1, #bokstaver do
	local bokstav = bokstaver:sub(i, i)
	if not brukt[bokstav] then
		chifferalfabet = chifferalfabet .. bokstav
		brukt[bokstav] = true
	end
end

-- Lag en oversikt fra hver chifferbokstav til den opprinnelige bokstaven.
local dekoding = {}
for i = 1, #alfabet do
	local chifferbokstav = chifferalfabet:sub(i, i)
	local klartekstbokstav = alfabet:sub(i, i)
	dekoding[chifferbokstav] = klartekstbokstav
end

local budskap = kryptert:gsub("[A-Z]", function(bokstav)
	return dekoding[bokstav]
end)

-- %s+ betyr ett eller flere mellomrom eller linjeskift.
local passord = budskap:match("PASSORDET%s+TIL%s+KAMMERET%s+ER%s+(%u+)")
assert(passord, "Fant ikke passordet i budskapet")

local forste, andre = budskap:match("BOKSTAVEN%s+(%u)%s+STAAR.-BOKSTAVEN%s+(%u)%s+STAAR")
assert(forste and andre, "Fant ikke regneinstruksjonen i budskapet")

local antallForste = 0
local antallAndre = 0
for i = 1, #budskap do
	local bokstav = budskap:sub(i, i)
	if bokstav == forste then
		antallForste = antallForste + 1
	end
	if bokstav == andre then
		antallAndre = antallAndre + 1
	end
end

print(passord:lower() .. " " .. (antallForste - antallAndre))
