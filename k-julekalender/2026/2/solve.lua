local directions = {
    { 0, 1 }, -- nord
    { 1, 0 }, -- øst
    { 0, -1 }, -- sør
    { -1, 0 }, -- vest
}

local function trim(tekst)
    return (tekst:match("^%s*(.-)%s*$"))
end

local function split_on_comma(tekst)
    local parts = {}
    local start = 1
    while true do
        local comma = tekst:find(",", start, true)
        if comma == nil then
            parts[#parts + 1] = tekst:sub(start)
            break
        end
        parts[#parts + 1] = tekst:sub(start, comma - 1)
        start = comma + 1
    end
    return parts
end

local function los(tekst)
    local x = 0
    local y = 0
    local direction = 1 -- 1 = nord

    local visited = {}
    visited["0,0"] = true

    local distance_first_repeated = nil

    for _, del in ipairs(split_on_comma(tekst)) do
        local instructions = trim(del):upper()

        if instructions ~= "" then
            local sving = instructions:sub(1, 1)
            local step = tonumber(instructions:sub(2))
            if sving == "H" then
                direction = direction + 1
                if direction > 4 then
                    direction = 1
                end
            else
                direction = direction - 1
                if direction < 1 then
                    direction = 4
                end
            end

            local diff = directions[direction]

            for _ = 1, step do
                x = x + diff[1]
                y = y + diff[2]
                local route = x .. "," .. y

                if visited[route] then
                    if distance_first_repeated == nil then
                        distance_first_repeated = math.abs(x) + math.abs(y)
                    end
                else
                    visited[route] = true
                end
            end
        end
    end

    local distance_home = math.abs(x) + math.abs(y)

    if distance_first_repeated == nil then
        distance_first_repeated = 0
    end

    return distance_home, distance_first_repeated
end

local VEIBESKRIVELSE = [[
V5, H1, H29, H1, V18, H16, V22, V13, H23, V18, H15, V1, V20, H6, H9, V10, H23, H21, V17, V30, H21, V6, H28, V19, H17, V10, H21, V2, H25, V5, H12, V22, V10, H9, H25, V22, H5, V23, V15, H21, H2, V13, V2, H20, H7, V9, H21, H20, V1, V20, H27, V8, H7, V9, H12, V21, H19, H28, V1, V23, H1, V19, H14, V23, H17, V7, V29, H3, H6, V24, V1, H21, H13, V10, H17, V21, H16, V19, H28, V28, H30, V12, H27, V28, H23, V4, H29, V29, H2, V12, H17, V18, H19, V6, H4, V2, H10, V8, H12, H27, V9, H8, V27, V9, H18, V20, H10, V18, H25, V12, H28, V1, H13, V27, H25, H19, V7, V30, V21, H25, H17, V12, H17, V16, H13, V24, H25, V17, H28, V8, H11, V6, H21, V4, H8, V22, H1, V18, H15, V10, H26, V23, V22, H24, H1, V17, H24, V24, H20, V23, H30, V7, H19, V26, V22, H13, H14, V22, H14, V28, H13, V4, H19, V28, H5, V3, V28, H1, H3, V8, H2, V5, H28, V20, H19, V18, H30, V17, H19, V30, H16, H17, V10, V29, H8, V21, H16, V2, H30, V7, H15, H1, V7, V13, H17, V6, H30, V8, H11, V21, H18, V19, H2, V28, H15, H23, V9, V17, H11, V4, H10, V1, V27, H2, H21, V14, H1, V27, H23, V20, H14, V3, V7, H12, H18, V23, H20, V7, H22, V25, H12, V20, H12, V17, H8, V17, H11, V26, H27, V27, H18, V9, H1, H18, V2, V5, H17, V25, H26, V13, H4, V21, H14, V28, H27, V4, H16, V3, V4, H4, H7, V7, H17, V8, H26, V21, H22, H18, V23, H25, V27, V14, V15, H27, H10, V1, H2, V20, H30, V14, H13, V8, H27, V21, H14, V13, V2, H12, H11, V1, H1, H27, H21, V5, H1, V14, V27, V19, H18, V10, V29, H5, V29, H22, V5, H22, V22, H5, V4, V21, V27, H1, V16, H10, H7, H11, H22, V21, H5, H14, H12, H5, V26, H30, V5, H9, H24, V19, H22, V9, V12, V28, V21, V27, V13, H30, V1, V22, H19, H23, H10, H27, H30, V7, H16, V5, V4, H28, H16, V27, V2, V6, H18, V27, H30, V26, V6, V11, H29, V6, H4, V9, V11, H18, H18, V20, V26, V4, H9, V28, V14, V15, V8, V23, H20, V16, V25, V2, V6, H16, H27, V19, H9, H10, V17, H19, V21, V14, H25, V12, V24, V30, V17, H9, V29, H7, H26, H2, V27, H15, V5, V5, V21, H23, V12, V20, H2, V21, H26, V10, V28, H15, V1, H11, V11, V21, H28, V29, H25, V5, V2, V26, H16, V1, H13, H7, V6, H30, H4, V30, H14, V21, V16, H8, H25, H7, H1, V4, V17, H22, H28, V18, V10, V17, H12, V23, H20, V23, V28, V23, V9, H21, H19, V28, V27, H27, H11, H29, V24, H30, H2, V7, V6, H1, V25, V29, V8, V9, V6, H22, H11, V8, H20, H21, H4, V26, H6, H26, H29, H8, H11, V4, V23, H26, H21, V4, H25, V9, H19, V30, V9, V2, V25, V23, H19, V6, V15, V6, H19, H1, H12, V29, V26, V20, H23, V9, H15, V23, V4, V2, V20, H27, H10, V10, V16, H18, H9, H27, V25, V29, V29, H8, H11, V14, H29, V13, V24, H6, H25, H20, V25, V14, H21, H9, V11, H11, V2, H24, V11, H20, H4, H22, H6, V11, H13, H3, H21, V4, H13, V26, V4, V6, H22, H21, H11, H12, H20, V11, V6, V11, V18, V16, H11, H28, H17, V1, H12, H15, H2, H4, V2, V24, V21, V13, H15, H11, V28, V3, H8, V13, H20, V21, H9, V3, V14, V27, V29, H7, H11, H4, H29, V25, V26, H3, H2, H2, H1, H11, H2, H11, V14, H24, H12, V30, H20, V25, V20, H18, V20, V3, V20, V29, H14, H3, H26, H24, H2, H16, V29, H29, V16, V9, V12, H16, H30, H16, H1, V8, H20, H9, V11, H22, V16, H29, H15, V25, H9, V11, V5, V20, H17, V16, V24, V24, V12, H10, V15, V18, V7, H22, V3, H10, H11, V21, H19, V27, V13, V7, V26, H7, H7, H4, H14, V6, V6, V7, H30, H1, H28, H2, H25, H1, V24, V6, V4, V3, H4, V11, H16, V3, V16, V4, H8, V13, H25, H30, H23, H20, V14, H13, V27, V14, H15, H27, H27, V13, H18, H19, V21, V20, V6, V29, H12, H4, V5, H30, H13, V11, H10, V14, H3, H15, H2, V12, V21, H24, H3, V1, V5, V3, H29, V21, V9, H9, V3, H30, H4, V11, V12, H3, H25, V15, H19, V28, V26, V6, H6, V17, H24, V23, H20, V4, H21, V24, V18, V30, V10, H27, H1, V7, H21, H12, V15, H25, V30, V27, H22, H19, V20, V22, V7, H8, V14, H1, V28, H8, V2, H10, V10, H4, V19, V14, H6, V25, H12, V2, V2, V8, H27, V15, V22, V17, H13, H19, V5, H3, V27, V30, V23, V23, V11, H4, V30, V1, H29, V13, V17, H14, V18, H20, H13, V3, V19, V2, H5, H20, V13, V21, V7, V3, V27, H28, H2, V25, V15, V15, H11, H13, H6, H26, V28, V6, H6, V5, V29, V25, V11, V28, V5, V7, H24, V11, V25, V4, H29, V23, H18, H20, H24, V18, H30, V17, H28, V26, H27, H2, V8, V18, H8, V22, H4, H7, H5, V16, H15, H25, H11, V10, H23, V4, V13, H12, V12, V18, V24, H9, V17, V6, H12, H24, V6, V1, H17, V12, V15, H26, V14, V30, H5, V30, H29, V15, H23, V26, H18, V28, H3, H29, V12, V28, H28, H13, H19, V7, H1, H28, V21, H6, H6, H16, H15, V8, H22, H20, H25, V10, H30, H25, V1, V22, H4, H19, V28, H11, H24, V1, V1, H27, H4, H14, H6, V26, H2, H3, H29, V15, V2, V29, H16, V22, V5, H10, V4, V28, V15, H26, H18, H5, H15, H25, V24, H21, H23, V8, V26, H26, H28, H2, H2, V15, V2, V26, H26, V7, V7, V8, V27, H19, H19, V1, H15, V22, V27, V8, H9, V21, V9, H14, H24, V5, H14, H15, H4, V30, H2, V13, V8, H26, V11, V17, H5, V19, V24, V7, H6, H9, H11, H26, H12, V3, V28, V15, V9, H4, V28, H23, H6, H19, V12, V22, V26, V43
]]

local distance_home, distance_first_repeated = los(VEIBESKRIVELSE)
print(string.format("%d %d", distance_home, distance_first_repeated))
