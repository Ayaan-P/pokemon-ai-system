# 🤖 Pokemon AI System

**Real-time AI-driven move injection for Pokemon Emerald using Claude Code and mGBA.**

Transform your Pokemon gameplay with an autonomous AI Game Master that intelligently injects contextual moves based on your location and progress.

## ✨ Features

- 🗺️ **Real-time transition detection** - Monitors map changes automatically
- 🧠 **Autonomous AI decisions** - Claude Code analyzes context and makes smart choices  
- ⚡ **Live move injection** - Pokemon learn moves during active gameplay
- 🔐 **Encryption-aware** - Safe memory modification preserving save integrity
- 🎯 **Contextual moves** - AI selects appropriate moves based on environment
- 🚫 **Non-disruptive** - No game interruption or manual intervention required

## 🚀 Quick Start

1. **Start mGBA with AI socket server:**
   ```bash
   mGBA -l mgba_socket_server.lua your_modified_rom.gba
   ```

2. **Run the AI client:**
   ```bash
   python3 ai_client.py
   ```

3. **Play the game** - Move between areas and watch the AI enhance your Pokemon!

## 📁 Project Structure

```
pokemon-ai-system/
├── README.md                     # This overview
├── SETUP.md                      # Detailed setup guide
├── ARCHITECTURE.md               # Technical documentation
├── EXAMPLES.md                   # Example sessions and outputs
├── ROM_MODIFICATION_GUIDE.md     # ROM modification instructions
├── mgba_socket_server.lua        # mGBA socket server + transition detector
├── ai_client.py                  # Python AI client + Claude Code interface
├── .gitignore                    # Git ignore patterns
└── [your-files]                  # ROM, save files, AI-generated scripts
```

## 🛠️ Requirements

- **Modified Pokemon Emerald ROM** (checksum validation disabled)
- **mGBA emulator** (0.10.5+)
- **Claude Code CLI** with API access
- **Python 3** (3.8+)

## 📖 Documentation

| File | Purpose |
|------|---------|
| [`SETUP.md`](SETUP.md) | Step-by-step setup and usage guide |
| [`ROM_MODIFICATION_GUIDE.md`](ROM_MODIFICATION_GUIDE.md) | How to create the required modified ROM |
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Technical architecture and component details |
| [`EXAMPLES.md`](EXAMPLES.md) | Example sessions, outputs, and AI decision patterns |

## 🎯 How It Works

1. **mGBA detects** when you move between game areas
2. **AI analyzes** the transition context (location, Pokemon data, game state)
3. **Claude Code decides** if a move injection is warranted and which move to inject
4. **AI creates** an encryption-aware Lua script for the specific move
5. **Script executes** in real-time, teaching your Pokemon the new move
6. **You continue playing** with enhanced Pokemon abilities!

## ✅ Verified Working

- ✅ **Real-time transition detection** 
- ✅ **Autonomous AI decision making**
- ✅ **Contextual move selection** (Tackle for early routes, Water moves for coastal areas)
- ✅ **Encryption-aware injection** without corrupting Pokemon data
- ✅ **Live gameplay integration** with no interruptions
- ✅ **Safe save file preservation**

## 🔧 Customization

The AI can be customized for different move selection strategies by modifying the prompt in `ai_client.py`. Examples include:

- **Environmental context** (water moves near coastlines, fire moves in volcanic areas)
- **Pokemon level consideration** (basic moves early, advanced moves later)
- **Route-specific logic** (exploration moves for new areas, battle moves for trainer routes)

## 🛡️ Safety

- **Preserves encryption** - No corruption of Pokemon data structures
- **Bypasses checksum only** - ROM modified minimally for injection compatibility  
- **Species protection** - Detection logic prevents modifying Pokemon species
- **Save compatibility** - Works with existing save files

---

**Status**: ✅ **Production Ready** - Fully tested and working
**License**: Educational/Research Use
**Last Updated**: August 2025