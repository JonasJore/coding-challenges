local husene = { "Griffing", "Håsblås", "Ravnklo", "Smygard" }

local egenskap_til_hus = {
    modig = "Griffing",
    dristig = "Griffing",
    ridderlig = "Griffing",

    lojal = "Håsblås",
    ["tålmodig"] = "Håsblås",
    rettferdig = "Håsblås",

    klok = "Ravnklo",
    vittig = "Ravnklo",
    ["lærevillig"] = "Ravnklo",

    ["ambisiøs"] = "Smygard",
    listig = "Smygard",
    stolt = "Smygard",
}

local function trim(tekst)
    return (tekst:match("^%s*(.-)%s*$"))
end

local function smaa_bokstaver(tekst)
    tekst = tekst:lower()
    tekst = tekst:gsub("Å", "å")
    tekst = tekst:gsub("Ø", "ø")
    tekst = tekst:gsub("Æ", "æ")
    return tekst
end

local function del_opp_ved_komma(tekst)
    local deler = {}
    local start = 1
    while true do
        local komma = tekst:find(",", start, true) -- true = søk etter vanlig tekst
        if komma == nil then
            deler[#deler + 1] = tekst:sub(start)
            break
        end
        deler[#deler + 1] = tekst:sub(start, komma - 1)
        start = komma + 1
    end
    return deler
end

local function les_linje(linje)
    local kolon = linje:find(":", 1, true)
    if kolon == nil or kolon == 1 then
        return nil
    end
    local resten = trim(linje:sub(kolon + 1))

    local parentes = resten:find("(", 1, true)
    if parentes == nil then
        return resten, nil
    end

    local onske = resten:sub(parentes):match("^%(ønsker:%s*([^)]+)%)$")
    if onske == nil then
        return nil
    end
    local egenskaper = trim(resten:sub(1, parentes - 1))
    return egenskaper, trim(onske)
end

local function sorter_elev(egenskaper, onske)
    local poeng = {}
    for _, hus in ipairs(husene) do
        poeng[hus] = 0
    end

    for _, del in ipairs(del_opp_ved_komma(egenskaper)) do
        local hus = egenskap_til_hus[smaa_bokstaver(trim(del))]
        if hus ~= nil then
            poeng[hus] = poeng[hus] + 1
        end
    end

    local hoyeste = 0
    for _, hus in ipairs(husene) do
        if poeng[hus] > hoyeste then
            hoyeste = poeng[hus]
        end
    end

    local beste = {}
    for _, hus in ipairs(husene) do
        if poeng[hus] == hoyeste then
            beste[#beste + 1] = hus
        end
    end

    if #beste == 1 then
        return beste[1]
    end

    local onsket_hus = smaa_bokstaver(onske or "")
    for _, hus in ipairs(beste) do
        if smaa_bokstaver(hus) == onsket_hus then
            return hus
        end
    end

    return nil
end

local mappe = arg[0]:match("^(.*)/[^/]*$") or "."

local antall = {}
for _, hus in ipairs(husene) do
    antall[hus] = 0
end
local uavklart = 0

for linje in io.lines(mappe .. "/input.txt") do
    local egenskaper, onske = les_linje(trim(linje))
    -- Hopp over linjer som ikke ser ut som en elev.
    if egenskaper ~= nil then
        local hus = sorter_elev(egenskaper, onske)
        if hus ~= nil then
            antall[hus] = antall[hus] + 1
        else
            uavklart = uavklart + 1
        end
    end
end

print(
    string.format(
        "%d %d %d %d %d",
        antall["Griffing"],
        antall["Håsblås"],
        antall["Ravnklo"],
        antall["Smygard"],
        uavklart
    )
)
