local filnavn = arg[1] or "input.txt"
local retterPerMinutt = {}

for linje in io.lines(filnavn) do
    -- Hent de to tallene på slutten av linja.
    local startTekst, sluttTekst = linje:match("(%d+)%-(%d+)%s*$")
    local startMinutt = tonumber(startTekst)
    local sluttMinutt = tonumber(sluttTekst)

    -- Sluttminuttet teller ikke: da er retten allerede ute av ovnen.
    for minutt = startMinutt, sluttMinutt - 1 do
        local antall = retterPerMinutt[minutt] or 0
        retterPerMinutt[minutt] = antall + 1
    end
end

local flestSamtidig = 0
local travleMinutter = 0

-- Tabellen inneholder bare minutter der minst én ovn var i bruk.
for minutt, antall in pairs(retterPerMinutt) do
    travleMinutter = travleMinutter + 1
    if antall > flestSamtidig then
        flestSamtidig = antall
    end
end

print(string.format("%d %d", flestSamtidig, travleMinutter))