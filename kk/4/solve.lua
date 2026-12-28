-- Les filnavnet fra kommandolinjen, for eksempel: lua solve.lua input.txt
local filename = arg[1]

if filename == nil then
    error("Bruk: lua solve.lua input.txt")
end

local file = io.open(filename, "r")

if file == nil then
    error("Kunne ikke apne filen: " .. filename)
end

local input_text = file:read("*a")
file:close()

-- Hent alle tallene fra filen. Dette hopper over tekst som "M =" og "start =".
local numbers = {}

for number_text in input_text:gmatch("%-?%d+") do
    table.insert(numbers, tonumber(number_text))
end

local modulus = numbers[1]
local strength = numbers[2]
local rounds_to_play = numbers[3]

-- De tre forste tallene er innstillinger. Resten kommer som par (a, b).
local formula_count = math.floor((#numbers - 3) / 2)
local multiply_by = {}
local add_value = {}

for formula_number = 1, formula_count do
    local number_position = 2 * formula_number + 2
    multiply_by[formula_number] = numbers[number_position]
    add_value[formula_number] = numbers[number_position + 1]
end

-- Lagre hvilken runde hver tilstand dukket opp i forste gang.
-- En tilstand bestar bade av viljestyrken og neste formelnummer.
local first_round_seen = {}

-- Lagre viljestyrken for hver runde, sa vi kan finne svaret etter en syklus.
local strength_at_round = {}

local round = 0

while true do
    -- Rundene bruker formlene i rekkefolge, fra formel 0.
    local formula_index = round % formula_count
    local state_key = strength .. "," .. formula_index
    local first_round = first_round_seen[state_key]

    if first_round ~= nil then
        -- Vi har funnet samme tilstand igjen: fra naa av gjentar alt seg.
        local period = round - first_round
        local answer_round

        if rounds_to_play < round then
            -- Svaret ligger for syklusen begynner.
            answer_round = rounds_to_play
        else
            -- Hopp over hele sykluser og finn tilsvarende runde inni syklusen.
            answer_round = first_round + ((rounds_to_play - first_round) % period)
        end

        io.write(strength_at_round[answer_round], " ", period, "\n")
        break
    end

    first_round_seen[state_key] = round
    strength_at_round[round] = strength

    -- Lua-tabeller starter paa 1, sa vi legger 1 til formelnummeret.
    local formula_number = formula_index + 1
    strength = (strength * multiply_by[formula_number] + add_value[formula_number]) % modulus
    round = round + 1
end