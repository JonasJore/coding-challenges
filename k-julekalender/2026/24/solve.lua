local filnavn = arg[1] or "input.txt"

-- Heltallsdivisjon som fungerer i både Lua 5.5 og LuaJIT
local function divide(teller, nevner)
    return math.floor(teller / nevner)
end

-- Utvidet Euklid: finner fellesdivisor og koeffisient for foerste tall
local function extended_gcd(foerste, andre)
    if andre == 0 then
        return foerste, 1, 0
    end
    local rest = foerste % andre
    local fellesdivisor, neste_koeffisient, neste_faktor = extended_gcd(andre, rest)
    local faktor = neste_koeffisient - divide(foerste, andre) * neste_faktor
    return fellesdivisor, neste_faktor, faktor
end

local function append(rest_en, periode_en, rest_to, periode_to)
    local fellesdivisor, koeffisient = extended_gcd(periode_en, periode_to)
    local steg = divide(periode_to, fellesdivisor)
    local differanse_delt = divide(rest_to - rest_en, fellesdivisor)
    local multiplikator = (differanse_delt * koeffisient) % steg
    local ny_periode = divide(periode_en, fellesdivisor) * periode_to
    local ny_rest = (rest_en + periode_en * multiplikator) % ny_periode
    return ny_rest, ny_periode
end

local tidspunkt = 0
local periode = 1

local relikvier = {
    { 5, 23 },
    { 7, 30 },
    { 9, 42 },
    { 11, 37 },
}

for _, relikvie in ipairs(relikvier) do
    local relikvie_periode = relikvie[1]
    local relikvie_fase = relikvie[2]
    tidspunkt, periode = append(tidspunkt, periode, relikvie_fase, relikvie_periode)
end

for linje in io.lines(filnavn) do
    local lys_periode, lys_fase = linje:match("(%d+)%s+(%d+)")
    if lys_periode then
        tidspunkt, periode = append(tidspunkt, periode, tonumber(lys_fase), tonumber(lys_periode))
    end
end

print(tidspunkt, tidspunkt + periode)
