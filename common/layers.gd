class_name Layers
extends RefCounted
## Máscaras de bits de las capas de colisión (ver [layer_names] en project.godot).
## Capa n -> valor 1 << (n - 1).

const WORLD: int = 1
const PLAYER: int = 2
const ENEMY: int = 4
const PLAYER_PROJECTILE: int = 8
const ENEMY_PROJECTILE: int = 16
const PICKUP: int = 32
const VEHICLE: int = 64
