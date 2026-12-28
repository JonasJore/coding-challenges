-- Løsning på oppgaven om harmoniske tall (Ravnklotårnets ørn)
-- Kjøres fra terminalen slik: lua solve.lua input.txt

-- Funksjon 1: Regner ut tverrsummen (summen av alle sifrene i et tall)
-- Eksempel: tverrsum(123) -> 1 + 2 + 3 = 6
local function tverrsum(tall)
  local sum = 0

  -- Vi plukker av ett og ett siffer fra høyre til tallet blir 0
  while tall > 0 do
    local siste_siffer = tall % 10 -- % (modulo) gir resten ved deling på 10, altså siste siffer
    sum = sum + siste_siffer
    tall = tall // 10              -- // er heltallsdivisjon (fjerner siste siffer)
  end

  return sum
end

-- Funksjon 2: Sjekker om et tall er et primtall
-- Et primtall er et tall større enn 1 som bare kan deles på 1 og seg selv
local function er_primtall(tall)
  -- Tall mindre enn 2 (f.eks. 0 og 1) er ikke primtall
  if tall < 2 then
    return false
  end

  -- Vi tester om tallet kan deles på noen tall fra 2 og opp til kvadratroten av tallet
  local deler = 2
  while deler * deler <= tall do
    if tall % deler == 0 then
      -- Fant en deler uten rest -> da er det IKKE et primtall
      return false
    end
    deler = deler + 1
  end

  -- Ingen delere funnet -> tallet ER et primtall
  return true
end

-- Henter filnavnet som ble sendt inn i terminalen (f.eks. "input.txt")
-- I Lua inneholder den innebygde tabellen `arg` argumentene fra kommandolinjen
local filnavn = arg[1]

-- Sjekker at brukeren faktisk oppga et filnavn
if not filnavn then
  print("Bruk: lua solve.lua <filnavn>")
  os.exit(1)
end

-- Åpner filen for lesing ("r" står for "read")
local fil, feil = io.open(filnavn, "r")
if not fil then
  print("Kunne ikke åpne filen: " .. tostring(feil))
  os.exit(1)
end

-- Variabler for å lagre svarene vi leter etter
local antall_harmoniske = 0
local storste_med_primtall = 0

-- Går gjennom filen linje for linje
for linje in fil:lines() do
  -- Henter ut de to tallene på hver side av bindestreken, f.eks. "10-30"
  -- (%d+) betyr "ett eller flere sifre", og %- betyr en vanlig bindestrek
  local fra_tekst, til_tekst = linje:match("(%d+)%-(%d+)")

  -- Hvis linjen inneholdt et gyldig tallområde
  if fra_tekst and til_tekst then
    -- Gjør om tekststrengene til tall vi kan regne med
    local fra = tonumber(fra_tekst)
    local til = tonumber(til_tekst)

    -- Går gjennom hvert eneste tall fra og med `fra` til og med `til`
    for tall = fra, til do
      local sum = tverrsum(tall)

      -- Et tall er harmonisk hvis det går opp når det deles på tverrsummen sin (rest = 0)
      if sum > 0 and tall % sum == 0 then
        antall_harmoniske = antall_harmoniske + 1

        -- Sjekker om tverrsummen er et primtall og om tallet er det største vi har sett hittil
        if er_primtall(sum) and tall > storste_med_primtall then
          storste_med_primtall = tall
        end
      end
    end
  end
end

-- Lukker filen når vi er ferdige med å lese den
fil:close()

-- Skriver ut svaret på formatet "<antall> <største>"
-- ".." brukes i Lua for å sette sammen tekst og tall
print(antall_harmoniske .. " " .. storste_med_primtall)
