local function divide(teller, nevner)
    return math.floor(teller / nevner)
end

local function tverrsum(tall)
    local sum = 0

    while tall > 0 do
        local siste_siffer = tall % 10
        sum = sum + siste_siffer
        tall = divide(tall, 10)
    end

    return sum
end

local function er_primtall(tall)
    if tall < 2 then
        return false
    end

    local deler = 2
    while deler * deler <= tall do
        if tall % deler == 0 then
            return false
        end
        deler = deler + 1
    end

    return true
end

local filnavn = arg[1]

if not filnavn then
    print("Bruk: lua solve.lua <filnavn>")
    os.exit(1)
end

local fil, feil = io.open(filnavn, "r")
if not fil then
    print("Kunne ikke åpne filen: " .. tostring(feil))
    os.exit(1)
end

local antall_harmoniske = 0
local storste_med_primtall = 0

for linje in fil:lines() do
    local fra_tekst, til_tekst = linje:match("(%d+)%-(%d+)")

    if fra_tekst and til_tekst then
        local fra = tonumber(fra_tekst)
        local til = tonumber(til_tekst)

        for tall = fra, til do
            local sum = tverrsum(tall)

            if sum > 0 and tall % sum == 0 then
                antall_harmoniske = antall_harmoniske + 1

                if er_primtall(sum) and tall > storste_med_primtall then
                    storste_med_primtall = tall
                end
            end
        end
    end
end

fil:close()

print(antall_harmoniske .. " " .. storste_med_primtall)
