# ANTIGRAVITY MASTER INSTRUCTIONS — LEVIATHAN 3D & 2D (OFFLINE-ONLY)

Read `docs/ARCHITECTURE_3D.md`, `docs/ASSET_MANIFEST_3D.md`, and `docs/HUD_AND_3D_BLUEPRINT.jpg` completely before editing any file.

## Non-Negotiable Rules
1. **OFFLINE-ONLY FIRST:** Do NOT add multiplayer, online lobbies, WebSockets, or backend networking. Support offline **Campaign**, **Normal Skirmish**, **Survival**, and **Offline Titan vs. AI Rival Titan**.
2. **MODULARITY:** Never exceed ~350 lines per `.gd` script. Keep every entity (`Titan3D`, `DeckTurret3D`, `Unit3D`, `Worker3D`, `Enemy3D`, `MobileHUD`) in its own scene and script under `scenes_3d/` and `scripts_3d/`.
3. **PRESERVE LEGACY 2D SAFELY:** Do not delete `data/*.json`, `assets/sprites/portrait_*.png`, `export_presets.cfg`, or `.github/workflows/build-android.yml`. Keep old 2D files isolated or on a `legacy-2d` branch while ensuring existing 2D scripts (`scripts/main.gd`) remain bug-free.
4. **SWAP-READY 3D ASSETS:** Every 3D unit, Titan part, turret, and building must check `AssetLoader.load_glb("res://assets/models/<name>.glb")` using `ResourceLoader.exists()`. If the `.glb` is not present yet, build a clean metallic Steam-Diesel procedural 3D fallback mesh matching the exact pivot hierarchy (`Base -> Head -> Barrel -> Muzzle`)—**never** leave flat brown/tan placeholder rectangles or stray lines.
5. **100% CLEAN TEARDOWN:** Returning to `MainMenu3D` (or `MainMenuOverlay` in 2D) from any mode must stop all timers, battle audio loops, and signals, reset `Engine.time_scale = 1.0`, and free all spawned nodes with zero orphan leaks.
6. **STRICT AUDIO POLICY:** Never add clip-length/duration filtering. Never synthesize retro/arcade/chiptune/DOOM-style cues. Use realistic mechanical/combat `.ogg`/`.wav`/`.mp3` clips from `res://assets/audio/` with safe fallback.
7. **ANDROID PERFORMANCE:** Target `FPS 24+` minimum on mid-range Android devices (`Mobile` renderer, pooled projectiles/VFX, throttled AI/HUD updates, `MultiMeshInstance3D` for props).
8. **GODOT VERSION SYNC:** Ensure `project.godot` and `.github/workflows/build-android.yml` use the exact same Godot 4 release so `leviathan-debug.apk` builds cleanly in GitHub Actions.
9. **REAL INTERACTIVITY (ZERO DUMMY BUTTONS):** Every HUD button, deck building, turret, worker, squad command (`Rally`, `Focus Target`, `Deploy`, `Extract`), and Titan ability (`Anchor`, `Stomp`, `Ram Charge`, `Harpoon Yank`, `Heart Surge`) must execute real gameplay mechanics with visual/audio feedback—never static or decorative UI.
10. **COMPACT 72% DECK SIZES & EXACT BLUEPRINT MATCH:** Scale deck tiles, buildings, and weapon sponsons to **72% compact footprint** so multi-floor decks (F1–F3) never clip or crowd the hull, and match the layout, silhouette, and HUD proportions shown in `docs/HUD_AND_3D_BLUEPRINT.jpg`.
11. **MANDATORY PNG SPRITE RENDERING (ZERO GEOMETRIC PLACEHOLDERS):** Every 2D/UI building, sponson weapon, soldier unit, worker, hero, portrait, Titan hull/leg part, fortress structure, and terrain prop MUST load and render its matching `.png` texture from `assets/sprites/` via `sprite_manifest.json` (`SpriteManifest.get_texture(sprite_id)`). Never render colored rectangles, circles, or procedural polygon fallbacks when a `.png` asset exists in `assets/sprites/`.
12. **DISTINCT GAME MODE INITIALIZATION (CAMPAIGN VS. NORMAL VS. SURVIVAL):** Never share identical spawn coordinates, starter decks, or map setups across modes in `scripts/main.gd`, `data/game_modes.json`, or `BattleSession3D`:
    - **Campaign:** Starts at `sector_spawn_pos` (`Vector2(-950, 120)`) with Tier 1 starter hull, guided objectives, active Enemy Fortress, and full campaign carry-over.
    - **Normal Skirmish:** Spawns at `_forest_ground.sector_spawn_pos + Vector2(-280.0, -220.0)` with a pre-built Sawmill, Autocannon sponson, 2 starter escort soldiers (`vanguard`, `rifleman`), and an accelerated Rival Titan encounter (`_auto_spawn_timer = 6.0`).
    - **Survival Arena:** Centers the Titan at `Vector2.ZERO` in an open defense arena, hides/disables Campaign Enemy Fortresses (`fort.is_destroyed = true; fort.visible = false`) and Enemy Lords (`_enemy_lord.is_defeated = true`), pre-equips perimeter Obsidian Walls + twin Autocannons + extra building stockpiles (`180` Coal, `75` Lumber, `24` Planks), and spawns escalating radial waves after the 16s prep countdown.

