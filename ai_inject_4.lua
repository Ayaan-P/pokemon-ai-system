console:log("🤖 AI Move Injection for transition 0,9 → 0,16 (Littleroot Town → Route 101)")
local PLAYER_PARTY_ADDR = 0x020244EC
local pokemonAddr = PLAYER_PARTY_ADDR + (0 * 100)
local personality = emu:read32(pokemonAddr + 0)
local otId = emu:read32(pokemonAddr + 4) 
local key = (personality & 0xFFFF) ~ (otId & 0xFFFF)
local secureAddr = pokemonAddr + 32

for substructIdx = 0, 3 do
    local substructAddr = secureAddr + (substructIdx * 12)
    local move1 = emu:read16(substructAddr + 0) ~ key
    if move1 == 280 or move1 == 299 then
        -- Contains species, skip
    elseif move1 > 0 and move1 <= 354 then
        -- Found moves! Inject contextual move here
        local moveId = 33  -- Tackle - perfect for starting journey
        local newMoveEncrypted = moveId ~ key
        emu:write16(substructAddr + 0, newMoveEncrypted)
        console:log("✅ AI injected move " .. moveId .. " (Tackle) for beginner route")
        break
    end
end