# LEVIATHAN — Single Source of Truth

LEVIATHAN is a **100% offline Android APK** built in **Godot 4.7.2-stable (GDScript)**. There is no cloud backend and no Supabase integration.

---

## Locked Technical Rules

### 1. Engine & Performance
- **Engine:** Godot `4.7.2-stable`
- **Language:** GDScript
- **Renderer:** Mobile renderer (Vulkan)
- **Performance Target:** Stable 60 FPS on mid-range Android devices
- **Distribution:** 100% offline Android `.apk` (arm64-v8a)

### 2. Perspective & World Grid
- **Projection:** 2.5D isometric
- **Tile Size:** 2:1 diamond tiles (`128x64` px)
- **Depth Ordering:** Y-sorting enabled on world layers and actors

### 3. UI Ergonomics & Controls
- **Orientation:** Landscape mobile layout
- **Viewport & Scaling:** `1920x1080` base viewport, `canvas_items` stretch mode, `expand` stretch aspect
- **Safe Area:** Respect `DisplayServer.get_display_safe_area()` margins for camera cutouts, notches, and rounded corners
- **HUD Layout:** Collapsible HUD drawers to keep the battlefield unobstructed
- **Input:** Touch-only controls (mouse-to-touch emulation enabled for desktop testing):
  - **Drag:** Pan camera
  - **Pinch:** Zoom camera
  - **Tap-and-Drag:** Deploy units / structures

### 4. Visual Palette
| Role | Name | Hex |
| --- | --- | --- |
| Primary Background / Surfaces | Matte Charcoal | `#141518` |
| Primary Text / Highlights | Warm Ivory | `#F4EFE6` |
| Accents / Interactive Focus | Muted Rose-Gold | `#C88A6B` |

### 5. Data & Local Saves
- **Tunable Data:** All tunable gameplay numbers live in `/data/*.json` — never hardcode balance constants in scripts.
- **Offline Saves:** Local saves on Android are stored on-device (`user://`) and must include a `save_version` integer.
- **Forward-Safe Loading:** When loading saves, always merge onto defaults from `/data/*.json` so newly added fields fall back safely without breaking older saves.

---

## Project Folder Structure

- `/data` — Tunable JSON configs and default schemas (`*.json`)
- `/scenes` — Godot `.tscn` scenes (entry point: `scenes/Main.tscn`)
- `/scripts` — GDScript game logic and autoloads
- `/art` — Sprites, isometric tiles, shaders, and visual assets
- `/audio` — Sound effects and music
- `/ui` — HUD scenes, themes, and safe-area layout components
- `/docs` — Design notes and reference documentation

---

## Workflow Rule

1. Work on **one small step at a time**.
2. Explain changes in **plain English (3 sentences max)**.
3. Provide a short **"How to test it"** checklist.
4. **Stop** and wait for the user to say `"next"` before starting the next step.
