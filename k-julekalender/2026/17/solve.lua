local function divide(a, b)
    return math.floor(a / b)
end

local filnavn = arg[1]
if not filnavn then
    io.stderr:write("Bruk: lua solve.lua input.txt\n")
    os.exit(1)
end

local fil, feilmelding = io.open(filnavn, "r")
if not fil then
    io.stderr:write(feilmelding .. "\n")
    os.exit(1)
end

local stillinger = { 67, 95, 36, 77 }
local grunntall = {}
for i, stilling in ipairs(stillinger) do
    grunntall[i] = stilling % 17 + 2
end

local antall_palindromer = 0
local siffersum = 0
local ring = 1

for linje in fil:lines() do
    local tall = tonumber(linje)
    if not tall or tall < 0 or tall % 1 ~= 0 then
        error("Ugyldig tall: " .. linje)
    end

    local base = grunntall[ring]
    local sifre = {}

    -- Resten er neste siffer, fra høyre mot venstre.
    repeat
        local siffer = tall % base
        sifre[#sifre + 1] = siffer
        siffersum = siffersum + siffer
        tall = divide(tall, base)
    until tall == 0

    local palindrom = true
    for i = 1, divide(#sifre, 2) do
        if sifre[i] ~= sifre[#sifre - i + 1] then
            palindrom = false
            break
        end
    end

    if palindrom then
        antall_palindromer = antall_palindromer + 1
    end

    ring = ring % #grunntall + 1
end

fil:close()
io.write(antall_palindromer, " ", siffersum % 9, "\n")
