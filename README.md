# DOODLE SHOOTER

Run & gun 2D de plataformas con scroll lateral y bullet hell ligero, con estética de **garabato en cuaderno**:
papel cuadriculado, trazos de lápiz que tiemblan a 8 fps y colores planos de marcador. Humor y parodia
(siempre con nombres alterados y personajes ficticios), inspirado en el clásico *Doodle Army*.

- Motor: **Godot 4.3 o superior** (probado en el diseño con 4.7), versión estándar con **GDScript** (no la de .NET).
- Plataformas objetivo: **Windows, Linux, Android e iOS**.
- Todo el arte y el audio es **procedural** (sin archivos externos).

> **Estado honesto:** el proyecto se escribió sin poder ejecutarlo en Godot. Los autotests y revisiones estáticas
> pasan, pero **no se ha jugado**. Espera encontrar algún error de parseo o de tipos al abrirlo (Godot 4.7 es más
> estricto que 4.3) y ajustes de equilibrio. Ver "Pendientes y cosas sin probar" al final.

## Cómo abrir y ejecutar

1. Descomprime el ZIP y deja la carpeta en un sitio fijo.
2. Abre Godot -> **Importar** -> selecciona `project.godot` -> **Importar y editar**.
3. Pulsa **F5**. La primera vez Godot importa los recursos y tarda unos segundos.
4. Menú principal -> **Historia** -> nivel **1-1** (al completarlo se desbloquea el 1-2).

En compilaciones de **depuración** (como al ejecutar desde el editor) el menú principal añade:
- **Arena de pruebas:** terreno con las 13 armas, muñecos, enemigos, powerups y vehículos.
- **Diagnóstico:** autoprueba de ~16 comprobaciones (componentes, armas, enemigos, jefe...). También se imprime en la consola.
- **Jefe: Anton Chigurr:** entra directo al nivel 1-6.

Si Godot muestra errores en rojo, cópialos tal cual: casi siempre son de una sola línea y fáciles de corregir.

## Controles

| Acción | Teclado y ratón | Mando | Táctil |
|---|---|---|---|
| Mover | A / D (o flechas) | Stick izquierdo | Joystick izquierdo |
| Saltar | Espacio / W | A | Botón SALTO |
| Agacharse | S (o flecha abajo) | Stick abajo | Joystick izquierdo hacia abajo |
| Dash (invulnerable un instante) | Mayúsculas | B | Botón DASH |
| Apuntar | Ratón | Stick derecho | Joystick derecho |
| Disparar | Clic izquierdo | Gatillo derecho | Joystick derecho (más allá de la zona muerta) |
| Lanzar granada / molotov | G o clic derecho | Gatillo izquierdo | Botón LANZAR |
| Recargar | R | X | Botón R |
| Cambiar de arma | Q | Y | Botón ARMA |
| Interactuar (recoger, subir/bajar de vehículo) | E | Start/Botón 9 | Botón E |
| Pausa | Esc | Select/Botón 6 | Botón Pausa del HUD / botón Atrás de Android |

**Arena de pruebas (solo depuración):** 1-4 cambian de skin, 5 activa el doble salto, 6 y 7 crean un jeep o una avioneta,
T reaparece a los enemigos.

**Controles táctiles:** los joysticks son flotantes (aparecen donde pones el dedo) y se pueden usar varios dedos a la vez.
Aparecen solos en móvil. En Opciones puedes elegir *Automático / Siempre visibles / Ocultos*, la opacidad y el tamaño.
En escritorio, con "Siempre visibles", el ratón actúa como un dedo para probarlos.

## Qué incluye

### Modo Historia
Mundo 1 -> Capítulo 1 **"Pulp Friction"** (parodia de Pulp Fiction), 6 niveles:

| Nivel | Título | Estado |
|---|---|---|
| 1-1 | Callejón del Maletín | **Jugable.** Tutorial implícito con carteles, Matón, Escopetero, powerup. |
| 1-2 | Autopista Garabato | **Jugable.** Jeep, avioneta, fosos, Francotirador, Pesado, Dron, Lanzagranadas, Kamikaze, Pirómano, mini-jefe opcional. |
| 1-3 a 1-5 | Hamburguesas Peligrosas, Sótano de los Trajes, Concurso de Baile | Esqueletos ("próximamente"). |
| 1-6 | Anton Chigurr | **Jugable** (jefe final con moneda cara/cruz). Exige completar el 1-5, así que solo se entra por el atajo de depuración. |

Cada nivel: cámara con límites y suavizado, parallax de papel, checkpoints, monedas, medidor de progreso, pantalla de victoria
con **estrellas** (tiempo, daño recibido y monedas) y pantalla de Game Over con reintento desde el último checkpoint.
Al morir se conserva la mitad de las monedas de la partida.

