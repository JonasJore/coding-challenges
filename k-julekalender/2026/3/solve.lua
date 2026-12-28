local filename = arg[1]
if filename == nil then
    filename = "input.txt"
end

local grid = {}
local start_row, start_col
for line in io.lines(filename) do
    local row = line:gsub("\r$", "")
    grid[#grid + 1] = row
    local col = row:find("S", 1, true)
    if col then
        start_row, start_col = #grid, col
    end
end
assert(start_row, "Input has no starting tile (S)")

local moves = {
    { 0, 0 }, -- Waiting still takes a minute.
    { -1, 0 },
    { 1, 0 },
    { 0, -1 },
    { 0, 1 },
    { -1, -1 },
    { -1, 1 },
    { 1, -1 },
    { 1, 1 },
}

local function passable(tile, minute)
    if tile == "/" then
        return minute % 2 == 0
    end
    if tile == "\\" then
        return minute % 2 == 1
    end
    return tile == "." or tile == "S" or tile == "E"
end

local function position_key(row, col, minute)
    return row .. "," .. col .. "," .. (minute % 2)
end

local function shortest_time(allow_diagonals)
    local move_count = 5
    if allow_diagonals then
        move_count = #moves
    end

    local queue = {}
    queue[1] = { row = start_row, col = start_col, minute = 0 }
    local seen = {}
    seen[position_key(start_row, start_col, 0)] = true

    local head = 1
    while head <= #queue do
        local current = queue[head]
        head = head + 1
        if grid[current.row]:sub(current.col, current.col) == "E" then
            return current.minute
        end

        local next_minute = current.minute + 1
        for i = 1, move_count do
            local move = moves[i]
            local row = current.row + move[1]
            local col = current.col + move[2]
            local line = grid[row]

            if line and col >= 1 and col <= #line then
                local tile = line:sub(col, col)
                local key = position_key(row, col, next_minute)
                if not seen[key] and passable(tile, next_minute) then
                    seen[key] = true
                    queue[#queue + 1] = { row = row, col = col, minute = next_minute }
                end
            end
        end
    end

    error("No route from S to E")
end

local walking = shortest_time(false)
local jumping = shortest_time(true)
print(walking .. " " .. jumping)
