class_name EnemyFactory
extends RefCounted
## Creates an enemy from its id (EnemyData.variant decides the class).
## Usage: var enemy := EnemyFactory.create(&"thug"); enemy.position = ...; add_child(enemy)

static func create(enemy_id: StringName) -> BaseEnemy:
	var data: EnemyData = GameManager.get_enemy(enemy_id)
	if data == null:
		push_warning("EnemyFactory: unknown enemy '%s'" % enemy_id)
		return null
	var enemy: BaseEnemy = null
	match data.variant:
		&"thug": enemy = Thug.new()
		&"sniper": enemy = Sniper.new()
		&"shotgunner": enemy = Shotgunner.new()
		&"heavy": enemy = Heavy.new()
		&"grenadier": enemy = Bomber.new()
		&"drone": enemy = Drone.new()
		&"kamikaze": enemy = Kamikaze.new()
		&"pyromaniac": enemy = Pyromaniac.new()
		_:
			push_warning("EnemyFactory: unknown variant '%s'" % data.variant)
			return null
	enemy.setup(data)
	return enemy
