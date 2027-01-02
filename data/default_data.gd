extends RefCounted
## Data created in memory when no .tres files exist. GameManager calls
## populate() on startup; anything already loaded from .tres takes priority.
## To tweak a weapon, just change its row in _add_weapons().
##
## Weapons are a single data model: enemies and vehicles carry tuned COPIES of
## registered weapons (see WeaponFactory), never hand-written stubs.

const SPRITE_HEIGHT: float = 20.0


static func populate(gm: Object) -> void:
	_add_skins(gm)
	_add_weapons(gm)
	_add_enemies(gm)
	_add_powerups(gm)
	_add_vehicles(gm)
	_add_chapters(gm)


# ------------------------------------------------------------------ Skins
static func _add_skins(gm: Object) -> void:
	_skin(gm, &"doodle_soldier", "Doodle Soldier", "The classic notebook recruit.", 0,
			Color(0.50, 0.62, 0.38), Color(0.10, 0.12, 0.10), Color(0.35, 0.45, 0.25), &"helmet")
	_skin(gm, &"sharp_agent", "Sharp Agent", "Suit, tie and zero sense of ridicule.", 150,
			Color(0.22, 0.22, 0.28), Color(0.08, 0.08, 0.12), Color(0.85, 0.15, 0.15), &"hat_tie")
	_skin(gm, &"pen_cowboy", "Pen Cowboy", "Drawn in blue ink with plenty of attitude.", 200,
			Color(0.75, 0.50, 0.30), Color(0.15, 0.10, 0.20), Color(0.55, 0.33, 0.15), &"cowboy_hat")
	_skin(gm, &"notebook_ninja", "Notebook Ninja", "Stealthy, except for the ink stains.", 250,
			Color(0.16, 0.16, 0.22), Color(0.05, 0.05, 0.10), Color(0.85, 0.20, 0.25), &"ninja_band")


static func _skin(gm: Object, id: StringName, display_name: String, description: String, price: int,
		body: Color, outline: Color, accent: Color, hat: StringName) -> void:
	var skin: SkinData = SkinData.new()
	skin.id = id
	skin.display_name = display_name
	skin.description = description
	skin.price = price
	skin.unlocked_by_default = price == 0
	skin.body_color = body
	skin.outline_color = outline
	skin.accent_color = accent
	skin.hat_kind = hat
	gm.call("register_resource", &"skin", skin)


