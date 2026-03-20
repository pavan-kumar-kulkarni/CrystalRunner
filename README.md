# ⚡ Crystal Runner

A **2D top-down action/collection game** built from scratch in **Godot 4.6** using **GDScript**. Demonstrates professional game development patterns including signal-driven architecture, finite-state enemy AI, dynamic difficulty scaling, and polished game-feel systems.

> Built as a portfolio work sample showcasing Godot Engine expertise.

---

## 🎮 Gameplay

Navigate your 🏃 character through a dark arena. Collect all 💎 crystals while dodging 💀 skull enemies that patrol and chase you. Each crystal you collect makes the enemies faster. You have only **3 hearts** — survive long enough to grab them all!

**Controls:** Arrow keys to move | **R** to restart

---

## 🛠 Technical Highlights

### Architecture & Patterns
- **Signal-driven design** — `health_changed`, `died`, `damaged`, `collected` signals decouple game systems
- **Scene composition** — reusable `.tscn` scenes for Player, Enemy, and Collectible, instanced in the main scene
- **Game state management** — centralized game manager handles win/lose conditions, UI updates, and scene restart
- **Clean separation of concerns** — each script handles one responsibility (movement, AI, collection, orchestration)

### Godot-Specific Features
- **CharacterBody2D** physics with `move_and_slide()` for player and enemies
- **Area2D** collision detection for collectible pickups
- **Camera2D** with position smoothing and arena limit clamping
- **CanvasLayer** UI overlay independent of world camera
- **AudioStreamPlayer** nodes with runtime WAV loading and looping background music
- **@export** variables for designer-tunable parameters (speed, health, detection range)
- **@onready** node references following Godot best practices
- **Groups** system for cross-scene node discovery (`player` group)

### Game Feel & Polish
- **Screen shake** on damage with intensity decay
- **Invulnerability blink** — rapid opacity toggling during i-frames
- **Smooth acceleration/deceleration** — `move_toward()` for momentum-based movement
- **Floating crystal animation** — sine-wave bob + scale pulse with randomized phase offsets
- **Dynamic difficulty** — enemies speed up 8% per crystal collected
- **Heart-based HP display** — ❤️/🖤 visual health indicator
- **Live timer** — tracks completion time displayed on win screen
- **Styled win/lose panels** — colored overlay popups with game statistics

### Enemy AI (Finite State Machine)
- **PATROL state** — wanders randomly, picks new direction every 1.5–3.5 seconds
- **CHASE state** — activates when player enters detection range (500px), pursues with smooth acceleration
- **Hysteresis** — only returns to patrol at 130% of detection range to prevent flickering
- **Difficulty scaling** — `increase_difficulty()` API called by game manager per collection event

---

## 📁 Project Structure

```
CrystalRunner/
├── project.godot              # Engine config (Godot 4.6, 1280×720, canvas_items stretch)
├── scenes/
│   ├── main.tscn              # Game scene — arena, walls, pillars, collectibles, enemies, UI
│   ├── player.tscn            # CharacterBody2D + emoji label + collision + camera
│   ├── enemy.tscn             # CharacterBody2D + emoji label + collision
│   └── collectible.tscn       # Area2D + emoji label + collision
├── scripts/
│   ├── main.gd                # Game manager — state, UI, audio, difficulty, win/lose
│   ├── player.gd              # Movement, health, screen shake, invulnerability blink
│   ├── enemy.gd               # Patrol/chase FSM, detection range, difficulty scaling
│   └── collectible.gd         # Pickup detection, bob animation, signal emission
├── audio/
│   ├── bg_music.wav           # Ambient pad loop (procedurally generated)
│   ├── collect.wav            # Crystal pickup chime
│   ├── win.wav                # Victory jingle
│   ├── lose.wav               # Defeat sound
│   └── hit.wav                # Damage impact
└── .gitignore
```

---

## 🚀 How to Run

1. Install [Godot 4.6+](https://godotengine.org/download)
2. Clone this repository
3. Open the project in Godot (`Project > Import > select project.godot`)
4. Press **F5** to play

---

## 💡 Design Decisions

| Decision | Rationale |
|---|---|
| **GDScript over C#** | Tighter engine integration, faster iteration, idiomatic for Godot |
| **Signals over direct calls** | Loose coupling enables independent testing of each system |
| **@export for tuning** | Designers can adjust balance in the Inspector without touching code |
| **Emoji rendering** | Cross-platform visuals via system fonts — no external asset dependencies |
| **Procedural audio** | Self-contained project with zero third-party assets |
| **3 HP (not 5)** | Tighter difficulty creates urgency — every hit matters |

---

## 🔧 Built With

- **Godot Engine 4.6.1** — open-source game engine
- **GDScript** — Python-like scripting language native to Godot
- **No external assets** — all visuals (emoji), audio (procedural WAV), and code are original

---

*Developed as a technical portfolio piece demonstrating Godot 4 proficiency.*
