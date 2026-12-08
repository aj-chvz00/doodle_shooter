# Arquitectura de DOODLE SHOOTER

Documento para quien continúe el proyecto (personas u otros modelos). Resume cómo está organizado, qué convenciones
se siguen y qué lecciones se aprendieron.

## Idea general
- **Todo se construye por código**: los actores y niveles arman su árbol de nodos en `_ready()`. Solo existe `main.tscn`.
- **Composición sobre herencia**: componentes reutilizables (vida, golpes, movimiento...) y una máquina de estados común.
- **Datos como recursos**: armas, enemigos, skins, powerups, vehículos y capítulos son `Resource` (`class_name`).
  Se definen en `data/default_data.gd` y se pueden convertir en `.tres` con `tools/data_builder.gd`.
- **Señales en vez de referencias**: los nodos hablan por el bus global `Events`.
- **Arte procedural**: `DoodleDraw` dibuja trazos con jitter determinista; el shader `boil.gdshader` los hace temblar a 8 fps.

## Estructura de carpetas
```
res://
├── project.godot            autoloads, input map, capas de colisión con nombre, 1280x720 canvas_items/expand
├── main.tscn / main.gd      raíz: enrutador de pantallas (Events.screen_requested) + autoprueba (solo debug)
├── autoload/                events, game_manager, save_system, audio_manager
├── common/
│   ├── layers.gd            máscaras de bits de las capas de colisión
│   ├── camera_rig.gd        cámara con suavizado, límites y sacudida
│   ├── components/          health, hitbox, hurtbox, velocity, flash_on_hit, drop, burn
│   ├── state_machine/       StateMachine + State
│   ├── resource_classes/    WeaponData, EnemyData, SkinData, PowerupData, VehicleData, LevelData, ChapterData,
│   │                        BulletPattern, DamageTypes
│   └── doodle/              doodle_draw, doodle_shapes (armas, sombreros, llamas), powerup_icons, doodle_platform,
│                            doodle_parallax, paper_background, shaders (paper, boil)
├── data/default_data.gd     datos por defecto en memoria (skins, armas, enemigos, powerups, vehículos, capítulos)
├── actors/
│   ├── player/              player, player_states, player_visual, aim_arm, hit_heart, shield_visual
│   ├── enemies/             base_enemy, enemy_states, enemy_factory, variants/ (8 tipos)
│   ├── bosses/              base_boss, boss_states, boss_factory, variants/anton_chigurr
│   └── vehicles/            base_vehicle, vehicle_factory, ground/jeep, air/paper_plane
├── weapons/                 weapon_handler, weapon_state, pattern_runner, projectiles/ (bullet, enemy_bullet, rocket,
│                            flame_shot, explosion, fire_zone, thrown_projectile)
├── items/                   falling_pickup (base), coin, ammo/health pickups, weapon_pickup, powerup_pickup,
│                            powerup_manager, item_spawner
├── levels/                  base_level, checkpoint, goal, level_sign, spikes, test_arena, test_dummy,
│                            chapters/cap_01_pulp_friction/level_1_1 ... level_1_6
├── ui/
│   ├── menus/               ui_kit, menu_screen, main_menu, story_select, options_menu, diagnostics_menu,
│   │                        victory_screen, game_over_screen, star_icon
│   ├── hud/                 level_hud
│   ├── customization/       customization_menu, customization_preview
│   └── touch_controls/      touch_controls
├── tools/data_builder.gd    generador de .tres (script de editor; excluir al exportar)
└── assets/                  fonts/ audio/ paper/ (vacío: placeholders; se rellena con archivos reales)
```

## Capas de colisión (project.godot)
| Capa | Nombre | Valor (bit) | Quién |
|---|---|---|---|
| 1 | world | 1 | suelo, plataformas, paredes |
| 2 | player | 2 | cuerpo y hurtbox del jugador (y del vehículo ocupado) |
| 3 | enemy | 4 | hurtboxes de enemigos y jefes |
| 4 | player_projectile | 8 | balas del jugador |
| 5 | enemy_projectile | 16 | balas enemigas |
| 6 | pickup | 32 | objetos recogibles |
| 7 | vehicle | 64 | cuerpo de los vehículos |

Los cuerpos de los enemigos usan capa 0 (no empujan al jugador): el daño pasa solo por `HurtboxComponent`/`HitboxComponent`.
Constantes en `common/layers.gd`.

## Autoloads
- **Events:** bus de señales (sin lógica).
- **GameManager:** plataforma (`is_mobile`, `touch_controls_enabled`, `can_quit`), registros de datos, flujo de nivel
  (`start_level`, `complete_level`, `fail_level`, pausa), estadísticas de la partida y cálculo de estrellas.
- **SaveSystem:** `user://save.json` con guardado diferido (monedas, desbloqueos, estrellas, opciones).
- **AudioManager:** buses Music/SFX, reproductores en pool y SFX sintetizados (los archivos reales los sustituyen).

