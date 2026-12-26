# Session prompts — DOODLE SHOOTER (v2)

Verified against `main`, commit `faae18e`. Renumbered by dependency order.

**How to use:** in each new chat write: "Read docs/SESSION_PROMPTS.md and follow the COMMON BLOCK and SESSION N."
One session per task, one at a time. Upload what a session delivers to `main` (and test it in Godot) before opening the next.

| # | Area | Needs |
|---|---|---|
| 1 | Survival: health, shield, energy, lives, movement | - |
| 2 | Weapons and ammo | 1 |
| 3 | Enemy AI (behavior) | 2 |
| 4 | Structure, modes, progress and obstacles | 1 (can be prepared while 3 runs, but upload one at a time) |
| 5 | Enemy director (spawning and pacing) | 3 and 4 |
| 6 | Vehicles | 1 and 2 |
| 7 | Upgrades and player level | 1 and 2 |
| 8 | Coins, gems, drops, powerups by rarity | 1, 2 and 5 |
| 9 | Art and animations | after the data models settle |

Later (design first, then prompts): menus/UX, objectives and achievements, audio, balance, bosses, localization, publishing.

---

## COMMON BLOCK (paste first, always)

PROJECT: DOODLE SHOOTER (Godot 4.7, typed GDScript). 2D side-scrolling run & gun with a notebook-doodle look and
light bullet hell. Targets: Windows, Linux, Android and iOS.

CONTEXT: the GitHub repo `aj-chvz00/doodle_shooter` (branch main) is the source of truth for the CURRENT state;
`docs/DESIGN_DOCUMENT_v1.md` is the source of truth for the INTENDED state. Before proposing anything read
README.md (it is outdated: the code wins), docs/ARCHITECTURE.md, autoload/EVENTS.md and the design sections named in
your session. Check in main what is already done for your area and do not redo it.

DO NOT TOUCH GITHUB: no commits, branches or pull requests. Deliver files; I upload them manually.

ONE AREA PER SESSION: work only on your area. Anything useful outside it goes in "Out-of-scope findings".

LANGUAGE: code, identifiers, comments and technical docs in English. Talk to me in Spanish.
Player-facing text: every NEW text uses `tr("UPPER_CASE_KEY")` and its row is added to `data/translations.csv`
(columns: key, en; create the file if it does not exist). Existing texts are NOT modified.

CONVENTIONS
- Explicitly typed GDScript (no `:=`), tabs, short comments.
- No magic numbers. Feel and balance VALUES (jump, speeds, times, costs, damage, ranges, rates, limits) live in
  `common/balance.gd`, grouped under `# --- Section ---` headers. Per-weapon, per-enemy or per-tier numbers live
  in Resources (`data/default_data.gd` or .tres). Never hard-code them inside logic. Do not create a second
  tuning file; if you think a Resource editable from the Inspector is needed, propose it, do not build it.
- Signals through the global `Events` bus, not direct node references.
- Data in Resources; logic in scripts. Composition over inheritance.
- Never name an enum or inner class like a global `class_name` (it already caused an error with `State`).
- Areas and collisions created inside physics callbacks: `call_deferred` / `set_deferred`.
- Mobile budget: avoid per-frame raycasts per entity and allocations in hot loops.

EVENTS: objectives, achievements and statistics will be built on game events. Every session EMITS the events of
its area from day one, even if nobody listens yet, and records them in `autoload/EVENTS.md` (name, parameters, when).
Additive only. NEVER add parameters to an existing signal (other scripts are connected with the current
signature and Godot 4 raises an error): create a new signal instead. Renaming or removing = CONTRACT CHANGE.

SHARED FILES (autoload/events.gd, game_manager.gd, save_system.gd, data/default_data.gd, common/balance.gd,
actors/player/player.gd, ui/hud/level_hud.gd, main.gd): minimal, additive changes; do not reorder or reformat.
New signals go at the end of their group.

WORKFLOW
1. Before code: at most 8 lines on what you understood, a step plan and at most 5 blocking questions. Wait for my OK.
2. Small changes: patches, not rewrites.
3. Deliver ONLY new or modified files, complete and with their path, plus: Summary · Files (add / replace /
   delete) · Contract changes · Events added · How to test in Godot (steps) · Pending and risks ·
   Out-of-scope findings.
4. Verify: if you can run Godot 4.7 headless, import the project, run it and keep the self-test in `main.gd`
   (`_run_selftest`) green; add checks for what is new. If you cannot, say exactly what you did not verify.

---

## SESSION 1 — Survival: health, shield, energy, lives and movement

Design: sections 3 and 4.

ALREADY DONE: health, shield and energy bars (HealthComponent, ShieldComponent, EnergyComponent, HUD),
dash that spends energy, health and energy pickups, `common/balance.gd`.

