class_name BossFactory
extends RefCounted
## Creates a boss from its id. EnemyData.variant decides the class.
## Uso: var boss := BossFactory.create(&"anton_chigurr"); boss.position = ...; add_child(boss)

static func create(boss_id: StringName) -> BaseBoss:
	var data: EnemyData = GameManager.get_enemy(boss_id)
	if data == null:
		push_warning("BossFactory: unknown boss '%s'" % boss_id)
		return null
	var boss: BaseBoss = null
	match data.variant:
		&"anton_chigurr":
			boss = AntonChigurr.new()
		_:
			push_warning("BossFactory: unknown variant '%s'" % data.variant)
			return null
	boss.setup(data)
	return boss
