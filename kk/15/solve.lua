-- Løsning for Ravnklotårnets gåter (logikkgåter med 6 studiebåser)
-- Kjøres med: lua solve.lua input.txt

-- Alle egenskapene delt inn i de tre kategoriene fra oppgaven
local kategorier = {
    fag = {
        "runestudenten",
        "formelstudenten",
        "astronomistudenten",
        "talmagistudenten",
        "alkymistudenten",
        "eliksirstudenten",
    },
    kjaeledyr = {
        "katteeieren",
        "ugleeieren",
        "paddeeieren",
        "ravneeieren",
        "salamandereieren",
        "rotteeieren",
    },
    drikk = {
        "tedrikkeren",
        "kaffedrikkeren",
        "smørøldrikkeren",
        "gresskarsaftdrikkeren",
        "kakaodrikkeren",
        "melkedrikkeren",
    },
}

-- Lag en samlet liste over alle 18 egenskaper, og et oppslag som
-- forteller hvilken kategori hver egenskap tilhører.
local alle_egenskaper = {}
local kategori_for = {}

for kategori_navn, liste in pairs(kategorier) do
    for _, egenskap in ipairs(liste) do
        table.insert(alle_egenskaper, egenskap)
        kategori_for[egenskap] = kategori_navn
    end
end

-- Gjør første bokstav liten (alle ordene våre starter med A-Z, så dette er trygt for æ/ø/å)
local function liten_forbokstav(tekst)
    return tekst:sub(1, 1):lower() .. tekst:sub(2)
end

-- Tolker én hint-linje til en enkel tabell som er lett å sjekke i koden
local function tolk_hint(linje)
    local x, y, n

    x, n = linje:match("^(%S+) sitter i bås (%d+)%.$")
    if x then
        return { type = "i_baas", x = liten_forbokstav(x), baas = tonumber(n) }
    end

    x, n = linje:match("^(%S+) sitter ikke i bås (%d+)%.$")
    if x then
        return { type = "ikke_i_baas", x = liten_forbokstav(x), baas = tonumber(n) }
    end

    x, y = linje:match("^(%S+) sitter i samme bås som (%S+)%.$")
    if x then
        return { type = "samme_baas", x = liten_forbokstav(x), y = liten_forbokstav(y) }
    end

    x, y = linje:match("^(%S+) sitter ikke i samme bås som (%S+)%.$")
    if x then
        return { type = "ikke_samme_baas", x = liten_forbokstav(x), y = liten_forbokstav(y) }
    end

    x, y = linje:match("^(%S+) sitter rett til venstre for (%S+)%.$")
    if x then
        return { type = "rett_til_venstre", x = liten_forbokstav(x), y = liten_forbokstav(y) }
    end

    x, y = linje:match("^(%S+) sitter et sted til venstre for (%S+)%.$")
    if x then
        return { type = "et_sted_til_venstre", x = liten_forbokstav(x), y = liten_forbokstav(y) }
    end

    x, y = linje:match("^(%S+) sitter ved siden av (%S+)%.$")
    if x then
        return { type = "ved_siden_av", x = liten_forbokstav(x), y = liten_forbokstav(y) }
    end

    error("Klarte ikke å tolke hintet: " .. linje)
end

-- Leser input-filen og returnerer en liste med gåter (hver gåte er en liste med hint)
local function les_gaater(filnavn)
    local gaater = {}
    local gjeldende_gaate = nil

    for raa_linje in io.lines(filnavn) do
        -- Fjern eventuelt \r (Windows-linjeskift) på slutten av linjen
        local linje = raa_linje:gsub("\r$", "")

        if linje:match("^Gåte ") then
            gjeldende_gaate = {}
            table.insert(gaater, gjeldende_gaate)
        elseif linje ~= "" and gjeldende_gaate ~= nil then
            table.insert(gjeldende_gaate, tolk_hint(linje))
        end
    end

    return gaater
end

