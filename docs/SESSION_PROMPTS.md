# Prompts por sesión — DOODLE SHOOTER

Estado de partida revisado en `main`, commit `faae18e` (16 dic 2026).

**Uso:** en cada sesión escribe: «Lee docs/SESSION_PROMPTS.md y sigue el BLOQUE COMÚN y la SESIÓN N».
Una sesión por tarea. Sube a `main` lo que entregue antes de abrir una sesión que dependa de ella.

**Orden:** 1 → 2 → 3 → 4, después 5, 6, 7 y 8, y al final 9.
1 y 2 son la base. 3 depende de 2. 4 depende de 3. 5 depende de 1 y 2. 6 depende de 1 y 2. 7 depende de 1, 2 y 4. 8 depende de 4.

---

## BLOQUE COMÚN

PROYECTO: DOODLE SHOOTER (Godot 4.7, GDScript tipado). Run & gun 2D de scroll lateral con estética de
garabato de cuaderno y bullet hell ligero. Plataformas: Windows, Linux, Android e iOS.

CONTEXTO: el repositorio `aj-chvz00/doodle_shooter` (rama main) es la fuente de verdad de lo que existe;
`docs/DESIGN_DOCUMENT_v1.md` es la fuente de verdad de lo que se quiere. Antes de proponer nada lee
README.md, docs/ARCHITECTURE.md, docs/EVENTS.md y las secciones del diseño de tu sesión. Comprueba en
main qué parte de tu área ya está hecha y no la repitas. El README está atrasado: manda el código.

NO MODIFIQUES GITHUB (ni commits, ni ramas, ni PR). Me entregas los archivos y yo los subo.

TRABAJAS UNA SOLA ÁREA. Lo que veas fuera de ella anótalo en «Hallazgos fuera de alcance».

CONVENCIONES
- Código, ids, comentarios, textos del juego y documentos del repo en inglés. Conmigo habla en español.
- GDScript tipado explícito (sin `:=`), tabuladores, comentarios breves.
- Sin números mágicos. Los valores de sensación y balance (salto, velocidades, tiempos, costos, daño,
  rangos) van en `common/balance.gd` o en Resources, nunca sueltos en la lógica.
- Comunicación por el bus `Events`. Cada señal nueva se emite desde que se crea la mecánica y se anota
  en docs/EVENTS.md.
- Datos en Resources (`data/default_data.gd` o .tres); lógica en scripts. Composición sobre herencia.
- No des a un enum o clase interna el nombre de un `class_name` global.
- Áreas y colisiones dentro de callbacks de física: `call_deferred` / `set_deferred`.

ARCHIVOS COMPARTIDOS (events.gd, game_manager.gd, save_system.gd, default_data.gd, balance.gd,
player.gd, level_hud.gd, main.gd): cambios mínimos y aditivos, sin reordenar ni reformatear. Si cambias la
firma o el nombre de algo público, decláralo como CAMBIO DE CONTRATO.

FORMA DE TRABAJO
1. Antes de escribir código: máximo 8 líneas con lo que entendiste, plan por pasos y hasta 5 preguntas
   bloqueantes. Espera mi OK.
2. Entrega solo archivos nuevos o modificados, completos y con su ruta.
3. Nota final: Resumen · Archivos (agregar / reemplazar / eliminar) · Cambios de contrato · Cómo probar ·
   Pendientes y riesgos · Hallazgos fuera de alcance.
4. Verifica: si puedes ejecutar Godot 4.7 sin ventana, hazlo y mantén en verde el autotest de `main.gd`
   (`_run_selftest`); añade comprobaciones para lo nuevo. Si no puedes, di qué no verificaste.

---

## SESIÓN 1 — Supervivencia: salud, escudo, energía, vidas y movimiento

Diseño: secciones 3 y 4.

YA HECHO: barras de salud, escudo y energía (`HealthComponent`, `ShieldComponent`, `EnergyComponent`,
HUD), dash con costo de energía, pickups de salud y energía, `common/balance.gd`.

FALTA
- Vidas x2 (máximo x6): reaparecer unos metros atrás, en suelo seguro, con parpadeo invulnerable. Sin
  vidas: Game Over, vuelta al selector y reinicio con x2. Eliminar checkpoints y banderas.
- Salto base más bajo (hoy sube unos 150 px).
- Propulsión = doble salto: impulso corto, salto variable, gasta energía, costo que sube un poco por nivel.
  Hoy el doble salto es solo un powerup y no gasta energía.
- Dash en 5 etapas. Hoy el dash hace invulnerable a todo (equivale a la etapa 2): la etapa 1 solo esquiva
  balas normales. Hay que distinguir el origen del daño (bala, contacto, obstáculo, misil).
- Hitbox del tamaño del cuerpo (hoy círculo de 9 px de radio).
- Barra de salud verde → amarilla → roja con parpadeo en crítico.
- Escudo en porcentaje: tope 100 %, 200 % solo con el especial (hoy tope de 50 puntos).
- Mover las constantes de movimiento y dash de `player.gd` a `balance.gd`.

