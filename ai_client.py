#!/usr/bin/env python3

"""

Pokemon AI System - Claude Code Client

Connects to mGBA and makes autonomous move injection decisions

"""

 

import socket

import subprocess

import json

import time

from pathlib import Path

 

class PokemonAIClient:

    def __init__(self, host="localhost", port=8888):

        self.host = host

        self.port = port

        self.socket = None

        self.running = False

       

    def connect(self):

        """Connect to mGBA AI socket server"""

        try:

            self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)

            self.socket.connect((self.host, self.port))

            print(f"🤖 Connected to Pokemon AI System at {self.host}:{self.port}")

            return True

        except Exception as e:

            print(f"❌ Connection failed: {e}")

            return False

   

    def call_claude_ai(self, transition_data):

        """Call Claude Code to make autonomous move injection decision"""

        print(f"🧠 AI Transition: {transition_data}")

       

        # Parse transition data

        try:

            parts = transition_data.split('|')

            transition_id = parts[0].split(':')[1]

            from_map = parts[1].split(':')[1]

            to_map = parts[2].split(':')[1]

           

            context = {

                "source": "POKEMON_AI_SYSTEM",

                "transition_id": transition_id,

                "from_map": from_map,

                "to_map": to_map,

                "timestamp": time.time()

            }

           

            # Create AI prompt for Claude Code

            ai_prompt = f"""Analyze Pokemon transition {from_map} → {to_map} and inject an appropriate move if warranted.

 

Context: {json.dumps(context, indent=2)}

 

Create a Lua script called ai_inject_{transition_id}.lua that uses this encryption-aware method:

 

```lua

console:log("🤖 AI Move Injection for transition {from_map} → {to_map}")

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

        local moveId = CHOOSE_CONTEXTUAL_MOVE_ID  -- Replace with appropriate move

        local newMoveEncrypted = moveId ~ key

        emu:write16(substructAddr + 0, newMoveEncrypted)

        console:log("✅ AI injected move " .. moveId)

        break

    end

end

```

 

Then execute it by sending: echo 'dofile("ai_inject_{transition_id}.lua")' | python3 -c "import socket; s=socket.socket(); s.connect(('localhost',8888)); s.send(b'dofile(\\"ai_inject_{transition_id}.lua\\")\\\\n'); s.close()"

 

Choose contextual moves based on transition (e.g., Water moves for coastal areas, Fire moves for volcanic areas, etc.)."""

 

            try:

                print("🧠 Calling Claude Code AI...")

                start_time = time.time()

               

                # Call Claude Code with tool permissions from correct directory

                process = subprocess.Popen(

                    ["claude", "--allowedTools", "Write(*)", "Bash(*)", "--permission-mode", "bypassPermissions", ai_prompt],

                    stdout=subprocess.PIPE,

                    stderr=subprocess.STDOUT,

                    text=True,

                    bufsize=1,

                    cwd=Path.cwd()  # Ensure Claude creates files in current directory

                )

               

                # Stream AI output in real-time

                for line in iter(process.stdout.readline, ''):

                    print(line.rstrip())

               

                process.wait()

                elapsed = time.time() - start_time

               

                print(f"⏱️ AI decision took {elapsed:.1f} seconds")

                print(f"✅ AI completed with code {process.returncode}")

                   

            except Exception as e:

                print(f"❌ AI error: {e}")

               

        except Exception as e:

            print(f"❌ Parse error: {e}")

   

    def listen(self):

        """Listen for transitions from mGBA"""

        buffer = ""

        while self.running:

            try:

                data = self.socket.recv(1024).decode('utf-8')

                if not data:

                    break

               

                buffer += data

               

                # Process complete lines

                while '\n' in buffer:

                    line, buffer = buffer.split('\n', 1)

                    if line.strip() and "AI_TRANSITION:" in line:

                        self.call_claude_ai(line.strip())

                       

            except Exception as e:

                print(f"❌ Listen error: {e}")

                break

   

    def run(self):

        """Main AI client loop"""

        print("🤖 POKEMON AI SYSTEM")

        print("====================")

        print(f"📡 Connecting to mGBA at {self.host}:{self.port}")

        print("🎮 Ensure mGBA is running with: mgba_socket_server.lua")

        print()

       

        if not self.connect():

            return

       

        self.running = True

       

        try:

            self.listen()

        except KeyboardInterrupt:

            print("\n🛑 Stopping AI system")

        finally:

            self.running = False

            if self.socket:

                self.socket.close()

 

if __name__ == "__main__":

    client = PokemonAIClient()

    client.run()