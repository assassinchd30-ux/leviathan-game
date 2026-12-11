# LEVIATHAN Master Brief: Aggression and Masterpiece Pass (`leviathan2.md`)

## 1. Rules for Gemini (read first)
- The owner has no coding experience. Explain every change in plain words, 3 sentences or fewer.
- Do one numbered step at a time. After each step give a short "How to test it" list and stop until the owner says "next".
- Use placeholder shapes and free sound first. Real art comes in Step 5.
- Commit to GitHub before every step. Never delete a working feature without asking.
- Every number lives in `/data/*.json` so the owner can tune the game without touching code.
- If the owner reports a bug, ask what they saw, then fix only that bug.
- The game is fully offline (the only exception is the optional rewarded-ad button).
- The game must run well on all Android phones, from old low-end to new flagships (section 13).
- Credit saving (important): the owner has limited Antigravity credits. Build each step in one pass. Do not re-read or rewrite files that already work. Ask at most one question per step. If a step is too big to finish, finish the must-haves first, then say what is left.

## 2. The vision
LEVIATHAN is an offline 2.5D isometric strategy game where your fortress stands on a colossal walking Titan. You march across hostile regions, build and defend a fully destructible deck, and fight rival Titans, castles, and cities. Your soldiers, upgrades, and buildings carry from mission to mission, but each new mission is bigger, stronger, smarter, and more dangerous than the last. The game starts easy and ends hardcore.
- Feeling: power, fear, mystery, and strategy, mixed differently in each mission.
- Fight control: a mix per mission: real-time tap abilities, tactical pause, and place-squads-then-watch.
- Mission length: varies, from short raids to long sieges.
- Resources: change per mission and get tighter as you advance.

## 3. Campaign structure and carry-over
- The campaign has chapters. Each chapter is one biome: Timber Forest, Cinder Ridge, Iron Wastes, then Silver Peaks, Ash Desert, and Glacial Ridge. Each chapter has 4 to 6 missions.
- Carry-over: soldiers, heroes, buildings, weapons, upgrades, Titan tier, and Heart Furnace level all move with the player into the next mission. Nothing is lost between missions.
- Scaling: every mission applies a strength multiplier to enemies (health, damage, numbers, speed, AI level, economy speed). It grows each mission and jumps at chapter starts. Put it in `/data/difficulty.json`.
- Mission end and the next map: show a short debrief (loot, region rewards, hero changes, story beat), save, and return to the main menu. The player taps Next Mission to start the next map.
- Each new map is larger and tougher: map size, resource nodes, enemy strength, and the number of rival cities and Titans all grow. Values live in `/data/maps.json`.
- Some missions add more rival cities or rival Titans, and some put several enemy lords against each other.

## 4. Difficulty curve and failure rule
- **Missions 1 to 3 (Easy and teaching):** Slow enemies, long build-up times, free repairs, auto-checkpoint on, frequent Lyra hints.
- **Missions 4 to 8 (Fair challenge):** Normal enemies, repairs cost resources, two attack directions at once.
- **Missions 9 to 14 (Hard):** Fast-building enemy armies, smarter AI, resource scarcity, heroes can be wounded.
- **Missions 15 and up (Hardcore):** No auto-checkpoint, no free repairs, heroes die permanently, ambushes from three or more sides.
- **Failure rule (overrides the old checkpoint rule):** If the Heart Furnace is destroyed, the mission restarts from its start unless the player has saved. Manual save slots and Quick Save always work. The auto-checkpoint exists only in the easy stage (a flag in `/data/difficulty.json`). Show a "Save before this fight?" prompt before every boss.

## 5. Mission templates
Each mission picks one main template plus one twist, so no two feel alike:
- **Siege (Power):** Crack a castle: destroy gates, towers, and the keep.
- **Survival (Fear):** Hold the deck for 10 Days against growing enemy armies.
- **Hunt (Tension):** A stealth Titan stalks you in fog. Find and kill it.
- **Race (Strategy):** Reach the next sector before a rival Titan or a doomsday timer.
- **Escort (Strategy):** Protect a convoy while enemies hit it.
- **Mystery (Discovery):** Explore ruins, read logs, choose what to do.
- **Boss (All):** A Warlord Titan with a real damage model.
- **Twists:** storm, night, low fuel, traitor on deck, three-way war, avalanche, wild beast, enemy superweapon countdown.

