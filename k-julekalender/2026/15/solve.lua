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

local alle_egenskaper = {}
local kategori_for = {}

for kategori_navn, liste in pairs(kategorier) do
    for _, egenskap in ipairs(liste) do
        table.insert(alle_egenskaper, egenskap)
        kategori_for[egenskap] = kategori_navn
    end
end

local function liten_forbokstav(tekst)
    return tekst:sub(1, 1):lower() .. tekst:sub(2)
end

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

local function solve_riddles(filnavn)
    local riddle = {}
    local current_riddle = nil

    for raa_linje in io.lines(filnavn) do
        local linje = raa_linje:gsub("\r$", "")

        if linje:match("^Gåte ") then
            current_riddle = {}
            table.insert(riddle, current_riddle)
        elseif linje ~= "" and current_riddle ~= nil then
            table.insert(current_riddle, tolk_hint(linje))
        end
    end

    return riddle
end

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

local function lag_rekkefoelge(hintene)
    local poeng = {}
    for _, egenskap in ipairs(alle_egenskaper) do
        poeng[egenskap] = 0
    end

    for _, hint in ipairs(hintene) do
        if hint.type == "i_baas" then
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

local function loes_gaate(hintene)
    local rekkefoelge = lag_rekkefoelge(hintene)

    local plass = {}

    local brukt = {
        fag = {},
        kjaeledyr = {},
        drikk = {},
    }

    local function plasser_neste(indeks)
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

local filnavn = arg[1] or "input.txt"
local gaater = solve_riddles(filnavn)

local sum_koder = 0
local antall_te = 0

for _, hintene in ipairs(gaater) do
    local plass = loes_gaate(hintene)

    local kode = plass["formelstudenten"] * 1000
        + plass["runestudenten"] * 100
        + plass["alkymistudenten"] * 10
        + plass["talmagistudenten"]

    sum_koder = sum_koder + kode

    if plass["runestudenten"] == plass["tedrikkeren"] then
        antall_te = antall_te + 1
    end
end

print(sum_koder .. " " .. antall_te)
