class_name StateMachine
extends Node
## Máquina de estados reutilizable (jugador, enemigos, jefes).
## Los estados son nodos State hijos, o se añaden por código con add_state().
## Los nombres se comparan en minúsculas.

signal state_changed(previous: StringName, next: StringName)

@export var initial_state: StringName = &""

var actor: Node
var current_state: State
var current_name: StringName = &""
var _states: Dictionary = {}


## Llamar una vez desde el dueño cuando ya tiene todo listo.
func setup(owner_actor: Node) -> void:
	actor = owner_actor
	for child: Node in get_children():
		if child is State and not _states.values().has(child):
			_register(StringName(String(child.name).to_lower()), child as State)
	for state: State in _states.values():
		state.actor = actor
	if initial_state != &"":
		transition_to(initial_state)


## Añade un estado construido por código.
func add_state(state_name: StringName, state: State) -> void:
	state.name = String(state_name)
	if state.get_parent() == null:
		add_child(state)
	_register(StringName(String(state_name).to_lower()), state)
	state.actor = actor


func transition_to(next: StringName, data: Dictionary = {}) -> void:
	var key: StringName = StringName(String(next).to_lower())
	if not _states.has(key):
		push_warning("StateMachine: estado inexistente '%s'" % next)
		return
	var previous: StringName = current_name
	if current_state != null:
		current_state.exit()
	current_state = _states[key] as State
	current_name = key
	current_state.enter(previous, data)
	state_changed.emit(previous, key)


func is_in(state_name: StringName) -> bool:
	return current_name == StringName(String(state_name).to_lower())


func _register(key: StringName, state: State) -> void:
	_states[key] = state
	state.state_machine = self
	if not state.finished.is_connected(transition_to):
		state.finished.connect(transition_to)


func _process(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state != null:
		current_state.handle_input(event)