DECISIÓN PENDIENTE (pregúntame antes de tocarlo): la regeneración de energía. El diseño dice que se
regenera despacio; el código solo la prevé en el nivel máximo de mejora.

CONTRATOS: una API de estadísticas del jugador (por ejemplo un recurso PlayerStats) para salud y energía
máximas, salto, propulsión, etapa de dash y recarga; funciones para curar, restaurar energía y dar escudo
en %. Señales de vidas, salto, propulsión, dash y bala esquivada.

FUERA: comprar mejoras (sesión 6), rarezas (7), marcador de progreso (8).

ACEPTACIÓN: en 1-1 morir con vidas reaparece atrás; sin vidas lleva a Game Over; dash y propulsión
gastan energía; el escudo absorbe en %.

---

## SESIÓN 2 — Armas y munición

Diseño: secciones 5, 6.1 y 6.4.

YA HECHO: un solo recurso `WeaponData`, copias para enemigos y vehículos (`WeaponFactory`),
`ProjectileSpawner`, ruleta con munición por arma, 14 armas, los enemigos sueltan su arma.

FALTA
- Unificar el comportamiento, no solo los datos: recarga, cargador, ráfaga y calentamiento viven solo en
  `WeaponHandler`. `BaseEnemy` y `BaseVehicle` llevan su propia cadencia; los enemigos no recargan;
  `Bomber` y `Pyromaniac` crean sus proyectiles sin pasar por `ProjectileSpawner`. Propón un componente
  «usar arma» común a jugador, enemigos y vehículos, con apuntar, disparar y recargar.
- El thug (el enemigo más común) no suelta nada porque la Beretta es infinita: define qué pasa (munición
  o nada) y pregúntame.
- Glock 9mm como arma inicial (hoy es la Beretta).
- Descubrimiento en historia → comprable, mejorable y elegible como inicial. Lo recogido se pierde.
- Nuevos tipos: cuerpo a cuerpo, rebote, láser pulsante y láser continuo.
- Daño atribuible: cada impacto debe saber qué arma lo causó (para eventos, críticos y objetivos).
- Escalado de armas enemigas según el avance. Armas por escenario y armas únicas de jefe.
- Ir hacia ~40 armas definidas como datos; documentar cómo añadir una.

CONTRATOS: API «usar arma» para la IA (sesión 3) y la motocross (5): puede disparar, está recargando,
alcance efectivo. Modificadores de arma para las mejoras (6).

FUERA: comportamiento de los enemigos (3), mejoras (6), botín (7).

ACEPTACIÓN: jugador, enemigo y vehículo disparan y recargan con la misma lógica; la ruleta funciona en PC
y móvil.

---

## SESIÓN 3 — IA de enemigos (comportamiento)

Diseño: secciones 6.1, 6.3 y 6.5.

ESTADO: `base_enemy.gd`, `enemy_states.gd` y 8 variantes. Problemas comprobados:
- Solo se activan si ven al jugador; un bloque en medio los deja quietos.
- Si pierden la vista 2.5 s, vuelven a patrullar.
- No saltan: se detienen ante fosos y chocan con bloques.
- En alerta se detienen al 75 % de su alcance.

OBJETIVO: enemigos que van hacia el jugador para atacarlo, sin quedarse atascados.

INCLUYE
- Persecución sin necesidad de línea de visión una vez activos.
- Sondeos con raycast y salto de obstáculos bajos y fosos. Sin navegación compleja. Si no puede llegar,
  se reposiciona o dispara desde donde está.
- Arquetipos definidos por datos: embestidor, tirador, flanqueador, francotirador, granadero, volador,
  kamikaze. Añadir un enemigo debe ser añadir datos (arma, vida, ritmo, patrón, opción aleatoria).
- Ataque con su arma usando la API de la sesión 2: ráfagas, recarga, distancia preferida según el arma.
- Coordinación: máximo de atacantes simultáneos y separación para que no se amontonen.
- La IA decide según el estado del jugador y algo de azar.
- Banco de pruebas en `levels/test_arena.gd` para ver cada arquetipo.

CONTRATOS: expón para el director (sesión 4) una forma de crear un enemigo ya activo, su costo en puntos
de dificultad, si es terrestre o volador y una señal cuando muere o se retira.

FUERA: cuántos y cuándo aparecen (4), jefes.

ACEPTACIÓN: en la arena todos los terrestres alcanzan o disparan al jugador tras un bloque y un foso; no
disparan todos a la vez.

---

## SESIÓN 4 — Director de enemigos (aparición y ritmo)

Diseño: secciones 6.2 y 12. Requiere la sesión 3.

ESTADO: los enemigos están colocados a mano (11 en 1-1) y `BaseLevel._cull_enemies()` desactiva los
lejanos.

OBJETIVO: presión constante. Los enemigos no dejan de llegar; el número por nivel no es fijo.

