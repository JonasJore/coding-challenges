local filename = arg[1]
if not filename then
	print("Bruk: lua solve.lua <filnavn>")
	os.exit(1)
end

-- Gjør om ett tegn til tallverdien sin, eller nil hvis tegnet er ugyldig på denne plassen.
-- I Lua teller vi fra 1, så plassene er 1 til 10.
local function char_value(ch, pos)
	if ch == "X" then
		if pos == 10 then
			return 10
		else
			return nil -- X er bare lov på siste plass
		end
	end

	return tonumber(ch)
end

-- Sjekker om en fullstendig kode (uten ?) er gyldig.
local function is_valid(code)
	if #code ~= 10 then
		return false
	end

	local sum = 0
	for pos = 1, 10 do
		local ch = string.sub(code, pos, pos)
		local value = char_value(ch, pos)
		-- I Lua er 0 "sant" (truthy); bare nil og false er "usant".
		if not value then
			return false
		end
		sum = sum + value * pos
	end

	return sum % 11 == 0
end

-- Finner verdien (0-9, eller 0-10 på plass 10) til det manglende ?-tegnet.
local function find_missing_value(code)
	local sum = 0
	local missing_pos = nil

	for pos = 1, 10 do
		local ch = string.sub(code, pos, pos)
		if ch == "?" then
			missing_pos = pos
		else
			local value = char_value(ch, pos)
			sum = sum + value * pos
		end
	end

	-- På siste plass (10) kan svaret også være X (= 10)
	local max_value = 9
	if missing_pos == 10 then
		max_value = 10
	end

	for candidate = 0, max_value do
		if (sum + candidate * missing_pos) % 11 == 0 then
			return candidate
		end
	end
end

local valid_count = 0
local missing_sum = 0

-- io.lines leser filen linje for linje
for line in io.lines(filename) do
	-- Fjerner eventuelt Windows-linjeskift (\r) på slutten av linjen
	local code = string.gsub(line, "\r$", "")

	if code ~= "" then
		-- 4. argument (true) gjør at "?" søkes som vanlig tekst, ikke som mønster
		if string.find(code, "?", 1, true) then
			missing_sum = missing_sum + find_missing_value(code)
		elseif is_valid(code) then
			valid_count = valid_count + 1
		end
	end
end

print(valid_count .. " " .. missing_sum)
