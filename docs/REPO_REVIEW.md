# Revisión del repositorio

`main`, commit `faae18e`. Importado y ejecutado en Godot 4.7 sin ventana: sin errores de script al
arrancar y los 17 puntos del autotest en OK. No se probó la sensación de juego, lo visual ni el táctil.

## Comprobado ejecutando
| Qué | Resultado |
| --- | --- |
| Enemigos en 1-1 | 11, todos puestos al cargar |
| Kamikaze con un bloque de 90 px en medio, 5 s | No se mueve: sigue patrullando porque no te ve |
| Monedas estando en el jeep | No se recogen (el cuerpo del jugador se desactiva) |
| Altura de salto | ~150 px |
| Energía 5 s después de gastar 50 | No se regenera |
| Arma que suelta el thug | Ninguna |

## Por qué los enemigos no vienen hacia ti
- Cantidad fija, escrita en `level_1_1.gd` y `level_1_2.gd`.
- Necesitan línea de visión para activarse, y vuelven a patrullar tras 2.5 s sin verte.
- No tienen salto; se frenan en los fosos y chocan con los bloques.
- En alerta se paran al 75 % de su alcance.

Se arregla con las sesiones 3 (IA) y 4 (director). Subir solo el número de enemigos no basta.

## Código contra diseño
- Sin vidas; siguen los checkpoints.
- Escudo con tope de 50 puntos, sin 200 %.
- Energía sin regeneración (el diseño la marca como decidida). **Necesito que decidas cuál vale.**
- El dash hace invulnerable a todo, o sea que ya se comporta como la etapa 2.
- Hitbox de 9 px de radio.
- Jeep con torreta apuntable.
- Arma inicial Beretta, no Glock.

## Arquitectura
Buena base: componentes, datos en Resources, bus de señales y `balance.gd`. Lo que conviene cambiar:
1. **Arma unificada a medias.** Los datos sí; recarga, ráfaga y cargador solo los tiene el jugador.
   `Bomber` y `Pyromaniac` crean proyectiles por su cuenta.
2. **Rendimiento antes del flujo continuo.** Cada bala, moneda y enemigo se crea y destruye como nodo
   nuevo con sus áreas, y el dibujo procedural se rehace en cada paso de animación. Conviene reutilizar
   objetos (pooling) y medir en un teléfono real.
3. **Constantes de movimiento** en `player.gd`; muévelas a `balance.gd` para afinar el control en un sitio.
4. **Guardado** con número de versión pero sin migración.

## Limpieza (la haces tú en GitHub)
- Eliminar `docs/.~lock.base idea.odt#` (archivo de bloqueo del editor) y añadir `.~lock.*` a `.gitignore`.
- Textos aún en español: `"PAUSA"` (`level_hud.gd`), `"[E] Subir: "` (`base_vehicle.gd`),
  `"Lanzacohetes"` y `"Lanzallamas"` (`default_data.gd`), grupos `"Forma"` y `"Ondas"`
  (`bullet_pattern.gd`).
- README atrasado: dice que no se ha jugado, habla de 13 armas (hay 14) y de checkpoints.
- Hay un diseño en `.md` (inglés) y otro en `.docx`/`.pdf` (español). Deja el `.md` como único vigente;
  si no, se van a contradecir.