### Armas (13) — `data/default_data.gd`
Beretta (munición infinita), Uzi, MP5, AR-15 (ráfaga), AK-47, FAL, SCAR-L, M249, Minigun (giro previo y te frena),
Lanzacohetes (explosión de área con humo), Lanzallamas (quemadura), Granada (arco y mecha) y Molotov (zona de fuego).
Tres slots: primaria, secundaria y arrojadiza. Cada arma tiene su sprite doodle reconocible por la silueta.

### Enemigos (8 + mini-jefe) — patrón de ataque por tipo
Matón Básico, Francotirador (láser de aviso), Escopetero (cono), Pesado (armadura: resiste balas, débil a explosivos),
Lanzagranadas (marca el impacto), Dron (anillo y espiral), Kamikaze, Pirómano (resiste fuego, débil a explosiones).
Los patrones de bullet hell son: ráfaga dirigida, abanico, anillo, espiral, lluvia y ondas (`BulletPattern`).

### Powerups (9)
Escudo de papel, Cadencia doble, Daño x2, Velocidad y super salto, Imán de monedas, Munición infinita, Tiempo lento,
Invencibilidad y Doble salto. Se apilan si son distintos y se ven en el HUD con su temporizador.

### Vehículos (2)
Jeep Garabato (torreta apuntable, embiste) y Avioneta de Papel (vuelo libre, ametralladora frontal).

### Jefe: Anton Chigurr
Parodia satírica con nombre alterado. Una **moneda** decide el ataque (CARA = patrón A, CRUZ = patrón B), con aviso visual
antes de disparar, 3 fases, diálogos cómicos y derrota exagerada.

### Interfaz
Menú principal, selección de capítulo/nivel con candados y estrellas, Opciones (volúmenes, controles táctiles, hitbox,
sacudida, borrar progreso), Personalización (skins y arma inicial con vista previa; se compran con monedas), HUD, pausa,
victoria y Game Over. Si añades `res://assets/fonts/handwritten.ttf`, la interfaz usa esa fuente manuscrita automáticamente.

## Exportar

En el editor: **Proyecto -> Exportar** (descarga antes las *export templates* en Editor -> Administrar plantillas de exportación).
Excluye la carpeta `tools/` en la pestaña *Recursos*.

- **Windows / Linux:** añade el preset correspondiente y exporta.
- **Android:** instala JDK 17 y el Android SDK, configúralos en *Editor Settings -> Export -> Android* y añade un preset Android.
  Orientación horizontal ya forzada en `project.godot`. El botón Atrás abre la pausa (`quit_on_go_back = false`).
- **iOS:** requiere macOS con Xcode. Godot genera un proyecto Xcode que compilas y firmas allí. El botón "Salir" se oculta solo.
- Renderer: **Compatibility** (`gl_compatibility`) en todas las plataformas, sin exigir Vulkan.

## Guía de extensión

Detalles de arquitectura y convenciones en `docs/ARQUITECTURA.md`.

### Añadir un arma
1. Añade una fila en `_add_weapons()` de `data/default_data.gd` (daño, cadencia, cargador, modo de disparo, etc.).
2. Dibuja su sprite: una función `_mi_arma()` en `common/doodle/doodle_shapes.gd`, su entrada en el `match` de
   `draw_weapon()` y su ancho en `NATURAL_WIDTH`. El origen del dibujo es la **mano** y el arma apunta a +X.
3. Opcional: ponla en el expositor de `levels/test_arena.gd` (`RACK_WEAPONS`) o en un nivel con `add_weapon(&"id", x)`.
4. Para venderla en Personalización basta con darle `price > 0`.

### Añadir un enemigo
1. Fila en `_add_enemies()` (vida, velocidad, rangos, resistencias, botín, `patterns` y `weapon`).
2. Si necesita comportamiento nuevo: clase en `actors/enemies/variants/` que extienda `BaseEnemy` y sobrescriba
   `_draw_accessories`, `alert_move`, `patrol_move`, `_perform_attack`, `on_telegraph_tick`...
3. Regístrala en `EnemyFactory` (`variant` -> clase).
4. Úsala en un nivel con `add_enemy(&"id", x)`.

### Añadir un patrón de balas
Crea un `BulletPattern` (recurso) con su `kind` (`AIMED_BURST, FAN, RING, SPIRAL, RAIN, WAVE`) y parámetros, y asígnalo a
`EnemyData.patterns`. Los jefes pueden encadenarlos con `PatternRunner.fire(..., start_delay)`.

