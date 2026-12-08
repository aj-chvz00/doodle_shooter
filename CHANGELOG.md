# Parts history

1. **Core:** `project.godot` (layers, input, 1280x720), autoloads (Events, GameManager, SaveSystem, AudioManager), resource classes.
2. **Components and state machine:** Health, Hitbox, Hurtbox, Velocity, FlashOnHit, Drop; StateMachine/State.
3. **Doodle art and player:** DoodleDraw, paper and boil shaders, player (coyote time, jump buffer, variable jump, dash with i-frames), skins.
4. **Weapons:** WeaponHandler, 13 weapons with their own sprites, projectiles, ammo, reload, 3 slots.
5. **Enemies and bullet hell:** BulletPattern, PatternRunner, BaseEnemy with states, 8 types.
6. **Powerups and vehicles:** 9 powerups with HUD, ammo/health pickups, jeep and plane.
7. **Levels:** BaseLevel, checkpoints, goal, HUD, victory with stars and Game Over, levels 1-1 and 1-2, skeletons 1-3 to 1-6.
8. **Menus and touch:** main menu, story, options, customization with shop, multitouch touch controls.
9. **Boss:** BaseBoss, Anton Chigurr (heads/tails coin, 3 phases, dialogues, exaggerated defeat) and level 1-6.
10. **Wrap-up:** final static review, `tools/data_builder.gd`, documented README and architecture, `.gitignore`.
