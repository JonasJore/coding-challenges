-- Sorteringshatten
--
-- Hver elev i notater.txt har noen egenskaper, og kanskje et ønske:
--   Navn Navnesen: modig, klok, lojal (ønsker: Ravnklo)
-- Hver egenskap hører til ett av fire elevhus. Eleven havner i huset
-- med flest egenskaper. Ved uavgjort brukes ønsket, hvis det er blant
-- husene som står likt. Ellers blir eleven "uavklart".
--
-- Kjør med:  lua sorteringshatten.lua

-- En liste (tabell) med de fire husene. Lua teller fra 1, ikke fra 0.
-- Rekkefølgen her er også rekkefølgen svaret skrives ut i.
local husene = { "Griffing", "Håsblås", "Ravnklo", "Smygard" }

-- En oppslagstabell: egenskap -> hus.
local egenskap_til_hus = {
	modig = "Griffing",
	dristig = "Griffing",
	ridderlig = "Griffing",

	lojal = "Håsblås",
	["tålmodig"] = "Håsblås",
	rettferdig = "Håsblås",

	klok = "Ravnklo",
	vittig = "Ravnklo",
	["lærevillig"] = "Ravnklo",

	["ambisiøs"] = "Smygard",
	listig = "Smygard",
	stolt = "Smygard",
}
-- (Nøkler med æ, ø, å må skrives som ["..."], vanlige ord kan skrives rett.)

-- Fjerner mellomrom i begynnelsen og slutten av en tekst.
local function trim(tekst)
	-- %s betyr "mellomrom", .- betyr "så lite som mulig".
	return (tekst:match("^%s*(.-)%s*$"))
end

-- Gjør en tekst om til små bokstaver. Luas egen lower() klarer ikke Å, Ø og Æ,
-- så vi bytter dem ut selv.
local function smaa_bokstaver(tekst)
	tekst = tekst:lower()
	tekst = tekst:gsub("Å", "å")
	tekst = tekst:gsub("Ø", "ø")
	tekst = tekst:gsub("Æ", "æ")
	return tekst
end

-- Deler en tekst opp ved komma og returnerer en liste med delene.
-- "a, b, c" blir { "a", " b", " c" }
local function del_opp_ved_komma(tekst)
	local deler = {}
	local start = 1
	while true do
		local komma = tekst:find(",", start, true) -- true = søk etter vanlig tekst
		if komma == nil then
			-- Ingen flere komma: resten av teksten er den siste delen.
			deler[#deler + 1] = tekst:sub(start)
			break
		end
		deler[#deler + 1] = tekst:sub(start, komma - 1)
		start = komma + 1
	end
	return deler
end

-- Leser én linje fra notatene.
-- Returnerer egenskapene og ønsket (ønsket er nil hvis det mangler).
-- Returnerer bare nil hvis linjen ikke ser ut som en elev.
local function les_linje(linje)
	-- Alt før første kolon er navnet. Vi trenger det ikke, bare resten.
	local kolon = linje:find(":", 1, true)
	if kolon == nil or kolon == 1 then
		return nil
	end
	local resten = trim(linje:sub(kolon + 1))

	-- Hvis det ikke er noen parentes, er hele resten egenskaper.
	local parentes = resten:find("(", 1, true)
	if parentes == nil then
		return resten, nil
	end

	-- Ellers ser vi etter "(ønsker: Hus)" helt på slutten av linjen.
	local onske = resten:sub(parentes):match("^%(ønsker:%s*([^)]+)%)$")
	if onske == nil then
		return nil
	end
	local egenskaper = trim(resten:sub(1, parentes - 1))
	return egenskaper, trim(onske)
end

-- Finner huset til en elev. Returnerer husnavnet, eller nil hvis uavklart.
local function sorter_elev(egenskaper, onske)
	-- Start med null poeng for hvert hus.
	local poeng = {}
	for _, hus in ipairs(husene) do
		poeng[hus] = 0
	end

	-- Gi ett poeng til huset for hver egenskap vi kjenner igjen.
	for _, del in ipairs(del_opp_ved_komma(egenskaper)) do
		local hus = egenskap_til_hus[smaa_bokstaver(trim(del))]
		if hus ~= nil then
			poeng[hus] = poeng[hus] + 1
		end
	end

	-- Finn høyeste poengsum.
	local hoyeste = 0
	for _, hus in ipairs(husene) do
		if poeng[hus] > hoyeste then
			hoyeste = poeng[hus]
		end
	end

	-- Samle alle hus som har høyeste poengsum.
	local beste = {}
	for _, hus in ipairs(husene) do
		if poeng[hus] == hoyeste then
			beste[#beste + 1] = hus
		end
	end

	-- Bare ett hus på topp: da er det klart.
	if #beste == 1 then
		return beste[1]
	end

	-- Uavgjort: se om ønsket er blant husene som står likt.
	local onsket_hus = smaa_bokstaver(onske or "")
	for _, hus in ipairs(beste) do
		if smaa_bokstaver(hus) == onsket_hus then
			return hus
		end
	end

	return nil -- ingen vinner
end

-- Finner mappen scriptet ligger i, slik at notater.txt blir funnet
-- uansett hvor du kjører kommandoen fra. arg[0] er scriptets filsti.
local mappe = arg[0]:match("^(.*)/[^/]*$") or "."

-- Teller hvor mange elever som havner i hvert hus.
local antall = {}
for _, hus in ipairs(husene) do
	antall[hus] = 0
end
local uavklart = 0

for linje in io.lines(mappe .. "/notater.txt") do
	local egenskaper, onske = les_linje(trim(linje))
	-- Hopp over linjer som ikke ser ut som en elev.
	if egenskaper ~= nil then
		local hus = sorter_elev(egenskaper, onske)
		if hus ~= nil then
			antall[hus] = antall[hus] + 1
		else
			uavklart = uavklart + 1
		end
	end
end

-- Skriv ut: antall for hvert hus, så antall uavklarte, skilt med mellomrom.
-- (print med kommaer ville brukt tab, så vi bygger teksten selv. %d = heltall.)
print(string.format("%d %d %d %d %d", antall["Griffing"], antall["Håsblås"], antall["Ravnklo"], antall["Smygard"], uavklart))