# ------------------------------------------------------------------ Weapons
static func _add_weapons(gm: Object) -> void:
	var primary: WeaponData.Slot = WeaponData.Slot.PRIMARY
	var secondary: WeaponData.Slot = WeaponData.Slot.SECONDARY
	var throwable: WeaponData.Slot = WeaponData.Slot.THROWABLE
	var auto: WeaponData.FireMode = WeaponData.FireMode.AUTO

	_weapon(gm, &"beretta", {
		"display_name": "Beretta", "slot": secondary, "fire_mode": WeaponData.FireMode.SEMI,
		"damage": 8, "fire_rate": 4.5, "bullet_speed": 1100.0, "bullet_lifetime": 1.0,
		"spread_degrees": 1.5, "recoil": 20.0, "magazine_size": 12, "reserve_ammo": 0,
		"reload_time": 1.0, "infinite_ammo": true, "muzzle_offset": Vector2(36.0, -5.0),
		"unlocked_by_default": true, "sfx_id": &"shoot"})
	_weapon(gm, &"uzi", {
		"display_name": "Uzi", "slot": primary, "fire_mode": auto,
		"damage": 5, "fire_rate": 16.0, "bullet_speed": 1000.0, "bullet_lifetime": 0.8,
		"spread_degrees": 9.0, "recoil": 25.0, "magazine_size": 30, "reserve_ammo": 150,
		"reload_time": 1.4, "muzzle_offset": Vector2(38.0, -5.0), "price": 300, "sfx_id": &"shoot_smg"})
	_weapon(gm, &"mp5", {
		"display_name": "MP5", "slot": primary, "fire_mode": auto,
		"damage": 7, "fire_rate": 11.0, "bullet_speed": 1100.0, "bullet_lifetime": 1.0,
		"spread_degrees": 3.5, "recoil": 28.0, "magazine_size": 30, "reserve_ammo": 150,
		"reload_time": 1.5, "muzzle_offset": Vector2(48.0, -5.0), "price": 400, "sfx_id": &"shoot_smg"})
	_weapon(gm, &"ar15", {
		"display_name": "AR-15", "slot": primary, "fire_mode": WeaponData.FireMode.BURST,
		"damage": 11, "fire_rate": 3.0, "burst_count": 3, "burst_interval": 0.07,
		"bullet_speed": 1300.0, "bullet_lifetime": 1.2, "spread_degrees": 2.0, "recoil": 45.0,
		"magazine_size": 30, "reserve_ammo": 120, "reload_time": 1.7,
		"muzzle_offset": Vector2(56.0, -6.0), "price": 500, "sfx_id": &"shoot"})
	_weapon(gm, &"ak47", {
		"display_name": "AK-47", "slot": primary, "fire_mode": auto,
		"damage": 15, "fire_rate": 8.0, "bullet_speed": 1200.0, "bullet_lifetime": 1.2,
		"spread_degrees": 4.5, "recoil": 90.0, "magazine_size": 30, "reserve_ammo": 120,
		"reload_time": 2.0, "muzzle_offset": Vector2(54.0, -5.0), "price": 600, "sfx_id": &"shoot_heavy"})
	_weapon(gm, &"fal", {
		"display_name": "FAL", "slot": primary, "fire_mode": auto,
		"damage": 18, "fire_rate": 5.5, "bullet_speed": 1300.0, "bullet_lifetime": 1.3,
		"spread_degrees": 2.5, "recoil": 70.0, "magazine_size": 20, "reserve_ammo": 100,
		"reload_time": 1.9, "muzzle_offset": Vector2(60.0, -5.5), "price": 650, "sfx_id": &"shoot_heavy"})
	_weapon(gm, &"scar_l", {
		"display_name": "SCAR-L", "slot": primary, "fire_mode": auto,
		"damage": 12, "fire_rate": 9.0, "bullet_speed": 1250.0, "bullet_lifetime": 1.2,
		"spread_degrees": 1.5, "recoil": 35.0, "magazine_size": 30, "reserve_ammo": 150,
		"reload_time": 1.6, "muzzle_offset": Vector2(54.0, -6.0), "price": 700, "sfx_id": &"shoot"})
	_weapon(gm, &"m249", {
		"display_name": "M249", "slot": primary, "fire_mode": auto,
		"damage": 10, "fire_rate": 12.0, "bullet_speed": 1150.0, "bullet_lifetime": 1.1,
		"spread_degrees": 5.0, "recoil": 40.0, "magazine_size": 100, "reserve_ammo": 200,
		"reload_time": 4.0, "move_speed_multiplier": 0.8, "muzzle_offset": Vector2(70.0, -7.0),
		"price": 800, "sfx_id": &"shoot_heavy"})
	_weapon(gm, &"shotgun", {
		"display_name": "Shotgun", "slot": primary, "fire_mode": WeaponData.FireMode.SEMI,
		"damage": 6, "fire_rate": 1.2, "pellets": 7, "spread_degrees": 30.0,
		"bullet_speed": 900.0, "bullet_lifetime": 0.5, "recoil": 80.0,
		"magazine_size": 6, "reserve_ammo": 36, "reload_time": 2.0,
		"muzzle_offset": Vector2(52.0, -6.0), "price": 450, "sfx_id": &"shoot_heavy"})
	_weapon(gm, &"minigun", {
		"display_name": "Minigun", "slot": primary, "fire_mode": auto, "windup_time": 0.8,
		"damage": 6, "fire_rate": 30.0, "bullet_speed": 1100.0, "bullet_lifetime": 1.0,
		"spread_degrees": 8.0, "recoil": 15.0, "magazine_size": 200, "reserve_ammo": 400,
		"reload_time": 4.5, "move_speed_multiplier": 0.45, "muzzle_offset": Vector2(60.0, -8.0),
		"price": 1200, "sfx_id": &"shoot_smg"})
	_weapon(gm, &"rocket_launcher", {
		"display_name": "Lanzacohetes", "slot": primary, "fire_mode": WeaponData.FireMode.EXPLOSIVE,
		"damage": 60, "damage_type": DamageTypes.Type.EXPLOSION, "fire_rate": 0.9,
		"bullet_speed": 650.0, "bullet_lifetime": 2.2, "spread_degrees": 0.5, "recoil": 140.0,
		"magazine_size": 1, "reserve_ammo": 8, "reload_time": 2.2, "explosion_radius": 130.0,
		"projectile_kind": WeaponData.PROJ_ROCKET, "muzzle_offset": Vector2(66.0, -6.0),
		"price": 1000, "sfx_id": &"shoot_heavy"})
	_weapon(gm, &"flamethrower", {
		"display_name": "Lanzallamas", "slot": primary, "fire_mode": WeaponData.FireMode.CONTINUOUS,
		"damage": 4, "damage_type": DamageTypes.Type.FIRE, "fire_rate": 14.0,
		"bullet_speed": 420.0, "bullet_lifetime": 0.45, "spread_degrees": 12.0, "recoil": 5.0,
		"magazine_size": 100, "reserve_ammo": 200, "reload_time": 3.0, "burn_dps": 8.0,
		"burn_duration": 3.0, "move_speed_multiplier": 0.85,
		"projectile_kind": WeaponData.PROJ_FLAME, "muzzle_offset": Vector2(58.0, -6.0),
		"price": 900, "sfx_id": &"flame"})
	_weapon(gm, &"grenade", {
		"display_name": "Grenade", "slot": throwable, "fire_mode": WeaponData.FireMode.THROWN,
		"damage": 70, "damage_type": DamageTypes.Type.EXPLOSION, "fire_rate": 1.5,
		"bullet_speed": 650.0, "magazine_size": 1, "reserve_ammo": 3, "reload_time": 0.4,
		"explosion_radius": 120.0, "fuse_time": 1.8, "arc_gravity": 900.0,
		"projectile_kind": WeaponData.PROJ_GRENADE, "muzzle_offset": Vector2(6.0, 0.0),
		"price": 150, "sfx_id": &"throw"})
	_weapon(gm, &"molotov", {
		"display_name": "Molotov", "slot": throwable, "fire_mode": WeaponData.FireMode.THROWN,
		"damage": 3, "damage_type": DamageTypes.Type.FIRE, "fire_rate": 1.5,
		"bullet_speed": 600.0, "magazine_size": 1, "reserve_ammo": 3, "reload_time": 0.4,
		"explosion_radius": 80.0, "burn_dps": 10.0, "burn_duration": 3.0, "zone_duration": 4.0,
		"arc_gravity": 900.0, "projectile_kind": WeaponData.PROJ_MOLOTOV,
		"muzzle_offset": Vector2(22.0, -2.0), "price": 200, "sfx_id": &"throw"})


