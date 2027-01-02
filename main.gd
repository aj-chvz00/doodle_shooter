extends Node
## Game root. Switches between screens by listening to Events.screen_requested:
## menus (main_menu, story_select, customization, options, diagnostics) and gameplay
## (level, victory, game_over, restart_level, next_level, test_arena).

var _menu_layer: CanvasLayer
var _paper: PaperBackground
var _current_menu: Control
var _current_menu_id: StringName = &""
var _arena: TestArena
var _level: BaseLevel
var _overlay: Node
var _selftest_text: String = ""
var _menu_time: float = 0.0

const MENU_SCROLL_SPEED: Vector2 = Vector2(18.0, 9.0)


# Test state (inner class) used to verify the StateMachine
class _TestState extends State:
	var entered: int = 0
	var exited: int = 0

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		entered += 1

	func exit() -> void:
		exited += 1


func _ready() -> void:
	Events.back_requested.connect(_on_back_requested)
	Events.screen_requested.connect(_on_screen_requested)
	_paper = PaperBackground.new()
	add_child(_paper)
	_menu_layer = CanvasLayer.new()
	add_child(_menu_layer)
	if OS.is_debug_build():
		_selftest_text = _run_selftest()
		print(_selftest_text)
	_show_menu_screen(&"main_menu")


func _process(delta: float) -> void:
	if _menu_layer.visible:
		_menu_time += delta
		_paper.set_scroll(MENU_SCROLL_SPEED * _menu_time)


func _notification(what: int) -> void:
	# Android Back button
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Events.back_requested.emit()


func _on_back_requested() -> void:
	# In a level the HUD handles it (pause)
	if _arena != null:
		Events.screen_requested.emit(&"main_menu", {})
	elif _level == null and _current_menu_id != &"main_menu":
		Events.screen_requested.emit(&"main_menu", {})


# ------------------------------------------------------------ Screens
func _on_screen_requested(screen: StringName, payload: Dictionary) -> void:
	match screen:
		&"main_menu", &"story_select", &"customization", &"options", &"diagnostics":
			_go_to_menu(screen)
		&"test_arena":
			_open_arena()
		&"level":
			_open_level(payload["level"] as LevelData)
		&"victory":
			_show_overlay(VictoryScreen.create(payload, GameManager.get_next_level(GameManager.current_level)))
		&"game_over":
			_show_overlay(GameOverScreen.create())
		&"restart_level":
			GameManager.start_level(GameManager.current_chapter, GameManager.current_level)
		&"next_level":
			GameManager.start_level(GameManager.current_chapter, payload["level"] as LevelData)


func _go_to_menu(screen: StringName) -> void:
	_close_world()
	AudioManager.stop_music()
	_show_menu_screen(screen)


func _show_menu_screen(screen: StringName) -> void:
	if _current_menu != null:
		_current_menu.queue_free()
		_current_menu = null
	_current_menu_id = screen
	match screen:
		&"story_select":
			_current_menu = StorySelect.new()
		&"customization":
			_current_menu = CustomizationMenu.new()
		&"options":
			_current_menu = OptionsMenu.new()
		&"diagnostics":
			_current_menu = DiagnosticsMenu.create(_selftest_text)
		_:
			_current_menu = MainMenu.new()
			_current_menu_id = &"main_menu"
	_menu_layer.add_child(_current_menu)
	_menu_layer.visible = true
	_paper.visible = true


func _hide_menus() -> void:
	_menu_layer.visible = false
	_paper.visible = false


func _show_overlay(overlay: Node) -> void:
	_clear_overlay()
	_overlay = overlay
	add_child(overlay)
	get_tree().paused = true


func _clear_overlay() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	get_tree().paused = false


func _close_world() -> void:
	Events.time_scale_requested.emit(1.0)
	_clear_overlay()
	if _arena != null:
		_arena.queue_free()
		_arena = null
	if _level != null:
		_level.queue_free()
		_level = null


func _open_arena() -> void:
	if _arena != null:
		return
	_close_world()
	_hide_menus()
	_arena = TestArena.new()
	add_child(_arena)


