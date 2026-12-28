local filename = arg[1] or "input.txt"
local file = assert(io.open(filename, "r"))
local inscription = file:read("*a")
file:close()

local motto = "FIDELITAS"
local mottoStart = assert(inscription:find(motto, 1, true))
local mottoEnd = mottoStart + #motto - 1
local shifts = {8, 10, 542, 6}

local letterCount = 0
local runeSum = 0
local name = ""

for i = 1, #inscription do
    local letter = inscription:sub(i, i)

    if letter >= "A" and letter <= "Z" then
        letterCount = letterCount + 1
        local shift = shifts[(letterCount - 1) % #shifts + 1]
        local position = string.byte(letter) - string.byte("A")
        local newPosition = (position + shift) % 26
        local encryptedLetter = string.char(string.byte("A") + newPosition)

        runeSum = runeSum + newPosition + 1
        if i >= mottoStart and i <= mottoEnd then
            name = name .. encryptedLetter
        end
    end
end

print(name .. " " .. runeSum % 5)