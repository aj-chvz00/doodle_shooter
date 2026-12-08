# DOODLE SHOOTER

2D side-scrolling run & gun platformer with light bullet hell, with a **notebook doodle** look:
graph paper, pencil strokes that wobble at 8 fps and flat marker colors. Humor and parody
(always with altered names and fictional characters), inspired by the classic *Doodle Army*.

- Engine: **Godot 4.3 or newer** (tested in the design with 4.7), standard version with **GDScript** (not the .NET one).
- Target platforms: **Windows, Linux, Android and iOS**.
- All art and audio is **procedural** (no external files).

> **Honest status:** the project was written without being able to run it in Godot. The self-tests and static reviews
> pass, but **it has not been played**. Expect to find some parse or type errors when opening it (Godot 4.7 is stricter
> than 4.3) and balance tweaks. See "Pending and untested items" at the end.

## How to open and run

1. Unzip the ZIP and leave the folder somewhere permanent.
2. Open Godot -> **Import** -> select `project.godot` -> **Import & Edit**.
3. Press **F5**. The first time Godot imports the resources and takes a few seconds.
4. Main menu -> **Story** -> level **1-1** (completing it unlocks 1-2).

In **debug** builds (such as when running from the editor) the main menu adds:
- **Test arena:** terrain with all 13 weapons, dummies, enemies, powerups and vehicles.
- **Diagnostics:** self-test of ~16 checks (components, weapons, enemies, boss...). It is also printed to the console.
- **Boss: Anton Chigurr:** jumps straight into level 1-6.

If Godot shows errors in red, copy them as-is: they are almost always one-liners and easy to fix.

## Controls

| Action | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Move | A / D (or arrows) | Left stick | Left joystick |
| Jump | Space / W | A | JUMP button |
| Crouch | S (or down arrow) | Stick down | Left joystick down |
| Dash (briefly invulnerable) | Shift | B | DASH button |
| Aim | Mouse | Right stick | Right joystick |
| Shoot | Left click | Right trigger | Right joystick (past the dead zone) |
| Throw grenade / molotov | G or right click | Left trigger | THROW button |
| Reload | R | X | R button |
| Swap weapon | Q | Y | WEAPON button |
| Interact (pick up, enter/exit vehicle) | E | Start/Button 9 | E button |
| Pause | Esc | Select/Button 6 | HUD Pause button / Android Back button |

**Test arena (debug only):** 1-4 switch skin, 5 toggles double jump, 6 and 7 spawn a jeep or a plane,
T respawns the enemies.

**Touch controls:** the joysticks are floating (they appear where you put your finger) and several fingers can be used at once.
They appear automatically on mobile. In Options you can choose *Automatic / Always visible / Hidden*, the opacity and the size.
On desktop, with "Always visible", the mouse acts as a finger so you can test them.

## What is included

### Story mode
World 1 -> Chapter 1 **"Pulp Friction"** (parody of Pulp Fiction), 6 levels:

| Level | Title | Status |
|---|---|---|
| 1-1 | Briefcase Alley | **Playable.** Implicit tutorial with signs, Basic Thug, Shotgunner, powerup. |
| 1-2 | Doodle Highway | **Playable.** Jeep, plane, pits, Sniper, Heavy, Drone, Grenadier, Kamikaze, Pyromaniac, optional mini-boss. |
| 1-3 to 1-5 | Dangerous Burgers, Suit Basement, Dance Contest | Skeletons ("coming soon"). |
| 1-6 | Anton Chigurr | **Playable** (final boss with heads/tails coin). Requires completing 1-5, so it can only be entered through the debug shortcut. |

Each level: camera with limits and smoothing, paper parallax, checkpoints, coins, progress meter, victory screen
with **stars** (time, damage taken and coins) and Game Over screen with retry from the last checkpoint.
On death, half of the run's coins are kept.

