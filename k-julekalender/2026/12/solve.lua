local startRom = "DØREN"
local sluttRom = "STILLEROMMET"

local ganger = {}

local function leggTilGang(fraRom, tilRom, lengde)
    if ganger[fraRom] == nil then
        ganger[fraRom] = {}
    end
    table.insert(ganger[fraRom], { rom = tilRom, lengde = lengde })
end

local filnavn = arg[1] or "input.txt"

for linje in io.lines(filnavn) do
    local romA, romB, lengdeTekst = string.match(linje, "([^%-]+)%-([^%s]+)%s+(%d+)")
    if romA and romB and lengdeTekst then
        local lengde = tonumber(lengdeTekst)
        leggTilGang(romA, romB, lengde)
        leggTilGang(romB, romA, lengde)
    end
end

local avstand = {}
local antallVeier = {}
local ferdig = {}

avstand[startRom] = 0
antallVeier[startRom] = 1

while true do
    local nesteRom = nil
    local minsteAvstand = math.huge

    for rom, dist in pairs(avstand) do
        if not ferdig[rom] and dist < minsteAvstand then
            minsteAvstand = dist
            nesteRom = rom
        end
    end

    if nesteRom == nil or nesteRom == sluttRom then
        break
    end

    ferdig[nesteRom] = true

    for _, gang in ipairs(ganger[nesteRom] or {}) do
        local nabo = gang.rom
        local nyAvstand = avstand[nesteRom] + gang.lengde

        if avstand[nabo] == nil or nyAvstand < avstand[nabo] then
            avstand[nabo] = nyAvstand
            antallVeier[nabo] = antallVeier[nesteRom]
        elseif nyAvstand == avstand[nabo] then
            antallVeier[nabo] = antallVeier[nabo] + antallVeier[nesteRom]
        end
    end
end

print(avstand[sluttRom] .. " " .. antallVeier[sluttRom])