func _open_level(level: LevelData) -> void:
	_close_world()
	var script: GDScript = load(level.builder_path) as GDScript
	if script == null:
		push_error("Could not load level: %s" % level.builder_path)
		_go_to_menu(&"main_menu")
		return
	var instance: BaseLevel = script.new() as BaseLevel
	instance.setup(GameManager.current_chapter, level)
	_hide_menus()
	_level = instance
	add_child(_level)


# ------------------------------------------------------------- Self-test
func _run_selftest() -> String:
	var lines: PackedStringArray = []

	# 1) HealthComponent
	var health: HealthComponent = HealthComponent.new()
	add_child(health)
	health.setup(20)
	var died: Array[bool] = [false]
	health.died.connect(func() -> void: died[0] = true)
	health.take_damage(5)
	var ok_damage: bool = health.current_health == 15
	health.heal(3)
	var ok_heal: bool = health.current_health == 18
	health.take_damage(100)
	lines.append(_line("HealthComponent (damage/healing/death)", ok_damage and ok_heal and health.is_dead and died[0]))
	health.queue_free()

	# 2) Hurtbox + Hitbox with resistances (explosion x2)
	var target_health: HealthComponent = HealthComponent.new()
	target_health.setup(100)
	var hurtbox: HurtboxComponent = HurtboxComponent.new()
	hurtbox.health = target_health
	var data: EnemyData = EnemyData.new()
	data.resist_explosion = 2.0
	hurtbox.enemy_data = data
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = 10
	hitbox.damage_type = DamageTypes.Type.EXPLOSION
	var applied: int = hurtbox.receive_hit(hitbox)
	lines.append(_line("Hurtbox/Hitbox + resistances (10 x2 = 20)", applied == 20 and target_health.current_health == 80))
	hurtbox.free()
	hitbox.free()
	target_health.free()

	# 3) DropComponent (3 coins + 1 guaranteed item = 4 notices)
	var drops: Array[int] = [0]
	var counter: Callable = func(_id: StringName, _pos: Vector2) -> void: drops[0] += 1
	Events.drop_requested.connect(counter)
	var drop: DropComponent = DropComponent.new()
	drop.coin_reward = 3
	drop.drop_table = [{"id": &"ammo", "chance": 1.0}]
	drop.drop(Vector2.ZERO)
	Events.drop_requested.disconnect(counter)
	lines.append(_line("DropComponent (4 drops)", drops[0] == 4))
	drop.free()

	# 4) StateMachine
	var machine: StateMachine = StateMachine.new()
	add_child(machine)
	var idle: _TestState = _TestState.new()
	var run: _TestState = _TestState.new()
	machine.add_state(&"idle", idle)
	machine.add_state(&"run", run)
	machine.initial_state = &"idle"
	machine.setup(self)
	idle.finished.emit(&"run", {})
	var ok_machine: bool = machine.is_in(&"run") and idle.entered == 1 and idle.exited == 1 and run.entered == 1 and run.actor == self
	lines.append(_line("StateMachine (idle -> run)", ok_machine))
	machine.queue_free()

	# 5) Deterministic DoodleDraw (same seed = same doodle)
	var base_points: PackedVector2Array = DoodleDraw.rect_points(Rect2(0.0, 0.0, 10.0, 10.0))
	var wobble_a: PackedVector2Array = DoodleDraw.wobble(base_points, 2.0, 42)
	var wobble_b: PackedVector2Array = DoodleDraw.wobble(base_points, 2.0, 42)
	lines.append(_line("DoodleDraw (jitter determinista)", wobble_a == wobble_b and base_points.size() == 4))

	# 6) Skins and boil shader
	var boil: ShaderMaterial = DoodleDraw.make_boil_material()
	lines.append(_line("Skins (%d) and boil shader" % GameManager.skins.size(), GameManager.skins.size() >= 4 and boil.shader != null))

	# 7) Weapons: 13 defined and well formed
	var ak: WeaponData = GameManager.get_weapon(&"ak47")
	var weapons_ok: bool = GameManager.weapons.size() >= 13 and ak != null \
			and ak.fire_mode == WeaponData.FireMode.AUTO and DoodleShapes.natural_width(&"minigun") > 0.0
	lines.append(_line("Weapons loaded (%d of 13)" % GameManager.weapons.size(), weapons_ok))

	# 8) WeaponState: magazine, reserve and reserve cap
	if ak != null:
		var state: WeaponState = WeaponState.new(ak)
		var ok_start: bool = state.in_mag == ak.magazine_size and state.reserve == ak.reserve_ammo
		state.in_mag = 5
		var ok_reload: bool = state.needs_reload()
		state.add_ammo(100000)
		lines.append(_line("WeaponState (reload and reserve cap)", ok_start and ok_reload and state.reserve == ak.reserve_ammo * WeaponState.RESERVE_CAP_FACTOR))
	else:
		lines.append(_line("WeaponState", false))

	# 9) Fire resistance in BurnComponent/Hurtbox (fire x0.1)
	var fire_health: HealthComponent = HealthComponent.new()
	fire_health.setup(100)
	var fire_hurtbox: HurtboxComponent = HurtboxComponent.new()
	fire_hurtbox.health = fire_health
	var fire_data: EnemyData = EnemyData.new()
	fire_data.resist_fire = 0.1
	fire_hurtbox.enemy_data = fire_data
	lines.append(_line("Fire multiplier (0.1)", is_equal_approx(fire_hurtbox.get_multiplier(DamageTypes.Type.FIRE), 0.1)))
	fire_hurtbox.free()
	fire_health.free()

	# 10) BulletPattern: ring and fan (pure data, no scene)
	var ring_pattern: BulletPattern = BulletPattern.new()
	ring_pattern.kind = BulletPattern.Kind.RING
	ring_pattern.bullet_count = 12
	var ring_shots: Array[Dictionary] = ring_pattern.compute_shots(Vector2.ZERO, Vector2.RIGHT)
	var fan_pattern: BulletPattern = BulletPattern.new()
	fan_pattern.kind = BulletPattern.Kind.FAN
	fan_pattern.bullet_count = 5
	fan_pattern.spread_degrees = 60.0
	var fan_shots: Array[Dictionary] = fan_pattern.compute_shots(Vector2.ZERO, Vector2.RIGHT)
	var fan_span: float = absf(rad_to_deg((fan_shots[4]["direction"] as Vector2).angle() - (fan_shots[0]["direction"] as Vector2).angle()))
	var spiral_pattern: BulletPattern = BulletPattern.new()
	spiral_pattern.kind = BulletPattern.Kind.SPIRAL
	spiral_pattern.bullet_count = 10
	spiral_pattern.arms = 2
	var ok_patterns: bool = ring_shots.size() == 12 and fan_shots.size() == 5 and is_equal_approx(fan_span, 60.0) \
			and spiral_pattern.compute_shots(Vector2.ZERO, Vector2.RIGHT).size() == 20
	lines.append(_line("BulletPattern (ring 12, fan 60 degrees, spiral 2x10)", ok_patterns))

	# 11) All 8 enemies exist and the factory creates the right class
	var enemy_ids: Array[StringName] = [&"thug", &"sniper", &"shotgunner", &"heavy",
			&"grenadier", &"drone", &"kamikaze", &"pyromaniac"]
	var enemies_ok: bool = true
	for enemy_id: StringName in enemy_ids:
		var enemy: BaseEnemy = EnemyFactory.create(enemy_id)
		if enemy == null:
			enemies_ok = false
			continue
		enemy.free()
	lines.append(_line("Enemies (8 variants created by EnemyFactory)", enemies_ok and GameManager.enemies.size() >= 8))

	# 12) Shield bar: absorbs damage first, the overflow reaches health
	var shield_health: HealthComponent = HealthComponent.new()
	shield_health.setup(10)
	var shield_bar: ShieldComponent = ShieldComponent.new()
	shield_bar.setup(5, 5)
	var shield_hurtbox: HurtboxComponent = HurtboxComponent.new()
	shield_hurtbox.health = shield_health
	shield_hurtbox.shield = shield_bar
	var shield_hitbox: HitboxComponent = HitboxComponent.new()
	shield_hitbox.damage = 3
	var first_hit: int = shield_hurtbox.receive_hit(shield_hitbox)
	var second_hit: int = shield_hurtbox.receive_hit(shield_hitbox)
	lines.append(_line("Shield bar (3 absorbed, then 2 shield + 1 health)", first_hit == HurtboxComponent.ABSORBED \
			and second_hit == 1 and shield_bar.current_shield == 0 and shield_health.current_health == 9))
	shield_hurtbox.free()
	shield_hitbox.free()
	shield_bar.free()
	shield_health.free()

	# 12b) Energy bar: spends, refuses when short, never exceeds the maximum
	var energy_bar: EnergyComponent = EnergyComponent.new()
	energy_bar.setup(100)
	var spent_ok: bool = energy_bar.try_spend(Balance.DASH_ENERGY_COST)
	energy_bar.current_energy = 10
	var refused: bool = not energy_bar.try_spend(Balance.DASH_ENERGY_COST) and energy_bar.current_energy == 10
	energy_bar.restore(1000)
	lines.append(_line("Energy bar (spend, refuse when short, capped)", spent_ok and refused \
			and energy_bar.current_energy == 100))
	energy_bar.free()

	# 12c) Shield layers: normal pickups cap at 100 %, only the double shield reaches 200 %,
	# damage spends the purple layer first
	var layered: ShieldComponent = ShieldComponent.new()
	layered.setup(Balance.PLAYER_MAX_SHIELD, 0, Balance.SHIELD_OVERCHARGE_EXTRA)
	layered.add_percent(75)
	var capped: bool = layered.add_percent(75) == 25 and layered.current_shield == 100
	var no_overcharge: bool = layered.add_percent(50) == 0 and not layered.has_overcharge()
	layered.add_percent(Balance.DOUBLE_SHIELD_PERCENT, true)
	var doubled: bool = layered.current_shield == 200 and layered.has_overcharge()
	layered.absorb(120)
	var purple_first: bool = layered.current_shield == 80 and not layered.has_overcharge()
	lines.append(_line("Shield layers (cap 100 %, double = 200 %, purple spent first)", capped and no_overcharge \
			and doubled and purple_first))
	layered.free()

	# 12d) PlayerStats: jump height, propulsion, dash stages, regeneration only at the last energy level
	var stats: PlayerStats = PlayerStats.new()
	var jump_ok: bool = is_equal_approx(pow(stats.jump_velocity(), 2.0) / (2.0 * Balance.GRAVITY), Balance.JUMP_HEIGHT_BASE_PX)
	stats.dash_stage = 1
	var stage_one: bool = DamageSource.BULLET in stats.dash_dodged_kinds() and not (DamageSource.CONTACT in stats.dash_dodged_kinds())
	stats.dash_stage = 2
	var stage_two: bool = DamageSource.CONTACT in stats.dash_dodged_kinds() and not stats.dash_deals_damage()
	stats.dash_stage = 5
	var stage_five: bool = stats.dash_deals_damage() and stats.dash_ignites()
	var regen_off: bool = not stats.energy_regen_enabled()
	stats.energy_level = Balance.ENERGY_MAX_LEVEL
	var regen_on: bool = stats.energy_regen_enabled() and stats.max_energy() == Balance.PLAYER_MAX_ENERGY + Balance.ENERGY_PER_LEVEL * Balance.ENERGY_MAX_LEVEL
	lines.append(_line("PlayerStats (jump 100 px, dash stages 1/2/5, regen only at max energy)", jump_ok and stage_one \
			and stage_two and stage_five and regen_off and regen_on))

	# 12e) Dodge by damage kind: stage-1 dash lets bullets through but not contact; infinite energy spends nothing
	var dodge_health: HealthComponent = HealthComponent.new()
	dodge_health.setup(50)
	var dodge_hurtbox: HurtboxComponent = HurtboxComponent.new()
	dodge_hurtbox.health = dodge_health
	dodge_hurtbox.dodge_kinds = Balance.DASH_BASIC_DODGED_KINDS
	var dodge_hitbox: HitboxComponent = HitboxComponent.new()
	dodge_hitbox.damage = 5
	var bullet_ignored: bool = dodge_hurtbox.receive_hit(dodge_hitbox) == 0 and dodge_health.current_health == 50
	dodge_hitbox.source_kind = DamageSource.CONTACT
	var contact_hits: bool = dodge_hurtbox.receive_hit(dodge_hitbox) == 5 and dodge_health.current_health == 45
	var infinite_energy: EnergyComponent = EnergyComponent.new()
	infinite_energy.setup(10)
	infinite_energy.infinite = true
	var free_spend: bool = infinite_energy.try_spend(1000) and infinite_energy.current_energy == 10
	lines.append(_line("Dash dodge by kind (bullet ignored, contact hits) and infinite energy", bullet_ignored \
			and contact_hits and free_spend))
	dodge_hurtbox.free()
	dodge_hitbox.free()
	dodge_health.free()
	infinite_energy.free()

	# 12f) Lives: x2 at the start, capped at x6
	var lives_before: int = GameManager.extra_lives
	GameManager.extra_lives = Balance.MAX_EXTRA_LIVES - 1
	var added_lives: int = GameManager.add_extra_lives(5)
	var lives_ok: bool = added_lives == 1 and GameManager.extra_lives == Balance.MAX_EXTRA_LIVES \
			and Balance.STARTING_EXTRA_LIVES == 2
	GameManager.extra_lives = lives_before
	lines.append(_line("Lives (x2 start, capped at x6)", lives_ok))

	# 13) Powerups (9) and vehicles (2) with their factory
	var vehicles_ok: bool = true
	for vehicle_id: StringName in [&"jeep", &"paper_plane"]:
		var vehicle: BaseVehicle = VehicleFactory.create(vehicle_id)
		if vehicle == null:
			vehicles_ok = false
			continue
		vehicle.free()
	lines.append(_line("Powerups (%d of 9) and vehicles (jeep, paper plane)" % GameManager.powerups.size(),
			GameManager.powerups.size() >= 9 and vehicles_ok and ItemSpawner.create(&"nothing", Vector2.ZERO) == null))

	# 14) Chapter 1: 6 levels, 1-1 and 1-2 implemented and their scripts loadable
	var chapter_ok: bool = false
	var chapters: Array[ChapterData] = GameManager.get_chapters_sorted()
	if not chapters.is_empty() and chapters[0].levels.size() == 6:
		chapter_ok = chapters[0].levels[0].implemented and chapters[0].levels[1].implemented \
				and not chapters[0].levels[2].implemented
		for level_data: LevelData in chapters[0].levels:
			var level_script: GDScript = load(level_data.builder_path) as GDScript
			if level_script == null:
				chapter_ok = false
				continue
			var level_node: Object = level_script.new()
			chapter_ok = chapter_ok and level_node is BaseLevel
			(level_node as Node).free()
	lines.append(_line("Chapter 1 (6 levels; 1-1 and 1-2 playable)", chapter_ok))

	# 15) Menu screens and touch controls: scripts load and can be created
	var menus_ok: bool = true
	var menu_nodes: Array[Node] = [MainMenu.new(), StorySelect.new(), OptionsMenu.new(),
			CustomizationMenu.new(), DiagnosticsMenu.create(""), TouchControls.new(),
			VictoryScreen.create({}, null), GameOverScreen.create(), CustomizationPreview.new()]
	for menu_node: Node in menu_nodes:
		menus_ok = menus_ok and menu_node != null
		menu_node.free()
	var button_test: Button = UiKit.make_button("x", Callable())
	menus_ok = menus_ok and button_test.text == "x"
	button_test.free()
	lines.append(_line("Menus and touch controls (9 classes)", menus_ok))

	# 16) Boss Anton Chigurr: factory, health-based phases and the coin (heads/tails)
	var boss: BaseBoss = BossFactory.create(&"anton_chigurr")
	var boss_ok: bool = boss is AntonChigurr
	if boss_ok:
		var anton: AntonChigurr = boss as AntonChigurr
		boss_ok = anton._phase_for_ratio(0.9) == 1 and anton._phase_for_ratio(0.5) == 2 \
				and anton._phase_for_ratio(0.2) == 3 and anton.intro_lines().size() == 3
		var results: Dictionary = {}
		for i: int in 40:
			results[anton.pick_attack()] = true
		boss_ok = boss_ok and results.has(AntonChigurr.HEADS) and results.has(AntonChigurr.TAILS)
		anton.free()
	lines.append(_line("Boss Anton Chigurr (3 phases, heads/tails coin)", boss_ok))

	return "\n".join(lines)


func _line(label: String, ok: bool) -> String:
	return "%s  %s" % ["[OK]  " if ok else "[FAIL]", label]