MISSING
- Lives x2 (max x6): respawn a few meters back on safe ground with invulnerable blinking. No lives left: Game Over,
  back to the level selector, restart with x2. Remove checkpoints and flags (`checkpoint.gd`, `checkpoint_reached`,
  the checkpoint text in the Game Over screen).
- Lower base jump (it rises about 150 px today).
- Propulsion = double jump: short boost, variable, spends energy, fixed cost that grows slightly per level. Today the
  double jump is only a powerup and spends nothing.
- Dash in 5 cumulative stages. Today the dash makes you immune to everything (it equals stage 2). Stage 1 only dodges
  normal enemy bullets, so damage needs a SOURCE KIND (bullet, contact, obstacle, missile).
- Hitbox the size of the body (today a circle of 9 px radius on the chest).
- Health bar green → yellow → red, blinking when critical.
- Shield in percent: cap 100 %, 200 % only for the special pickup (today a 50-point cap).
- Move movement and dash constants out of `player.gd` into `balance.gd`.

ASK ME FIRST: energy regeneration. The design says it regenerates slowly; the code only plans it for the maximum
upgrade level and today it does not regenerate.

CONTRACTS: one clear player-stats API (for example a PlayerStats resource) for max health, max energy, jump,
propulsion, dash stage and reload multiplier; functions to heal, restore energy and add shield in %.

EVENTS: new `player_hit(amount, source_kind)` (do NOT change `player_damaged`), `lives_changed`, `life_lost`,
`player_jumped`, `player_propelled`, `dash_used(stage)`, `bullet_dodged_with_dash`.

OUT OF SCOPE: buying upgrades (7), rarities (8), progress marker (4).

ACCEPTANCE: in 1-1, dying with lives left respawns you back; no lives leads to Game Over; dash and propulsion spend
energy; the shield absorbs in %.

---

## SESSION 2 — Weapons and ammo

Design: sections 5, 6.1 and 6.4.

ALREADY DONE: one `WeaponData` resource, tuned copies for enemies and vehicles (`WeaponFactory`),
`ProjectileSpawner`, weapon wheel with per-weapon ammo, 14 weapons, enemies drop their weapon, bullets leave from the
muzzle.

MISSING
- Unify BEHAVIOR, not only data. Reload, magazine, burst and windup live only in `WeaponHandler`. `BaseEnemy` and
  `BaseVehicle` carry their own cadence, enemies never reload, and `Bomber` and `Pyromaniac` create projectiles without
  `ProjectileSpawner`. Propose a common "weapon user" component for player, enemies and vehicles.
- The thug (the most common enemy) drops nothing because the Beretta is infinite. Decide with me: ammo or nothing.
- Glock 9 mm as the starting weapon (today the Beretta).
- Discovery in story mode: picked up from an enemy → can be bought, upgraded and chosen as starting weapon. Weapons
  picked up along the way are lost. Picking up one you own only adds ammo.
- New types: melee, bouncing, pulsing laser and continuous laser.
- Attributable damage: every hit knows which weapon caused it (for events, criticals and objectives).
- Enemy weapon scaling with story progress; weapons per scenario and unique boss weapons. Aim for ~40 weapons as data;
  document how to add one (data + sprite).

CONTRACTS (enemies use this API; WHEN and WHERE they fire is decided by the AI session, 3, not here): a weapon-user
interface (aim, fire request, reload state, effective range), a weapon level/tier hook for the Director (5), and
modifiers on weapon stats for upgrades (7).

EVENTS: `damage_dealt(amount, target_kind, weapon_id, was_critical)`, `critical_hit(position)`,
`weapon_picked_up(weapon_id, is_new)`, `weapon_discovered(weapon_id)`, and a NEW `enemy_defeated(enemy_id, position,
weapon_id, was_critical)` (do NOT change `enemy_killed`).

OUT OF SCOPE: enemy behavior (3), upgrades (7), loot values (8).

ACCEPTANCE: player, enemy and vehicle fire and reload with the same logic; the wheel works on PC and mobile.

---

## SESSION 3 — Enemy AI (behavior)

Design: sections 2 (principle 2), 6.1, 6.3, 6.5 and 7.

CONFIRMED PROBLEMS (headless test): enemies only activate if they SEE the player (a 90 px block leaves a kamikaze
idle); they go back to patrolling after 2.5 s without sight; they cannot jump so pits and blocks stop them; in alert
they stop at 75 % of their range. Bullets already leave from the muzzle: do not redo that.

GOAL: enemies that hunt the player continuously and attack with the weapon they carry.

INCLUDES
- States: hunt (move toward the player from spawn), engage (get in range and fire), reposition, reload, hurt/stagger
  (optional), die. `patrol` stays only for scripted or ambient enemies, not for Director-spawned ones.
