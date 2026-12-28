local input
if arg[1] then
    local file, err = io.open(arg[1], "r")
    if not file then
        error("Could not open input file: " .. err)
    end
    input = file:read("*a")
    file:close()
else
    input = io.read("*a")
end

local numbers = {}
for text in input:gmatch("%-?%d+") do
    numbers[#numbers + 1] = assert(tonumber(text))
end

if #numbers < 18 then
    error("Expected a modulus, n, 8 starting values, and 8 coefficients")
end

local modulus = numbers[1]
local n = numbers[2]
if modulus <= 0 or n < 0 then
    error("The modulus must be positive and n must be non-negative")
end

local start = {}
local coefficients = {}
for i = 1, 8 do
    start[i] = numbers[i + 2] % modulus
    coefficients[i] = numbers[i + 10] % modulus
end

if n < 8 then
    local sum = 0
    for i = 1, n + 1 do
        sum = (sum + start[i]) % modulus
    end
    print(start[n + 1] .. " " .. sum)
    return
end

local size = 9
local transition = {}
for row = 1, size do
    transition[row] = {}
    for column = 1, size do
        transition[row][column] = 0
    end
end

for column = 1, 8 do
    transition[1][column] = coefficients[column]
end

for row = 2, 8 do
    transition[row][row - 1] = 1
end

for column = 1, 8 do
    transition[9][column] = coefficients[column]
end
transition[9][9] = 1

local function multiply_matrices(left, right)
    local result = {}
    for row = 1, size do
        result[row] = {}
        for column = 1, size do
            local value = 0
            for k = 1, size do
                value = (value + left[row][k] * right[k][column]) % modulus
            end
            result[row][column] = value
        end
    end
    return result
end

local function multiply_matrix_by_vector(matrix, vector)
    local result = {}
    for row = 1, size do
        local value = 0
        for column = 1, size do
            value = (value + matrix[row][column] * vector[column]) % modulus
        end
        result[row] = value
    end
    return result
end

local function divide(a, b)
    return math.floor(a / b)
end

local state = {}
local running_sum = 0
for i = 1, 8 do
    state[i] = start[9 - i]
    running_sum = (running_sum + start[i]) % modulus
end
state[9] = running_sum

local steps = n - 7
local power = transition
while steps > 0 do
    if steps % 2 == 1 then
        state = multiply_matrix_by_vector(power, state)
    end
    steps = divide(steps, 2)
    if steps > 0 then
        power = multiply_matrices(power, power)
    end
end

print(state[1] .. " " .. state[9])
