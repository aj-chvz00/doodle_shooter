extends Node
## Global signal bus. No node references another directly:
## everything emits/listens here. Contains no logic.

# --- Screen navigation (listened to by main.gd) ---
signal screen_requested(screen: StringName, payload: Dictionary)
signal back_requested  # Android Back button / Back key

# --- Player ---
signal player_health_changed(current: int, maximum: int)
signal player_shield_changed(current: int, maximum: int)
signal player_energy_changed(current: int, maximum: int)
signal player_damaged(amount: int)
signal player_died
signal touch_aim_changed(direction: Vector2, is_firing: bool)  # Touch right joystick
## `index` is the position of the weapon in the player's inventory (weapon wheel).
signal weapon_changed(weapon: WeaponData, index: int)
## The wheel contents changed: `states` is the live Array[WeaponState] inventory.
signal weapon_inventory_changed(states: Array, current_index: int)
signal ammo_changed(in_mag: int, reserve: int, infinite: bool)
signal reload_started(duration: float)
signal vehicle_entered(vehicle_name: String)
signal vehicle_exited
signal vehicle_health_changed(current: int, maximum: int)

# --- Economy and powerups ---
signal coin_collected(amount: int)
signal coins_changed(total: int)
signal powerup_started(data: PowerupData, duration: float)
signal powerup_tick(id: StringName, remaining: float, duration: float)
signal powerup_ended(data: PowerupData)

# --- Combat ---
signal enemy_killed(data: EnemyData, world_position: Vector2)
signal boss_spawned(boss_name: String, max_health: int)
signal boss_health_changed(current: int, maximum: int)
signal boss_phase_changed(phase: int)
signal boss_dialogue(lines: PackedStringArray)
signal boss_defeated
signal drop_requested(item_id: StringName, world_position: Vector2)  # Loot (coins, items)
signal camera_shake_requested(strength: float, duration: float)
signal time_scale_requested(scale: float)  # Bullet time

# --- Level flow ---
signal level_started(level: LevelData)
signal level_progress_changed(ratio: float)
signal checkpoint_reached(world_position: Vector2)
signal level_completed(result: Dictionary)
signal game_over

# --- System ---
signal pause_changed(is_paused: bool)
signal settings_changed
