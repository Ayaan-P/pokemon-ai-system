# Pokemon AI System - Architecture

## System Overview

The Pokemon AI System is a real-time AI-driven move injection system for Pokemon Emerald that uses Claude Code for autonomous decision making and mGBA's Lua scripting for game modification.

## Component Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Pokemon Game  │    │  mGBA Emulator   │    │  Python Client  │
│   (Emerald ROM) │◄──►│  + Socket Server │◄──►│  + Claude Code   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
        │                        │                        │
        │                        │                        │
    Game State              Real-time              AI Decision
    Monitoring              Communication           Making
```

## Data Flow

1. **Game State Monitoring**
   - mGBA Lua script monitors memory addresses
   - Detects map transitions via frame callbacks
   - Extracts Pokemon party data and game context

2. **Real-time Communication**
   - TCP socket server (port 8888) handles external connections
   - Rich context data sent as structured messages
   - Bi-directional command execution support

3. **AI Decision Making**
   - Python client receives transition data
   - Claude Code analyzes context and makes decisions
   - AI generates contextually appropriate move injection scripts

4. **Script Execution**
   - AI-generated Lua scripts sent via socket
   - mGBA executes scripts in real-time
   - Encryption-aware memory modification

## Technical Stack

### Core Technologies
- **mGBA**: Game Boy Advance emulator with Lua scripting
- **Claude Code**: AI assistant with tool execution capabilities
- **Python 3**: Socket client and process management
- **Lua**: Game scripting and memory manipulation

### Communication Protocol
- **Transport**: TCP sockets (localhost:8888)
- **Message Format**: Structured text with pipe separators
- **Command Format**: `dofile("script.lua")` for execution

### Memory Management
- **Pokemon Data**: Encrypted 100-byte structures
- **Party Address**: `0x020244EC` (gPlayerParty)
- **Encryption**: XOR with `(personality & 0xFFFF) ^ (otId & 0xFFFF)`
- **Substruct Detection**: Species vs. moves identification

## Component Details

### mGBA Socket Server (`mgba_socket_server.lua`)

**Purpose**: Monitor game state and execute AI commands

**Key Functions**:
```lua
getCurrentMap()           -- Read current map coordinates
getPartyData()           -- Extract Pokemon party information  
broadcastTransition()    -- Send transition data to AI client
socketReceived()         -- Execute AI-generated commands
```

**Memory Monitoring**:
- Frame-based polling of map data
- Real-time Pokemon data extraction
- Encrypted substruct parsing

### Python AI Client (`ai_client.py`)

**Purpose**: Interface between mGBA and Claude Code AI

**Key Functions**:
```python
connect()                # Connect to mGBA socket server
call_claude_ai()         # Invoke Claude Code for decisions
listen()                 # Process incoming transition data
```

**Claude Code Integration**:
- Subprocess execution with tool permissions
- Real-time output streaming
- Error handling and retry logic

### AI-Generated Scripts (`ai_inject_X.lua`)

**Purpose**: Perform actual move injection with encryption

**Standard Structure**:
```lua
-- Read Pokemon data and encryption keys
local personality = emu:read32(pokemonAddr + 0)
local otId = emu:read32(pokemonAddr + 4)
local key = (personality & 0xFFFF) ~ (otId & 0xFFFF)

-- Find move substruct and inject
for substructIdx = 0, 3 do
    local move1 = emu:read16(substructAddr) ~ key
    if move1 > 0 and move1 <= 354 then  -- Move data found
        local newMoveEncrypted = moveId ~ key
        emu:write16(substructAddr, newMoveEncrypted)
        break
    end
end
```

## Security & Safety

### Game Integrity Protection
- **Encryption Preservation**: XOR encryption maintained
- **Checksum Bypass**: ROM modified to skip validation only
- **Species Protection**: Detection logic avoids corrupting Pokemon species
- **Save Compatibility**: No changes to save file format

### Error Handling
- **Script Validation**: `pcall()` wrapper for safe execution
- **Connection Recovery**: Automatic socket reconnection
- **Memory Bounds**: Address validation before writes
- **Tool Permissions**: Explicit Claude Code tool access controls

## Performance Characteristics

### Latency Profile
- **Transition Detection**: ~16ms (frame-based)
- **Socket Communication**: <1ms (localhost)
- **AI Decision Making**: 25-100 seconds (Claude Code processing)
- **Script Execution**: <10ms (mGBA Lua)

### Resource Usage
- **Memory**: ~50MB additional (Python + Claude processes)
- **CPU**: Minimal during idle, burst during AI calls
- **Network**: Localhost only, no external connections
- **Storage**: AI scripts accumulate (~1-2KB each)

## Extensibility Points

### Custom Move Logic
Modify AI prompt in `ai_client.py` to change decision criteria:
```python
ai_prompt = f"""
Custom move selection logic:
- Route transitions: {custom_route_moves}
- Environmental context: {environmental_moves}
- Pokemon level consideration: {level_based_moves}
"""
```

### Multiple Pokemon Support
Extend injection to target different party slots:
```lua
for slot = 0, 5 do  -- All party members
    local pokemonAddr = PLAYER_PARTY_ADDR + (slot * 100)
    -- Injection logic for each Pokemon
end
```

### Real-time Battle Integration
Add battle state monitoring for combat-based decisions:
```lua
-- Monitor battle state memory addresses
local battleState = emu:read32(BATTLE_STATE_ADDR)
if battleState > 0 then
    -- Battle-specific AI logic
end
```

## Configuration Options

### Socket Server Settings
```lua
local port = 8888              -- Server port
local maxConnections = 5       -- Concurrent client limit
local framePollingRate = 60    -- Transition check frequency
```

### AI Client Settings
```python
class PokemonAIClient:
    def __init__(self, host="localhost", port=8888, timeout=120):
        # Connection and timeout configuration
```

### Claude Code Permissions
```bash
--allowedTools "Write(*)" "Bash(*)"
--permission-mode "bypassPermissions"
```

---

**Architecture Status**: Production Ready
**Scalability**: Single-instance, localhost only  
**Maintenance**: Self-contained, minimal dependencies