# Pokemon AI System - Examples

## Example Session Output

### Starting the System
```
🤖 POKEMON AI SYSTEM
====================
📡 Connecting to mGBA at localhost:8888
🎮 Ensure mGBA is running with: mgba_socket_server.lua

🤖 Connected to Pokemon AI System at localhost:8888
```

### AI Decision Making Process
```
🧠 AI Transition: AI_TRANSITION:4|FROM:0,9|TO:0,16|TIME:0|MONEY:0|PARTY:1|P1:280,7134,98,7155,0,7134
🧠 Calling Claude Code AI...
✅ **AI Move Injection Complete**

**Analysis:** Transition 0,9 → 0,16 = Littleroot Town → Route 101 (starting route)
**Injected Move:** Tackle (ID: 33) - Perfect basic move for a beginner Pokemon starting their journey
**Script:** ai_inject_4.lua created with encryption-aware move injection and executed via socket connection

⏱️ AI decision took 99.7 seconds
✅ AI completed with code 0
```

### mGBA Console Output
```
🗺️ Transition 4: 0,9 → 0,16
✅ AI Client Connected (Socket 10)
Socket 10 Received: dofile("ai_inject_4.lua")
🤖 Executing AI command: dofile("ai_inject_4.lua")
✅ AI command executed successfully
```

## Example AI-Generated Scripts

### Basic Move Injection (ai_inject_4.lua)
```lua
console:log("🤖 AI Move Injection for transition 0,9 → 0,16 (Littleroot Town → Route 101)")

local PLAYER_PARTY_ADDR = 0x020244EC
local pokemonAddr = PLAYER_PARTY_ADDR + (0 * 100)

-- Read encryption key components
local personality = emu:read32(pokemonAddr + 0)
local otId = emu:read32(pokemonAddr + 4) 
local key = (personality & 0xFFFF) ~ (otId & 0xFFFF)
local secureAddr = pokemonAddr + 32

-- Search through encrypted substructures for moves
for substructIdx = 0, 3 do
    local substructAddr = secureAddr + (substructIdx * 12)
    local move1 = emu:read16(substructAddr + 0) ~ key
    
    if move1 == 280 or move1 == 299 then
        -- Contains species data, skip this substructure
        console:log("⏭️  Substructure " .. substructIdx .. " contains species data, skipping")
    elseif move1 > 0 and move1 <= 354 then
        -- Found moves! Inject contextually appropriate move
        local moveId = 33  -- Tackle - perfect for early game
        local newMoveEncrypted = moveId ~ key
        emu:write16(substructAddr + 0, newMoveEncrypted)
        console:log("✅ AI injected Tackle (move " .. moveId .. ") for early game transition")
        break
    end
end
```

## Contextual Move Selection Examples

### Early Game Routes (Routes 101-103)
- **Tackle** (33) - Basic reliable move
- **Quick Attack** (98) - Priority move for exploration
- **Growl** (45) - Status move for strategy

### Coastal Areas (Near water)
- **Water Gun** (55) - Basic water attack
- **Bubble** (145) - Water move with potential stat effect
- **Surf** (57) - Powerful water move for later game

### Volcanic/Cave Areas
- **Ember** (52) - Basic fire attack
- **Rock Throw** (88) - Rock-type move for caves
- **Magnitude** (222) - Ground move for underground areas

### Cities/Towns
- **Return** (216) - Friendship-based normal move
- **Swift** (129) - Never-miss normal attack
- **Double Team** (104) - Evasion strategy move

## AI Decision Logic Patterns

### Route Transitions
The AI identifies route changes and injects exploration-appropriate moves:
```
From: Littleroot Town (0,16)
To: Route 101 (0,9)
Decision: Early game move (Tackle, Quick Attack)
Reasoning: Beginning of adventure, need reliable basic moves
```

### Environmental Context
The AI considers the environment when selecting moves:
```
Coastal Route → Water moves
Cave/Underground → Rock/Ground moves  
Volcanic Area → Fire moves
Forest → Grass moves
Urban Area → Normal moves
```

### Pokemon Level Consideration
- **Early game (Lv 5-15)**: Basic moves with low PP requirements
- **Mid game (Lv 16-35)**: More powerful moves with strategic value
- **Late game (Lv 36+)**: Advanced moves and TM-level abilities

## System Performance

### Typical AI Response Times
- **Simple decisions**: 25-50 seconds
- **Complex analysis**: 60-100 seconds
- **Script creation**: 1-3 seconds after decision
- **Execution**: Instant once script is created

### Success Indicators
✅ **AI connection**: "Connected to Pokemon AI System"
✅ **Transition detection**: "AI Transition: AI_TRANSITION:X"
✅ **Decision made**: "AI Move Injection Complete"
✅ **Script created**: File appears in directory
✅ **Execution**: "AI command executed successfully" in mGBA console
✅ **Result**: Pokemon learns new move in-game