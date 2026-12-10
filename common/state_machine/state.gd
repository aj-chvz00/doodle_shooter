class_name State
extends Node
## Base state. Override enter/exit/update/physics_update.
## To change state, emit: finished.emit(&"name", {data}).

signal finished(next_state: StringName, data: Dictionary)

var actor: Node  # The owner (player, enemy, boss...). Assigned by StateMachine.
var state_machine: StateMachine


func enter(_previous: StringName, _data: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass
