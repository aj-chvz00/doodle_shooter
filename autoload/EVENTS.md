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

## Implemented (commit faae18e)
| Group | Signals |
| --- | --- |
| Screens | `screen_requested`, `back_requested` |
| Player | `player_health_changed`, `player_shield_changed`, `player_energy_changed`, `player_damaged(amount)`, `player_died`, `touch_aim_changed` |
| Weapons | `weapon_changed`, `weapon_inventory_changed`, `ammo_changed`, `reload_started` |
| Vehicles | `vehicle_entered`, `vehicle_exited`, `vehicle_health_changed` |
| Economy and powerups | `coin_collected`, `coins_changed`, `powerup_started`, `powerup_tick`, `powerup_ended` |
| Combat | `enemy_killed(data, position)`, `boss_spawned`, `boss_health_changed`, `boss_phase_changed`, `boss_dialogue`, `boss_defeated`, `drop_requested`, `camera_shake_requested`, `time_scale_requested` |
| Level and system | `level_started`, `level_progress_changed`, `checkpoint_reached` (removed in session 1), `level_completed`, `game_over`, `pause_changed`, `settings_changed` |

## Planned (names are a proposal; the owning session may refine them)
| Signal | Parameters | Emitted when | Session |
| --- | --- | --- | --- |
| `player_hit` | amount, source_kind | the player takes damage (adds the source to `player_damaged`) | 1 |
| `lives_changed` / `life_lost` | lives / lives_left | the counter changes / a life is lost | 1 |
| `player_jumped` / `player_propelled` | - | jump / double jump | 1 |
| `dash_used` | stage | the dash is used | 1 |
| `bullet_dodged_with_dash` | - | a projectile is avoided thanks to dash invulnerability | 1 |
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
