local grid = {}
for line in io.lines("input.txt") do
    if #line > 0 then
        grid[#grid + 1] = line
    end
end

local rows = #grid
local cols = #grid[1]

local visited = {}

local function cell(r, c)
    if r < 1 or r > rows or c < 1 or c > cols then
        return "."
    end
    return grid[r]:sub(c, c)
end

local function exploreLion(startR, startC)
    local stack = { { startR, startC } }
    visited[startR .. "," .. startC] = true
    local size = 0

    while #stack > 0 do
        local pos = table.remove(stack)
        local r, c = pos[1], pos[2]
        size = size + 1

        local neighbors = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }
        for _, d in ipairs(neighbors) do
            local nr, nc = r + d[1], c + d[2]
            local key = nr .. "," .. nc
            if cell(nr, nc) == "L" and not visited[key] then
                visited[key] = true
                stack[#stack + 1] = { nr, nc }
            end
        end
    end

    return size
end

local count = 0
local biggest = 0

for r = 1, rows do
    for c = 1, cols do
        if cell(r, c) == "L" and not visited[r .. "," .. c] then
            count = count + 1
            local size = exploreLion(r, c)
            if size > biggest then
                biggest = size
            end
        end
    end
end

print(count .. " " .. biggest)