- Pursuit without navigation: cheap probes (ledge, wall, pit) plus jumps over low obstacles and pits. If it cannot
  reach the player, it repositions or fires from where it is. Document what each archetype can do (jump, drop, climb).
- Archetypes as DATA (a Resource: speed, preferred range, aggression, reaction time, aim error, burst habits, jump
  ability, flee threshold): rusher, gunner, flanker, sniper, grenadier, flyer (drone), kamikaze, flamer, heavy.
  Adding an enemy = adding data (weapon, health, rhythm, pattern, random option).
- Attack through the weapon API of session 2. The AI only decides when and where. Aim error and reaction time shrink
  with the enemy tier.
- Bullet-hell patterns ONLY for drones, obstacles and bosses.
- Coordination: attack tokens (max simultaneous shooters, 3-4, in `balance.gd`); the rest advance or reposition;
  no stacking on the same spot.
- Telegraphs only for special attacks (sniper laser, grenade marker, kamikaze).
- Performance: stagger AI updates, shared line-of-sight budget, simplified AI far off-screen. Target: 15 enemies on
  screen on a mid-range phone; measure and report.

CONTRACTS FOR THE DIRECTOR (5): `spawn(enemy_id, position, tier)` with the enemy starting in hunt; its cost in
difficulty points, whether it is ground or flying; a way to order retreat or despawn; a signal when it dies or leaves.

EVENTS: `enemy_spawned(enemy_id)` (new). Use session 2's `enemy_defeated`.

TEST SETUP: in `levels/test_arena.gd` add keys to spawn each archetype, a "spawn 15 and survive" button and a debug
overlay (state, target distance, tokens).

OUT OF SCOPE: how many enemies appear, when and where (5), weapon models (2), drops (8).

ACCEPTANCE: enemies keep coming and engage with their weapon; none gets stuck on a ledge or wall; at most N shoot at
once; the frame rate holds with 15 enemies.

---

## SESSION 4 — Structure, modes, progress and obstacles

Design: sections 7, 12 and 13.

GOAL: the episode structure, the three modes and the level format, ready for the Director to spawn into.

INCLUDES
- Data: world → episode/chapter → levels, with a boss at the end of each episode.
- `LevelData` DECLARES what the Director needs (agree the exact fields with session 5): scenario id, tier/difficulty
  curve, spawn table id, rampage zones (range plus kind of lock), safe zones, boss position. Levels stop placing
  common enemies by hand: they define scenery, obstacles, pickups, vehicles and the boss (scripted enemies stay
  allowed).
