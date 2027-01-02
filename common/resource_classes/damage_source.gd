class_name DamageSource
extends RefCounted
## Where a hit on the player comes from. Used by the dash stages (which kinds they dodge)
## and by the `player_hit` event. Distinct from DamageTypes (resistances of enemies).

## Normal weapon projectiles (enemy guns, flames from a flamethrower).
const BULLET: StringName = &"bullet"
## Bullet-hell pattern bullets (drones, bosses).
const PATTERN: StringName = &"pattern"
## Touching an enemy or a boss.
const CONTACT: StringName = &"contact"
## Grenades, rockets and other explosions.
const EXPLOSION: StringName = &"explosion"
## Fire zones and burning.
const FIRE: StringName = &"fire"
## Level obstacles (spikes, traps).
const OBSTACLE: StringName = &"obstacle"
## Obstacle missiles (reserved for session 4).
const MISSILE: StringName = &"missile"
## Falling into a pit.
const FALL: StringName = &"fall"

## Every kind, for effects that cover all of them (the dodge dash from stage 2).
const ALL_KINDS: Array[StringName] = [BULLET, PATTERN, CONTACT, EXPLOSION, FIRE, OBSTACLE, MISSILE, FALL]