### Weapons (13) — `data/default_data.gd`
Beretta (infinite ammo), Uzi, MP5, AR-15 (burst), AK-47, FAL, SCAR-L, M249, Minigun (spin-up and slows you down),
Rocket Launcher (area explosion with smoke), Flamethrower (burn), Grenade (arc and fuse) and Molotov (fire zone).
Three slots: primary, secondary and throwable. Each weapon has its own doodle sprite, recognizable by its silhouette.

### Enemies (8 + mini-boss) — attack pattern per type
Basic Thug, Sniper (warning laser), Shotgunner (cone), Heavy (armor: resists bullets, weak to explosives),
Grenadier (marks the impact), Drone (ring and spiral), Kamikaze, Pyromaniac (resists fire, weak to explosions).
The bullet hell patterns are: aimed burst, fan, ring, spiral, rain and waves (`BulletPattern`).

### Powerups (9)
Paper Shield, Double Fire Rate, Double Damage, Speed & Super Jump, Coin Magnet, Infinite Ammo, Slow Time,
Invincibility and Double Jump. They stack if they are different and show in the HUD with their timer.

### Vehicles (2)
Doodle Jeep (aimable turret, rams) and Paper Plane (free flight, front machine gun).

### Boss: Anton Chigurr
Satirical parody with an altered name. A **coin** decides the attack (HEADS = pattern A, TAILS = pattern B), with a visual warning
before firing, 3 phases, comic dialogues and an exaggerated defeat.

### Interface
Main menu, chapter/level select with locks and stars, Options (volumes, touch controls, hitbox,
shake, erase progress), Customization (skins and starting weapon with preview; bought with coins), HUD, pause,
victory and Game Over. If you add `res://assets/fonts/handwritten.ttf`, the interface uses that handwritten font automatically.

## Export

In the editor: **Project -> Export** (first download the *export templates* in Editor -> Manage Export Templates).
Exclude the `tools/` folder in the *Resources* tab.

- **Windows / Linux:** add the matching preset and export.
- **Android:** install JDK 17 and the Android SDK, configure them in *Editor Settings -> Export -> Android* and add an Android preset.
  Landscape orientation is already forced in `project.godot`. The Back button opens the pause menu (`quit_on_go_back = false`).
- **iOS:** requires macOS with Xcode. Godot generates an Xcode project that you build and sign there. The "Quit" button hides itself.
- Renderer: **Compatibility** (`gl_compatibility`) on all platforms, with no Vulkan requirement.

## Extension guide

Architecture details and conventions are in `docs/ARCHITECTURE.md`. Code, ids, comments and docs are all in English.

### Add a weapon
1. Add a row in `_add_weapons()` of `data/default_data.gd` (damage, fire rate, magazine, fire mode, etc.).
2. Draw its sprite: a `_my_weapon()` function in `common/doodle/doodle_shapes.gd`, its entry in the `match` of
   `draw_weapon()` and its width in `NATURAL_WIDTH`. The drawing origin is the **hand** and the weapon points toward +X.
3. Optional: put it on the rack in `levels/test_arena.gd` (`RACK_WEAPONS`) or in a level with `add_weapon(&"id", x)`.
4. To sell it in Customization, just give it `price > 0`.

### Add an enemy
1. Row in `_add_enemies()` (health, speed, ranges, resistances, loot, `patterns` and `weapon`).
2. If it needs new behavior: a class in `actors/enemies/variants/` that extends `BaseEnemy` and overrides
   `_draw_accessories`, `alert_move`, `patrol_move`, `_perform_attack`, `on_telegraph_tick`...
3. Register it in `EnemyFactory` (`variant` -> class).
4. Use it in a level with `add_enemy(&"id", x)`.

The variant ids are the English ones: `thug`, `sniper`, `shotgunner`, `heavy`, `grenadier`, `drone`, `kamikaze`,
`pyromaniac` (and `mini_boss`). For example, `thug` is the class `Thug` in `actors/enemies/variants/thug.gd`.

### Add a bullet pattern
Create a `BulletPattern` (resource) with its `kind` (`AIMED_BURST, FAN, RING, SPIRAL, RAIN, WAVE`) and parameters, and assign it to
`EnemyData.patterns`. Bosses can chain them with `PatternRunner.fire(..., start_delay)`.