## 6. Enemy design
### 6.1 Enemy Titan types (tuned in `/data/enemies.json`)
- **Fast Hunter:** Chases you across sectors, rams legs, harasses with harpoons. Counter: Main Cannon, Ram Charge, chain cannons.
- **Armored Fortress:** Slow, heavy plating, many turrets, carries siege towers. Counter: Target weak seams and boilers, boarding raids.
- **Long-range Artillery:** Stays far away and shells your deck and legs. Counter: Glider raids, fast approach, flanking.
- **Stealth Ambusher:** Hides in fog, trees, or storms and strikes from the side. Counter: Radar upgrades, Lyra's warnings, searchlights.

### 6.2 Ways enemies attack your Titan
- Ladders and grapple hooks: raiders climb the hull. Tap or defend to cut them.
- Siege towers and bridges: towers roll up beside the Titan and drop a bridge onto the deck.
- Battering rams: hit the hull and legs. Armor and spikes reduce the damage.
- Gliders and air drops: enemy Sky-Drifters and drop pods land troops inside your defenses.
- Ground cannons: cannon crews on the terrain shell your legs, hull, and buildings.
- Harpoon lock: enemy Titans can lock onto you and pull.

### 6.3 Enemy lords with their own economies and armies
- Each enemy lord (a rival Titan captain, castle lord, or city lord) runs its own economy, like the lords in Stronghold Crusader. The lord's workers gather wood, stone, iron, coal, and food anywhere on the map. The lord builds barracks, forges, and towers, and trains its own army from its stockpile.
- The lord attacks when its army is ready, not on a fixed timer. A bigger economy means a bigger and earlier attack.
- Attacks leave the lord's rally point as organized groups: infantry first, then siege gear, then support. Lyra warns you when one marches.
- The player can stop it: raid enemy workers, burn stockpiles, destroy barracks, or take out the lord early. A starved lord attacks less. A rich lord replaces its losses fast.
- Later missions add more lords, faster economies, and lords who also fight each other. Tuning lives in `/data/enemy_lords.json` (gather rates, build lists, army size needed to attack, aggression).

### 6.4 Visible enemy strength
- Enemy strength is always visible, even from far away. Each enemy Titan, castle, and city shows a strength banner or icon with its army size and power, readable on the map and on the radar.
- Their armies are visible too: soldiers on the top floor of a Titan, inside a city, or marching across the land can all be seen.
- The enemy can see the player's growing strength the same way, so both sides decide whether to strike early or prepare. Fog of war still hides stealth Titans, ambush troops, and unscouted camps.

### 6.5 Terrain-based tactics and factions
- **Timber Forest:** Ambushes from tree cover, poison archers, fire arrows (Timber Wardens).
- **Cinder Ridge:** Lava vents, fire raiders, smoke screens (The Cinder Guild).
- **Iron Wastes:** Rockfall, flanking through canyons, heavy rams (The Ironclad Clan).
- **Silver Peaks:** Lightning strikes, glider raids, high-ground artillery (Storm-Spire).
- **Ash Desert:** Sandstorm raids, sand-skiff lancers, mirage decoys (Sun-Dune).
- **Glacial Ridge:** Ice-slide charges, blizzard stealth, ice-breaking rams (Frost-Fjord).

### 6.6 AI that gets smarter every mission
- The AI Director has levels (`AI 1` to `AI 10`), one step up per mission. Higher levels add: attacks targeting your weakest side and lightest defenses; counters to your favorite weapons (flak vs. gliders, shields vs. cannons); feints (small attack first, real attack from another side); targeting priority (boilers, legs, then Heart Furnace); retreat and regroup when losing, then return stronger.
- The AI never cheats on information in easy missions. In hardcore missions it may scout your layout. Rules live in `/data/ai.json`.

### 6.7 Cities and castles
- Cities and castles are enemy targets the player can siege. Each has walls, gates, towers, and a keep, with defenders that react to your attack. Destroying the keep ends the siege and gives loot. Castles also attack you with cannons and send out ladders and towers of their own.

