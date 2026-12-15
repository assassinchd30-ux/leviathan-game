# LEVIATHAN — Full 3D Redesign Architecture (Godot 4 Mobile)

## 1. Executive Decision: Clean 3D Rebuild, Keep the Good Data
The existing 2D codebase (`scripts/main.gd` at 8,915 lines, `scripts/titan_chassis.gd` at 4,329 lines, `scenes/Main.tscn` at 2,035 lines) is too monolithic to convert in place.

**Migration Strategy:**
1. Preserve the current 2D game untouched on a `legacy-2d` branch (or move old 2D scripts into `legacy_2d/` excluded from the build).
2. Keep and reuse:
   - `data/*.json` (`game_modes.json`, `units.json`, `structures.json`, `weapons.json`, `titan_config.json`, `campaign_missions_config.json`, `campaign_story_config.json`, `enemy_lords.json`)
   - `assets/sprites/portrait_*.png` and `enemy_commander_portrait_alt.png` (14 portraits for the 2D HUD and campaign dispatches)
   - `assets/sprites/vfx_*.png`, `muzzle_flash.png`, `impact_splatter.png`, `flak_burst.png`, `smoke_plume.png` (billboarded 3D particle textures)
   - `export_presets.cfg` and `.github/workflows/build-android.yml` (keep local Godot and CI on the exact same version, e.g. `4.7.2-stable` or `4.8-stable`).
3. Build the new **Full 3D** game cleanly under `scenes_3d/` and `scripts_3d/` with **strict modularity: no single script over ~350 lines**.

---

## 2. World Scale & Coordinate Conversion
All legacy `data/*.json` distances are in pixels (`range_px`, `move_speed`, `walk_bounds`).
Use a single global constant in `scripts_3d/core/constants.gd`:
- **`PX_TO_METERS = 0.025`** (`40 px = 1.0 meter` in 3D world space).
  - Example: `main_cannon.range_px = 1420` -> `35.5 meters`.
  - Example: `rifleman.range = 250` -> `6.25 meters`.
  - Example: `titan_config.walk_bounds` (`±1550 × ±1000 px`) -> `±38.75m × ±25.0m` arena.

---

## 3. Modular Scene Tree (100% Clean Teardown)
Never build gameplay inside the root scene. Always swap scenes cleanly through `AppRoot`:

```text
AppRoot (Node) [scripts_3d/core/app_root.gd]
├── SceneContainer (Node)           # Holds EITHER MainMenu3D OR BattleSession3D (never both)
│   ├── MainMenu3D.tscn             # Offline Mode Selector: Campaign / Normal / Survival / Rival Titan
│   └── BattleSession3D.tscn        # Instantiated fresh per match, queue_free()'d on exit
│       ├── WorldEnvironment & DirectionalLight3D
│       ├── CameraRig3D             # 1-finger pan, 2-finger pinch-zoom, smooth tilt, map bounds
│       ├── Terrain3D               # NavigationRegion3D + low-poly biome ground + MultiMesh props
│       ├── PlayerTitan3D.tscn      # Walking 3D hull, 4-6 articulated legs, deck grid, turrets
│       ├── RivalTitan3D.tscn       # Optional AI Warlord Titan (Normal / Rival Duel / Survival Boss)
│       ├── EnemyFortress3D.tscn    # Sector Castle (Tier 1-3)
│       ├── UnitsContainer          # 3D human squads, workers, enemies (NavigationAgent3D)
│       ├── ProjectilesPool         # Pre-allocated pooled 3D shells, harpoons, rockets
│       ├── VfxPool                 # Pooled sparks, muzzle flashes, flak bursts, dust
│       └── MobileHUD.tscn          # CanvasLayer: non-blocking edge-anchored touch UI
└── Autoloads (Singletons)
    ├── DataRegistry                # Loads & caches data/*.json with safe defaults
    ├── AssetLoader                 # ResourceLoader.exists() guard for all .glb, .png, .ogg/.wav
    ├── AudioController             # Realistic mechanical/combat SFX & loops (NO duration filters)
    ├── EventBus                    # Typed signals (cleared on teardown)
    └── SaveManager                 # Offline campaign carry-over & settings
```

### Mandatory Teardown Contract (`BattleSession3D.teardown()`)
Whenever returning to `MainMenu3D` or restarting a match:
1. Set `Engine.time_scale = 1.0` and `get_tree().paused = false`.
2. Stop all active `Timer` nodes and clear all pooled projectiles/VFX.
3. Call `AudioController.stop_all_battle_loops()` (engine rumble, sawmill loop, combat ambience).
4. Disconnect every session signal on `EventBus`.
5. `queue_free()` the entire `BattleSession3D` instance and wait one frame before loading `MainMenu3D`.

---

## 4. Full 3D Rendering & Android Performance Budget (`FPS 24+` Floor)
- **Renderer:** Godot 4 `Mobile` renderer, ETC2/ASTC VRAM compression enabled.
- **Triangle Budget:** Target **< 55,000 visible triangles** total on screen.
- **Shared Materials:** Use **1–2 shared PBR trim-sheet materials** (riveted steel, brass, dark iron, glowing furnace) across the Titan, deck buildings, and turrets to maximize batching.
- **Shared Humanoid Rig:** All 3D human soldiers (`vanguard`, `bulwark`, `rifleman`, `breacher`, `harpooner`, `worker`, `enemy_soldier`) share **1 low-poly skeleton** (`600–1,200 tris`, 4 clips: `Idle`, `Run`, `Attack`, `Die`), swapping helmet/backpack/weapon via `BoneAttachment3D`.
- **Throttled Ticks:** Run AI decisions, resource ticks, and HUD label refreshes at **4–10 Hz** (timer-driven), never per-frame in `_process`.
- **Environment Props:** Render trees, rocks, craters, and sandbags using `MultiMeshInstance3D`.

---

## 5. Mobile HUD Layout (Non-Blocking Touch Design)
- **Top Bar:** Compact resource readout (Coal, Lumber/Planks, Steel, Food/Morale), Titan HP, FPS counter, and corner Radar Minimap (tap-to-pan). Alert ticker sits **below the top bar**—never blocking the center battlefield.
- **Left Edge:** Collapsible Crew/Worker counter + Biome/Objective tracker.
- **Bottom-Left:** Core squad cards (with `portrait_*.png`), `Select All`, and worker recall/deploy.
- **Bottom-Right:** `Build` drawer (opens cleanly for `Sawmill (3x2)`, `Deck Cannon`, `Flak`, `Harpoon`, `Repair Deck`) + Titan action buttons (`Raise/Drop Anchor`, `Stomp`, `Heart Surge`, `Ram Charge`, `Fire Harpoons`) + `1x`/`2x` speed, audio toggle, and pause.

---

## 6. Strict Audio Rules
- **NO duration-based filtering or deletion** (`19s`, `20s`, or any clip-length cap is permanently forbidden).
- **NO retro, arcade, chiptune, FM-synth, or DOOM-style synthetic beeps.**
- Use realistic dieselpunk mechanical/impact `.ogg`/`.wav` clips loaded via `AssetLoader` with safe silent fallback if a clip is not yet uploaded.