## Creates a WeaponData applying the dictionary properties (keys = variable names).
static func _weapon(gm: Object, id: StringName, props: Dictionary) -> void:
	var weapon: WeaponData = WeaponData.new()
	weapon.id = id
	weapon.sprite_kind = id
	weapon.sprite_size = Vector2(DoodleShapes.natural_width(id), SPRITE_HEIGHT)
	for key: Variant in props:
		weapon.set(String(key), props[key])
	gm.call("register_resource", &"weapon", weapon)


## Looks up an already registered weapon (weapons are registered before enemies/vehicles).
static func _weapon_of(gm: Object, id: StringName) -> WeaponData:
	return gm.call("get_weapon", id) as WeaponData


# ---------------------------------------------------------------- Enemies
static func _add_enemies(gm: Object) -> void:
	var ring: BulletPattern = _pattern({"kind": BulletPattern.Kind.RING, "bullet_count": 10,
			"bullet_speed": 230.0, "bullet_damage": Balance.PATTERN_BULLET_DAMAGE})
	var spiral: BulletPattern = _pattern({"kind": BulletPattern.Kind.SPIRAL, "bullet_count": 24,
			"duration": 1.2, "arms": 2, "rotation_step_degrees": 22.0, "bullet_speed": 220.0, "bullet_damage": Balance.PATTERN_BULLET_DAMAGE})

	# Common enemies: weapon only (no patterns). The weapon defines how they shoot.
	_enemy(gm, &"thug", {
		"display_name": "Basic Thug", "variant": &"thug", "body_color": Color(0.85, 0.35, 0.35),
		"max_health": 30, "move_speed": 80.0, "detect_range": 520.0, "attack_range": 420.0,
		"attack_cooldown": 1.4, "telegraph_time": 0.3, "contact_damage": Balance.CONTACT_DAMAGE, "patrol_range": 180.0,
		"coin_reward": 3, "score": 100},
		_patterns([]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"beretta")), _drops(0.15, 0.05, 0.05))

	_enemy(gm, &"sniper", {
		"display_name": "Sniper", "variant": &"sniper", "body_color": Color(0.30, 0.50, 0.35),
		"max_health": 25, "move_speed": 90.0, "detect_range": 950.0, "attack_range": 850.0,
		"attack_cooldown": 3.0, "telegraph_time": 1.0, "contact_damage": Balance.CONTACT_DAMAGE, "patrols": false,
		"approaches": false, "min_distance": 260.0, "coin_reward": 6, "score": 200},
		_patterns([]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"fal"), {"fire_mode": WeaponData.FireMode.SEMI,
			"damage": 25, "bullet_speed": 950.0, "bullet_lifetime": 2.5}), _drops(0.25, 0.1, 0.12))

	_enemy(gm, &"shotgunner", {
		"display_name": "Shotgunner", "variant": &"shotgunner", "body_color": Color(0.80, 0.55, 0.25),
		"max_health": 45, "move_speed": 100.0, "detect_range": 450.0, "attack_range": 300.0,
		"attack_cooldown": 1.8, "telegraph_time": 0.45, "contact_damage": Balance.CONTACT_DAMAGE,
		"coin_reward": 5, "score": 150},
		_patterns([]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"shotgun"), {"spread_degrees": 55.0,
			"bullet_speed": 330.0, "bullet_lifetime": 0.9}), _drops(0.2, 0.08, 0.08))

	_enemy(gm, &"heavy", {
		"display_name": "Heavy", "variant": &"heavy", "body_color": Color(0.45, 0.45, 0.55),
		"body_scale": 1.35, "max_health": 160, "move_speed": 50.0, "detect_range": 520.0,
		"attack_range": 430.0, "attack_cooldown": 2.2, "telegraph_time": 0.5, "recover_time": 0.6,
		"contact_damage": Balance.CONTACT_DAMAGE, "resist_bullet": 0.4, "resist_explosion": 1.6,
		"coin_reward": 10, "score": 300},
		_patterns([]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"m249"), {"spread_degrees": 8.0}), _drops(0.35, 0.2, 0.15))

	# Mini-boss keeps bullet-hell patterns; its weapon is visual only
	_enemy(gm, &"mini_boss", {
		"display_name": "Captain Toll", "variant": &"heavy", "body_color": Color(0.60, 0.35, 0.35),
		"body_scale": 1.6, "max_health": 350, "move_speed": 40.0, "detect_range": 600.0,
		"attack_range": 480.0, "attack_cooldown": 1.8, "telegraph_time": 0.6, "recover_time": 0.6,
		"contact_damage": Balance.CONTACT_DAMAGE, "resist_bullet": 0.5, "resist_explosion": 1.4, "patrol_range": 80.0,
		"coin_reward": 40, "score": 800},
		_patterns([
			_pattern({"kind": BulletPattern.Kind.AIMED_BURST, "bullet_count": 6, "burst_interval": 0.12,
				"bullet_speed": 330.0, "bullet_damage": Balance.PATTERN_BULLET_DAMAGE, "spread_degrees": 8.0}),
			_pattern({"kind": BulletPattern.Kind.FAN, "bullet_count": 9, "spread_degrees": 70.0,
				"bullet_speed": 300.0, "bullet_damage": Balance.PATTERN_BULLET_DAMAGE, "bullet_lifetime": 1.6}),
			ring]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"m249")),
		_drops_list([{"id": &"health", "chance": 1.0}, {"id": &"powerup_shield", "chance": 1.0}]))

	_enemy(gm, &"anton_chigurr", {
		"display_name": "Anton Chigurr", "variant": &"anton_chigurr", "body_color": Color(0.16, 0.16, 0.19),
		"body_scale": 1.3, "max_health": 500, "move_speed": 90.0, "detect_range": 950.0,
		"attack_range": 700.0, "contact_damage": Balance.CONTACT_DAMAGE, "resist_bullet": 0.8, "resist_explosion": 1.2,
		"resist_fire": 0.6, "coin_reward": 100, "score": 2000},
		_patterns([]), null, _drops_list([{"id": &"health", "chance": 1.0}]))

	_enemy(gm, &"grenadier", {
		"display_name": "Grenadier", "variant": &"grenadier", "body_color": Color(0.50, 0.55, 0.35),
		"max_health": 28, "move_speed": 60.0, "detect_range": 620.0, "attack_range": 540.0,
		"attack_cooldown": 2.6, "telegraph_time": 0.8, "contact_damage": Balance.CONTACT_DAMAGE, "min_distance": 200.0,
		"resist_bullet": 1.3, "coin_reward": 6, "score": 200},
		_patterns([]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"grenade"), {"damage": 35, "explosion_radius": 95.0,
			"fuse_time": 1.6}), _drops(0.2, 0.1, 0.1))

	# Drone: bullet-hell patterns, no weapon
	_enemy(gm, &"drone", {
		"display_name": "Drone", "variant": &"drone", "body_color": Color(0.55, 0.60, 0.72),
		"max_health": 20, "move_speed": 120.0, "detect_range": 750.0, "attack_range": 520.0,
		"attack_cooldown": 2.2, "telegraph_time": 0.5, "contact_damage": Balance.CONTACT_DAMAGE, "flying": true,
		"patrol_range": 140.0, "coin_reward": 4, "score": 150},
		_patterns([ring, spiral]), null, _drops(0.1, 0.05, 0.1))

	_enemy(gm, &"kamikaze", {
		"display_name": "Kamikaze", "variant": &"kamikaze", "body_color": Color(0.90, 0.60, 0.20),
		"body_scale": 0.9, "max_health": 15, "move_speed": 230.0, "detect_range": 650.0,
		"attack_range": 70.0, "attack_cooldown": 0.2, "telegraph_time": 0.55, "recover_time": 0.2,
		"contact_damage": 0, "patrols": false, "coin_reward": 2, "score": 120},
		_patterns([]), null, _drops(0.0, 0.0, 0.0))

	_enemy(gm, &"pyromaniac", {
		"display_name": "Pyromaniac", "variant": &"pyromaniac", "body_color": Color(0.90, 0.40, 0.20),
		"max_health": 70, "move_speed": 70.0, "detect_range": 500.0, "attack_range": 270.0,
		"attack_cooldown": 1.6, "telegraph_time": 0.5, "recover_time": 0.5, "contact_damage": Balance.CONTACT_DAMAGE,
		"resist_fire": 0.1, "resist_explosion": 1.8, "coin_reward": 8, "score": 250},
		_patterns([]),
		WeaponFactory.for_enemy(_weapon_of(gm, &"flamethrower"), {"damage": 8, "bullet_speed": 360.0,
			"bullet_lifetime": 0.5, "spread_degrees": 14.0, "burn_dps": 6.0, "burn_duration": 2.5}),
		_drops(0.2, 0.15, 0.1))


