local filename = arg[1]
if not filename then
    print("Bruk: lua solve.lua <filnavn>")
    os.exit(1)
end

local function char_value(ch, pos)
    if ch == "X" then
        if pos == 10 then
            return 10
        else
            return nil
        end
    end

    return tonumber(ch)
end

local function is_valid(code)
    if #code ~= 10 then
        return false
    end

    local sum = 0
    for pos = 1, 10 do
        local ch = string.sub(code, pos, pos)
        local value = char_value(ch, pos)
        if not value then
            return false
        end
        sum = sum + value * pos
    end

    return sum % 11 == 0
end

local function find_missing_value(code)
    local sum = 0
    local missing_pos = nil

    for pos = 1, 10 do
        local ch = string.sub(code, pos, pos)
        if ch == "?" then
            missing_pos = pos
        else
            local value = char_value(ch, pos)
            sum = sum + value * pos
        end
    end

    local max_value = 9
    if missing_pos == 10 then
        max_value = 10
    end

    for candidate = 0, max_value do
        if (sum + candidate * missing_pos) % 11 == 0 then
            return candidate
        end
    end
end

local valid_count = 0
local missing_sum = 0

for line in io.lines(filename) do
    local code = string.gsub(line, "\r$", "")

    if code ~= "" then
        if string.find(code, "?", 1, true) then
            missing_sum = missing_sum + find_missing_value(code)
        elseif is_valid(code) then
            valid_count = valid_count + 1
        end
    end
end

print(valid_count .. " " .. missing_sum)