## Catálogo de señales de `Events`
**Navegación entre pantallas (la escucha main.gd):** `screen_requested`, `back_requested`

**Jugador:** `player_health_changed`, `player_damaged`, `player_died`, `touch_aim_changed`, `weapon_changed`, `ammo_changed`, `reload_started`, `vehicle_entered`, `vehicle_exited`, `vehicle_health_changed`

**Economía y powerups:** `coin_collected`, `coins_changed`, `powerup_started`, `powerup_tick`, `powerup_ended`

**Combate:** `enemy_killed`, `boss_spawned`, `boss_health_changed`, `boss_phase_changed`, `boss_dialogue`, `boss_defeated`, `drop_requested`, `camera_shake_requested`, `time_scale_requested`

**Flujo de nivel:** `level_started`, `level_progress_changed`, `checkpoint_reached`, `level_completed`, `game_over`

**Sistema:** `pause_changed`, `settings_changed`


## Flujo de datos
1. `GameManager._ready()` carga los `.tres` de `res://data/*` y luego llama a `default_data.gd -> populate()`, que registra
   lo que falte (**los `.tres` tienen prioridad**). En exportados se tolera el sufijo `.remap`.
2. Las fábricas (`EnemyFactory`, `BossFactory`, `VehicleFactory`) crean el nodo según `variant`/`kind`.
3. `BaseLevel` monta el mundo; los niveles solo llaman a sus ayudantes `add_*`.
4. Los objetos suelen salir por `Events.drop_requested` -> `ItemSpawner.create()` (monedas, munición, vida, powerups).

## Flujo de pantallas
`main.gd` escucha `Events.screen_requested` y cambia entre: `main_menu`, `story_select`, `customization`, `options`,
`diagnostics`, `test_arena`, `level`, `victory`, `game_over`, `retry`, `restart_level`, `next_level`.
Victoria y Game Over son superposiciones con el árbol en pausa. Tras morir hay un retraso de 1,2 s antes del Game Over.

## Convenciones de código
- GDScript **tipado explícito** en todo (se evita la inferencia `:=`); constantes con nombre en vez de números mágicos.
- **Tabuladores** para sangrar. Comentarios breves en español explicando el propósito de cada script.
- Sin referencias directas entre nodos: señales (`Events`) o referencias asignadas por el dueño (`player.weapons`, etc.).
- Cada script de actor/nivel arma sus nodos en `_ready()`; los hijos de un nodo con material "boil" usan `use_parent_material`.
- Los datos van en recursos; la lógica en scripts. Nuevo contenido = una fila de datos + (si hace falta) una clase pequeña.

## Lecciones y trampas ya resueltas
- Un `enum State` en `GameManager` chocaba con la clase global `State` (máquina de estados): se renombró a `GameState`.
  **No pongas nombres de enum/clase interna iguales a un `class_name` global.**
- Crear nodos con áreas/colisiones **dentro de callbacks de física** (`area_entered`, `body_entered`) da error: se usa
  `add_child.call_deferred(...)` (por eso `Explosion.spawn`, `FireZone.spawn`, `ItemSpawner` + `add_child.call_deferred`).
- Activar/desactivar áreas o formas dentro de esos callbacks: `set_deferred("monitoring" / "disabled", ...)`.
- `get_overlapping_areas()` solo funciona con `monitoring = true`.
- Las lambdas de varias líneas **seguidas de más argumentos** en la misma llamada son ambiguas: usa métodos con `.bind(...)`.
- El tiempo lento (`Engine.time_scale`) se mide en tiempo real en powerups y en la muerte del jefe (se divide el `delta`).
- Un escudo devuelve `HurtboxComponent.ABSORBED` (-1) para que la bala se consuma sin quemar al jugador.
- En móvil el toque genera ratón emulado: con controles táctiles activos, `Player.wants_to_fire()` ignora la acción `shoot`.
- Los enemigos lejanos se desactivan (`process_mode = DISABLED`) en `BaseLevel._cull_enemies()` para ahorrar CPU.

## Pruebas
- `main.gd -> _run_selftest()` (solo en depuración): componentes, resistencias, drops, máquina de estados, `DoodleDraw`,
  skins/shader, armas, `WeaponState`, patrones de balas, fábricas de enemigos y vehículos, escudo, capítulo 1, menús y jefe.
- Revisión estática usada al crear el proyecto: clases duplicadas, miembros inexistentes entre clases, señales de `Events`,
  SFX y acciones de input usadas, firmas de métodos sobrescritos y rutas `res://`.

## Para trabajar con varios colaboradores / modelos
- Usa **git** (hay `.gitignore` para Godot) o guarda un ZIP por versión.
- Al pasar cambios, envía los **archivos completos modificados** y una nota de qué cambió y por qué.
- Cuidado con cambiar firmas de métodos públicos (`Player`, `WeaponData`, `EnemyData`, `Events`): otros scripts dependen de ellas.
- Mantén las convenciones de arriba para que la revisión automática siga siendo útil.
