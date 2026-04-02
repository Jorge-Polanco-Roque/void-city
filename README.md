# VOID//CITY

A cyberpunk cosmic horror RPG built in Godot 4.6 — explore a corrupted neon city, solve riddles from enigmatic NPCs, battle a possessed trainer in turn-based combat, and argue philosophy with an AI-powered NPC to convince him he lives in a simulation.

---

## Gameplay

You are the last Runner in Void City. Three months ago, portals tore open across the skyline and an entity known only as **EREBUS** began corrupting reality through a mysterious signal. Your mission: discover the entity's true name by gathering clues from the city's inhabitants, then confront and defeat it.

### Core Loop

1. **Explore** — Navigate the cyberpunk city streets, read terminals, discover lore
2. **Investigate** — Talk to 5 NPCs, each holding a fragment of EREBUS spelled out through riddles
3. **Confront** — Once all clues are gathered, challenge the possessed Satoshi in turn-based combat
4. **Descend** — After winning, enter The Core for a harder second level with Erebus Prime
5. **Philosophize** — Find Diogenes-9 and convince him he lives in a simulation using real-time conversation powered by GPT-4o-mini

### Controls

| Key | Action |
|-----|--------|
| Arrow keys / WASD | Move |
| Shift | Sprint |
| E | Interact / Confirm |
| P | Pause menu (Bag, Journal, Save, Aesthetics) |

---

## Features

### Riddle-Based Progression
Each NPC speaks in cryptic riddles that reveal one letter of the entity's name. A clue journal tracks your progress. The battle NPC dynamically changes dialogue based on how many clues you've found.

### Turn-Based Combat
Pokemon-inspired battle system with:
- 4 attack moves (Cyber Slash, Void Pulse, Nano Heal, Glitch Bomb)
- In-battle item usage from your bag
- Critical hits, screen shake, HP color transitions
- Sleep status effect (Dream Dust item)
- Defeat consequences: lose a random item, respawn at half HP

### LLM-Powered Philosopher NPC
Diogenes-9 is connected to OpenAI's GPT-4o-mini. He responds in Socratic/Platonic style, matching whatever language you write in. You have 5 messages to convince him his world is a simulation. Success rewards Dream Dust — an item that puts enemies to sleep for 2 turns.

### 6 Visual Themes
Selectable from the main menu or pause menu:

| Theme | Description |
|-------|-------------|
| Cyberpunk | Neon cyan and purple on black |
| Game Boy | Classic 4-shade green |
| Noir | Black and white film aesthetic |
| Vaporwave | Hot pink and sky blue pastels |
| Amber Terminal | CRT monitor orange on black |
| Blood Moon | Crimson cosmic horror |

Themes affect all UI elements and apply a CanvasModulate color filter to the entire game world.

### Additional Systems
- **HUD** — HP bar, level name, clue counter, quest tracker, interaction prompts
- **Inventory** — Potions, Void Shards, Neural Dampeners, Nano Kits, Dream Dust
- **Save/Load** — Full persistence of position, progress, inventory, stats, and theme
- **Intro Sequence** — 8-page typewriter narrative setting up the story
- **Animated Sprites** — 4-frame walk cycles with arm/leg movement for all characters
- **Procedural SFX** — Menu beeps, typing sounds, battle hits, victory/defeat fanfares
- **Scene Transitions** — Fade to black between all screens
- **Readable Terminals** — Lore scattered across the world (MegaCorp bulletins, runner logs, graffiti)
- **Portal/Crystal FX** — Animated pulsing portals and color-shifting crystals

---

## Project Structure

```
├── art/                    # All pixel art assets (generated procedurally via Python)
├── scenes/
│   ├── main_menu.tscn      # Title screen with theme selector
│   ├── intro_story.tscn    # Narrative intro sequence
│   ├── village.tscn         # Level 1: Void City
│   └── level2.tscn          # Level 2: The Core
├── scripts/
│   ├── player/
│   │   └── player_controller.gd
│   ├── npc/
│   │   ├── npc.gd           # Base NPC with riddle dialogue
│   │   ├── npc_level2.gd    # Level 2 NPC variant
│   │   └── philosopher.gd   # LLM-powered NPC
│   ├── battle/
│   │   └── battle_manager.gd
│   ├── animated_character.gd
│   ├── chat_ui.gd
│   ├── crystal_fx.gd
│   ├── dialogue_ui.gd
│   ├── hud.gd
│   ├── intro_story.gd
│   ├── inventory.gd          # Autoload
│   ├── level_manager.gd      # Autoload
│   ├── main_menu.gd
│   ├── pause_menu.gd
│   ├── portal_fx.gd
│   ├── save_manager.gd       # Autoload
│   ├── sfx.gd                # Autoload — procedural audio
│   ├── terminal.gd
│   ├── theme_applicator.gd
│   ├── theme_manager.gd      # Autoload
│   └── transition.gd         # Autoload — scene fade transitions
├── project.godot
├── .env.example
└── .gitignore
```

---

## Setup

### Requirements
- [Godot 4.6+](https://godotengine.org/download)
- OpenAI API key (optional — only needed for the Philosopher NPC)

### Running the Game

1. Clone the repository
   ```bash
   git clone https://github.com/Jorge-Polanco-Roque/void-city.git
   ```

2. Open the project in Godot 4.6
   ```bash
   cd void-city
   godot --editor --path .
   ```

3. (Optional) Configure the LLM-powered NPC — create `.env.local` in the project root:
   ```
   OPENAI_API_KEY=sk-your-key-here
   ```

4. Press F5 to play

---

## Technical Notes

- All pixel art was generated procedurally using Python scripts (not included in repo) — no external asset dependencies
- Audio is generated at runtime using `AudioStreamGenerator` — no audio files needed
- The Philosopher NPC makes HTTP requests to the OpenAI API directly from GDScript
- Save data is stored at `user://savegame.json`
- The game runs fullscreen with `canvas_items` stretch mode for resolution independence

---

## Credits

Built with [Godot Engine 4.6](https://godotengine.org) and [OpenAI API](https://platform.openai.com).

Game design, code, and art generation assisted by Claude (Anthropic).

---

## License

MIT
