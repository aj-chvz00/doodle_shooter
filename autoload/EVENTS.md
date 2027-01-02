# Events contract

All gameplay communication goes through the `Events` autoload (`autoload/events.gd`). Objectives, achievements and
statistics will be built on these signals, so every mechanic emits its events from day one.

## Rules
- Past-tense names (`dash_used`, `weapon_discovered`).
- Pass ids and values, not node references.
- Additive only. NEVER add parameters to an existing signal: scripts are already connected with the current signature
  (for example `GameManager` listens to `enemy_killed(data, position)` and `player_damaged(amount)`) and Godot 4 raises
  an error. Create a new signal instead.
- Renaming or removing a signal is a CONTRACT CHANGE and must be declared.
- The session that implements a signal moves it from "Planned" to "Implemented".

<<<<<<< HEAD
## Implemented (commit faae18e + session 1)
| Group | Signals |
| --- | --- |
| Screens | `screen_requested`, `back_requested` |
| Player | `player_health_changed`, `player_shield_changed(current, maximum)` (current can reach 200 with the purple layer; maximum stays 100), `player_energy_changed`, `player_damaged(amount)`, `player_died`, `touch_aim_changed` |
| Player (session 1) | `player_hit(amount, source_kind)`, `player_jumped`, `player_propelled(level)`, `dash_used(stage)`, `bullet_dodged_with_dash`, `lives_changed(lives)`, `life_lost(lives_left)`, `player_respawn_requested`, `player_respawned(world_position)` |
=======
## Implemented (commit faae18e)
| Group | Signals |
| --- | --- |
| Screens | `screen_requested`, `back_requested` |
| Player | `player_health_changed`, `player_shield_changed`, `player_energy_changed`, `player_damaged(amount)`, `player_died`, `touch_aim_changed` |
>>>>>>> ea74af0683a49ed01fdb846223e7611e2b15a935
| Weapons | `weapon_changed`, `weapon_inventory_changed`, `ammo_changed`, `reload_started` |
| Vehicles | `vehicle_entered`, `vehicle_exited`, `vehicle_health_changed` |
| Economy and powerups | `coin_collected`, `coins_changed`, `powerup_started`, `powerup_tick`, `powerup_ended` |
| Combat | `enemy_killed(data, position)`, `boss_spawned`, `boss_health_changed`, `boss_phase_changed`, `boss_dialogue`, `boss_defeated`, `drop_requested`, `camera_shake_requested`, `time_scale_requested` |
<<<<<<< HEAD
| Level and system | `level_started`, `level_progress_changed`, `level_completed`, `game_over`, `pause_changed`, `settings_changed` |
=======
| Level and system | `level_started`, `level_progress_changed`, `checkpoint_reached` (removed in session 1), `level_completed`, `game_over`, `pause_changed`, `settings_changed` |
>>>>>>> ea74af0683a49ed01fdb846223e7611e2b15a935

## Planned (names are a proposal; the owning session may refine them)
| Signal | Parameters | Emitted when | Session |
| --- | --- | --- | --- |
<<<<<<< HEAD
=======
| `player_hit` | amount, source_kind | the player takes damage (adds the source to `player_damaged`) | 1 |
| `lives_changed` / `life_lost` | lives / lives_left | the counter changes / a life is lost | 1 |
| `player_jumped` / `player_propelled` | - | jump / double jump | 1 |
| `dash_used` | stage | the dash is used | 1 |
| `bullet_dodged_with_dash` | - | a projectile is avoided thanks to dash invulnerability | 1 |
>>>>>>> ea74af0683a49ed01fdb846223e7611e2b15a935
| `damage_dealt` | amount, target_kind, weapon_id, was_critical | the player or its vehicle deals damage | 2 |
| `critical_hit` | position | a critical hit lands | 2 |
| `enemy_defeated` | enemy_id, position, weapon_id, was_critical | an enemy dies (adds fields to `enemy_killed`) | 2 |
| `weapon_picked_up` | weapon_id, is_new | a weapon is picked up | 2 |
| `weapon_discovered` | weapon_id | a weapon is discovered in story mode | 2 |
| `enemy_spawned` | enemy_id | an enemy is created | 3 |
| `distance_changed` | meters | meters travelled (infinite) | 4 |
| `rampage_zone_entered` / `rampage_zone_cleared` | zone_id | rampage zones | 4 |
| `wave_started` / `wave_cleared` | number | rampage waves | 5 |
| `director_intensity_changed` | value 0..1 | the intensity curve changes | 5 |
| `vehicle_used` | vehicle_id | the player boards a vehicle | 6 |
| `gem_collected` | kind, value | a gem is picked up | 8 |
| `combo_changed` | value | the combo multiplier changes | 8 |
| `powerup_collected` | id, rarity | a powerup is picked up | 8 |
<<<<<<< HEAD

## Session 1 details
| Signal | Parameters | Emitted when |
| --- | --- | --- |
| `player_hit` | amount, source_kind | a hit lands and is not dodged or ignored by i-frames. `amount` is before the shield. Also for pit falls. Burn ticks do not emit it. |
| `player_jumped` | - | a normal jump from the ground (or coyote time) |
| `player_propelled` | level | propulsion was used (energy spent) |
| `dash_used` | stage | a dash starts (stage 1..5) |
| `bullet_dodged_with_dash` | - | a hit was ignored because of the dash (stage 1: bullets only; stage 2+: everything) |
| `lives_changed` | lives | the extra-lives counter changes (x2 at the start, up to x6) |
| `life_lost` | lives_left | the player died; `lives_left` is the counter afterwards. Also fires on the final death, followed by `game_over` |
| `player_respawn_requested` | - | GameManager asks the level to bring the player back (internal) |
| `player_respawned` | world_position | the player reappeared after losing a life |

`source_kind` values (`DamageSource`): `bullet` (normal weapon projectiles), `pattern` (bullet-hell patterns),
`contact`, `explosion`, `fire`, `obstacle`, `missile` (reserved for session 4), `fall`.

## Contract changes (session 1)
- Removed `checkpoint_reached`, the `Checkpoint` class, `BaseLevel.add_checkpoint()`, `BaseLevel.has_checkpoint()`,
  `GameManager.resume_after_game_over()` and the `retry` screen id.
- `BaseLevel.respawn_point` is now `spawn_point` (where the level starts). `respawn_player()` now uses safe ground.
- `GameOverScreen.create()` takes no arguments.
- Powerup `double_jump` replaced by `infinite_energy` (`PowerupData.Effect.DOUBLE_JUMP` -> `INFINITE_ENERGY`); new `double_shield`.
- `Player.double_jump_enabled` removed (propulsion comes from `PlayerStats.propulsion_level`).
- Shield is in percent (cap 100, `player_shield_changed` current can reach 200).
=======
>>>>>>> ea74af0683a49ed01fdb846223e7611e2b15a935
