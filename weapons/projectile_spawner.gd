class_name ProjectileSpawner
extends RefCounted
## Single entry point that turns a WeaponData into projectiles in the world.
## Used by the player's WeaponHandler, by vehicles and by enemies, so a weapon
## behaves the same no matter who holds it. `player_owned` only switches the team
## (collision layers and look). To support a new projectile kind, add one branch
## in spawn_one() and nothing else.

const THROW_UPWARD_BIAS: float = -140.0


## One trigger pull: `weapon.pellets` projectiles spread by `weapon.spread_degrees`.
static func fire(parent: Node, weapon: WeaponData, muzzle: Vector2, direction: Vector2,
		damage: int, player_owned: bool = true) -> void:
	if parent == null or weapon == null:
		return
	for i: int in maxi(weapon.pellets, 1):
		var angle: float = direction.angle() + deg_to_rad(weapon.spread_degrees) * randf_range(-0.5, 0.5)
		spawn_one(parent, weapon, muzzle, Vector2.from_angle(angle), damage, player_owned)


## Spawns a single projectile of the weapon's kind.
static func spawn_one(parent: Node, weapon: WeaponData, position: Vector2, direction: Vector2,
		damage: int, player_owned: bool) -> void:
	match weapon.projectile_kind:
		WeaponData.PROJ_ROCKET:
			var rocket: Rocket = Rocket.new()
			rocket.setup(weapon, direction, damage, player_owned)
			parent.add_child(rocket)
			rocket.global_position = position
		WeaponData.PROJ_FLAME:
			var flame: FlameShot = FlameShot.new()
			flame.setup(weapon, direction, damage, player_owned)
			parent.add_child(flame)
			flame.global_position = position
		WeaponData.PROJ_GRENADE, WeaponData.PROJ_MOLOTOV:
			var launch: Vector2 = direction * weapon.bullet_speed + Vector2(0.0, THROW_UPWARD_BIAS)
			throw(parent, weapon, position, launch, damage, player_owned)
		_:
			var bullet: Bullet = Bullet.new()
			bullet.setup(weapon, direction, damage, player_owned)
			parent.add_child(bullet)
			bullet.global_position = position


## Lobbed projectile (grenade, molotov) with an explicit launch velocity.
static func throw(parent: Node, weapon: WeaponData, origin: Vector2, launch_velocity: Vector2,
		damage: int, player_owned: bool = true) -> void:
	var thrown: ThrownProjectile = ThrownProjectile.new()
	thrown.setup(weapon, launch_velocity, damage, player_owned)
	parent.add_child(thrown)
	thrown.global_position = origin
