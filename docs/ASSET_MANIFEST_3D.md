# LEVIATHAN — 3D Models & Realistic Audio Asset Checklist

Drop files into these exact lowercase `snake_case` paths. The game uses `ResourceLoader.exists()` so missing assets fall back safely until you upload them.

## 1. 3D Models (`res://assets/models/*.glb`)
Export from Blender (glTF 2.0 `.glb`), Y-up, facing `-Z`, origin at bottom center (or hinge pivot for turret heads/legs). Share 1–2 PBR trim-sheet textures (`512x512` or `1024x1024`).

### Titans & Legs
| Filename | Hierarchy / Notes | Triangle Budget |
| --- | --- | --- |
| `titan_hull.glb` | Main armored deck, smokestacks, bow ram, furnace core | 5,000–8,000 |
| `titan_leg.glb` | Articulated thigh/knee/foot (pivot at hip joint, instanced 4–6×) | 1,200–1,800 |
| `enemy_titan_tier1.glb` | Rival Warlord Titan (Tier 1) | 4,000–6,000 |
| `enemy_titan_tier2.glb` | Heavy Rival Warlord Titan (Tier 2) | 4,500–6,500 |

### Mounted Deck Turrets (Split Hierarchy: `Base` -> `Head` -> `Barrel` -> `Muzzle`)
| Filename | Role | Triangle Budget |
| --- | --- | --- |
| `deck_cannon.glb` | Main / autocannon turret with recoiling barrel | 800–1,200 |
| `deck_flak.glb` | Twin-barrel flak battery | 900–1,400 |
| `deck_harpoon.glb` | Twin harpoon winch launcher | 700–1,000 |

### Deck Buildings & World Fortresses
| Filename | Grid / Role | Triangle Budget |
| --- | --- | --- |
| `structure_sawmill.glb` | `3×2` Sawmill with spinning blade child | 1,000–1,500 |
| `deck_barracks.glb` | `2×2` Squad training bay | 900–1,400 |
| `deck_workshop.glb` | `2×2` Repair / upgrade bay | 900–1,400 |
| `deck_bunker.glb` | `2×2` Armored crew shelter | 600–900 |
| `structure_generator.glb` | `2×2` Boiler / coal generator | 800–1,200 |
| `structure_silo.glb` | `1×2` Resource stockpile | 500–800 |
| `enemy_fortress.glb` | Sector Castle (scaled/decorated for Tiers 1–3) | 2,500–4,000 |

### 3D Human Soldiers (1 Shared Skeleton + Swappable Gear)
| Filename | Animations / Notes | Triangle Budget |
| --- | --- | --- |
| `soldier_base.glb` | Rigged low-poly trench soldier (`Idle`, `Run`, `Attack`, `Die` via Mixamo/Blender) | 600–1,200 |
| `gear_rifle.glb` | Grapple Ranger rifle attachment | 150–300 |
| `gear_flamer.glb` | Boiler Breacher / Flamer pack + nozzle | 250–450 |
| `gear_shield_hammer.glb` | Vanguard / Bulwark heavy shield & maul | 200–400 |
| `gear_harpoon.glb` | Siege Harpooner launcher | 200–400 |
| `gear_worker_pack.glb` | Worker wrench + carry crate | 150–300 |

### 3D Projectiles
| Filename | Usage | Triangle Budget |
| --- | --- | --- |
| `canon_shell.glb` | Heavy artillery shell | 100–250 |
| `harpoon_spear.glb` | Tethered harpoon bolt | 150–300 |
| `rocket_shell.glb` | Flak / siege rocket | 150–300 |

---

## 2. Reused 2D Assets (`res://assets/sprites/*.png`) — Already in Repo!
- **UI Portraits (14 files):** `portrait_lyra.png`, `portrait_lord_vane.png`, `enemy_commander_portrait_alt.png`, `portrait_rifleman.png`, `portrait_vanguard.png`, `portrait_bulwark.png`, `portrait_breacher.png`, `portrait_harpooner.png`, etc.
- **3D Particle Billboards:** `vfx_sparks.png`, `muzzle_flash.png`, `impact_splatter.png`, `flak_burst.png`, `smoke_plume.png`, `vfx_fire_persistent.png`.

---

## 3. Realistic Mechanical Audio (`res://assets/audio/*.ogg` or `*.wav`)
**No duration limits, no retro/chiptune synths.**
- `titan_step_heavy.ogg` — hydraulic piston + ground thud
- `titan_engine_loop.ogg` — steady diesel/steam boiler rumble (looping)
- `anchor_drop.ogg` / `anchor_raise.ogg` — heavy iron chains + metallic lock
- `titan_stomp.ogg` — seismic slam + debris
- `heart_surge.ogg` — pressurized furnace roar + steam hiss
- `ram_charge.ogg` — diesel overdrive + steel crunch
- `cannon_fire.ogg` — heavy breech cannon blast
- `flak_fire.ogg` — rapid autocannon / flak thump
- `harpoon_fire.ogg` — pneumatic launch + chain rattle
- `rifle_shot.ogg` — crisp bolt/trench rifle crack
- `impact_metal.ogg` / `explosion_heavy.ogg` — shell detonation & shrapnel
- `repair_sparks.ogg` / `sawmill_loop.ogg` — welding sparks & industrial saw
- `ui_click_metal.ogg` — heavy brass switch click
