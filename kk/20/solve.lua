-- Les RGB-fargene fra bildet som en rekke byteverdier.
-- ImageMagick gjør PNG-dekodingen; Lua tar seg av meldingen.
local image_path = arg[1]
if not image_path then
    error("Bruk: lua solve.lua <bildefil>")
end

-- Sett filnavnet i anførselstegn slik at også filnavn med mellomrom virker.
local quoted_path = "'" .. image_path:gsub("'", "'\\''") .. "'"
local pipe = io.popen("magick " .. quoted_path .. " -depth 8 rgb:-", "r")
if not pipe then
    error("Kunne ikke starte ImageMagick. Er 'magick' installert?")
end

local pixels = pipe:read("*a")
local ok, _, exit_code = pipe:close()
if not ok then
    error("ImageMagick klarte ikke å lese portrett.png (feilkode " ..
        tostring(exit_code) .. ").")
end

-- Hver piksel skal ha én byte for rød, grønn og blå.
if #pixels % 3 ~= 0 then
    error("Bildedataene inneholder ikke hele RGB-piksler.")
end

local decoded_bytes = {}
local current_byte = 0
local bits_in_byte = 0

-- Gå gjennom hver fargeverdi. Partall gir bit 0, oddetall gir bit 1.
for i = 1, #pixels do
    local color_value = pixels:byte(i)
    local bit = color_value % 2

    -- Bitene legges til fra venstre mot høyre (mest signifikant først).
    current_byte = current_byte * 2 + bit
    bits_in_byte = bits_in_byte + 1

    if bits_in_byte == 8 then
        -- Nullbyte markerer slutten på meldingen.
        if current_byte == 0 then
            break
        end

        decoded_bytes[#decoded_bytes + 1] = current_byte
        current_byte = 0
        bits_in_byte = 0
    end
end

local message = {}
local byte_sum = 0
for i, value in ipairs(decoded_bytes) do
    message[i] = string.char(value)
    byte_sum = byte_sum + value
end
message = table.concat(message)

-- Finn siste ord ved å ta den siste gruppen som ikke er mellomrom.
local last_word = message:match("(%S+)%s*$")
if not last_word then
    error("Fant ikke noe ord i den skjulte meldingen.")
end

-- Fjern vanlig tegnsetting fra slutten av ordet.
last_word = last_word:gsub("[.,!?;:'\"%)%]%}]+$", "")

print(last_word .. " " .. byte_sum)