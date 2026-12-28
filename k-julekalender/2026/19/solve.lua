local filnavn = arg[1]
if filnavn == nil then
    error("Bruk: lua solve.lua <inputfil>")
end

local fil, feil = io.open(filnavn, "r")
if fil == nil then
    error("Kunne ikke åpne filen: " .. feil)
end

local nokkelord = {}
local kryptert = {}
local leser_kryptert_tekst = false
local hopp_over_overskrift = true

for linje in fil:lines() do
    if not leser_kryptert_tekst then
        if linje:match("^%s*$") then
            leser_kryptert_tekst = true
        elseif hopp_over_overskrift then
            hopp_over_overskrift = false
        else
            for ord in linje:gmatch("%S+") do
                table.insert(nokkelord, ord)
            end
        end
    else
        table.insert(kryptert, linje)
    end
end

fil:close()

kryptert = table.concat(kryptert, "\n")

local function dekrypter(ord)
    local klartekst_bokstaver = {}
    local resultat = {}
    local bokstavnummer = 0

    for i = 1, #kryptert do
        local tegn = kryptert:sub(i, i)
        local tegnkode = string.byte(tegn)

        if tegnkode >= string.byte("A") and tegnkode <= string.byte("Z") then
            bokstavnummer = bokstavnummer + 1

            local nokkelkode
            if bokstavnummer <= #ord then
                nokkelkode = string.byte(ord, bokstavnummer) - string.byte("A")
            else
                nokkelkode = klartekst_bokstaver[bokstavnummer - #ord]
            end

            local kryptert_verdi = tegnkode - string.byte("A")

            local klartekst_verdi = (kryptert_verdi - nokkelkode) % 26
            local klartekstkode = klartekst_verdi + string.byte("A")
            local klarteksttegn = string.char(klartekstkode)

            table.insert(klartekst_bokstaver, klartekst_verdi)
            table.insert(resultat, klarteksttegn)
        else
            table.insert(resultat, tegn)
        end
    end

    return table.concat(resultat)
end

local funnet_ord = nil
local vokaler = nil

for _, ord in ipairs(nokkelord) do
    local klartekst = dekrypter(ord)

    if klartekst:find("MEDALJONGEN", 1, true) then
        if funnet_ord ~= nil then
            error("Flere nøkkelord ga MEDALJONGEN")
        end

        funnet_ord = ord
        vokaler = 0

        for _ in klartekst:gmatch("[AEIOUY]") do
            vokaler = vokaler + 1
        end
    end
end

if funnet_ord == nil then
    error("Fant ikke noe nøkkelord som gir MEDALJONGEN")
end

print(funnet_ord .. " " .. vokaler)
