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
## Shield is measured in percent: 1 point = 1 %. The base bar caps at 100 %.
const PLAYER_MAX_SHIELD: int = 100
const PLAYER_MAX_ENERGY: int = 100
## Energy spent by one dash.
const DASH_ENERGY_COST: int = 25

# --- Pickups ---
const HEALTH_PICKUP_AMOUNT: int = 20
const ENERGY_PICKUP_AMOUNT: int = 35
## Shield (in %) restored by the Paper Shield powerup.
const SHIELD_POWERUP_AMOUNT: int = 50

# --- Damage dealt to the player ---
## Enemies use the REAL damage of the weapon they carry, multiplied by this factor
## (and later by a per-level difficulty factor). Raise it to make every enemy hit harder.
const ENEMY_WEAPON_DAMAGE_SCALE: float = 1.0
const CONTACT_DAMAGE: int = HEART_HP
const SPIKE_DAMAGE: int = HEART_HP
const PIT_FALL_DAMAGE: int = HEART_HP
const PATTERN_BULLET_DAMAGE: int = HEART_HP

# --- Shield layers (percent) ---
## Capacity of the extra purple layer. Only the Double Shield pickup can fill it.
const SHIELD_OVERCHARGE_EXTRA: int = 100
## Total percent granted by the Double Shield pickup (base layer + purple layer).
const DOUBLE_SHIELD_PERCENT: int = PLAYER_MAX_SHIELD + SHIELD_OVERCHARGE_EXTRA

# --- Upgrade steps (levels are bought in session 7; 0 = base value) ---
const HEALTH_PER_LEVEL: int = 25
const HEALTH_MAX_LEVEL: int = 4
const ENERGY_PER_LEVEL: int = 15
const ENERGY_MAX_LEVEL: int = 4
const RELOAD_MAX_LEVEL: int = 4
## Reload time multiplier per reload level (index = level).
const RELOAD_TIME_MULTIPLIER: Array[float] = [1.0, 0.9, 0.8, 0.7, 0.6]

# --- Energy regeneration (only with the last energy upgrade) ---
const ENERGY_REGEN_PER_SECOND: float = 5.0
## Seconds without spending energy before regeneration starts.
const ENERGY_REGEN_DELAY: float = 1.0

# --- Movement ---
const RUN_SPEED: float = 330.0
const RUN_ACCEL: float = 2800.0
const RUN_FRICTION: float = 2600.0
const AIR_CONTROL: float = 0.65
const GRAVITY: float = 1800.0
const FALL_GRAVITY_SCALE: float = 1.25
const MAX_FALL_SPEED: float = 1100.0
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER_TIME: float = 0.12
const CROUCH_SPEED_FACTOR: float = 0.4

# --- Jump (heights in pixels; velocity is derived from GRAVITY) ---
const JUMP_HEIGHT_BASE_PX: float = 100.0
## Added per jump upgrade level (design: +15 px per level).
const JUMP_HEIGHT_PER_LEVEL_PX: float = 15.0
const JUMP_MAX_LEVEL: int = 4
## Releasing the jump button multiplies the upward speed by this (variable jump).
const JUMP_CUT_FACTOR: float = 0.45

# --- Propulsion (double jump that spends energy) ---
const PROPULSION_MAX_LEVEL: int = 4
## Boost height in pixels per propulsion level (index = level, 0 = locked).
const PROPULSION_HEIGHT_PX: Array[float] = [0.0, 45.0, 70.0, 95.0, 120.0]
## Fixed energy cost per use (index = level). Grows slightly with each level.
const PROPULSION_ENERGY_COST: Array[int] = [0, 20, 22, 24, 26]

# --- Dash (5 cumulative stages, see design 3.3) ---
const DASH_SPEED: float = 780.0
const DASH_COOLDOWN: float = 0.6
## Extra i-frame time after the dash movement ends.
const DASH_IFRAME_TAIL: float = 0.1
const DASH_EXIT_SPEED_FACTOR: float = 0.4
const DASH_INPUT_DEADZONE: float = 0.2
## Dash movement time per stage (index = stage, 0 = locked). Stage 3+ is the long dash.
const DASH_DURATION: Array[float] = [0.0, 0.18, 0.18, 0.26, 0.3, 0.3]
## From this stage the dash makes the player invulnerable to everything.
const DASH_FULL_DODGE_STAGE: int = 2
## Damage kinds that the basic dash (stage 1) dodges: only normal weapon bullets.
const DASH_BASIC_DODGED_KINDS: Array[StringName] = [DamageSource.BULLET]
## Stage that damages enemies while dashing, and the damage dealt.
const DASH_DAMAGE_STAGE: int = 4
const DASH_DAMAGE: int = 15
## Stage that sets enemies on fire, with its burn rate and duration.
const DASH_FIRE_STAGE: int = 5
const DASH_BURN_DPS: float = 6.0
const DASH_BURN_DURATION: float = 3.0

# --- Taking damage ---
const HIT_IFRAMES: float = 1.2
const HIT_STUN: float = 0.18
const SHIELD_IFRAMES: float = 0.4
const KNOCKBACK_X: float = 280.0
const KNOCKBACK_Y: float = -260.0

# --- Player hitbox ---
## Hurtbox size as a fraction of the body size (1.0 = the whole body). Tune by playing.
const PLAYER_HURTBOX_SCALE: Vector2 = Vector2(1.0, 1.0)

# --- Health bar colors (fraction of max health) ---
const HEALTH_YELLOW_RATIO: float = 0.6
const HEALTH_RED_RATIO: float = 0.3
const HEALTH_CRITICAL_RATIO: float = 0.2
## Blinks per second of the health bar while critical.
const HEALTH_CRITICAL_BLINK_HZ: float = 3.0

# --- Lives ---
## Extra lives at the start of a level: x2 means 3 lives in total.
const STARTING_EXTRA_LIVES: int = 2
const MAX_EXTRA_LIVES: int = 6
## Seconds to watch the death animation before respawning.
const RESPAWN_DELAY: float = 1.2
const RESPAWN_IFRAMES: float = 3.0
## Distance back (px) where the player reappears after losing a life.
const RESPAWN_DISTANCE_PX: float = 400.0
## Same, after falling into a pit (it only costs health).
const PIT_RESPAWN_DISTANCE_PX: float = 120.0
## Safe-ground samples: spacing, history length, and clearance rules.
const SAFE_SPOT_SPACING_PX: float = 40.0
const SAFE_SPOT_HISTORY: int = 64
const SAFE_SPOT_EDGE_MARGIN_PX: float = 48.0
const SAFE_SPOT_HAZARD_MARGIN_PX: float = 120.0