- Adventure: PROGRESSIVE marker that never reveals the map length (a marker advances leaving a green line; slower on
  longer maps; no goal flag). Infinite: meters instead of the marker. Rampage: waves with no lateral advance (the wave
  logic is the Director's; you provide the mode shell and start/end conditions).
- Mode start/end flow, score hooks and the results data each mode hands to the results screen. Stars and par values
  no longer rely on a fixed enemy or coin total: review them with session 5.
- Obstacles: false floor, quicksand, mud, mines, bear traps, wire, cannons, turrets and missiles with patterns
  (reuse BulletPattern). If it is too large, propose splitting "structure and modes" from "obstacles" and wait for my OK.
- Back/Esc on every screen.

CONTRACTS: document `LevelData` fields in docs/ARCHITECTURE.md, and how a level hands control to the Director and takes
it back (boss fights, cutscenes).

EVENTS: `distance_changed(meters)`, `rampage_zone_entered(zone_id)`, `rampage_zone_cleared(zone_id)`; reuse
`level_started`, `level_completed`, `boss_defeated`.

OUT OF SCOPE: enemy behavior (3), spawning and pacing (5), weapons (2), loot (8), menu screens (a later UX session:
only expose the data they need).

ACCEPTANCE: levels load from data and declare their zones; the marker does not reveal the end; infinite shows meters;
obstacles hurt according to the design.

---

## SESSION 5 — Enemy director (spawning and pacing)

Design: sections 6.2, 12 and 9 (when powerups appear).

GOAL: replace the fixed enemy count (11 in 1-1, hand placed) with a system that constantly sends enemies toward the
player, scaling with progress, scenario and mode.

INCLUDES
- Difficulty BUDGET: the Director spends points to spawn enemies; each type has a cost.
- Spawn points just outside the camera: ground enemies on ground connected to the player, flyers anywhere above. Never
  inside the view or inside solid geometry.
- Pacing: an intensity curve with peaks and breathers. Inputs: progress, scenario, tier, player state (low health eases
  the pressure a little).
- Spawn tables per scenario as Resources (enemy id, weight, cost, minimum progress or wave, tier range).
- Tiers: scale health, damage and weapon level (use session 2's tier hook).
- Mode rules: Adventure (continuous flow, far-behind enemies despawned or recycled, backtracking finds enemies,
  rampage zones block advance until cleared), Infinite (rate and tier grow with meters), Rampage (waves with breaks,
  growing composition, wave 50 much harsher with much better loot).
- Hard limits for mobile in `balance.gd`: max live enemies, projectile budget, spawn cooldown. Pooling or recycling
  instead of constant instantiate/free (bullets, enemies, coins).
- Pause during boss fights unless the boss data says otherwise.
- Debug: overlay (budget, live enemies, intensity, next spawn) and an optional fixed seed.

EVENTS: `wave_started(number)`, `wave_cleared(number)`, `director_intensity_changed(value)`. Zone events come from
session 4.

CONTRACTS: read `LevelData` (4); call the spawn API (3); expose the current tier and mode so loot (8) scales drops.

OUT OF SCOPE: how enemies move and attack (3), loot values (8), geometry and obstacles (4).

CURRENT STATE: `add_enemy` calls in `level_1_1.gd` and `level_1_2.gd`, `BaseLevel._cull_enemies()` (it only disables
far enemies).

ACCEPTANCE: 1-1 and 1-2 play with enemies arriving continuously and no hand-placed common enemies; the intensity visibly
rises and falls; the cap is respected; the 3 modes use the same Director with different rules.

---

## SESSION 6 — Vehicles

Design: sections 8 and 5.3.

ALREADY DONE: jeep (aimable turret) and paper plane.

KNOWN BUG (confirmed): coins are NOT collected while driving, because the player's body is disabled and pickups
detect the body. Fix it without touching the coin fall physics.

INCLUDES: jeep with FIXED turret; plane with fixed turret and bombs every so often; motocross with the wheel weapon,
weapon swap and shooting in any direction; boat with its own turret and the character walking on it (define water
behavior and how it works as a moving platform); helicopter (propose a definition and wait for my OK); damage,
explosion and ejection reusing what exists.

CONTRACTS: use the weapon API (2) and the lives and shield API (1). The hidden pilot takes no direct damage. Tell
session 5 how being in a vehicle affects spawning.

EVENTS: `vehicle_used(vehicle_id)`; reuse `vehicle_entered` and `vehicle_exited`.

ACCEPTANCE: the five vehicles can be boarded, driven, fired from and left; items are collected while driving.

---

## SESSION 7 — Upgrades and player level

Design: sections 10.1 and 11.

INCLUDES: player upgrades (4 levels each: Health, Energy, Damage, Reload, Dash, Jump, Propulsion); per-weapon upgrades
(ammo, fire rate, spread, ammo type); player level that unlocks, coins that pay; saving with version AND migration
(`SAVE_VERSION` exists with no migration); "Guns" and "Character" screens (propose a simple design and wait for my OK
or for my menu design). Put the points formula and the experience curve in easy-to-edit data.

CONTRACTS: use PlayerStats (1) and the weapon modifiers (2). Do not duplicate logic.

ACCEPTANCE: buying changes real behavior, persists, and "Erase progress" reverts it.

---

## SESSION 8 — Coins, gems, drops and powerups by rarity

Design: sections 9 and 10.

INCLUDES: platinum coins and gems; loot per mode and difficulty (adventure, infinite, rampage); combo and criticals;
powerups in 4 rarities (instant: health, ammo, energy, shield; timed: immortality, infinite magazine, huge ray, double
fire rate, double coins, all maxed); more legendaries the longer the player stays in critical state; epics and
legendaries scarce and in tense moments. Keep the coins and their fall physics (`FallingPickup`, `Coin`). With a
constant enemy flow, control the economy and group coins instead of creating dozens of nodes. Drop tables in data.

CONTRACTS: instant powerups use session 1's heal, energy and shield API; dropped weapons use session 2's API; read the
current tier and mode from the Director (5).

EVENTS: `gem_collected(kind, value)`, `powerup_collected(id, rarity)`, `combo_changed(value)`; reuse `coin_collected`.

OUT OF SCOPE: what coins buy (7), enemy spawning (5).

ACCEPTANCE: loot tables are editable data and differ by mode.

---

## SESSION 9 — Art and animations

Design: section 1. Start only when I say gameplay is polished.

STEPS (wait for my OK between them): 1) an `@tool` editor tool that bakes the current drawing to PNG, with a sample of
the character (idle, run, jump, dash, hurt, death), arm and weapon, 3 weapons and the spinning coin; 2) compare a shader
wobble against 2-3 baked frames alternating at 8 fps, with estimated mobile cost; 3) modular skins (body, head,
accessory, palette shader) toward ~100; 4) migrate actors to sprites behind a switch, keeping the procedural drawing
as a fallback. Document cell size, foot anchor, names and folders.

OUT OF SCOPE: gameplay changes.

ACCEPTANCE: it looks as "doodled" as the original and draws cheaper on mobile.