static func _enemy(gm: Object, id: StringName, props: Dictionary, patterns: Array[Resource],
		weapon: WeaponData, drops: Array[Dictionary]) -> void:
	var enemy: EnemyData = EnemyData.new()
	enemy.id = id
	for key: Variant in props:
		enemy.set(String(key), props[key])
	enemy.patterns = patterns
	enemy.weapon = weapon
	enemy.drop_table = drops
	gm.call("register_resource", &"enemy", enemy)


static func _pattern(props: Dictionary) -> BulletPattern:
	var pattern: BulletPattern = BulletPattern.new()
	for key: Variant in props:
		pattern.set(String(key), props[key])
	return pattern


static func _patterns(list: Array) -> Array[Resource]:
	var result: Array[Resource] = []
	for item: Variant in list:
		result.append(item as Resource)
	return result


## Loot table: ammo, health and energy (yellow bolt).
static func _drops(ammo_chance: float, health_chance: float, energy_chance: float = 0.0) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if ammo_chance > 0.0:
		result.append({"id": &"ammo", "chance": ammo_chance})
	if health_chance > 0.0:
		result.append({"id": &"health", "chance": health_chance})
	if energy_chance > 0.0:
		result.append({"id": &"energy", "chance": energy_chance})
	return result


# ---------------------------------------------------------------- Powerups
static func _add_powerups(gm: Object) -> void:
	var effect: Dictionary = {
		"shield": PowerupData.Effect.SHIELD, "fire_rate": PowerupData.Effect.FIRE_RATE,
		"damage": PowerupData.Effect.DAMAGE, "speed_jump": PowerupData.Effect.SPEED_JUMP,
		"magnet": PowerupData.Effect.MAGNET, "infinite_ammo": PowerupData.Effect.INFINITE_AMMO,
		"slow_time": PowerupData.Effect.SLOW_TIME, "invincible": PowerupData.Effect.INVINCIBLE,
		"infinite_energy": PowerupData.Effect.INFINITE_ENERGY, "double_shield": PowerupData.Effect.DOUBLE_SHIELD,
	}
	_powerup(gm, &"shield", effect["shield"], "Paper Shield", "Refills the shield bar.", 1.0, float(Balance.SHIELD_POWERUP_AMOUNT), Color(0.4, 0.7, 1.0), &"shield")
	_powerup(gm, &"fire_rate", effect["fire_rate"], "Double Fire Rate", "You shoot twice as fast.", 10.0, 2.0, Color(1.0, 0.6, 0.3), &"fire_rate")
	_powerup(gm, &"damage", effect["damage"], "Double Damage", "Your bullets deal twice the damage.", 10.0, 2.0, Color(0.95, 0.35, 0.35), &"damage")
	_powerup(gm, &"speed_jump", effect["speed_jump"], "Speed & Super Jump", "Run faster and jump higher.", 12.0, 1.5, Color(1.0, 0.9, 0.3), &"speed")
	_powerup(gm, &"magnet", effect["magnet"], "Coin Magnet", "Pulls in nearby coins.", 15.0, 350.0, Color(0.9, 0.4, 0.5), &"magnet")
	_powerup(gm, &"infinite_ammo", effect["infinite_ammo"], "Infinite Ammo", "You never spend ammo.", 8.0, 1.0, Color(0.5, 0.85, 0.5), &"infinite")
	_powerup(gm, &"slow_time", effect["slow_time"], "Slow Time", "Everything slows down: perfect for dodging.", 6.0, 0.45, Color(0.7, 0.6, 1.0), &"slow_time")
	_powerup(gm, &"invincible", effect["invincible"], "Invincibility", "Nothing can hurt you.", 6.0, 1.0, Color(1.0, 0.85, 0.2), &"star")
	_powerup(gm, &"infinite_energy", effect["infinite_energy"], TranslationServer.translate(&"POWERUP_INFINITE_ENERGY"),
			TranslationServer.translate(&"POWERUP_INFINITE_ENERGY_DESC"), 25.0, 1.0, Color(1.0, 0.85, 0.15), &"infinite_energy")
	_powerup(gm, &"double_shield", effect["double_shield"], TranslationServer.translate(&"POWERUP_DOUBLE_SHIELD"),
			TranslationServer.translate(&"POWERUP_DOUBLE_SHIELD_DESC"), 1.0, float(Balance.DOUBLE_SHIELD_PERCENT), Color(0.7, 0.4, 0.95), &"shield")


