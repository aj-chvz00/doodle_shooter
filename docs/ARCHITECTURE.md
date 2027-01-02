# DOODLE SHOOTER Architecture

Document for whoever continues the project (people or other models). It summarizes how things are organized, which conventions
are followed and which lessons were learned.

## Overview
- **Everything is built in code**: actors and levels assemble their node tree in `_ready()`. Only `main.tscn` exists.
- **Composition over inheritance**: reusable components (health, hits, movement...) and a common state machine.
- **Data as resources**: weapons, enemies, skins, powerups, vehicles and chapters are `Resource` (`class_name`).
  They are defined in `data/default_data.gd` and can be converted to `.tres` with `tools/data_builder.gd`.
- **Signals instead of references**: nodes talk through the global `Events` bus.
- **Procedural art**: `DoodleDraw` draws strokes with deterministic jitter; the `boil.gdshader` shader makes them wobble at 8 fps.

## Folder structure
```
res://
├── project.godot            autoloads, input map, named collision layers, 1280x720 canvas_items/expand
├── main.tscn / main.gd      root: screen router (Events.screen_requested) + self-test (debug only)
├── autoload/                events, game_manager, save_system, audio_manager
├── common/
│   ├── layers.gd            bitmasks of the collision layers
│   ├── camera_rig.gd        camera with smoothing, limits and shake
│   ├── components/          health, shield, energy, hitbox, hurtbox, velocity, flash_on_hit, drop, burn
│   ├── state_machine/       StateMachine + State
│   ├── resource_classes/    WeaponData, EnemyData, SkinData, PowerupData, VehicleData, LevelData, ChapterData,
│   │                        BulletPattern, DamageTypes, DamageSource, PlayerStats
│   └── doodle/              doodle_draw, doodle_shapes (weapons, hats, flames), powerup_icons, doodle_platform,
│                            doodle_parallax, paper_background, shaders (paper, boil)
├── data/default_data.gd     default in-memory data (skins, weapons, enemies, powerups, vehicles, chapters)
├── actors/
│   ├── player/              player, player_states, player_visual, aim_arm, hit_heart, shield_visual
│   ├── enemies/             base_enemy, enemy_states, enemy_factory, variants/ (8 types)
│   ├── bosses/              base_boss, boss_states, boss_factory, variants/anton_chigurr
│   └── vehicles/            base_vehicle, vehicle_factory, ground/jeep, air/paper_plane
├── weapons/                 weapon_handler, weapon_state, pattern_runner, projectiles/ (bullet, enemy_bullet, rocket,
│                            flame_shot, explosion, fire_zone, thrown_projectile)
├── items/                   falling_pickup (base), coin, ammo/health pickups, weapon_pickup, powerup_pickup,
│                            powerup_manager, item_spawner
├── levels/                  base_level, goal, level_sign, spikes, test_arena, test_dummy,
│                            chapters/cap_01_pulp_friction/level_1_1 ... level_1_6
├── ui/
│   ├── menus/               ui_kit, menu_screen, main_menu, story_select, options_menu, diagnostics_menu,
│   │                        victory_screen, game_over_screen, star_icon
│   ├── hud/                 level_hud
│   ├── customization/       customization_menu, customization_preview
│   └── touch_controls/      touch_controls
├── tools/data_builder.gd    .tres generator (editor script; exclude when exporting)
└── assets/                  fonts/ audio/ paper/ (empty: placeholders; fill with real files)
```

## Content ids
Enemy variant ids are English: `thug`, `sniper`, `shotgunner`, `heavy`, `grenadier`, `drone`, `kamikaze`, `pyromaniac`,
`mini_boss` (display names: Basic Thug, Sniper, Shotgunner, Heavy, Grenadier, Drone, Kamikaze, Pyromaniac, Captain Toll;
boss: Anton Chigurr). Variant classes live in `actors/enemies/variants/` (for example `thug.gd` -> class `Thug`).
Skins: Doodle Soldier, Sharp Agent, Pen Cowboy, Notebook Ninja. Vehicles: Doodle Jeep, Paper Plane.

## Collision layers (project.godot)
| Layer | Name | Value (bit) | Who |
|---|---|---|---|
| 1 | world | 1 | ground, platforms, walls |
| 2 | player | 2 | body and hurtbox of the player (and of the occupied vehicle) |
| 3 | enemy | 4 | hurtboxes of enemies and bosses |
| 4 | player_projectile | 8 | player bullets |
| 5 | enemy_projectile | 16 | enemy bullets |
| 6 | pickup | 32 | collectible items |
| 7 | vehicle | 64 | vehicle bodies |

Enemy bodies use layer 0 (they do not push the player): damage goes only through `HurtboxComponent`/`HitboxComponent`.
Constants in `common/layers.gd`.

## Autoloads
- **Events:** signal bus (no logic).
- **GameManager:** platform (`is_mobile`, `touch_controls_enabled`, `can_quit`), data registries, level flow
  (`start_level`, `complete_level`, `fail_level`, pause), run statistics and star calculation.
- **SaveSystem:** `user://save.json` with deferred saving (coins, unlocks, stars, options).
- **AudioManager:** Music/SFX buses, pooled players and synthesized SFX (real files replace them).

## `Events` signal catalog
**Screen navigation (listened to by main.gd):** `screen_requested`, `back_requested`

