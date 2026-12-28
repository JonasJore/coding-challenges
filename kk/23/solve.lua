local filename = arg[1]
if not filename then
	io.stderr:write("Bruk: lua solve.lua <filnavn>\n")
	os.exit(1)
end

local relics = {
	sverd = true,
	sverdet = true,
	beger = true,
	begeret = true,
	diadem = true,
	diademet = true,
	medaljong = true,
	medaljongen = true,
}

local current_letters = {} -- Bokstavene i strofen vi leser akkurat nå
local last_word = "" -- Siste ferdige ord i tilståelsen (signaturen)
local relic_count = 0 -- Antall ganger en relikvie nevnes

for line in io.lines(filename) do
	-- Fjern mellomrom og linjeskifttegn (inkludert \r fra Windows) i starten og slutten
	local trimmed = line:match("^%s*(.-)%s*$")

	if trimmed == "" then
		-- Tom linje markerer slutten på en strofe
		if #current_letters > 0 then
			last_word = table.concat(current_letters)
			current_letters = {}
		end
	else
		-- Hent første tegn på linjen (utf8.charpattern håndterer også æ, ø, å)
		local first_char = trimmed:match(utf8.charpattern)
		table.insert(current_letters, first_char)

		-- Gå gjennom hvert ord på linjen (alt som ikke er mellomrom eller tegnsetting)
		for word in trimmed:gmatch("[^%s%p]+") do
			if relics[word:lower()] then
				relic_count = relic_count + 1
			end
		end
	end
end

-- Hvis filen ikke slutter med en tom linje, lagrer vi den siste strofen her
if #current_letters > 0 then
	last_word = table.concat(current_letters)
end

print(last_word:lower() .. " " .. relic_count)
