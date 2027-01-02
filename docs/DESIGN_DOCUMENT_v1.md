# DOODLE SHOOTER ADVENTURE — Design Document (v1)

Source of truth for the game design. It gathers the author's original document and the decisions made afterwards. It lets any person or model working on the project know what is meant to be built and what is already decided.

**Legend:** **\[DECIDED\]** confirmed by the author · **\[PROPOSAL\]** suggestion pending confirmation · **\[PENDING\]** not defined yet.

## 1. Vision

- **Genre:** 2D side-scrolling run & gun platformer with light bullet hell elements in the style of Undertale (dodging bullet patterns). **\[DECIDED\]**
- **Art and controls:** based on Doodle Army (2010): graph paper, wobbling pencil strokes and flat marker colors. **\[DECIDED\]**
- **Progression:** linear, with level-ups, character and weapon upgrades, and temporary powerups classified by rarity. **\[DECIDED\]**
- **Setting:** parodies of movies, pop culture franchises and geopolitical events, always satirical and with altered names and characters. **\[DECIDED\]**
- **Platforms:** Windows, Linux, Android and iOS. **\[DECIDED\]**

## 2. Design principles

1. You win by dodging with skill (jump, dash, scenery, vehicles), not just by soaking up damage.
2. Player and enemies share the same combat language: the same weapons and the same projectiles.
3. Special attack patterns (bullet hell) are for obstacles, drones and bosses.
4. Each setting has its own arsenal and atmosphere.
5. Everything must work equally well on mobile and PC.

## 3. Movement and energy

### 3.1 Jump

- The current normal jump and double jump are too high: they need to be reduced. **\[DECIDED\]** Today the jump rises about 144 px; the final value is tuned by playing.
- The jump is variable: the longer it is held, the higher it goes. The JUMP upgrade increases its height (+15 per level).

### 3.2 Propulsion (double jump)

- Propulsion **is** the double jump. It is not a free-flight jetpack. **\[DECIDED\]**
- When unlocked it is only a small boost in the air, with the same variable jump mechanic (held longer, rises more). Each use spends energy.
- When upgraded it gets closer to the current double jump: a more aggressive and longer takeoff. It works like a small tank of thrusters on the feet; upgrading the tank upgrades the propulsion.
- The energy cost per use rises slightly with each upgrade, in a fixed amount and not proportional to how long the boost is.

### 3.3 Dash by levels

The dash is unlocked and upgraded in stages, and each stage inherits the effects of the previous one. **\[DECIDED\]**

| Stage | Name | Effect |
| --- | --- | --- |
| 1 | Basic dash | Fast movement at the cost of energy. Dodges normal enemy bullets, but physical contact with enemies and obstacles, missiles and obstacle ammo still deal damage. |
| 2 | Dodge dash | Total invulnerability during the dash: enemies, obstacles, all ammo and missiles. |
| 3 | Long dash | Longer dash, with the previous effects. |
| 4 | Damage dash | Longer and also deals light damage to enemies. |
| 5 | Fire dash | Sets enemies on fire: light chronic damage until the fire goes out. |

### 3.4 Energy bar

- Energy is spent on the dash and on propulsion, and regenerates slowly. **\[DECIDED\]**
- ENERGY upgrade: +15 per level (capacity).
- Drinks and candy restore it (see powerups).

## 4. Health, shield and lives

### 4.1 Health

- Green bar that turns yellow and then red as it drops, and blinks at a critical level. **\[DECIDED\]**
- It is damaged by enemy projectiles, melee contact and obstacles.
- HEALTH upgrade: +25 per level.
- The player's hitbox must be the size of the body: the current one (chest only) is too small. **\[DECIDED\]** The exact size is tuned by playing.

### 4.2 Shield

- Additional bar that only appears while there is shield; it is stackable up to a 100% cap (not upgradeable) and disappears when depleted. **\[DECIDED\]**
- Drops of 25%, 50%, 75% and 100%. The 100% one is epic (see section 9).
- There is an especially rare option that fills the bar to 200% (double shield, legendary).

### 4.3 Lives

- Counter with a heart: starts at x2 (3 lives in total) and reaches x0 on the last life. More can be unlocked up to a maximum of x6 (7 lives). **\[DECIDED\]**
- When the health bar is depleted a life is lost: the player **respawns a few meters back** with a blink of a few seconds that grants invincibility. **\[DECIDED\]**
- **There are no checkpoints or flags.** **\[DECIDED\]**
- Respawn distance: **\[PROPOSAL\]** about 400 px back, on safe ground; adjustable parameter.
- With no lives left and the bar depleted: Game Over. The player returns to the level selector and restarts the level from the beginning with the counter at x2. **\[DECIDED\]**
- To recover lives up to x6, the player can play other levels or find lives and hidden life spots. **\[PENDING\]** How the additional lives (x3 to x6) are unlocked.

## 5. Weapons

### 5.1 Arsenal

Goal: about 40 weapons, spread across settings.

