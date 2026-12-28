-- Løsning på oppgaven om Salazars medaljong (gjerdechiffer i fire lag).
-- Kjøres med: lua solve.lua input.txt

-- Strammingene for løkkene M, N, O og P i rekkefølgen de ble kryptert med.
local LOOP_TENSIONS = { 47, 34, 52, 61 }

-- Lager en oppslagstabell som gir hver norsk bokstav (stor og liten) verdi 1–29.
local function build_letter_values()
    local alphabet = {
        "a", "b", "c", "d", "e", "f", "g", "h", "i", "j",
        "k", "l", "m", "n", "o", "p", "q", "r", "s", "t",
        "u", "v", "w", "x", "y", "z", "æ", "ø", "å",
    }
    local uppercase = {
        "A", "B", "C", "D", "E", "F", "G", "H", "I", "J",
        "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
        "U", "V", "W", "X", "Y", "Z", "Æ", "Ø", "Å",
    }

    local values = {}
    for i = 1, #alphabet do
        values[alphabet[i]] = i
        values[uppercase[i]] = i
    end
    return values
end

-- Deler en UTF-8-tekst inn i en liste med enkelttegn (slik at æ, ø, å teller som 1 tegn).
local function split_utf8(text)
    local chars = {}
    for _, code in utf8.codes(text) do
        chars[#chars + 1] = utf8.char(code)
    end
    return chars
end

-- Regner ut antall rader for en gitt stramming.
local function rows_for_tension(tension)
    return (tension % 15) + 2
end

-- Dekrypterer ett lag av gjerdechifferet.
local function decrypt_rail_fence(chars, num_rows)
    local length = #chars

    -- Steg 1: Følg sikksakk-mønsteret for å finne hvilken rad hvert tegn hører til,
    -- og tell hvor mange tegn som havner på hver rad.
    local row_for_pos = {}
    local row_counts = {}
    for r = 1, num_rows do
        row_counts[r] = 0
    end

    local row = 1
    local direction = 1 -- 1 = nedover, -1 = oppover
    for i = 1, length do
        row_for_pos[i] = row
        row_counts[row] = row_counts[row] + 1

        if row == 1 then
            direction = 1
        elseif row == num_rows then
            direction = -1
        end
        row = row + direction
    end

    -- Steg 2: Del den krypterte teksten opp i radene den ble lest av fra.
    local rows = {}
    local pos = 1
    for r = 1, num_rows do
        rows[r] = {}
        for j = 1, row_counts[r] do
            rows[r][j] = chars[pos]
            pos = pos + 1
        end
    end

    -- Steg 3: Les tegnene tilbake i sikksakk-rekkefølge.
    local next_index = {}
    for r = 1, num_rows do
        next_index[r] = 1
    end

    local result = {}
    for i = 1, length do
        local r = row_for_pos[i]
        local idx = next_index[r]
        result[i] = rows[r][idx]
        next_index[r] = idx + 1
    end

    return result
end

-- Dekrypterer alle løkkene i motsatt rekkefølge av krypteringen (P -> O -> N -> M).
local function decrypt_message(ciphertext, tensions)
    local chars = split_utf8(ciphertext)
    for i = #tensions, 1, -1 do
        local num_rows = rows_for_tension(tensions[i])
        chars = decrypt_rail_fence(chars, num_rows)
    end
    return chars
end

-- Finner det lengste sammenhengende ordet av bokstaver.
local function find_longest_word(chars, letter_values)
    local longest = {}
    local current = {}

    for i = 1, #chars do
        local ch = chars[i]
        if letter_values[ch] then
            current[#current + 1] = ch
        else
            if #current > #longest then
                longest = current
            end
            current = {}
        end
    end

    -- Sjekk siste ord hvis teksten slutter med en bokstav.
    if #current > #longest then
        longest = current
    end

    return table.concat(longest)
end

-- Beregner Smygards rune: alternerende sum (+ - + - ...) modulo 11.
local function calculate_rune(chars, letter_values)
    local sum = 0
    local sign = 1

    for i = 1, #chars do
        local value = letter_values[chars[i]]
        if value then
            sum = sum + sign * value
            sign = -sign
        end
    end

    -- I Lua gir % alltid et ikke-negativt tall (0–10) når divisoren er positiv (11).
    return sum % 11
end

-- Leser kryptert linje fra fil, uten å fjerne eventuelle mellomrom på slutten.
local function read_ciphertext(filename)
    local file, err = io.open(filename, "r")
    if not file then
        io.stderr:write("Kunne ikke åpne filen: " .. tostring(err) .. "\n")
        os.exit(1)
    end

    local content = file:read("*a")
    file:close()

    -- Fjern kun linjeskift på slutten (\r og \n), ikke mellomrom.
    return (content:gsub("[\r\n]+$", ""))
end

-- Hovedprogram
local filename = arg[1]
if not filename then
    io.stderr:write("Bruk: lua solve.lua <inputfil>\n")
    os.exit(1)
end

local letter_values = build_letter_values()
local ciphertext = read_ciphertext(filename)
local decrypted_chars = decrypt_message(ciphertext, LOOP_TENSIONS)

local longest_word = find_longest_word(decrypted_chars, letter_values)
local rune = calculate_rune(decrypted_chars, letter_values)

print(longest_word .. " " .. rune)