## 7. Living world rules
- **Workers gather anywhere:** Workers can gather from anywhere on the current mission map (trees, ore, coal, stone, food, ruins, battlefield wreckage). No distance limit, and no need to be anchored. They walk there on their own and carry loads back to the Titan or to a Supply Post the player can build to shorten trips.
- **Workers can be attacked:** The player can attack enemy workers, and enemies can attack the player's workers. Wandering far is risky, so escort or defend them.
- **Titans never pass through each other:** Fix the glitch. Add solid collision shapes to every Titan, so colliding Titans, legs, and hulls push against each other, slow down, slide, and stop instead of overlapping.
- **People below the Titan change color:** Workers mining, walking, or cutting trees, and soldiers walking underneath the Titan, get a clear tint or outline (for example, a cool shadow tint plus a bright rim) so the player can always see them under the hull.
- **Soldiers can move on the land:** Squads can leave the deck, walk across the terrain, fight on the ground, and return.
- **Visible harpoon with an operator:** The harpoon launcher shows a crew member who aims and fires it. If the operator is killed, the harpoon stops until another takes over.
- **Cannons have operators too:** Every cannon shows its gunner. Operators can be killed, replaced, or promoted, and a hero operator makes the weapon stronger.

## 8. Player weapons and defenses
Every item belongs to a category. The Build Drawer shows category tabs. Items unlock as the campaign advances:
- **Attack:** Main Cannon, Twin Harpoons, Ram Charge, Harpoon Yank, Chain Cannons, Ballistae
- **Deck defense:** Walls, Gates, Turrets, Flak, Flamethrowers, Boiling Oil, Spike Traps
- **Hull defense:** Spiked Armor Plating, Steam Vents, Reinforced Legs
- **Titan actions:** Stomp and Shake (throws climbers off), Heart Surge
- **Utility:** Searchlights, Radar upgrades, Repair Drones, Medic stations
- **Economy:** Sawmill, Smelter, Mint, Granary, Poultry Coop, Marketplace
- **Heart Surge (new):** When the Heart Furnace is full of fuel and the player is under pressure, a button unleashes a short overdrive: stronger cannons, faster legs, glowing runes, and a roar. After it ends the Titan is slowed and overheating until it cools.

### 8.1 Auto-defense structures
- Defense structures fight by themselves (automatic, not manual): flak hits gliders, cannons hit towers and rams, flamethrowers and oil hit climbers, ballistae hit Titan parts.
- Range and arc: a visible range circle and a turn speed.
- Ammo and fuel: Coal, Steel, or oil supply, so the player must keep them stocked.
- Priority setting: tap a structure to set nearest, strongest, or weakest first.
- Crew bonus: a soldier or hero stationed there makes it stronger.
- Upgrades and repair: structures level up, can be destroyed, and workers repair them. Stats live in `/data/structures.json`.

## 9. Units and crew
- The existing 6-unit roster stays.
- **Sky-Drifter (glider soldier):** Launches from the deck, glides across gaps, drops bombs or lands behind enemy lines. Vulnerable in the air. Countered by flak and archers. Skills: Dive Ambush, Flare Blind, Quick Extract.
- **Regional soldiers:** Winning a region unlocks units from that terrain (forest rangers, canyon miners, peak lightning troops, desert lancers, ice berserkers).
- **Named heroes:** Your best soldiers get names, ranks, and traits and level up across missions. In hardcore stages they can die permanently.
- **Lyra (companion, or one trusted officer):** Gives advice, warns of ambushes, and has a bond meter that grows as you listen and make choices. High bond unlocks story scenes and a bonus ability.

## 10. Destruction, weather, and set pieces
- **Destruction:** Everything can be destroyed on both sides: walls, buildings, turrets, decks, legs, hull sections, and enemy parts. Destroyed parts leave debris, fire, and smoke. Damaged legs slow the Titan. Damaged boilers cut fuel efficiency. Repair costs resources.
- **Day, night, and weather:** Night lowers visibility and helps stealth Titans. Storms add lightning, wind that bends shells, and slick decks. Blizzards and sandstorms hide enemies. Both sides can use each hazard.
- **Big set pieces (a few per chapter):** Three-way Titan war (two enemy Titans fight each other and you); Avalanche or earthquake (the ground changes under you—move or take damage); Giant wild beast attack (a huge creature attacks Titans and decks); Enemy superweapon countdown (destroy the weapon or flee before it fires).

