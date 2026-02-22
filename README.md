# Rogue Game (Go)

A terminal-based roguelike game featuring procedural level generation and a save system.

## Project Goals

- Implement a console game in Go, emphasizing testable and readable code  
- Practice layered architecture and separation of concerns  
- Design an extensible entity system (monsters, items, effects)  
- Learn terminal interaction using `tcell`  
- Implement core game mechanics: combat, movement, world generation, and difficulty balancing  
- Collaborate in a two-person team using Git, merge requests, and mandatory code reviews  

## Tech Stack

- **Go 1.24.4**  
- **github.com/gdamore/tcell/v2** — terminal handling  
- **JSON Lines** — format for stats and save data  
- **Makefile** — project build and execution  

## Quick Start

```bash
git clone https://github.com/alrch/rogue_game_go  
cd rogue_game_go

# Build and run via Makefile
make run

# Or run directly with Go
go run ./cmd/rogue_game/main.go
```

The game launches in full-screen terminal mode.  
Debug logs are written to `debug.log`.

## Features

### Procedural Generation
- 21 unique levels  
- Grid of 3×3 rooms (configurable via settings)  
- Straight or winding corridors  
- Locked doors requiring corresponding keys (with accessibility validation)

### Character System
- Player character with health, strength, and agility  
- 6 monster types with distinct behaviors  
- Status effects: sleep, invisibility, tricks

### Inventory
- Backpack with up to 9 slots  
- Consumables: food, potions, scrolls  
- Weapons with permanent stat bonuses

### Combat System
- Turn-based battles within 1-cell radius  
- Hit chance based on agility  
- Damage scaled by strength (or % of max HP for vampires)

### Progression
- Level-up system for character stats  
- Dynamic difficulty scaling based on resource consumption  
- Persistent stats and high-score leaderboard

### Save System
- Manual save at any time (outside combat)  
- Auto-load most recent save on startup  
- Automatic deletion of save file after loading (permadeath-inspired)

## Architecture

The project follows **layered architecture** principles and adheres to the standard Go project layout.

### High-Level Overview

```md
┌───────────────┐
│   Presentation│  tcell UI + controllers
│   (screen)    │
└───────┬───────┘
        │
        ▼
┌────────────────────┐
│    Application     │
│  • Game loop       │
│  • Level logic     │
└───────┬────────────┘
        │
        ▼
┌────────────────────┐
│    Domain Layer    │
│  • Entities        │
│  • Combat          │
│  • Movement        │
│  • World gen       │
└───────┬────────────┘
        │
        ▼
┌────────────────────┐
│ Data / Persistence │
│ • JSON Lines files │
│ • Stats & saves    │
└────────────────────┘
```

### Project Structure

```md
cmd/                — entry point
internal/
  app/              — main game loop
  config/           — game constants & settings
  domain/           — core business logic
    entities/       — player, monsters, items
    character/      — combat & movement logic
    generation/     — level generation
  presentation/     — UI & input handlers
  logger/           — logging utilities
  ds/               — MST (Minimum Spanning Tree) algorithm
datalayer/          — file I/O (saves, stats)
```

## Layers & Responsibilities

### Domain
- Core models: `GameSession`, `Player`, `Monster`, `Item`, `MapShot`  
- Combat logic: `FightProcess`, `DoDamage`, `isHitMissed`  
- Movement: `MoveUnit`, `CalcMonsterPosTowardPlayer`  
- Generation: rooms, corridors, items, monsters, doors/keys  
- Validation: state consistency, collisions, path accessibility

### Presentation
- Fog-of-war map rendering  
- Input handling via `tcell.EventKey`  
- UI for inventory, stats, combat feedback  
- Menus: start, load, quit, stats

### Data Layer
- **JSON Lines** format: one JSON object per line  
- Saves: `GameSave` (full session + metadata)  
- Stats: `GameStats` (treasures collected, completion time)  
- Sorting: by treasure count, save timestamp

### Configuration
- All game parameters centralized in `internal/config`  
- Two generation modes: `CenteredGeometry` and "dancing"  
- Balance controls: `BalanceLevelDifficultyCoefStep`, `BalanceCheckPerLevel`

## Controls

| Key   | Action                        |
|-------|-------------------------------|
| W/A/S/D | Move                         |
| H     | Use weapon                    |
| J     | Eat food                      |
| K     | Drink potion                  |
| E     | Use scroll                    |
| Q     | Save and quit                 |
| L     | Force level advance (for testing) |

In item selection menus:  
- `0` — cancel or unequip weapon  
- `1–9` — select item from list

## Testing

The project includes:
- Unit tests for generation algorithms (`internal/ds/mst.go`)  
- Integration tests for combat and movement logic  
- Manual balance verification  

```bash
go test ./...
```

> ⚠️ A comprehensive automated test suite is planned for upcoming releases.

## Next Steps

- Add **unit tests** for combat and generation logic  
- Work out more informative comments
- Integrate **sound effects** (via terminal bells or external library)  
- Externalize **configuration** to YAML/JSON with DI support  
- Set up **CI pipeline** for builds and tests  
- Provide a **Docker image** for cross-platform execution
- Provide 3D game version

## Quick Rules

- Goal: Survive all 21 levels, collect as much treasure as possible.  
- Each level is a maze of rooms connected by corridors.  
- Doors are locked—you must find the matching key to proceed.  
- Monsters attack when you enter their vicinity; combat triggers automatically.  
- Damage and hit chance depend on your Strength and Agility.  
- Your inventory holds up to 9 items: weapons, food, potions, scrolls, and keys.  
- Food restores health; potions grant temporary buffs; scrolls trigger instant effects.  
- Defeating monsters grants XP, allowing you to level up stats.  
- You may save anytime (except during combat) and resume later.  
- Saves are deleted after loading—each run is unique.