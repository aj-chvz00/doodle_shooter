class_name Balance
extends RefCounted
## Central tuning values for the player's stat bars and the damage dealt to the player.
## Health, shield and energy are bars (not hearts). One old "heart" equals HEART_HP,
## which is the unit used to convert fixed damage values (contact, spikes, bullet
## patterns, pits). Change numbers here instead of hunting them across the project.

## Value of one old heart, used to convert fixed damage values to the bar scale.
const HEART_HP: int = 20

# --- Player stat bars ---
const PLAYER_MAX_HEALTH: int = 100
const PLAYER_MAX_SHIELD: int = 50
const PLAYER_MAX_ENERGY: int = 100
## Energy spent by one dash.
const DASH_ENERGY_COST: int = 25

# --- Pickups ---
const HEALTH_PICKUP_AMOUNT: int = 20
const ENERGY_PICKUP_AMOUNT: int = 35
## Shield restored by the Paper Shield powerup.
const SHIELD_POWERUP_AMOUNT: int = 50

# --- Damage dealt to the player ---
## Enemies use the REAL damage of the weapon they carry, multiplied by this factor
## (and later by a per-level difficulty factor). Raise it to make every enemy hit harder.
const ENEMY_WEAPON_DAMAGE_SCALE: float = 1.0
const CONTACT_DAMAGE: int = HEART_HP
const SPIKE_DAMAGE: int = HEART_HP
const PIT_FALL_DAMAGE: int = HEART_HP
const PATTERN_BULLET_DAMAGE: int = HEART_HP
