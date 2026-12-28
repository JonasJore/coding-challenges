local MOD = 1234567891

-- Leser rutenettet fra fil og finner posisjonen til stjernen (*).
local function read_grid(filename)
  local grid = {}
  local star_row, star_col

  for line in io.lines(filename) do
    -- Fjerner eventuelt \r på slutten av linjen (Windows-linjeskift)
    local clean_line = line:gsub("\r$", "")

    if #clean_line > 0 then
      -- Tabeller i Lua starter på indeks 1 (#grid er antall elementer)
      local row = #grid + 1
      grid[row] = clean_line

      -- string.find returnerer posisjonen til tegnet (true = vanlig tekstsøk, ikke mønster)
      local col = clean_line:find("*", 1, true)
      if col then
        star_row = row
        star_col = col
      end
    end
  end

  return grid, star_row, star_col
end

-- Teller antall gyldige veier fra (start_row, start_col) til (end_row, end_col)
-- når vi bare kan gå ned, til høyre, eller diagonalt ned til høyre.
local function count_ways(grid, start_row, start_col, end_row, end_col)
  -- Hvis start eller mål er en sky, finnes det ingen veier
  if grid[start_row]:sub(start_col, start_col) == "#" or
     grid[end_row]:sub(end_col, end_col) == "#" then
    return 0
  end

  -- dp[r][c] lagrer antall veier frem til rute (r, c)
  local dp = {}

  for r = start_row, end_row do
    dp[r] = {}
    for c = start_col, end_col do
      local cell = grid[r]:sub(c, c)

      if r == start_row and c == start_col then
        dp[r][c] = 1
      elseif cell == "#" then
        -- Sky: ingen veier kan gå gjennom denne ruten
        dp[r][c] = 0
      else
        local ways = 0

        -- Kommer ovenfra
        if r > start_row then
          ways = ways + dp[r - 1][c]
        end

        -- Kommer fra venstre
        if c > start_col then
          ways = ways + dp[r][c - 1]
        end

        -- Kommer diagonalt opp fra venstre
        if r > start_row and c > start_col then
          ways = ways + dp[r - 1][c - 1]
        end

        dp[r][c] = ways % MOD
      end
    end
  end

  return dp[end_row][end_col]
end

-- Hovedprogram: arg[1] er filnavnet som sendes inn på kommandolinjen
local filename = arg[1]
if not filename then
  io.stderr:write("Bruk: lua solve.lua <inputfil>\n")
  os.exit(1)
end

local grid, star_row, star_col = read_grid(filename)
local rows = #grid
local cols = #grid[1]

local all_ways = count_ways(grid, 1, 1, rows, cols)

local through_star = 0
if star_row and star_col then
  local to_star = count_ways(grid, 1, 1, star_row, star_col)
  local from_star = count_ways(grid, star_row, star_col, rows, cols)
  through_star = (to_star * from_star) % MOD
end

-- ".." setter sammen tekststrenger i Lua
print(all_ways .. " " .. through_star)