INCLUYE
- Presupuesto de dificultad según escenario, avance y dificultad; se gasta en crear enemigos.
- Aparición fuera de pantalla, por delante y por detrás; los terrestres en suelo conectado con el
  jugador; los voladores desde arriba o los lados.
- Ritmo con picos y pausas cortas. Flujo aunque el jugador se quede quieto, con tope.
- Zonas rampage que bloquean el avance.
- Retirar (no solo desactivar) a los que queden muy atrás.
- Límite de enemigos y proyectiles vivos, configurable para móvil; medir y proponer reutilización
  (pooling) de balas, enemigos y monedas.
- Todo en datos: tabla por nivel con enemigos posibles, pesos, presupuesto y ritmo.

CONTRATOS: API de reglas por modo (aventura, infinito, rampage) para la sesión 8; dificultad actual para
el botín (7).

FUERA: comportamiento (3), botín (7), obstáculos y menús (8). Revisa con la sesión 8 las metas de estrellas
y puntos, que dejan de tener un total fijo.

ACEPTACIÓN: 1-1 y 1-2 se juegan sin enemigos colocados a mano, con flujo continuo y sin superar el límite.

---

## SESIÓN 5 — Vehículos

Diseño: secciones 8 y 5.3.

ESTADO: jeep (torreta apuntable) y avioneta. Recogiendo desde un vehículo no se cuentan las monedas
(comprobado con el jeep): corrígelo.

INCLUYE: jeep con torreta fija; avioneta con torreta fija y bombas cada cierto tiempo; motocross con el
arma de la ruleta, cambio de arma y disparo en cualquier dirección; bote con torreta y el personaje
caminando encima (define agua y plataforma móvil); helicóptero (propón definición y espera mi OK); daño,
explosión y expulsión reutilizando lo existente.

CONTRATOS: usa la API de armas (2) y de vidas y escudo (1). Indica a la sesión 4 cómo afecta ir en
vehículo a la aparición.

ACEPTACIÓN: los cinco se suben, conducen, disparan y bajan; se recogen objetos conduciendo.

---

## SESIÓN 6 — Mejoras y nivel del jugador

Diseño: secciones 10.1 y 11.

INCLUYE: mejoras del jugador (4 niveles: Health, Energy, Damage, Reload, Dash, Jump, Propulsion); mejoras
por arma (munición, cadencia, dispersión, tipo de munición); nivel de jugador que desbloquea, monedas que
pagan; guardado con versión y migración (hoy hay `SAVE_VERSION` sin migración); pantalla «Guns» y
«Character» (propón un diseño sencillo y espera mi OK o mi diseño de menús).

CONTRATOS: usa PlayerStats (1) y los modificadores de arma (2). Propón fórmula de puntos y curva de
experiencia en datos fáciles de editar.

ACEPTACIÓN: comprar cambia el comportamiento, persiste y se borra con «erase progress».

---

## SESIÓN 7 — Monedas, gemas, drops y powerups por rareza

Diseño: secciones 9 y 10.

INCLUYE: platino y gemas; botín por modo y dificultad; combo y críticos; powerups en 4 rarezas; más
legendarios cuanto más tiempo en estado crítico. Conserva las monedas y su física de caída. Con flujo
continuo de enemigos, controla la economía (ritmo de monedas) y agrupa monedas en vez de crear decenas de
nodos.

CONTRATOS: usa las APIs de 1 y 2 y la dificultad del director (4). Emite los eventos de botín y combate.

FUERA: en qué se gastan (6), aparición de enemigos (4).

ACEPTACIÓN: tablas de botín editables como datos y distintas por modo.

---

## SESIÓN 8 — Episodios, modos, progreso y obstáculos

Diseño: secciones 7, 12 y 13.

INCLUYE: mundo → episodio → niveles con jefe al final; aventura con marcador progresivo que no revela la
longitud ni muestra bandera de meta; infinito con metros; rampage por oleadas sin avance; selección de
modo; volver y Esc/Atrás en todas las pantallas; obstáculos (piso falso, arena, lodo, minas, trampas,
alambres, cañones, torretas, misiles con `BulletPattern`). Si es demasiado, propón dividir niveles y
obstáculos.

CONTRATOS: usa el director (4) para la aparición; no la reimplementes.

ACEPTACIÓN: los tres modos arrancan y el marcador no revela el final.

---

## SESIÓN 9 — Arte y animaciones

Diseño: sección 1. Empieza cuando yo diga que la jugabilidad está pulida.

PASOS (espera mi OK entre ellos): 1) herramienta `@tool` que hornee el dibujo actual a PNG, con muestra
del personaje, brazo y arma, 3 armas y moneda; 2) comparar temblor por shader contra 2–3 fotogramas
horneados, con costo en móvil; 3) skins modulares hacia ~100; 4) migración a sprites con interruptor,
conservando el dibujo procedural. Documenta tamaño de celda, anclaje, nombres y carpetas.

FUERA: cambios de jugabilidad.

ACEPTACIÓN: se ve igual de garabateado y dibuja más barato en móvil.