static func _powerup(gm: Object, id: StringName, effect_type: int, display_name: String, description: String,
		duration: float, value: float, color: Color, icon: StringName) -> void:
	var powerup: PowerupData = PowerupData.new()
	powerup.id = id
	powerup.effect = effect_type as PowerupData.Effect
	powerup.display_name = display_name
	powerup.description = description
	powerup.duration = duration
	powerup.value = value
	powerup.color = color
	powerup.icon_kind = icon
	gm.call("register_resource", &"powerup", powerup)


# ---------------------------------------------------------------- Vehicles
static func _add_vehicles(gm: Object) -> void:
	# Vehicle guns are full-stat copies (player-scale damage), not enemy-scaled
	var jeep_gun: WeaponData = WeaponFactory.variant(_weapon_of(gm, &"m249"), {
		"display_name": "Mounted machine gun", "damage": 8, "fire_rate": 12.0, "bullet_speed": 1200.0,
		"bullet_lifetime": 1.1, "spread_degrees": 3.0, "recoil": 30.0, "sfx_id": &"shoot_smg",
		"sprite_size": Vector2(54.0, SPRITE_HEIGHT)})
	_vehicle(gm, &"jeep", {
		"display_name": "Doodle Jeep", "kind": VehicleData.Kind.GROUND, "max_health": 120,
		"max_speed": 380.0, "acceleration": 900.0, "friction": 700.0, "jump_velocity": -420.0,
		"size": Vector2(150.0, 56.0), "aimable_turret": true, "explosion_radius": 140.0,
		"explosion_damage": 40, "body_color": Color(0.45, 0.60, 0.35)}, jeep_gun)
	var plane_gun: WeaponData = WeaponFactory.variant(_weapon_of(gm, &"uzi"), {
		"display_name": "Front machine gun", "damage": 6, "fire_rate": 14.0, "bullet_speed": 1100.0,
		"bullet_lifetime": 1.0, "spread_degrees": 4.0, "recoil": 20.0, "sfx_id": &"shoot_smg"})
	_vehicle(gm, &"paper_plane", {
		"display_name": "Paper Plane", "kind": VehicleData.Kind.AIR, "max_health": 70,
		"max_speed": 420.0, "acceleration": 1400.0, "friction": 900.0, "size": Vector2(90.0, 36.0),
		"aimable_turret": false, "explosion_radius": 110.0, "explosion_damage": 30,
		"body_color": Color(0.96, 0.96, 1.0)}, plane_gun)