### Añadir un nivel
1. Crea `levels/chapters/<capitulo>/level_X_Y.gd` que extienda `BaseLevel`.
2. Sobrescribe `_build_level()` usando los ayudantes: `add_ground`, `add_block`, `add_platform`, `add_enemy`, `add_weapon`,
   `add_powerup`, `add_item`, `add_coins`, `add_vehicle`, `add_spikes`, `add_sign`, `add_checkpoint`, `add_goal`, `add_boss`.
   Opcional: `_parallax_style()` (`&"alley"` o `&"highway"`).
3. Añade su `LevelData` en `_add_chapters()` (`implemented = true`, `unlock_requires`, `length_px`, objetivos de estrellas).
   La meta debe quedar antes de `length_px`.

### Añadir un jefe
Clase que extienda `BaseBoss` (ver `actors/bosses/variants/anton_chigurr.gd`): diálogos, `pick_attack`,
`telegraph_time_for`, `perform_attack`, `fight_move` y el dibujo. Fila en `_add_enemies()` con `variant` propio y línea en `BossFactory`.

### Añadir un powerup, una skin o un vehículo
- **Powerup:** fila en `_add_powerups()`; si el efecto es nuevo, añade un valor a `PowerupData.Effect` y su caso en
  `PowerupManager._enable/_disable`. Icono: `common/doodle/powerup_icons.gd`.
- **Skin:** fila en `_add_skins()` (colores + `hat_kind`); un sombrero nuevo va en `DoodleShapes.draw_hat()`.
- **Vehículo:** fila en `_add_vehicles()`, clase que extienda `BaseVehicle` y línea en `VehicleFactory`.

### Editar datos desde el Inspector (.tres)
Abre `tools/data_builder.gd` en el editor de scripts y ejecútalo (Archivo -> Ejecutar). Genera los `.tres` de `res://data/`,
que tienen prioridad sobre `default_data.gd`. Borra un `.tres` para volver al valor por defecto.

### Cambiar sonidos
Pon `res://assets/audio/sfx/<id>.ogg` (o `.wav`/`.mp3`) y sustituye al sonido sintetizado. Ids: `shoot, shoot_smg, shoot_heavy,
explosion, jump, coin, hit, hurt, dash, reload, pickup, powerup, click, flame, throw, death, laser_warn`.
Música: `res://assets/audio/music/<id>.ogg` con el `music_id` del nivel.

## Pendientes y cosas sin probar

**Sin probar (hay que jugarlo):**
- Todo el proyecto: no se ha ejecutado en Godot. Prioridad al abrirlo: errores de parseo, colisiones, cámara y cadencia de disparo.
- Controles táctiles en dispositivos reales (colocación en pantallas muy anchas, comodidad con los pulgares).
- Vehículos (el apuntado de la torreta desde el vehículo y el vuelo de la avioneta).
- Equilibrio: vida, daño, cadencias, velocidades, dificultad de los niveles y del jefe, objetivos de estrellas y precios.
- `tools/data_builder.gd`.

**Contenido pendiente (TODO):**
- **Nivel 1-3 "Hamburguesas Peligrosas":** interior de restaurante, mesas como plataformas, "Royal con Pepino" como curación/powerup, Escopeteros y Kamikazes.
- **Nivel 1-4 "Sótano de los Trajes":** pasillos estrechos, muchos Matones/Pesados, trampas de pinchos y cajas.
- **Nivel 1-5 "Concurso de Baile":** patrones de bullet hell al ritmo de la música (necesita pista de música y marcas de compás).
- **Nivel 1-6:** ajustar la arena, añadir un tutorial de "esquiva la moneda" y, si se quiere, intro cinemática corta.
- Más enemigos y armas por mundo; mini-jefes por capítulo.
- **Capítulo 2:** parodia de 007 ("Agente 0-0-Siete y Medio") y capítulos de parodias geopolíticas satíricas (siempre con nombres alterados).
- **Multijugador local** y **modo infinito/survival** (la arquitectura está preparada: `BaseLevel`, `GameManager`, pantallas por señales).
- Arte y audio reales: sustituir sonidos sintetizados, añadir música y una fuente manuscrita.
- Pulido: bocetos de menús animados, logros, tabla de récords, localización.

**Ideas ya acordadas para la siguiente fase:** enemigos comunes que disparan con su propia arma y la sueltan al morir, patrones de bullet hell
reservados para drones/obstáculos/jefes, dificultad creciente por nivel, subida de nivel y mejoras de personaje y armas, barra de energía para
el dash y barra de vida, powerups por rareza (común, raro, épico, legendario), modos de juego, ~40 armas y ~100 skins por escenario,
y convertir el arte procedural a sprites horneados conservando el temblor.