### Add a level
1. Create `levels/chapters/<chapter>/level_X_Y.gd` that extends `BaseLevel`.
2. Override `_build_level()` using the helpers: `add_ground`, `add_block`, `add_platform`, `add_enemy`, `add_weapon`,
   `add_powerup`, `add_item`, `add_coins`, `add_vehicle`, `add_spikes`, `add_sign`, `add_checkpoint`, `add_goal`, `add_boss`.
   Optional: `_parallax_style()` (`&"alley"` or `&"highway"`).
3. Add its `LevelData` in `_add_chapters()` (`implemented = true`, `unlock_requires`, `length_px`, star goals).
   The goal must sit before `length_px`.

### Add a boss
A class that extends `BaseBoss` (see `actors/bosses/variants/anton_chigurr.gd`): dialogues, `pick_attack`,
`telegraph_time_for`, `perform_attack`, `fight_move` and the drawing. A row in `_add_enemies()` with its own `variant` and a line in `BossFactory`.

### Add a powerup, a skin or a vehicle
- **Powerup:** row in `_add_powerups()`; if the effect is new, add a value to `PowerupData.Effect` and its case in
  `PowerupManager._enable/_disable`. Icon: `common/doodle/powerup_icons.gd`.
- **Skin:** row in `_add_skins()` (colors + `hat_kind`); a new hat goes in `DoodleShapes.draw_hat()`.
- **Vehicle:** row in `_add_vehicles()`, a class that extends `BaseVehicle` and a line in `VehicleFactory`.

### Edit data from the Inspector (.tres)
Open `tools/data_builder.gd` in the script editor and run it (File -> Run). It generates the `.tres` files in `res://data/`,
which take priority over `default_data.gd`. Delete a `.tres` to go back to the default value.

### Change sounds
Put `res://assets/audio/sfx/<id>.ogg` (or `.wav`/`.mp3`) to replace the synthesized sound. Ids: `shoot, shoot_smg, shoot_heavy,
explosion, jump, coin, hit, hurt, dash, reload, pickup, powerup, click, flame, throw, death, laser_warn`.
Music: `res://assets/audio/music/<id>.ogg` with the level's `music_id`.

## Pending and untested items

**Untested (needs playing):**
- The whole project: it has not been run in Godot. Priority when opening it: parse errors, collisions, camera and fire rate.
- Touch controls on real devices (placement on very wide screens, thumb comfort).
- Vehicles (turret aiming from the vehicle and the plane's flight).
- Balance: health, damage, fire rates, speeds, level and boss difficulty, star goals and prices.
- `tools/data_builder.gd`.

**Pending content (TODO):**
- **Level 1-3 "Dangerous Burgers":** restaurant interior, tables as platforms, "Royal with Pickle" as healing/powerup, Shotgunners and Kamikazes.
- **Level 1-4 "Suit Basement":** narrow corridors, many Thugs/Heavies, spike traps and crates.
- **Level 1-5 "Dance Contest":** bullet hell patterns timed to the music (needs a music track and beat markers).
- **Level 1-6:** tune the arena, add a "dodge the coin" tutorial and, if wanted, a short cinematic intro.
- More enemies and weapons per world; mini-bosses per chapter.
- **Chapter 2:** 007 parody ("Agent 0-0-Seven and a Half") and satirical geopolitical parody chapters (always with altered names).
- **Local multiplayer** and **endless/survival mode** (the architecture is ready: `BaseLevel`, `GameManager`, screens driven by signals).
- Real art and audio: replace synthesized sounds, add music and a handwritten font.
- Polish: animated menu sketches, achievements, leaderboard, localization.

**Ideas already agreed for the next phase:** common enemies that shoot with their own weapon and drop it on death, bullet hell patterns
reserved for drones/obstacles/bosses, increasing difficulty per level, level-ups and character and weapon upgrades, an energy bar for
the dash plus a health bar, powerups by rarity (common, rare, epic, legendary), game modes, ~40 weapons and ~100 skins per setting,
and converting the procedural art to baked sprites while keeping the wobble.
