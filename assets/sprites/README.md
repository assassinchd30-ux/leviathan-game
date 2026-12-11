# Sprite drop folder

Drop transparent PNGs here using the exact filenames below (`res://assets/sprites/<id>.png`).
Missing files fall back to the built-in vector art, so you can add sprites one at a time.

pivot = pixel inside the PNG that maps to the node origin (feet for actors/trees, footprint centre for rocks/cliffs/veins). footprint = [rx, ry] ground ellipse in pixels at scale 1.

Variants: if `variants` > 1 the game also looks for `<id>_1.png` .. `<id>_N.png` and picks one per object (falls back to `<id>.png`).

Run `python3 tools/validate_sprites.py` to see which files are still missing.

| File | Category | Size (px) | Pivot (px) | Footprint rx,ry | Variants | Notes |
|---|---|---|---|---|---|---|
| `pine_tree.png` | tree | 92x156 | 47,147 | 13,7 | 3 | Trunk base at pivot. Optional variants pine_tree_1..3. |
| `tree_stump.png` | tree | 40x32 | 20,24 | 13,7 | 1 | Shown after a tree is felled or crushed. |
| `bush.png` | terrain | 56x40 | 28,32 | 20,10 | 3 | Walk-through foliage; flattened by Titan legs. |
| `bush_flat.png` | terrain | 60x24 | 30,16 | 20,10 | 1 | Crushed bush. |
| `rock_small.png` | rock | 104x76 | 51,55 | 41,21 | 3 | Destructible boulder. Scaled by footprint rx / 41. |
| `rock_large.png` | rock | 180x130 | 90,88 | 77,38 | 3 | Large destructible boulder / outcrop. |
| `cliff.png` | cliff | 260x200 | 130,138 | 112,56 | 3 | Indestructible cliff, blocks line of sight below height tier 1. |
| `rock_rubble.png` | rock | 90x40 | 45,24 | 40,18 | 1 | Remains of a broken rock. |
| `coal_vein.png` | resource | 128x80 | 64,54 | 44,24 | 1 | Coal seam. Pivot at footprint centre. |
| `ore_vein.png` | resource | 130x72 | 65,48 | 44,24 | 1 | Iron ore vein. Pivot at footprint centre. |
| `terrain_mud.png` | tile | 256x128 | 128,64 | - | 1 | Optional tiling fill for Mud Bog zones. |
| `terrain_highland.png` | tile | 256x128 | 128,64 | - | 1 | Optional tiling fill for Highland ridge zones. |
| `terrain_stone_road.png` | tile | 256x128 | 128,64 | - | 1 | Optional tiling fill for Stone Road segments. |
| `worker.png` | actor | 32x40 | 16,38 | 9,5 | 1 | Deck/field worker. Feet at pivot. |
| `enemy_worker.png` | actor | 32x40 | 16,38 | 9,5 | 1 | Enemy lord worker. Feet at pivot. |
| `civilian.png` | actor | 30x34 | 15,32 | - | 1 | Fallback civilian. Optional civilian_<profession>. |
| `unit_vanguard.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_vanguard.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_bulwark.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_bulwark.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_rifleman.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_rifleman.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_breacher.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_breacher.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_harpooner.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_harpooner.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_artisan.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_artisan.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_sky_drifter.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_sky_drifter.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_forest_ranger.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_forest_ranger.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_canyon_miner.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_canyon_miner.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_peak_stormguard.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_peak_stormguard.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_desert_lancer.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_desert_lancer.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
| `unit_ice_berserker.png` | actor | 34x40 | 17,38 | 11,6 | 1 | Combat unit sprite (scaled per unit). |
| `portrait_ice_berserker.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card portrait. |
