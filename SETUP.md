# Pokemon AI System - Setup Guide

## Prerequisites

### 1. Modified Pokemon Emerald ROM
Your ROM needs encryption disabled to allow move injection. See the main project's `MOVE_INJECTION_RULES.md` for instructions.

### 2. mGBA Emulator
Download from: https://mgba.io/downloads.html
Or use the DMG file in your Downloads folder.

### 3. Claude Code CLI
Install from: https://docs.anthropic.com/en/docs/claude-code
Ensure you have a Claude subscription and API access.

### 4. Python 3
Should be pre-installed on macOS. Verify with: `python3 --version`

## Quick Setup

### 1. Copy Your ROM
```bash
cp /path/to/your/modified/pokeemerald.gba pokemon-ai-system/
```

### 2. Start mGBA with AI Socket Server
```bash
cd pokemon-ai-system
mGBA -l mgba_socket_server.lua pokeemerald.gba
```

Expected output in mGBA console:
```
🤖 Pokemon AI System - Socket Server Starting...
🚀 AI Socket Server ready on port 8888
📡 Start Python AI client to connect
✅ Pokemon AI System ready!
```

### 3. Run AI Client (New Terminal)
```bash
cd pokemon-ai-system
python3 ai_client.py
```

Expected output:
```
🤖 POKEMON AI SYSTEM
====================
📡 Connecting to mGBA at localhost:8888
🤖 Connected to Pokemon AI System at localhost:8888
```

### 4. Play and Test
- Load your Pokemon save in mGBA
- Move between different maps/routes
- Watch the AI make autonomous decisions about move injection

## How It Works

1. **mGBA detects map transitions** and sends rich context to Python client
2. **Python client calls Claude Code** with full tool permissions
3. **Claude Code analyzes the transition** and decides if move injection is warranted
4. **Claude Code creates a Lua script** with the appropriate move injection
5. **Claude Code executes the script** via socket back to mGBA
6. **Your Pokemon learns new moves** contextually based on the area

## Customization

### Change Move Selection Logic
Edit `ai_client.py` and modify the AI prompt to specify different move selection criteria:

```python
# Add specific move preferences
ai_prompt = f"""...
Choose moves based on these preferences:
- Route 101-103: Fire moves (Ember=52, Flame Wheel=172)
- Coastal areas: Water moves (Surf=57, Water Pulse=352)
- Caves: Rock moves (Rock Slide=157, Rock Tomb=317)
- Cities: Normal moves (Swift=129, Return=216)
..."""
```

### Adjust AI Decision Frequency
The system currently triggers on every map transition. To reduce frequency, you can modify the transition detection logic in `mgba_socket_server.lua`.

## Troubleshooting

### "Connection failed"
- Ensure mGBA is running with the socket server script
- Check that nothing else is using port 8888

### "AI command failed"
- Verify your ROM has encryption disabled
- Check that Claude Code has proper permissions
- Look at mGBA console for specific Lua errors

### "Claude Code not found"
- Ensure Claude Code CLI is installed and in your PATH
- Test with: `claude --version`

### No move injection happening
- Verify Claude Code has API access and subscription
- Check that `--allowedTools` permissions are working
- Look for created `ai_inject_*.lua` files

## Files Created During Operation

- `ai_inject_X.lua` - AI-generated move injection scripts
- These files can be safely deleted between sessions

---

**Status**: Ready for use
**Requirements**: Modified ROM, mGBA, Claude Code CLI, Python 3