-- Sjekker om plasseringen så langt bryter noen av hintene.
-- Hint som gjelder egenskaper vi ikke har plassert ennå, hopper vi over inntil videre.
local function hint_stemmer(hintene, plass)
    for _, hint in ipairs(hintene) do
        local px = plass[hint.x]

        if hint.type == "i_baas" then
            if px ~= nil and px ~= hint.baas then
                return false
            end
        elseif hint.type == "ikke_i_baas" then
            if px ~= nil and px == hint.baas then
                return false
            end
        else
            local py = plass[hint.y]
            if px ~= nil and py ~= nil then
                if hint.type == "samme_baas" and px ~= py then
                    return false
                elseif hint.type == "ikke_samme_baas" and px == py then
                    return false
                elseif hint.type == "rett_til_venstre" and px ~= py - 1 then
                    return false
                elseif hint.type == "et_sted_til_venstre" and px >= py then
                    return false
                elseif hint.type == "ved_siden_av" and math.abs(px - py) ~= 1 then
                    return false
                end
            end
        end
    end

    return true
end

-- Sorterer egenskapene slik at de som har flest (og strengest) hint plasseres først.
-- Da oppdager vi feil tidlig og programmet blir veldig raskt.
local function lag_rekkefoelge(hintene)
    local poeng = {}
    for _, egenskap in ipairs(alle_egenskaper) do
        poeng[egenskap] = 0
    end

    for _, hint in ipairs(hintene) do
        if hint.type == "i_baas" then
            -- Fast bås gir høyest prioritet fordi den bare har én mulig plassering
            poeng[hint.x] = poeng[hint.x] + 100
        else
            poeng[hint.x] = poeng[hint.x] + 1
            if hint.y then
                poeng[hint.y] = poeng[hint.y] + 1
            end
        end
    end

    local rekkefoelge = {}
    for _, egenskap in ipairs(alle_egenskaper) do
        table.insert(rekkefoelge, egenskap)
    end

    table.sort(rekkefoelge, function(a, b)
        return poeng[a] > poeng[b]
    end)

    return rekkefoelge
end

-- Løser én gåte ved hjelp av backtracking (prøv en bås, gå videre, og angre hvis det stopper opp)
local function loes_gaate(hintene)
    local rekkefoelge = lag_rekkefoelge(hintene)

    -- plass[egenskap] = båsnummer (1 til 6)
    local plass = {}

    -- brukt[kategori][baas] = true hvis en egenskap fra den kategorien allerede sitter i båsen
    local brukt = {
        fag = {},
        kjaeledyr = {},
        drikk = {},
    }

    local function plasser_neste(indeks)
        -- Hvis vi har plassert alle 18 egenskapene, har vi funnet løsningen!
        if indeks > #rekkefoelge then
            return true
        end

        local egenskap = rekkefoelge[indeks]
        local kategori = kategori_for[egenskap]

        for baas = 1, 6 do
            if not brukt[kategori][baas] then
                -- Prøv å plassere egenskapen i denne båsen
                plass[egenskap] = baas
                brukt[kategori][baas] = true

                if hint_stemmer(hintene, plass) then
                    if plasser_neste(indeks + 1) then
                        return true
                    end
                end

                -- Det fungerte ikke, så vi angrer valget og prøver neste bås
                plass[egenskap] = nil
                brukt[kategori][baas] = false
            end
        end

        return false
    end

    local fant_loesning = plasser_neste(1)
    if not fant_loesning then
        error("Fant ingen løsning på gåten!")
    end

    return plass
end

-- Hovedprogram
local filnavn = arg[1] or "input.txt"
local gaater = les_gaater(filnavn)

local sum_koder = 0
local antall_te = 0

for _, hintene in ipairs(gaater) do
    local plass = loes_gaate(hintene)

    -- Firesifret kode: formelstudenten, runestudenten, alkymistudenten, talmagistudenten
    local kode = plass["formelstudenten"] * 1000
        + plass["runestudenten"] * 100
        + plass["alkymistudenten"] * 10
        + plass["talmagistudenten"]

    sum_koder = sum_koder + kode

    -- Sjekk om runestudenten drikker te (sitter i samme bås som tedrikkeren)
    if plass["runestudenten"] == plass["tedrikkeren"] then
        antall_te = antall_te + 1
    end
end

print(sum_koder .. " " .. antall_te)
