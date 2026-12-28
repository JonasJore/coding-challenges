-- Steg 1: les filen linje for linje inn i en tabell (liste) kalt "grid".
-- Hver linje er en tekststreng, f.eks. "L.L".
local grid = {}
for line in io.lines("input.txt") do
  if #line > 0 then          -- #line er lengden på teksten; hopp over tomme linjer
    grid[#grid + 1] = line   -- legg linjen til sist i listen (Lua teller fra 1!)
  end
end

local rows = #grid           -- antall rader
local cols = #grid[1]        -- antall kolonner

-- Steg 2: "visited" husker hvilke ruter vi allerede har telt.
-- Nøkkelen er en tekst som "rad,kolonne".
local visited = {}

-- Hent tegnet på rad r, kolonne c. string.sub(tekst, fra, til) gir ett tegn.
local function cell(r, c)
  if r < 1 or r > rows or c < 1 or c > cols then
    return "."               -- utenfor rutenettet regnes som tomt
  end
  return grid[r]:sub(c, c)
end

-- Steg 3: flood fill. Fra en start-L går vi til alle L-er som henger
-- sammen (opp, ned, venstre, høyre) og teller hvor mange vi finner.
-- Vi bruker en stack (liste) i stedet for rekursjon, så vi unngår
-- problemer med veldig dype kall.
local function exploreLion(startR, startC)
  local stack = { { startR, startC } }
  visited[startR .. "," .. startC] = true
  local size = 0

  while #stack > 0 do
    local pos = table.remove(stack)   -- ta ut siste element
    local r, c = pos[1], pos[2]
    size = size + 1

    -- de fire naboene: {endring i rad, endring i kolonne}
    local neighbors = { {-1, 0}, {1, 0}, {0, -1}, {0, 1} }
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

-- Steg 4: gå gjennom hele rutenettet. Treffer vi en L vi ikke har sett,
-- er det en ny løve: utforsk den, og husk om den er den største så langt.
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
