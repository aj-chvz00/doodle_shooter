class_name EnemyFactory
extends RefCounted
## Crea un enemigo a partir de su id (EnemyData.variant decide la clase).
## Uso: var enemy := EnemyFactory.create(&"maton"); enemy.position = ...; add_child(enemy)

static func create(enemy_id: StringName) -> BaseEnemy:
	var data: EnemyData = GameManager.get_enemy(enemy_id)
	if data == null:
		push_warning("EnemyFactory: enemigo desconocido '%s'" % enemy_id)
		return null
	var enemy: BaseEnemy = null
	match data.variant:
		&"maton": enemy = Maton.new()
		&"francotirador": enemy = Sniper.new()
		&"escopetero": enemy = Shotgunner.new()
		&"pesado": enemy = Heavy.new()
		&"lanzagranadas": enemy = Bomber.new()
		&"dron": enemy = Drone.new()
		&"kamikaze": enemy = Kamikaze.new()
		&"piromano": enemy = Pyromaniac.new()
		_:
			push_warning("EnemyFactory: variante desconocida '%s'" % data.variant)
			return null
	enemy.setup(data)
	return enemy