---

## Execution Milestones (Build & Verify One at a Time)

### Milestone 1 — App Shell, Offline Modes & Clean Teardown
- Create `scripts_3d/core/constants.gd`, `data_registry.gd`, `asset_loader.gd`, `audio_controller.gd`, `event_bus.gd`, and `app_root.gd`.
- Create `scenes_3d/MainMenu3D.tscn` with 4 working offline mode buttons (`Campaign`, `Normal Skirmish`, `Survival`, `Titan vs. AI Rival Titan`) reading `data/game_modes.json`.
- Create `scenes_3d/BattleSession3D.tscn` with a working `Pause -> Return to Main Menu` flow and verify zero leaked timers, audio loops, or signals across 5 consecutive enter/exit cycles.

### Milestone 2 — Walking 3D Leviathan Titan, Deck Grid & Turrets
- Build `scenes_3d/Titan3D.tscn`: articulated 3D hull + 4–6 alternating legs with grounded foot placement, hull suspension bounce, ground dust VFX, and furnace glow.
- Implement `Raise/Drop Anchor`, `Stomp`, `Heart Surge`, `Ram Charge`, and `Repair Deck` using stats from `data/titan_config.json`, `data/structures.json`, and `data/weapons.json`.
- Build snap-to-grid 3D deck placement including `Sawmill (3x2)` (`structure_sawmill.glb` / fallback) and animated 3D turrets (`deck_cannon`, `deck_flak`, `deck_harpoon`) with target tracking, barrel recoil, and pooled 3D projectiles + impact VFX.

### Milestone 3 — 3D Human Squads, Workers & Economy
- Build `scenes_3d/Unit3D.tscn` and `Worker3D.tscn` using `NavigationAgent3D` on a 3D `NavigationRegion3D` battlefield.
- Support the core human roster from `data/units.json` (`vanguard`, `bulwark`, `rifleman`, `breacher`, `harpooner`) with facing, walk/attack animation triggers, muzzle flash, carried resource crates while hauling, and repair/harvest sparks.
- Wire full economy flow (Coal, Lumber/Planks, Steel, Food/Morale) and interactive touch selection (`tap-to-select`, `Select All`, `tap-ground-to-move`, `1-finger pan`, `2-finger pinch-zoom`).