static func _vehicle(gm: Object, id: StringName, props: Dictionary, weapon: WeaponData) -> void:
	var vehicle: VehicleData = VehicleData.new()
	vehicle.id = id
	for key: Variant in props:
		vehicle.set(String(key), props[key])
	vehicle.weapon = weapon
	gm.call("register_resource", &"vehicle", vehicle)


## Loot table built from a literal list.
static func _drops_list(list: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Variant in list:
		result.append(entry as Dictionary)
	return result


# ---------------------------------------------------------------- Chapters and levels
const LEVEL_DIR: String = "res://levels/chapters/cap_01_pulp_friction/"


static func _add_chapters(gm: Object) -> void:
	var levels: Array[LevelData] = []
	levels.append(_level(&"1-1", 1, "Briefcase Alley",
			"An alley, a glowing briefcase and zero explanations.", "level_1_1.gd", true, false, &"", 7200.0, 150.0, 3, 15))
	levels.append(_level(&"1-2", 2, "Doodle Highway",
			"Drive, jump pits and pay the toll. With bullets.", "level_1_2.gd", true, false, &"1-1", 9800.0, 260.0, 4, 30))
	levels.append(_level(&"1-3", 3, "Dangerous Burgers",
			"Pending: the Royal with Pickle has secrets.", "level_1_3.gd", false, false, &"1-2", 8000.0, 200.0, 3, 20))
	levels.append(_level(&"1-4", 4, "Suit Basement",
			"Pending: too many ties for so little space.", "level_1_4.gd", false, false, &"1-3", 8000.0, 200.0, 3, 20))
	levels.append(_level(&"1-5", 5, "Dance Contest",
			"Pending: dodge to the beat of the music.", "level_1_5.gd", false, false, &"1-4", 8000.0, 200.0, 3, 20))
	levels.append(_level(&"1-6", 6, "Anton Chigurr",
			"A coin decides your fate. Heads or tails: you just dodge.", "level_1_6.gd", true, true, &"1-5", 2200.0, 180.0, 3, 10))
	var chapter: ChapterData = ChapterData.new()
	chapter.id = &"pulp_friction"
	chapter.title = "Pulp Friction"
	chapter.subtitle = "Parody of Pulp Fiction"
	chapter.description = "Suited agents, a mysterious briefcase and burgers with pickles."
	chapter.world_index = 1
	chapter.chapter_index = 1
	chapter.levels = levels
	chapter.boss_id = &"anton_chigurr"
	chapter.theme_color = Color(0.85, 0.35, 0.3)
	gm.call("register_resource", &"chapter", chapter)


static func _level(id: StringName, index: int, title: String, intro: String, script_name: String,
		implemented: bool, boss: bool, requires: StringName, length: float, par_time: float,
		max_damage: int, coins: int) -> LevelData:
	var level: LevelData = LevelData.new()
	level.id = id
	level.level_index = index
	level.title = title
	level.intro_text = intro
	level.builder_path = LEVEL_DIR + script_name
	level.implemented = implemented
	level.is_boss_level = boss
	level.unlock_requires = requires
	level.length_px = length
	level.par_time = par_time
	level.max_damage_for_star = max_damage
	level.coins_for_star = coins
	return level
