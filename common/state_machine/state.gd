class_name State
extends Node
## Estado base. Sobrescribe enter/exit/update/physics_update.
## Para cambiar de estado emite: finished.emit(&"nombre", {datos}).

signal finished(next_state: StringName, data: Dictionary)

var actor: Node  # El dueño (jugador, enemigo, jefe...). Lo asigna StateMachine.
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
