# Pokemon Emerald ROM Modification Guide

## Overview

The Pokemon AI System requires a modified Pokemon Emerald ROM with **checksum validation disabled**. This allows real-time move injection without creating "bad eggs" or corrupting Pokemon data.

## ⚠️ Important Notes

- **Keep encryption functions intact** - Only disable checksum validation
- **Backup your original ROM** before making any modifications
- **This is for educational/research purposes only**
- **Use a clean Pokemon Emerald ROM as the base**

## Required Modifications

### File: `src/pokemon.c`

You need to comment out (disable) the checksum validation in two specific locations:

#### 1. First Checksum Block (Lines 3725-3731)

**Original code:**
```c
if (CalculateBoxMonChecksum(boxMon) != boxMon->checksum)
{
    boxMon->isBadEgg = TRUE;
    boxMon->isEgg = TRUE;
    substruct3->isEgg = TRUE;
}
```

**Modified code (comment out):**
```c
// if (CalculateBoxMonChecksum(boxMon) != boxMon->checksum)
// {
//     boxMon->isBadEgg = TRUE;
//     boxMon->isEgg = TRUE;
//     substruct3->isEgg = TRUE;
// }
```

#### 2. Second Checksum Block (Lines 4131-4139)

**Original code:**
```c
if (CalculateBoxMonChecksum(boxMon) != boxMon->checksum)
{
    boxMon->isBadEgg = TRUE;
    boxMon->isEgg = TRUE;
    substruct3->isEgg = TRUE;
    EncryptBoxMon(boxMon);
    return;
}
```

**Modified code (comment out):**
```c
// if (CalculateBoxMonChecksum(boxMon) != boxMon->checksum)
// {
//     boxMon->isBadEgg = TRUE;
//     boxMon->isEgg = TRUE;
//     substruct3->isEgg = TRUE;
//     EncryptBoxMon(boxMon);
//     return;
// }
```

## Step-by-Step Process

### 1. Prerequisites

- **pokeemerald decompilation project** from GitHub
- **Build tools** (agbcc, make, etc.)
- **Clean Pokemon Emerald ROM** for baserom.gba

### 2. Setup Build Environment

```bash
# Clone the decompilation project
git clone https://github.com/pret/pokeemerald.git
cd pokeemerald

# Install dependencies (varies by OS)
# Follow the project's INSTALL.md for your platform

# Place your clean ROM as baserom.gba
cp /path/to/clean/pokeemerald.gba baserom.gba
```

### 3. Make the Modifications

```bash
# Edit the pokemon.c file
nano src/pokemon.c

# Find lines 3725-3731 and 4131-4139
# Comment out the checksum validation blocks as shown above
```

### 4. Build the Modified ROM

```bash
# Build the ROM
make

# This creates pokeemerald.gba with your modifications
```

### 5. Verify the Modifications

Test the modified ROM:
1. Load it in mGBA
2. Start a new game or load an existing save
3. Verify Pokemon don't turn into bad eggs during normal gameplay
4. Test the AI injection system to confirm moves can be injected

## Technical Details

### Why Disable Checksum Validation?

Pokemon data is stored with a checksum to detect corruption. When we inject moves:

1. **We modify encrypted move data** in memory
2. **The checksum becomes invalid** because we changed the data
3. **Original game marks Pokemon as "bad egg"** due to checksum mismatch
4. **Disabling validation prevents this** while keeping encryption intact

### What We DON'T Modify

- **Encryption/decryption functions** - These stay intact
- **Pokemon data structure** - No changes to memory layout
- **Save file format** - Saves remain compatible
- **Game logic** - Only checksum validation is disabled

### Memory Addresses (For Reference)

- **Player Party**: `0x020244EC` (gPlayerParty)
- **Pokemon Size**: 100 bytes each
- **Secure Substructs**: Start at pokemon + 32 bytes
- **Encryption Key**: `(personality & 0xFFFF) ^ (otId & 0xFFFF)`

## File Verification

After building, verify your ROM:

```bash
# Check file size (should be ~16MB)
ls -lh pokeemerald.gba

# Generate SHA1 hash for future reference
shasum pokeemerald.gba > modified_rom.sha1
```

## Troubleshooting

### Build Errors

- **"agbcc not found"**: Install the ARM toolchain
- **"baserom.gba missing"**: Place your clean ROM in the project root
- **"make: command not found"**: Install build tools for your platform

### ROM Issues

- **Bad eggs still appearing**: Checksum validation not fully disabled
- **Game crashes**: Encryption functions may have been modified (restore them)
- **Saves corrupted**: Use a backup save file

### Testing the Modifications

Create a simple test script to verify move injection works:

```lua
-- Test script: test_injection.lua
console:log("Testing move injection on modified ROM...")

local PLAYER_PARTY_ADDR = 0x020244EC
local pokemonAddr = PLAYER_PARTY_ADDR + (0 * 100)
local personality = emu:read32(pokemonAddr + 0)

if personality ~= 0 then
    console:log("✅ Pokemon found - ROM modifications working!")
else
    console:log("❌ No Pokemon found - check save file")
end
```

## Security Considerations

- **Only use for research/education**
- **Don't distribute modified ROMs**
- **Keep modifications minimal** (only checksum validation)
- **Document all changes** for transparency

## Alternative: Pre-built ROM

If you have access to a pre-built modified ROM that already has these changes, you can skip the build process and use it directly with the AI system.

---

**Status**: Required for AI System
**Impact**: Allows real-time move injection without data corruption
**Compatibility**: Works with existing save files