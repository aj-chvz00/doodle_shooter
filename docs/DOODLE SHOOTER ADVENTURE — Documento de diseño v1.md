# DOODLE SHOOTER ADVENTURE — Documento de diseño (v1)

Fuente de verdad del diseño del juego. Recoge el documento original del autor y las decisiones tomadas después. Sirve para que cualquier persona o modelo que trabaje en el proyecto sepa qué se quiere construir y qué está decidido.

**Leyenda:** **\[DECIDIDO\]** confirmado por el autor · **\[PROPUESTA\]** sugerencia pendiente de confirmar · **\[PENDIENTE\]** sin definir todavía.

## 1. Visión

- **Género:** run & gun 2D de plataformas con scroll lateral y elementos de bullet hell ligero al estilo Undertale (esquivar patrones de balas). **\[DECIDIDO\]**
- **Arte y controles:** basados en Doodle Army (2010): papel cuadriculado, trazos de lápiz que tiemblan y colores planos de marcador. **\[DECIDIDO\]**
- **Progreso:** lineal, con subida de nivel, mejoras de personaje y de armas, y powerups temporales clasificados por rareza. **\[DECIDIDO\]**
- **Ambientación:** parodias de películas, franquicias de cultura pop y eventos geopolíticos, siempre satíricas y con nombres y personajes alterados. **\[DECIDIDO\]**
- **Plataformas:** Windows, Linux, Android e iOS. **\[DECIDIDO\]**

## 2. Principios de diseño

1. Se gana esquivando con habilidad (salto, dash, escenografía, vehículos), no solo aguantando daño.
2. Jugador y enemigos comparten el mismo lenguaje de combate: las mismas armas y los mismos proyectiles.
3. Los patrones de ataque especiales (bullet hell) son para obstáculos, drones y jefes.
4. Cada escenario tiene su propio arsenal y su ambientación.
5. Todo debe funcionar igual de bien en móvil y en PC.

## 3. Movimiento y energía

### 3.1 Salto

- El salto normal y el doble salto actuales son demasiado altos: hay que reducirlos. **\[DECIDIDO\]** Hoy el salto sube unos 144 px; el valor final se ajusta jugando.
- El salto es variable: cuanto más tiempo se mantiene pulsado, más sube. La mejora JUMP aumenta su altura (+15 por nivel).

### 3.2 Propulsión (doble salto)

- La propulsión **es** el doble salto. No es un jetpack de vuelo libre. **\[DECIDIDO\]**
- Al desbloquearla es solo un pequeño impulso en el aire, con la misma mecánica de salto variable (más tiempo pulsado, más sube). Cada uso gasta energía.
- Al mejorarla se parece más al doble salto actual: despegue más agresivo y más prolongado. Funciona como un tanque pequeño de propulsores en los pies; mejorar el tanque mejora la propulsión.
- El costo de energía por uso sube ligeramente con cada mejora, de forma fija y no proporcional a lo prolongado que sea el impulso.

### 3.3 Dash por niveles

El dash se desbloquea y mejora por etapas, y cada etapa hereda los efectos de la anterior. **\[DECIDIDO\]**

| Etapa | Nombre | Efecto |
| --- | --- | --- |
| 1 | Dash básico | Desplazamiento rápido a costa de energía. Esquiva las balas enemigas normales, pero el contacto físico con enemigos y los obstáculos, misiles y municiones de obstáculos siguen haciendo daño. |
| 2 | Dodge dash | Invulnerabilidad total durante el dash: enemigos, obstáculos, toda munición y misiles. |
| 3 | Long dash | Dash más largo, con los efectos anteriores. |
| 4 | Damage dash | Más largo y además causa daño ligero a los enemigos. |
| 5 | Fire dash | Incendia a los enemigos: daño crónico ligero hasta que el fuego se apaga. |

### 3.4 Barra de energía

- La energía se gasta con el dash y con la propulsión, y se regenera despacio. **\[DECIDIDO\]**
- Mejora ENERGY: +15 por nivel (capacidad).
- Bebidas y caramelos la restauran (ver powerups).

## 4. Salud, escudo y vidas

### 4.1 Salud

- Barra verde que pasa a tonos amarillos y luego a rojo al bajar, y parpadea en nivel crítico. **\[DECIDIDO\]**
- Se daña por proyectiles enemigos, contacto cuerpo a cuerpo y obstáculos.
- Mejora HEALTH: +25 por nivel.
- La hitbox del jugador debe ser del tamaño del cuerpo: la actual (solo el pecho) es demasiado pequeña. **\[DECIDIDO\]** El tamaño exacto se ajusta jugando.

### 4.2 Escudo

- Barra adicional que solo aparece mientras haya escudo; es acumulable con tope de 100 % (no mejorable) y desaparece al agotarse. **\[DECIDIDO\]**
- Drops de 25 %, 50 %, 75 % y 100 %. El de 100 % es épico (ver sección 9).
- Existe una opción especialmente rara que llena la barra al 200 % (doble escudo, legendario).

### 4.3 Vidas

- Contador con un corazón: empieza en x2 (3 vidas en total) y llega a x0 en la última vida. Se pueden desbloquear más hasta un máximo de x6 (7 vidas). **\[DECIDIDO\]**
- Al agotar la barra de salud se pierde una vida: el jugador **reaparece unos metros atrás** con un parpadeo de unos segundos que le da invencibilidad. **\[DECIDIDO\]**
- **No hay checkpoints ni banderas.** **\[DECIDIDO\]**
- Distancia de reaparición: **\[PROPUESTA\]** unos 400 px atrás, sobre suelo seguro; parámetro ajustable.
- Sin vidas y con la barra agotada: Game Over. El jugador vuelve al selector de nivel y reinicia el nivel desde el principio con el contador en x2. **\[DECIDIDO\]**
- Para recuperar vidas hasta x6, el jugador puede jugar otros niveles o encontrar vidas y spots ocultos de vidas. **\[PENDIENTE\]** Cómo se desbloquean las vidas adicionales (x3 a x6).

