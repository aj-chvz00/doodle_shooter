class_name BossFactory
extends RefCounted
## Crea un jefe por id. EnemyData.variant decide la clase.
## Uso: var boss := BossFactory.create(&"anton_chigurr"); boss.position = ...; add_child(boss)

static func create(boss_id: StringName) -> BaseBoss:
	var data: EnemyData = GameManager.get_enemy(boss_id)
	if data == null:
		push_warning("BossFactory: jefe desconocido '%s'" % boss_id)
		return null
	var boss: BaseBoss = null
	match data.variant:
		&"anton_chigurr":
			boss = AntonChigurr.new()
		_:
			push_warning("BossFactory: variante desconocida '%s'" % data.variant)
			return null
	boss.setup(data)
	return boss
