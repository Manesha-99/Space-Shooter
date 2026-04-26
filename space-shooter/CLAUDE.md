# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Godot 4.5 vertical-scrolling space shooter written in GDScript. Renderer is `gl_compatibility` (also for mobile). Viewport is 450×600. Main scene is `MainScenes/gameplay.tscn` (referenced by UID `uid://dntxrrbt1sc21` in `project.godot`).

## Running / building

This project has no shell-driven build or test pipeline — it is opened and run from the Godot editor. To launch headless from CLI:

```bash
godot --path . MainScenes/gameplay.tscn   # run the main scene
godot --path . --editor                   # open in editor
```

There are no unit tests, linters, or CI configured.

## Architecture

The game is composed of small autonomous `Area2D` actors that communicate through a single global signal bus rather than direct references.

### Global signal bus (`AutoLoads/signals.gd`)

Registered as autoload `Signals` in `project.godot`. Exposes:
- `on_player_life_changed(life)` — emitted by `Player` on damage / heal / spawn.
- `on_score_increment(amount)` — emitted by `Enemy` and `Meteor` on death.

The HUD (`HUD/hud.gd`) is the only consumer; it connects in `_ready` and rebuilds life icons / updates the score label. New cross-cutting events should go through `Signals` rather than direct node lookups.

### Enemy class hierarchy

`Enemy/enemy.gd` (`class_name Enemy`, extends `Area2D`) is the base: vertical movement, contact damage to player while overlapping, `fire()` that instantiates `enemy_bullet.tscn` from each child of `FiringPositions`, and `damage()` that spawns an explosion + emits score on death. Subclasses override behavior:

- `fast_enemy.gd` — adds rotation in `_process`.
- `slow_shooter.gd` (`class_name SlowShooter`) — fires on `FireTimer` timeout.
- `bouncer_slow_shooter.gd` extends `SlowShooter` — adds horizontal bounce off viewport edges.

When adding a new enemy: extend `Enemy` (or `SlowShooter`), add its scene to `Spawner/spawner.gd`'s `preLoadEnemies` array, and ensure the scene has a `FiringPositions` node if it shoots.

### PowerUp polymorphism

`PowerUps/power_up.gd` (`class_name PowerUp`) defines an empty `applyPowerUp(player)` that subclasses override (`shield_power_up`, `rapid_fire_power_up`, `health_points_up`). The corresponding `Player` API is `applyShield(time)`, `applyRapidFire(time)`, `applyHP(amount)` — these are the integration points; do not mutate `Player` state directly from a power-up. New power-ups must also be added to `Spawner.preLoadPowerUps`.

### Player (`Player/player.gd`)

- Movement is in `_physics_process`; shooting is in `_process`. `move_fast` (Shift) swaps `speed` for `superSpeed`.
- Invincibility and shield visibility are gated by `InvincibilityTimer`. `applyShield` extends the timer additively (`time + invincibilityTimer.time_left`) — same pattern for rapid-fire. Preserve this stacking behavior when modifying.
- Bullets are spawned per child of `FiringPositions`, parented to `get_tree().current_scene` (not the player) so they survive player movement / death.

### Spawner difficulty curve

`Spawner/spawner.gd` shrinks `nextSpawnTime` by 0.1s per spawn down to `MIN_SPAWN_TIME = 1.5`. There's also a 20% chance to additionally spawn a meteor on each enemy tick. Power-ups have an independent timer with random interval `[minPowerUpSpawnTime, maxPowerUpSpawnTime]`.

### Damage and groups

`Bullet/bullet.gd` damages anything in the group `"damageble"` (note: typo is the actual group name — both `Enemy` and `Meteor` scenes must be in this group). Enemy bullets check `if area is Player` instead. Don't "fix" the typo without renaming the group on every relevant scene.

### Camera shake

`Camera/camera.gd` exposes `shake(magnitude)`. Other nodes locate it via `get_tree().current_scene.find_child("Camera", true, false)` — preserve the node name `"Camera"` if you rename or restructure the gameplay scene.

## Input map (from `project.godot`)

- `move_up/down/left/right` — WASD
- `shoot` — Space
- `move_fast` — Shift