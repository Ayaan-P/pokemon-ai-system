-- Pokemon AI System - mGBA Socket Server
-- Detects map transitions and executes AI-generated commands

console:log("🤖 Pokemon AI System - Socket Server Starting...")

-- Memory addresses
local SAVE_BLOCK1_PTR_ADDR = 0x03005e0c
local LOCATION_OFFSET = 0x04

local lastMapGroup, lastMapNum = nil, nil
local transitionCount = 0
local server = nil
local sockets = {}
local nextID = 1

function getCurrentMap()
    local saveBlock1 = emu:read32(SAVE_BLOCK1_PTR_ADDR)
    if saveBlock1 == 0 then return nil, nil end
    
    local mapGroup = emu:read8(saveBlock1 + LOCATION_OFFSET + 0)
    local mapNum = emu:read8(saveBlock1 + LOCATION_OFFSET + 1)
    return mapGroup, mapNum
end

function socketError(id, err)
    console:error("Socket " .. id .. " Error: " .. err)
    stopSocket(id)
end

function stopSocket(id)
    local sock = sockets[id]
    sockets[id] = nil
    if sock then
        sock:close()
    end
end

function socketReceived(id)
    local sock = sockets[id]
    if not sock then return end
    
    while true do
        local data, err = sock:receive(1024)
        if data then
            local command = data:match("^(.-)%s*$")
            console:log("Socket " .. id .. " Received: " .. command)
            
            -- Execute received Lua commands from AI
            if command and command ~= "" then
                console:log("🤖 Executing AI command: " .. command)
                
                local success, result = pcall(function()
                    return load(command)()
                end)
                
                if success then
                    console:log("✅ AI command executed successfully")
                    if result then
                        console:log("Result: " .. tostring(result))
                    end
                else
                    console:error("❌ AI command failed: " .. tostring(result))
                end
            end
        else
            if err ~= socket.ERRORS.AGAIN then
                console:error("Socket " .. id .. " Error: " .. err)
                stopSocket(id)
            end
            return
        end
    end
end

function acceptConnection()
    local sock, err = server:accept()
    if err then
        console:error("Accept Error: " .. err)
        return
    end
    
    local id = nextID
    nextID = id + 1
    sockets[id] = sock
    
    sock:add("received", function() socketReceived(id) end)
    sock:add("error", function(err) socketError(id, err) end)
    
    console:log("✅ AI Client Connected (Socket " .. id .. ")")
end

function getPartyData()
    local PLAYER_PARTY_ADDR = 0x020244EC
    local POKEMON_SIZE = 100
    local party = {}
    
    for slot = 0, 5 do
        local pokemonAddr = PLAYER_PARTY_ADDR + (slot * POKEMON_SIZE)
        local personality = emu:read32(pokemonAddr + 0)
        
        if personality ~= 0 then
            local otId = emu:read32(pokemonAddr + 4)
            local key = (personality & 0xFFFF) ~ (otId & 0xFFFF)
            local secureAddr = pokemonAddr + 32
            
            local pokemon = {slot = slot, species = 0, level = 0, moves = {}}
            
            -- Read substructs to get species, level, and moves
            for substructIdx = 0, 3 do
                local substructAddr = secureAddr + (substructIdx * 12)
                local value1 = emu:read16(substructAddr) ~ key
                local value2 = emu:read16(substructAddr + 2) ~ key
                local value3 = emu:read16(substructAddr + 4) ~ key
                local value4 = emu:read16(substructAddr + 6) ~ key
                
                if value1 > 0 and value1 <= 386 and pokemon.species == 0 then
                    pokemon.species = value1
                    pokemon.level = value2
                elseif value1 > 0 and value1 <= 354 then
                    pokemon.moves = {value1, value2, value3, value4}
                end
            end
            
            if pokemon.species > 0 then
                table.insert(party, pokemon)
            end
        end
    end
    
    return party
end

function broadcastTransition(fromMapGroup, fromMapNum, toMapGroup, toMapNum)
    transitionCount = transitionCount + 1
    
    local party = getPartyData()
    local gSaveBlock2Ptr = emu:read32(0x03005d8c)
    local playTime = 0
    local money = 0
    
    if gSaveBlock2Ptr ~= 0 then
        playTime = emu:read16(gSaveBlock2Ptr + 0x0E) * 60 + emu:read8(gSaveBlock2Ptr + 0x10)
    end
    
    local gSaveBlock1Ptr = emu:read32(0x03005d90)
    if gSaveBlock1Ptr ~= 0 then
        money = emu:read32(gSaveBlock1Ptr + 0x0490)
    end
    
    -- Send transition data to AI client
    local message = "AI_TRANSITION:" .. transitionCount .. "|"
    message = message .. "FROM:" .. fromMapGroup .. "," .. fromMapNum .. "|"
    message = message .. "TO:" .. toMapGroup .. "," .. toMapNum .. "|"
    message = message .. "TIME:" .. playTime .. "|"
    message = message .. "MONEY:" .. money .. "|"
    message = message .. "PARTY:" .. #party
    
    for i, pokemon in ipairs(party) do
        message = message .. "|P" .. i .. ":" .. pokemon.species .. "," .. pokemon.level
        if #pokemon.moves > 0 then
            message = message .. "," .. table.concat(pokemon.moves, ",")
        end
    end
    
    message = message .. "\n"
    
    console:log("🗺️ Transition " .. transitionCount .. ": " .. fromMapGroup .. "," .. fromMapNum .. " → " .. toMapGroup .. "," .. toMapNum)
    
    -- Send to AI client
    for id, sock in pairs(sockets) do
        if sock then
            sock:send(message)
        end
    end
end

-- Initialize server
local port = 8888
server = nil
while not server do
    server, err = socket.bind(nil, port)
    if err then
        if err == socket.ERRORS.ADDRESS_IN_USE then
            port = port + 1
        else
            console:error("Bind Error: " .. err)
            break
        end
    else
        local ok
        ok, err = server:listen()
        if err then
            server:close()
            console:error("Listen Error: " .. err)
        else
            console:log("🚀 AI Socket Server ready on port " .. port)
            console:log("📡 Start Python AI client to connect")
            server:add("received", acceptConnection)
        end
    end
end

-- Initialize map tracking
lastMapGroup, lastMapNum = getCurrentMap()

-- Monitor transitions
callbacks:add("frame", function()
    local mapGroup, mapNum = getCurrentMap()
    
    if mapGroup and mapNum and lastMapGroup and lastMapNum then
        if mapGroup ~= lastMapGroup or mapNum ~= lastMapNum then
            broadcastTransition(lastMapGroup, lastMapNum, mapGroup, mapNum)
        end
    end
    
    lastMapGroup, lastMapNum = mapGroup, mapNum
end)

console:log("✅ Pokemon AI System ready!")