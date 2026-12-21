# Events contract

All gameplay communication goes through the `Events` autoload (`autoload/events.gd`). Objectives,
achievements and statistics will be built on these signals, so every mechanic emits them from day one.

## Rules
- Past-tense names (`dash_used`, `weapon_discovered`).
- Pass ids and values, not node references, when possible.
- Never change the signature of an existing signal without declaring a contract change. Add a new one.
- The session that adds a signal moves it from "Planned" to "Implemented" in this file.

## Implemented (commit faae18e)
| Group | Signals |
| --- | --- |
| Screens | `screen_requested`, `back_requested` |
| Player | `player_health_changed`, `player_shield_changed`, `player_energy_changed`, `player_damaged`, `player_died`, `touch_aim_changed` |
| Weapons | `weapon_changed`, `weapon_inventory_changed`, `ammo_changed`, `reload_started` |
| Vehicles | `vehicle_entered`, `vehicle_exited`, `vehicle_health_changed` |
| Economy and powerups | `coin_collected`, `coins_changed`, `powerup_started`, `powerup_tick`, `powerup_ended` |
| Combat | `enemy_killed`, `boss_spawned`, `boss_health_changed`, `boss_phase_changed`, `boss_dialogue`, `boss_defeated`, `drop_requested`, `camera_shake_requested`, `time_scale_requested` |
| Level and system | `level_started`, `level_progress_changed`, `checkpoint_reached` (to be removed with lives), `level_completed`, `game_over`, `pause_changed`, `settings_changed` |

## Planned (names are a proposal; the owning session may refine them)
| Signal | Session |
| --- | --- |
| `lives_changed(lives: int)`, `life_lost(lives_left: int)` | 1 |
| `player_hit(amount: int, source_kind: StringName)` | 1 |
| `player_jumped`, `propulsion_used`, `dash_used(stage: int)`, `bullet_dodged` | 1 |
| `damage_dealt(amount: int, weapon_id: StringName, is_critical: bool)` | 2 |
| `enemy_defeated(enemy_id: StringName, weapon_id: StringName, is_critical: bool)` | 2 |
| `weapon_picked_up(weapon_id: StringName, is_new: bool)`, `weapon_discovered(weapon_id: StringName)` | 2 |
| `enemy_spawned(enemy_id: StringName)`, `rampage_zone_entered`, `rampage_zone_cleared` | 4 |
| `vehicle_used(vehicle_id: StringName)` | 5 |
| `gem_collected(gem_id: StringName, value: int)`, `combo_changed(count: int)`, `powerup_collected(powerup_id: StringName, rarity: int)` | 7 |
| `distance_changed(meters: int)`, `wave_started(index: int)`, `wave_cleared(index: int)` | 8 |