- Melee: chainsaw, machete, katana, nunchucks, bat, ninja stars.
- Pistols of different calibers and submachine guns.
- Assault rifles, machine guns and light machine guns.
- Shotguns of different fire rate and spread.
- Rifles and sniper rifles.
- Heavy weapons: minigun, flamethrower, missile launcher, grenade launcher.
- Alien weapons: bouncing bullets, pulsing laser, continuous laser.
- Historical weapons, only available in certain settings.

### 5.2 Obtaining and discovery

**\[DECIDED\]**

- Starting weapon: a 9 mm Glock-type pistol.
- Weapons are picked up from defeated enemies (automatic pickup) and stored in the weapon wheel during the run.
- **Weapons picked up along the way are lost.**
- Picking them up in story mode **discovers** them: from then on they can be bought and upgraded in the shop. Purchased ones can be chosen as the default starting weapon.
- They are only discovered in story mode. In endless or rampage, weapons more advanced than the player's story progress may appear: they can be used, but not discovered for purchase.
- If you pick up a weapon you already have, it only increases its ammo. Ammo is **per weapon**.
- There are ammo drops.
- Unique final boss weapons: only obtained once, by defeating the boss.
- Unique weapons per setting: in a World War II setting there are only weapons from that era.

### 5.3 Weapon wheel

- Lets you pick a weapon quickly during the mission.
- The current weapon and its ammo are shown in the top right corner.
- On mobile: touch the weapon and swipe up or down (it must be smooth). On PC: cursor over the weapon and mouse wheel.

## 6. Enemies and bosses

### 6.1 Common enemies

**\[DECIDED\]**

- They fire at will with conventional or upgraded weapons, depending on story progress.
- **They have no attack pattern of their own:** they attack with the same weapons and the same projectiles as the player. The attack depends on the weapon and on how the enemy "decides" to use it, based on the player's state or randomly.
- On death they **drop their weapon** for the player to pick up. They can also drop coins, gems, lives, powerups and shields.
- Their resistance and damage rise as the story advances, and they receive the same weapon upgrades the player has available.
- Types: thugs, heavy thugs, shotgunners, snipers, armored thugs, large armored, heavy armored, light bosses, kamikazes, grenadiers, vest bombers, drones, pyromaniacs, etc. They appear progressively.

### 6.2 Spawning

**\[DECIDED\]**

- Enemies have no fixed positions: they appear as you advance through the setting.
- Enemies keep coming toward the player to attack: pressure is constant and the number of enemies per level is not fixed. **\[DECIDED\]**
- A spawn director controls how many, when and where: difficulty budget, peaks and short breathers, a cap on living enemies for mobile. **\[PROPOSAL\]**
- **Rampage zones:** you cannot advance until you clear a zone where enemies keep appearing for a certain time.
- If the player backtracks on the map they may find enemies.

### 6.3 Drones

- They shoot conventionally (with long fire intervals) and also have special patterns and projectiles like obstacles: missiles or spirals of projectiles the player must dodge.

### 6.4 Final bosses

**\[DECIDED\]**

- One at the end of each episode.
- Unique special weapon, their own attack and movement patterns, different projectile types and different ways to defeat them. They can include mechanics beyond shooting (RPG style).
- They attack with their normal weapon and also with bullet hell patterns like the drones.
- First boss already designed: Anton Chigurr (parody; a heads or tails coin decides the pattern).

### 6.5 Enemy behavior (AI)

- Once active, enemies chase the player even without line of sight. **\[PROPOSAL\]**
- Ground enemies jump low obstacles and pits (simple raycast probes, no complex navigation). **\[PROPOSAL\]**
- Archetypes: rusher, shooter, flanker, sniper, grenadier, flyer, kamikaze. **\[PROPOSAL\]**
- Limited number of simultaneous attackers. **\[PROPOSAL\]**

## 7. Obstacles

The routes have obstacles that the player dodges with skill, advantages, vehicles, dash, double jump and the scenery. **\[DECIDED\]**

- **Ground:** pits, fake floor (it falls), quicksand (slows down and drains until it disappears) and mud (slows down).
- **Damage:** spikes, barbs, wires, mines and bear traps.
- **With attack patterns:** cannons, turrets and missiles (missile launcher). Unlike conventional enemies, they have patterns the player must dodge.

## 8. Vehicles

Five vehicles: jeep, motocross, boat, helicopter and plane. The jeep and the paper plane already exist (first version).

| Vehicle | Features |
| --- | --- |
| Jeep | **Fixed** turret. **\[DECIDED\]** (today it is aimable: it must be changed). |
| Plane | Fixed turret. Besides shooting, it can drop bombs every so often (bombing run). **\[DECIDED\]** |
| Motocross | The character rides it with the weapon chosen in the wheel. They can swap weapons while driving and shoot in any direction. **\[DECIDED\]** |
| Boat | Larger: it has a turret and the character can walk on it to use their own weapon. **\[DECIDED\]** |
| Helicopter | **\[PENDING\]** To be defined. Proposal: fixed turret and free flight with vertical descent. |
