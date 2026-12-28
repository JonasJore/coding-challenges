local trader = {}
for linje in io.lines(arg[1]) do
    local navn, bokstaver = linje:match("(%u): (%a+)")
    if navn then
        trader[navn] = bokstaver
    end
end

local rekkefolge = { "E", "F", "G", "H" }
local masker = {
    E = 29 % 13,
    F = 43 % 13,
    G = 46 % 13,
    H = 55 % 13,
}

local snor = ""
while #trader.E > 0 or #trader.F > 0 or #trader.G > 0 or #trader.H > 0 do
    for _, navn in ipairs(rekkefolge) do
        local antall = masker[navn]
        snor = snor .. trader[navn]:sub(1, antall)
        trader[navn] = trader[navn]:sub(antall + 1)
    end
end

local posisjon = snor:find("TENACITAS")

local sum = 0
for i = 1, #snor do
    local verdi = snor:byte(i) - string.byte("A") + 1
    sum = sum + verdi * i
end
local rune = sum % 7

print(posisjon .. " " .. rune)
