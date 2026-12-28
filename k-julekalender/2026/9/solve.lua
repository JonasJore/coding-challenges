local owls = {}

for line in io.lines("input.txt") do
    local name, weight = line:match("^(.-)%s+(%d+)%s*$")
    local arrival = #owls + 1
    owls[arrival] = {
        name = name,
        weight = tonumber(weight),
        arrival = arrival,
    }
end

table.sort(owls, function(a, b)
    if a.weight == b.weight then
        return a.arrival < b.arrival
    end
    return a.weight < b.weight
end)

local totalMovement = 0
for departure, owl in ipairs(owls) do
    totalMovement = totalMovement + math.abs(departure - owl.arrival)
end

print(owls[1224].name .. " " .. totalMovement)