## 5. Armas

### 5.1 Arsenal

Objetivo: unas 40 armas, repartidas por escenario.

- Cuerpo a cuerpo: motosierra, machete, katana, chacos, bate, estrellas ninja.
- Pistolas de distintos calibres y subametralladoras.
- Fusiles de asalto, ametralladoras y ametralladoras ligeras.
- Escopetas de distinta cadencia y dispersión.
- Rifles y francotiradores.
- Armas pesadas: minigun, lanzallamas, lanzamisiles, lanzagranadas.
- Armas alienígenas: balas de rebote, láser pulsante, láser continuo.
- Armas históricas, solo disponibles en ciertos escenarios.

### 5.2 Obtención y descubrimiento

**\[DECIDIDO\]**

- Arma inicial: una pistola 9 mm tipo Glock.
- Las armas se recogen de los enemigos abatidos (recogida automática) y se guardan en la ruleta de armas durante la partida.
- **Las armas recogidas en el trayecto se pierden.**
- Recogerlas en el modo historia las **descubre**: desde ese momento se pueden comprar y mejorar en la tienda. Las compradas se pueden elegir como arma inicial por defecto.
- Solo se descubren en el modo historia. En infinito o rampage pueden aparecer armas más avanzadas que el progreso del jugador en la historia: se pueden usar, pero no se descubren para comprarlas.
- Si se recoge un arma que ya se tiene, solo aumenta su munición. La munición es **por arma**.
- Hay drops de munición.
- Armas únicas de jefes finales: solo se obtienen una vez, al derrotar al jefe.
- Armas únicas por escenografía: en un escenario de la Segunda Guerra Mundial solo hay armas de esa época.

### 5.3 Ruleta de armas

- Permite elegir arma rápido durante la misión.
- Se muestra el arma actual y su munición en la esquina superior derecha.
- En móvil: tocar el arma y deslizar hacia arriba o abajo (debe ser fluido). En PC: cursor sobre el arma y rueda del ratón.

## 6. Enemigos y jefes

### 6.1 Enemigos comunes

**\[DECIDIDO\]**

- Hacen fuego a discreción con armas convencionales o mejoradas, según el progreso en la historia.
- **No tienen un patrón de ataque propio:** atacan con las mismas armas y los mismos proyectiles que el jugador. El ataque depende del arma y de cómo el enemigo «decida» usarla, según el estado del jugador o de forma aleatoria.
- Al morir **sueltan su arma** para que el jugador la recoja. También pueden soltar monedas, gemas, vidas, powerups y escudos.
- Su resistencia y su daño suben con el avance de la historia, y reciben las mismas mejoras de arma que tiene disponible el jugador.
- Tipos: matones, matones pesados, escopeteros, francotiradores, matones blindados, blindados grandes, blindados pesados, jefes ligeros, kamikazes, granaderos, chalecos bomba, drones, pirómanos, etc. Aparecen de forma progresiva.

### 6.2 Aparición

**\[DECIDIDO\]**

- Los enemigos no tienen posiciones fijas: aparecen conforme se avanza por el escenario.
- **Zonas rampage:** no se puede avanzar hasta limpiar una zona donde los enemigos siguen apareciendo durante cierto tiempo.
- Si el jugador retrocede en el mapa puede encontrar enemigos.

### 6.3 Drones

- Disparan de forma convencional (con cadencias largas) y además tienen patrones y proyectiles especiales como los obstáculos: misiles o espirales de proyectiles que el jugador debe esquivar.

### 6.4 Jefes finales

**\[DECIDIDO\]**

- Uno al final de cada episodio.
- Arma especial única, patrones de ataque y de movimiento propios, distintos tipos de proyectiles y distintas maneras de derrotarlos. Pueden incluir mecánicas más allá del disparo (estilo RPG).
- Atacan con su arma normal y, además, con patrones de bullet hell como los drones.
- Primer jefe ya diseñado: Anton Chigurr (parodia; una moneda cara o cruz decide el patrón).

## 7. Obstáculos

Los trayectos tienen obstáculos que el jugador esquiva con habilidad, ventajas, vehículos, dash, doble salto y la escenografía. **\[DECIDIDO\]**

- **Suelo:** vacíos, piso falso (se cae), arena movediza (ralentiza y consume hasta desaparecer) y lodo (ralentiza).
- **Daño:** picos, púas, alambres, minas y trampas de oso.
- **Con patrones de ataque:** cañones, torretas y misiles (lanzamisiles). A diferencia de los enemigos convencionales, tienen patrones que el jugador debe esquivar.

## 8. Vehículos

Cinco vehículos: jeep, motocross, bote, helicóptero y avioneta. Ya existen el jeep y la avioneta de papel (primera versión).

| Vehículo | Características |
| --- | --- |
| Jeep | Torreta **fija**. **\[DECIDIDO\]** (hoy es apuntable: hay que cambiarlo). |
| Avioneta | Torreta fija. Además de disparar, puede lanzar bombas cada cierto tiempo (bombardeo). **\[DECIDIDO\]** |
| Motocross | El personaje la monta con el arma elegida en la ruleta. Puede cambiar de arma mientras conduce y disparar en cualquier dirección. **\[DECIDIDO\]** |
| Bote | De mayor tamaño: tiene torreta y el personaje puede caminar sobre él para usar su propia arma. **\[DECIDIDO\]** |
| Helicóptero | **\[PENDIENTE\]** Definir. Propuesta: torreta fija y vuelo libre con descenso vertical. |