**Player:** `player_health_changed`, `player_damaged`, `player_died`, `touch_aim_changed`, `weapon_changed`, `ammo_changed`, `reload_started`, `vehicle_entered`, `vehicle_exited`, `vehicle_health_changed`

**Economy and powerups:** `coin_collected`, `coins_changed`, `powerup_started`, `powerup_tick`, `powerup_ended`

**Combat:** `enemy_killed`, `boss_spawned`, `boss_health_changed`, `boss_phase_changed`, `boss_dialogue`, `boss_defeated`, `drop_requested`, `camera_shake_requested`, `time_scale_requested`

**Level flow:** `level_started`, `level_progress_changed`, `level_completed`, `game_over`

The full, current signal list (with parameters and when each fires) is in `autoload/EVENTS.md`.

**System:** `pause_changed`, `settings_changed`


## Data flow
1. `GameManager._ready()` loads the `.tres` files in `res://data/*` and then calls `default_data.gd -> populate()`, which registers
   whatever is missing (**`.tres` files take priority**). In exported builds the `.remap` suffix is tolerated.
2. The factories (`EnemyFactory`, `BossFactory`, `VehicleFactory`) create the node according to `variant`/`kind`.
3. `BaseLevel` builds the world; levels only call their `add_*` helpers.
4. Objects usually come out through `Events.drop_requested` -> `ItemSpawner.create()` (coins, ammo, health, powerups).

## Screen flow
`main.gd` listens to `Events.screen_requested` and switches between: `main_menu`, `story_select`, `customization`, `options`,
`diagnostics`, `test_arena`, `level`, `victory`, `game_over`, `restart_level`, `next_level`.
Victory and Game Over are overlays with the tree paused. After dying there is a 1.2 s delay (`Balance.RESPAWN_DELAY`): with lives left
the level respawns the player; without lives Game Over sends the player back to the level selector.

## Player stats, damage sources and lives (session 1)
- `PlayerStats` (Resource) holds the upgrade levels (health, energy, jump, propulsion, dash stage, reload) and turns them into
  values from `Balance`. `Player.stats` can be assigned before the node enters the tree; changing a level refreshes the player.
- Player API: `heal()`, `restore_energy()`, `add_shield_percent(percent, allow_overcharge)`, `grant_double_shield()`.
- Shield is a two-layer bar in percent: blue up to 100, purple up to 200 (only the Double Shield pickup). Purple is spent first.
- Every `HitboxComponent` has a `source_kind` (`DamageSource`). The dash sets `hurtbox.dodge_kinds`: stage 1 dodges `bullet`
  only, stage 2+ dodges everything.
- Lives live in `GameManager.extra_lives` (x2 at the start of a level). `BaseLevel` keeps a short history of safe ground and
  respawns the player about `Balance.RESPAWN_DISTANCE_PX` back. A pit fall costs health, not a life.

## Code conventions
- **Explicitly typed** GDScript everywhere (the `:=` inference is avoided); named constants instead of magic numbers.
- **Tabs** for indentation. Code, ids, comments and docs are in English; brief comments explain the purpose of each script.
- No direct references between nodes: signals (`Events`) or references assigned by the owner (`player.weapons`, etc.).
- Each actor/level script builds its nodes in `_ready()`; children of a node with the "boil" material use `use_parent_material`.
- Data goes in resources; logic in scripts. New content = a data row + (if needed) a small class.

## Lessons and pitfalls already solved
- An `enum State` in `GameManager` clashed with the global `State` class (state machine): it was renamed to `GameState`.
  **Do not give enums/inner classes the same name as a global `class_name`.**
- Creating nodes with areas/collisions **inside physics callbacks** (`area_entered`, `body_entered`) raises an error: use
  `add_child.call_deferred(...)` (hence `Explosion.spawn`, `FireZone.spawn`, `ItemSpawner` + `add_child.call_deferred`).
- Enabling/disabling areas or shapes inside those callbacks: `set_deferred("monitoring" / "disabled", ...)`.
- `get_overlapping_areas()` only works with `monitoring = true`.
- Multi-line lambdas **followed by more arguments** in the same call are ambiguous: use methods with `.bind(...)`.
- Slow time (`Engine.time_scale`) is measured in real time in powerups and in the boss death (the `delta` is divided).
- A shield returns `HurtboxComponent.ABSORBED` (-1) so the bullet is consumed without burning the player.
- On mobile, touch generates emulated mouse: with touch controls active, `Player.wants_to_fire()` ignores the `shoot` action.
- Distant enemies are disabled (`process_mode = DISABLED`) in `BaseLevel._cull_enemies()` to save CPU.

## Testing
- `main.gd -> _run_selftest()` (debug only): components, resistances, drops, state machine, `DoodleDraw`,
  skins/shader, weapons, `WeaponState`, bullet patterns, enemy and vehicle factories, shield, chapter 1, menus and boss.
- Static review used when creating the project: duplicate classes, nonexistent members across classes, `Events` signals,
  SFX and input actions used, signatures of overridden methods and `res://` paths.

## Working with several collaborators / models
- Use **git** (there is a Godot `.gitignore`) or keep a ZIP per version.
- When handing over changes, send the **complete modified files** and a note on what changed and why.
- Be careful when changing signatures of public methods (`Player`, `WeaponData`, `EnemyData`, `Events`): other scripts depend on them.
- Keep the conventions above so the automatic review stays useful.
