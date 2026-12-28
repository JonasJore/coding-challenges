-- Løsning for labyrinten i Kom og gå-rommet (Dijkstras algoritme)

local startRom = "DØREN"
local sluttRom = "STILLEROMMET"

-- Tabell som lagrer alle ganger ut fra hvert rom.
-- Eksempel: ganger["DØREN"] = { { rom = "KOSTESKAPET", lengde = 2 }, ... }
local ganger = {}

local function leggTilGang(fraRom, tilRom, lengde)
    if ganger[fraRom] == nil then
        ganger[fraRom] = {}
    end
    table.insert(ganger[fraRom], { rom = tilRom, lengde = lengde })
end

-- 1. Les kartet fra filen som ble sendt inn som argument (f.eks. input.txt)
local filnavn = arg[1] or "input.txt"

for linje in io.lines(filnavn) do
    -- Hver linje har formatet: ROM1-ROM2 lengde
    local romA, romB, lengdeTekst = string.match(linje, "([^%-]+)%-([^%s]+)%s+(%d+)")
    if romA and romB and lengdeTekst then
        local lengde = tonumber(lengdeTekst)
        -- Gangene kan gås begge veier
        leggTilGang(romA, romB, lengde)
        leggTilGang(romB, romA, lengde)
    end
end

-- 2. Gjør klar tabeller for Dijkstras algoritme
local avstand = {}      -- Korteste kjente avstand fra DØREN til hvert rom
local antallVeier = {}  -- Hvor mange korteste veier som fører til hvert rom
local ferdig = {}       -- Rom vi allerede har funnet den endelige korteste veien til

avstand[startRom] = 0
antallVeier[startRom] = 1

-- 3. Finn korteste vei og tell alle korteste veier
while true do
    -- Finn det ubesøkte rommet med lavest avstand
    local nesteRom = nil
    local minsteAvstand = math.huge

    for rom, dist in pairs(avstand) do
        if not ferdig[rom] and dist < minsteAvstand then
            minsteAvstand = dist
            nesteRom = rom
        end
    end

    -- Stopp hvis det ikke finnes flere rom å sjekke, eller hvis vi er fremme
    if nesteRom == nil or nesteRom == sluttRom then
        break
    end

    ferdig[nesteRom] = true

    -- Gå gjennom alle naborom fra nesteRom
    for _, gang in ipairs(ganger[nesteRom] or {}) do
        local nabo = gang.rom
        local nyAvstand = avstand[nesteRom] + gang.lengde

        if avstand[nabo] == nil or nyAvstand < avstand[nabo] then
            -- Fant en ny, kortere vei til nabo
            avstand[nabo] = nyAvstand
            antallVeier[nabo] = antallVeier[nesteRom]
        elseif nyAvstand == avstand[nabo] then
            -- Fant flere veier med akkurat samme korteste lengde
            antallVeier[nabo] = antallVeier[nabo] + antallVeier[nesteRom]
        end
    end
end

-- 4. Skriv ut svaret: <korteste lengde> <antall korteste veier>
print(avstand[sluttRom] .. " " .. antallVeier[sluttRom])
