local filnavn = arg[1] or "input.txt"

local gyldigeArter = {
    alrune = true,
    diptam = true,
    gjellegress = true,
    tentakula = true,
    bubotuber = true,
}

local function heltallIMellom(verdi, minste, storste)
    if not verdi:match("^%d+$") then
        return false
    end
    local tall = tonumber(verdi)
    return tall >= minste and tall <= storste
end

local komplette = 0
local godkjente = 0

local function tellOppforing(oppforing)
    if not (oppforing.navn and oppforing.art and oppforing.bed and oppforing["år"]) then
        return
    end

    komplette = komplette + 1
    if
        gyldigeArter[oppforing.art]
        and heltallIMellom(oppforing.bed, 1, 12)
        and heltallIMellom(oppforing["år"], 1000, 2026)
        and utf8.len(oppforing.navn) >= 2
    then
        godkjente = godkjente + 1
    end
end

local oppforing = {}
for linje in io.lines(filnavn) do
    if not linje:match("%S") then
        tellOppforing(oppforing)
        oppforing = {}
    else
        for ord in linje:gmatch("%S+") do
            local nokkel, verdi = ord:match("^([^:]+):(.*)$")
            if nokkel then
                oppforing[nokkel] = verdi
            end
        end
    end
end

tellOppforing(oppforing)

print(komplette .. " " .. godkjente)
