class_name PlayerStats
extends Resource
## Upgrade levels of the player and the stats derived from them. Every number comes from
## `Balance`; this class only turns levels into values. Session 7 fills the levels from
## the save file. Changing a level emits `changed` so the Player refreshes itself.

## 0 = base. Each level adds Balance.HEALTH_PER_LEVEL.
@export var health_level: int = 0:
	set(value):
		health_level = clampi(value, 0, Balance.HEALTH_MAX_LEVEL)
		emit_changed()
## 0 = base. The LAST level also enables slow energy regeneration.
@export var energy_level: int = 0:
	set(value):
		energy_level = clampi(value, 0, Balance.ENERGY_MAX_LEVEL)
		emit_changed()
@export var jump_level: int = 0:
	set(value):
		jump_level = clampi(value, 0, Balance.JUMP_MAX_LEVEL)
		emit_changed()
## 0 = locked (no propulsion), 1..4 = unlocked tiers.
@export var propulsion_level: int = 1:
	set(value):
		propulsion_level = clampi(value, 0, Balance.PROPULSION_MAX_LEVEL)
		emit_changed()
## 0 = locked (no dash), 1..5 = dash stage.
@export var dash_stage: int = 1:
	set(value):
		dash_stage = clampi(value, 0, Balance.DASH_DURATION.size() - 1)
		emit_changed()
@export var reload_level: int = 0:
	set(value):
		reload_level = clampi(value, 0, Balance.RELOAD_MAX_LEVEL)
		emit_changed()


## Upward speed (negative) that reaches `height` pixels with gravity `Balance.GRAVITY`.
static func height_to_velocity(height: float) -> float:
	return -sqrt(2.0 * Balance.GRAVITY * maxf(height, 0.0))


func max_health() -> int:
	return Balance.PLAYER_MAX_HEALTH + Balance.HEALTH_PER_LEVEL * health_level


func max_energy() -> int:
	return Balance.PLAYER_MAX_ENERGY + Balance.ENERGY_PER_LEVEL * energy_level


func energy_regen_enabled() -> bool:
	return energy_level >= Balance.ENERGY_MAX_LEVEL


func jump_height() -> float:
	return Balance.JUMP_HEIGHT_BASE_PX + Balance.JUMP_HEIGHT_PER_LEVEL_PX * float(jump_level)


func jump_velocity() -> float:
	return height_to_velocity(jump_height())


func propulsion_unlocked() -> bool:
	return propulsion_level > 0


func propulsion_height() -> float:
	return Balance.PROPULSION_HEIGHT_PX[propulsion_level]


func propulsion_velocity() -> float:
	return height_to_velocity(propulsion_height())


func propulsion_cost() -> int:
	return Balance.PROPULSION_ENERGY_COST[propulsion_level]


func dash_unlocked() -> bool:
	return dash_stage > 0


func dash_duration() -> float:
	return Balance.DASH_DURATION[dash_stage]


## Damage kinds the dash dodges at the current stage (empty when locked).
func dash_dodged_kinds() -> Array[StringName]:
	if dash_stage >= Balance.DASH_FULL_DODGE_STAGE:
		return DamageSource.ALL_KINDS
	if dash_stage > 0:
		return Balance.DASH_BASIC_DODGED_KINDS
	return []


func dash_deals_damage() -> bool:
	return dash_stage >= Balance.DASH_DAMAGE_STAGE


func dash_ignites() -> bool:
	return dash_stage >= Balance.DASH_FIRE_STAGE


func reload_time_multiplier() -> float:
	return Balance.RELOAD_TIME_MULTIPLIER[reload_level]