## 11. Bosses: more real
- Bosses use the same destruction system as everything else, not just a big health bar.
- The boss Titan is built from parts: legs, boilers, armor plates, weapon mounts, bridge, and Heart Furnace.
- Damage is physical: cutting a leg slows it; killing a boiler lowers its power; ripping plates exposes the interior.
- The boss has 2 or 3 phases that change its tactics (for example, shedding armor and becoming faster). Each boss has a signature move and a counter the player can discover.

## 12. Story, rewards, and endgame
- **Story:** Radio chatter for quick moments, cutscenes for major beats, ruin logs and memory fragments for mystery, and choices that change the outcome. The Heart Furnace is a living heart that wakes a little more each zone.
- **Rewards:** Each region gives items and soldiers from that terrain (for example, the Iron Wastes give heavy rams and canyon miners).
- **Boss Arena:** After the campaign, a menu lets the player pick any beaten boss and fight it again with a difficulty slider.
- **Updates & Sandbox:** New missions and harder modes added later as data packs; Sandbox mode for free building and testing.

## 13. Visual style, audio, and performance
- **Visuals:** Weathered dieselpunk with glowing molten Heart Furnace, cyan Storm-Glass crackle, rose-gold accents, steam, sparks, and heat distortion. Keep the base palette (charcoal `#141518`, ivory `#F4EFE6`, rose-gold `#C88A6B`) and add molten orange and storm cyan as accents.
- **Game feel:** Footstep dust and shake, hit-stop on big hits, damage numbers, kill-streak bonus, last-stand rage for wounded units, slow motion on harpoon lock, camera swoop when a bridge drops, glow when the Commander rallies.
- **Audio:** Crossfading biome ambience, boiler hum that rises with fuel burn, hull groans with tilt, and dynamic music (calm, tense, full battle).
- **Performance:** Auto-detect device power on first launch and pick `Low`, `Medium`, or `High` quality (changeable in settings). Tiers change only visuals (particles, shadows, weather density, debris), never gameplay or fairness. Use object pooling for units, projectiles, particles, and debris, with caps per tier. Destruction breaks into fewer pieces on Low. Target 60 FPS on mid-range phones and a stable 30 FPS on low-end phones. Add a debug FPS counter.

## 14. The 5 steps
- **Step 1: Foundation and core combat** — Fix Android shutdown first; quality tiers and FPS counter (section 13); create the 12 data files in section 15; carry-over save (section 3); Titan collision, visible harpoons and Main Cannon with operators (section 7); Ram Charge, Harpoon Yank, and hit-feel effects (sections 8 and 13).
- **Step 2: Living world and enemy lords** — Living world rules (section 7) and destruction (section 10); auto-defense structures (section 8.1); enemy lords with economies and armies (section 6.3), and visible enemy strength (section 6.4).
- **Step 3: Sieges, enemy Titans, and defenses** — Enemy boarding methods (6.2), castles and cities (6.7), and the four Titan types (6.1); Sky-Drifter and enemy gliders with flak (sections 6.2 and 9); Build Drawer category tabs and every item in section 8, including Heart Surge.
- **Step 4: Campaign, story, world, and bosses** — Mission loop, scaling, difficulty, failure rule, and templates (sections 3 to 5); AI levels, terrain tactics, and factions (6.5 and 6.6); heroes, regional soldiers, and Lyra (section 9); story delivery and rewards (section 12); weather, day and night, and set pieces (section 10); bosses (section 11) and Boss Arena (section 12).
- **Step 5: Look, sound, and updates** — Visual blend and audio from section 13; load missions and difficulty packs from data files so new missions can be added later.

## 15. Data files to create
`/data/difficulty.json`, `/data/maps.json`, `/data/enemies.json`, `/data/enemy_lords.json`, `/data/ai.json`, `/data/weapons.json`, `/data/structures.json`, `/data/units.json`, `/data/missions.json`, `/data/regions.json`, `/data/weather.json`, `/data/quality.json`.