### Milestone 4 — Offline AI, All 4 Modes & Mobile HUD Polish
- Implement `RivalTitan3D.tscn`, `EnemyFortress3D.tscn`, and `EnemyAI3D` (wave spawner for Survival, Castle + Rival Titan for Normal, 1v1 Titan duel, and Campaign mission progression + Lyra/Vane portrait dispatches).
- Finalize `scenes_3d/MobileHUD.tscn` with edge-anchored non-blocking layout, top-bar alerts, working minimap tap-to-pan, `1x`/`2x` speed toggle, audio toggle, and pause menu.

### Milestone 5 — Game Mode Separation, Mandatory PNG Sprites & 72% Deck Polish
- Patch `scripts/main.gd` (`_start_normal_mode`, `_start_survival_mode`) and `data/game_modes.json` per **Rule 12** so Campaign, Normal Skirmish, and Survival Arena each launch with distinct coordinates, starter decks, units, and map states.
- Audit every key in `sprite_manifest.json` per **Rule 10 & Rule 11** so every building, sponson, unit, worker, portrait, Titan part, and prop renders its real `.png` texture from `assets/sprites/` scaled cleanly to 72% compact deck proportions.

### Milestone 6 — Final Verification & Android APK Build
- Run a static and headless Godot check confirming zero missing-asset paths (`.png`, `.glb`, `.ogg`/`.wav`/`.mp3`), zero broken signal connections, zero syntax errors, and valid `.github/workflows/build-android.yml` export for `leviathan-debug.apk`.
- Report every created/modified file and verification result.

- ## Rule 13: Exact Visual Parity with `docs/HUD_AND_3D_BLUEPRINT.jpg`
- **No Empty Flat Grids:** Render raised armored perimeter deck battlements, corner gun-sponson housings, metallic deck-plate rivets, cargo crates, and warm orange furnace/muzzle lighting on the Titan hull so the deck never looks like a flat untextured grid.
- **Populated Starter Decks in Skirmish & Survival:** Normal Skirmish and Survival Arena MUST spawn with pre-placed functional structures visible immediately on frame 1 (Sawmill with log conveyor, Perimeter Obsidian Walls, Twin Autocannon sponsons, and active Workers/Soldiers on deck) matching `docs/HUD_AND_3D_BLUEPRINT.jpg`.
- **Zero Fallback Rectangles:** Before completing Milestone 5 or 6, run an automated check verifying every `sprite_id` and `model_id` loads a real `.png` or `.glb`/textured 3D mesh—any flat colored rectangle or untextured box is a build failure.

- ## Rule 14: Complete Blueprint-to-Code Feature Sync (`docs/HUD_AND_3D_BLUEPRINT.jpg`)
- Every visual element in `docs/HUD_AND_3D_BLUEPRINT.jpg` MUST be a live, functional gameplay system—never static scenery:
  1. **Deck Architecture:** Render raised armored perimeter battlements (providing cover bonus), corner sponson housings, deck crane/coal hopper props, and glowing central Heart Furnace core.
  2. **Animated Machinery & Crew:** Sawmill blades and log conveyors animate while milling planks; workers visibly weld/hammer damaged structures; squads crouch/fire behind walls and cross harpoon bridges.
  3. **Exact 4-Corner HUD:** Match the Top-Left stacked dark-brass resource/tier cards (`LEVIATHAN TIER`, `COAL/LUMBER/PLANKS`, `ORE/STEEL/CORES/FOOD/MORALE`, `WAR WALKER`), Top-Center `LIVE TITAN BALANCE` tilt meter + mission pill, Top-Right red `NEXT RAID WAVE` alert + circular radar + `LYRA` portrait badge, Bottom-Left `F1/F2+/F3+` + `BUILD` + `REPAIR DECK`, Bottom-Center 6 illustrated `SQUAD` cards (`Vanguard`, `Bulwark`, `Ranger`, `Breacher`, `Drifter`, `Harpooner`), and Bottom-Right ability cluster (`Stomp`, `Heart Surge`, `Ram Charge`, `Roam Gather`, `Fire Harpoons`, `Raise Anchor`).
