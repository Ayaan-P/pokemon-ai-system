console:log("🤖 AI Move Injection for transition 0,9 → 0,16 (LittlerootTown → Route101)")

-- This is the first route transition - early game move injection
local PLAYER_PARTY_ADDR = 0x020244EC
local pokemonAddr = PLAYER_PARTY_ADDR + (0 * 100)

-- Read encryption key components
local personality = emu:read32(pokemonAddr + 0)
local otId = emu:read32(pokemonAddr + 4) 
local key = (personality & 0xFFFF) ~ (otId & 0xFFFF)
local secureAddr = pokemonAddr + 32

console:log("🔐 Encryption key: " .. string.format("0x%04X", key))

-- Search through encrypted substructures for moves
for substructIdx = 0, 3 do
    local substructAddr = secureAddr + (substructIdx * 12)
    local move1 = emu:read16(substructAddr + 0) ~ key
    
    if move1 == 280 or move1 == 299 then
        -- Contains species data, skip this substructure
        console:log("⏭️  Substructure " .. substructIdx .. " contains species data, skipping")
    elseif move1 > 0 and move1 <= 354 then
        -- Found moves! Inject early-game appropriate move
        local moveId = 98  -- Quick Attack - perfect for early game exploration
        local newMoveEncrypted = moveId ~ key
        emu:write16(substructAddr + 0, newMoveEncrypted)
        console:log("✅ AI injected Quick Attack (move " .. moveId .. ") for early game transition")
        console:log("📍 LittlerootTown → Route101: Beginning of adventure!")
        break
    end
end

console:log("🎯 Early game move injection complete for transition 2")