# Sprite drop folder

Drop transparent PNGs here using the exact lowercase snake_case filenames below (`res://assets/sprites/<id>.png`).
Missing files fall back to the built-in vector art, so you can add sprites one at a time.

pivot = pixel inside the PNG that maps to the node origin (feet for actors/trees, footprint centre for rocks/cliffs/veins). footprint = [rx, ry] ground ellipse in pixels at scale 1.

Variants: if `variants` > 1 the game also looks for `<id>_1.png` .. `<id>_N.png` and picks one per object (falls back to `<id>.png`).

Run `python3 tools/validate_sprites.py` to see which files are present or missing.

| File | Category | Size (px) | Pivot (px) | Footprint rx,ry | Variants | Notes |
|---|---|---|---|---|---|---|
| `pine_tree.png` | tree | 92x156 | 47,147 | 13,7 | 3 | Trunk base at pivot. Variants pine_tree_1..3. |
| `tree_stump.png` | tree | 46x30 | 23,23 | 13,7 | 1 | Shown after a tree is felled or crushed. |
| `tree_dead_charred.png` | tree | 110x156 | 55,144 | 14,7 | 1 | Scorched cinder biome tree. |
| `tree_snow_pine.png` | tree | 87x168 | 44,156 | 14,7 | 1 | Snowy mountain pine tree. |
| `cactus_cluster.png` | tree | 105x104 | 52,92 | 24,12 | 1 | Desert biome cactus cluster. |
| `ice_crystal_outcrop.png` | rock | 118x98 | 59,69 | 38,19 | 1 | Glacial crystal outcrop. |
| `bush.png` | terrain | 68x40 | 34,32 | 20,10 | 3 | Walk-through foliage; flattened by Titan legs. |
| `bush_flat.png` | terrain | 70x33 | 35,22 | 20,10 | 1 | Crushed bush. |
| `water_puddle_muddy.png` | tile | 140x66 | 70,33 | - | 1 | Muddy water puddle decal. |
| `rock_small.png` | rock | 104x76 | 51,55 | 41,21 | 3 | Destructible boulder. Variants rock_small_1..3. |
| `rock_large.png` | rock | 184x124 | 92,87 | 77,38 | 3 | Large destructible boulder / outcrop. |
| `rock_rubble.png` | rock | 90x42 | 45,25 | 40,18 | 1 | Remains of a broken rock. |
| `cliff.png` | cliff | 248x239 | 124,167 | 112,56 | 3 | Indestructible cliff blocking ground movement. |
| `coal_vein.png` | resource | 128x80 | 64,54 | 44,24 | 1 | Coal seam. Pivot at footprint centre. |
| `ore_vein.png` | resource | 130x72 | 65,48 | 44,24 | 1 | Iron ore vein. Pivot at footprint centre. |
| `terrain_grass.png` | tile | 240x129 | 120,64 | - | 1 | Isometric grassland ground tile. |
| `terrain_ash.png` | tile | 240x132 | 120,66 | - | 1 | Isometric volcanic ash ground tile. |
| `terrain_snow.png` | tile | 240x162 | 120,81 | - | 1 | Isometric snow ground tile. |
| `terrain_desert.png` | tile | 240x147 | 120,74 | - | 1 | Isometric desert sand ground tile. |
| `terrain_mud.png` | tile | 256x144 | 128,72 | - | 1 | Tiling fill for Mud Bog zones. |
| `terrain_highland.png` | tile | 256x144 | 128,72 | - | 1 | Tiling fill for Highland ridge zones. |
| `terrain_stone_road.png` | tile | 256x144 | 128,72 | - | 1 | Tiling fill for Stone Road segments. |
| `bridge_iron_plank.png` | bridge | 160x104 | 80,52 | - | 1 | Iron boarding gangplank / bridge section. |
| `bridge_stone_arch.png` | bridge | 156x152 | 78,76 | - | 1 | Stone road arch bridge. |
| `track_broken_rail.png` | prop | 144x93 | 72,46 | - | 1 | Broken railway track segment. |
| `wreck_supply_wagon.png` | prop | 140x100 | 70,70 | 48,24 | 1 | Destroyed supply wagon wreck. |
| `hazard_acid_pool.png` | hazard | 144x78 | 72,39 | 54,28 | 1 | Corrosive acid pool hazard. |
| `hazard_mine_cluster.png` | hazard | 108x59 | 54,30 | 36,18 | 1 | Proximity mine cluster hazard. |
| `hazard_spikes.png` | hazard | 108x97 | 54,85 | 38,18 | 1 | Iron spike barricade hazard. |
| `hazard_barbed_fence.png` | hazard | 120x92 | 60,81 | 42,20 | 1 | Barbed defense fence. |
| `spike_trap.png` | structure | 92x70 | 46,35 | - | 1 | Deck perimeter spike trap. |
| `debris_barbed_wire.png` | prop | 108x93 | 54,82 | 32,16 | 1 | Battlefield barbed wire tangle. |
| `debris_sandbags.png` | prop | 100x64 | 50,56 | 32,16 | 1 | Sandbag bunker cover. |
| `debris_sandbag_wall.png` | prop | 118x82 | 59,72 | 38,18 | 1 | Fortified sandbag barricade wall. |
| `debris_oil_drum.png` | prop | 68x62 | 34,55 | 22,11 | 1 | Oil drum debris cluster. |
| `debris_charred_log.png` | prop | 112x72 | 56,50 | 34,16 | 1 | Charred fallen log. |
| `prop_signal_beacon.png` | prop | 27x92 | 14,81 | - | 1 | Gateway / outpost signal beacon. |
| `pipe_pressure_valve.png` | prop | 54x49 | 27,24 | - | 1 | Steam pipe and brass pressure valve. |
| `deck_barracks.png` | structure | 136x136 | 68,120 | - | 1 | Deck Barracks & Crew Quarters module. |
| `deck_bunker.png` | structure | 92x64 | 46,56 | - | 1 | Obsidian Wall & Bunker cover module. |
| `deck_cannon.png` | structure | 108x96 | 54,84 | - | 1 | Deck cannon / autocannon turret. |
| `deck_flak.png` | structure | 100x109 | 50,96 | - | 1 | Anti-air Flak Battery turret. |
| `deck_harpoon.png` | structure | 116x107 | 58,94 | - | 1 | Heavy harpoon / ballista sponson. |
| `deck_workshop.png` | structure | 136x129 | 68,114 | - | 1 | Sawmill / Smeltery / Mint workshop module. |
| `heart_furnace.png` | structure | 168x168 | 84,148 | - | 1 | Central molten Heart Furnace core. |
| `radar_tower.png` | structure | 65x118 | 32,104 | - | 1 | Deck radar array tower. |
| `salvage_crane.png` | structure | 112x126 | 56,111 | - | 1 | Marketplace / repair crane module. |
| `searchlight_tower.png` | structure | 81x116 | 40,102 | - | 1 | Deck searchlight tower. |
| `structure_tent.png` | structure | 120x87 | 60,77 | - | 1 | Field tent / Supply Post / Medic station. |
| `structure_guard_tower.png` | structure | 69x128 | 34,113 | - | 1 | Fortified wooden/iron watchtower. |
| `structure_silo.png` | structure | 81x124 | 40,109 | - | 1 | Granary & Resource Silo. |
| `structure_water_pump.png` | structure | 114x112 | 57,99 | - | 1 | Boiler water pump / Mess Kitchen unit. |
| `structure_generator.png` | structure | 97x114 | 48,100 | - | 1 | Thermal generator / forge module. |
| `structure_barricade.png` | structure | 108x92 | 54,81 | - | 1 | Armored gate & heavy barricade. |
| `enemy_castle_tier1.png` | fortress | 320x320 | 160,224 | - | 1 | Tier 1 Timber Keep fortress. |
| `enemy_castle_tier2.png` | fortress | 340x307 | 170,215 | - | 1 | Tier 2 Obsidian Bastion fortress. |
| `enemy_castle_tier3.png` | fortress | 360x332 | 180,232 | - | 1 | Tier 3 Iron Citadel fortress. |
| `titan_hull.png` | titan | 820x562 | 410,281 | - | 1 | Player Titan armored chassis overlay. |
| `titan_leg.png` | titan | 104x240 | 52,16 | - | 1 | Player Titan articulated hydraulic leg. |
| `enemy_titan_tier1.png` | titan | 540x304 | 270,152 | - | 1 | Rival Hunter / Ambusher Titan chassis. |
| `enemy_titan_tier2.png` | titan | 640x360 | 320,180 | - | 1 | Rival Armored / Warlord Titan chassis. |
| `supply_crate.png` | crate | 46x41 | 23,20 | - | 1 | Field supply crate. |
| `supply_ammo_crate.png` | crate | 46x40 | 23,20 | - | 1 | Ammo supply crate. |
| `supply_repair_kit.png` | crate | 46x45 | 23,22 | - | 1 | Field repair kit. |
| `crate_ammo_stack.png` | crate | 56x51 | 28,45 | - | 1 | Stacked deck ammo crates. |
| `crate_coal.png` | crate | 36x34 | 18,30 | - | 1 | Coal cargo crate. |
| `crate_lumber.png` | crate | 36x35 | 18,31 | - | 1 | Lumber cargo crate. |
| `crate_steel.png` | crate | 36x35 | 18,31 | - | 1 | Steel ingot crate. |
| `salvage_scrap_pile.png` | crate | 92x61 | 46,30 | - | 1 | Salvageable scrap debris pile. |
| `worker.png` | actor | 22x44 | 11,42 | 9,5 | 1 | Deck/field worker. Feet at pivot. |
| `enemy_worker.png` | actor | 26x44 | 13,42 | 9,5 | 1 | Enemy lord worker. Feet at pivot. |
| `civilian.png` | actor | 19x40 | 10,38 | - | 3 | Deck civilian. Variants civilian_1..3. |
| `enemy_soldier_tier1.png` | actor | 29x42 | 14,40 | 11,6 | 1 | Enemy infantry tier 1 sprite. |
| `enemy_soldier_tier2.png` | actor | 28x46 | 14,44 | 12,7 | 1 | Enemy heavy soldier tier 2 sprite. |
| `unit_vanguard.png` | actor | 29x44 | 14,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_vanguard.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_bulwark.png` | actor | 29x44 | 14,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_bulwark.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_rifleman.png` | actor | 26x44 | 13,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_rifleman.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_breacher.png` | actor | 24x44 | 12,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_breacher.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_harpooner.png` | actor | 29x44 | 14,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_harpooner.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_artisan.png` | actor | 24x44 | 12,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_artisan.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_sky_drifter.png` | actor | 36x44 | 18,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_sky_drifter.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_forest_ranger.png` | actor | 27x44 | 14,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_forest_ranger.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_canyon_miner.png` | actor | 28x44 | 14,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_canyon_miner.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_peak_stormguard.png` | actor | 30x44 | 15,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_peak_stormguard.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_desert_lancer.png` | actor | 33x44 | 16,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_desert_lancer.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `unit_ice_berserker.png` | actor | 33x44 | 16,42 | 11,6 | 1 | Combat unit sprite (scaled per role). |
| `portrait_ice_berserker.png` | portrait | 96x120 | 0,0 | - | 1 | Unit card & HUD portrait. |
| `portrait_lyra.png` | portrait | 96x120 | 0,0 | - | 1 | Navigator Lyra portrait. |
| `portrait_lord_vane.png` | portrait | 96x120 | 0,0 | - | 1 | Enemy Warlord Vane portrait. |
| `enemy_commander_portrait_alt.png` | portrait | 120x120 | 0,0 | - | 1 | Alternate Enemy Commander portrait. |
| `explosion_sheet.png` | vfx | 144x144 | 72,72 | - | 1 | 6-frame horizontal explosion spritesheet (6x1). |
| `flak_burst.png` | vfx | 88x88 | 44,44 | - | 1 | Anti-air flak detonation burst. |
| `muzzle_flash.png` | vfx | 46x46 | 23,23 | - | 1 | Cannon / rifle muzzle flash. |
| `impact_splatter.png` | vfx | 54x54 | 27,27 | - | 1 | Hit splatter impact VFX. |
| `smoke_plume.png` | vfx | 50x64 | 25,56 | - | 1 | Rising steam / smoke plume. |
| `vfx_fire_persistent.png` | vfx | 71x64 | 36,56 | - | 1 | Persistent flame blaze VFX. |
| `vfx_scorch_mark.png` | vfx | 110x66 | 55,33 | - | 1 | Ground blast scorch decal. |
| `vfx_sparks.png` | vfx | 58x54 | 29,27 | - | 1 | Hammer / armor spark burst. |
| `vfx_tank_tracks.png` | vfx | 72x44 | 36,22 | - | 1 | Heavy tread / leg track mark. |
| `foot_crater.png` | vfx | 78x57 | 39,28 | - | 1 | Titan footstep ground crater. |
| `ground_blast_crater.png` | vfx | 96x55 | 48,28 | - | 1 | Shell impact ground crater. |
| `canon_shell.png` | projectile | 34x21 | 17,10 | - | 1 | Artillery cannon projectile. |
| `harpoon_spear.png` | projectile | 54x26 | 27,13 | - | 1 | Harpoon grapple spear head. |
| `rocket_shell.png` | projectile | 29x34 | 14,17 | - | 1 | High-explosive rocket shell. |
| `fuel_tank.png` | prop | 44x43 | 22,38 | - | 1 | Pressurized furnace fuel canister. |
