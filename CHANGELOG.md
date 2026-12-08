# Historial de partes

1. **Núcleo:** `project.godot` (capas, input, 1280x720), autoloads (Events, GameManager, SaveSystem, AudioManager), resource classes.
2. **Componentes y máquina de estados:** Health, Hitbox, Hurtbox, Velocity, FlashOnHit, Drop; StateMachine/State.
3. **Arte doodle y jugador:** DoodleDraw, shaders de papel y boil, jugador (coyote time, jump buffer, salto variable, dash con i-frames), skins.
4. **Armas:** WeaponHandler, 13 armas con sprite propio, proyectiles, munición, recarga, 3 slots.
5. **Enemigos y bullet hell:** BulletPattern, PatternRunner, BaseEnemy con estados, 8 tipos.
6. **Powerups y vehículos:** 9 powerups con HUD, pickups de munición/vida, jeep y avioneta.
7. **Niveles:** BaseLevel, checkpoints, meta, HUD, victoria con estrellas y Game Over, niveles 1-1 y 1-2, esqueletos 1-3 a 1-6.
8. **Menús y táctil:** menú principal, historia, opciones, personalización con tienda, controles táctiles multitáctil.
9. **Jefe:** BaseBoss, Anton Chigurr (moneda cara/cruz, 3 fases, diálogos, derrota exagerada) y nivel 1-6.
10. **Cierre:** revisión estática final, `tools/data_builder.gd`, README y arquitectura documentados, `.gitignore`.
