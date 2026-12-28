local input_filename = arg[1] or "input.txt"

-- Integer division compatible with both Lua 5.5 and LuaJIT
local function floor_divide(dividend, divisor)
    return math.floor(dividend / divisor)
end

local function extended_gcd(first, second)
    if second == 0 then
        return first, 1, 0
    end

    local remainder = first % second
    local divisor, next_coeff_first, next_coeff_second = extended_gcd(second, remainder)
    local coeff_first = next_coeff_second
    local coeff_second = next_coeff_first - floor_divide(first, second) * next_coeff_second

    return divisor, coeff_first, coeff_second
end

local function merge_congruences(rem_one, period_one, rem_two, period_two)
    local divisor, coeff_first = extended_gcd(period_one, period_two)
    local step = floor_divide(period_two, divisor)
    local diff_divided = floor_divide(rem_two - rem_one, divisor)
    local multiplier = (diff_divided * coeff_first) % step
    local next_period = floor_divide(period_one, divisor) * period_two
    local next_remainder = (rem_one + period_one * multiplier) % next_period

    return next_remainder, next_period
end

local timestamp = 0
local period = 1

-- { period, phase }
local relics = {
    { 5, 23 },
    { 7, 30 },
    { 9, 42 },
    { 11, 37 },
}

for _, relic in ipairs(relics) do
    local relic_period = relic[1]
    local relic_phase = relic[2]
    timestamp, period = merge_congruences(timestamp, period, relic_phase, relic_period)
end

for line in io.lines(input_filename) do
    local light_period, light_phase = line:match("(%d+)%s+(%d+)")
    if light_period then
        timestamp, period = merge_congruences(timestamp, period, tonumber(light_phase), tonumber(light_period))
    end
end

print(timestamp, timestamp + period)
