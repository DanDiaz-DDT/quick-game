# Glossary: how Daniel might say it → correct Godot 4 / game-dev term

Add a row whenever you learn a new mapping. Use the 2D or 3D variant that matches the project (see DESIGN.md).

| How I might say it | Correct term | Notes |
|---|---|---|
| the character, the player object, "the guy I control" | `CharacterBody2D` / `CharacterBody3D` | Move with `velocity` + `move_and_slide()` in `_physics_process`. |
| a thing that just sits there and blocks | `StaticBody2D` / `StaticBody3D` + `CollisionShape` | Walls, floors, props that never move. |
| a thing that gets pushed / falls with physics | `RigidBody2D` / `RigidBody3D` | Moved by forces/impulses, not by setting position. |
| trigger zone, "when I walk into this spot" | `Area2D` / `Area3D` + `body_entered` / `area_entered` signals | Needs a `CollisionShape` child and matching layers/masks. |
| "when X happens, tell Y" | signal (`signal died`, `died.emit()`, `died.connect(...)`) | Signals go up the tree, direct calls go down. |
| global manager, "something every scene can reach" | autoload (singleton) | Project Settings → Globals; here: `GameState`, `SaveSystem`. |
| data file for items / enemies / levels | custom `Resource` (`class_name ItemData extends Resource`, saved as `.tres`) | Edit in the Inspector; no magic numbers in code. |
| "make it smooth", "ease it in" | `Tween` (`create_tween()`), or `lerp()` / `move_toward()` scaled by `delta` | Frame-rate independent only when `delta` is used correctly. |
| every frame vs. physics frame | `_process(delta)` vs. `_physics_process(delta)` | Movement and physics in `_physics_process`; visuals/UI in `_process`. |
| "things collide wrong", "it goes through walls" | collision layers and masks | Layer = what I am; mask = what I detect. Also check shape sizes and tunnelling at high speed. |
| enemy pathfinding, "enemy follows me around walls" | `NavigationRegion2D/3D` + `NavigationAgent2D/3D` | Bake a navigation mesh/polygon; set `target_position`, read `get_next_path_position()`. |
| animation states (idle → run → jump) | `AnimationTree` with `AnimationNodeStateMachine` | Animations themselves live in an `AnimationPlayer`; 2D sprites can use `AnimatedSprite2D`. |
| screen shake | `Camera2D` / `Camera3D` `offset` (or `h_offset`/`v_offset`) driven by a decaying noise or random value | Trauma-based shake feels best. |
| camera follows the player | `Camera2D` with `position_smoothing_enabled`, or a 3D camera rig (`SpringArm3D` + `Camera3D`) | 3D: lerp the rig toward the target in `_physics_process`. |
| "the game feels laggy / stutters" | frame time, draw calls, physics ticks; use the Profiler and Monitors (Debugger panel) | Web: also check `.pck`/`.wasm` size and shader compilation hitches. |
| hitbox / hurtbox | attacking `Area2D/3D` (hitbox) overlapping a receiving `Area2D/3D` (hurtbox) on dedicated collision layers | Hurtbox emits a signal; the health component reacts. |
| spawn / despawn | `PackedScene.instantiate()` + `add_child()` / `queue_free()` | Preload scenes with `preload("res://...tscn")`. For many bullets, consider pooling. |
| UI that fits any screen | `Control` anchors and containers (`VBoxContainer`, `HBoxContainer`, `MarginContainer`, `GridContainer`), stretch mode `canvas_items` | Avoid absolute pixel positions. |
| game feel, juice | hit-stop (brief `Engine.time_scale` / pause), particles (`GPUParticles2D/3D`, `CPUParticles` on web), screen shake, sound (`AudioStreamPlayer`) | On the Compatibility renderer prefer `CPUParticles2D/3D`. |
| save game, "remember my progress" | `FileAccess` (JSON) or `ConfigFile` in `user://` | On the web, `user://` is stored in the browser (IndexedDB). Here it goes through the `SaveSystem` autoload. |
| "button does something when pressed" | `Button` + `pressed` signal | Connect in the editor or in `_ready()`. |
| controls / keybinds | Input Map actions (`Input.is_action_pressed("jump")`, `Input.get_vector(...)`) | Never check raw keys in gameplay code. |
| "pause the game" | `get_tree().paused = true` + `process_mode` on nodes | Pause menu node uses `PROCESS_MODE_WHEN_PAUSED` / `ALWAYS`. |
| "switch to another screen / level" | change the child under `Main` (or `get_tree().change_scene_to_packed()`) | Here `Main` swaps screens; `GameRoot` holds the game. |
| a reusable piece (health, inventory) | component node / scene (e.g. `HealthComponent`) | Composition over inheritance. |
| timer, "after 2 seconds do X" | `Timer` node or `await get_tree().create_timer(2.0).timeout` | Use a `Timer` node when it repeats or must be paused. |
| sound effects / music | `AudioStreamPlayer` (UI/music), `AudioStreamPlayer2D/3D` (positional), audio buses | Volume settings map to bus volumes in dB. |
| 3D model from Blender | `.glb` import → scene with `MeshInstance3D` | Check import settings (scale, collisions, LODs). |
| "the vampire game", "like Vampire Survivors" | survivors-like (also "bullet heaven") | Top-down 2D, weapons fire on their own, enemy waves, XP pickups, pick 1 of 3 upgrades per level. Genre only: our own characters, names and art. |
| "AOE attack", "hits everyone around" | area damage: `Crowd.hit_circle(center, radius, damage, push)` | Leo's sound wave, stamps, dunks and exploding notes all use it. |
| "little animation when someone joins / appears" | introduction: an `IntroAct` scene played by `IntroScreen` (tweens while the tree is paused) | Short, skippable with a tap; one act per character in `scenes/game/ui/intro/acts/`. |
| "more satisfying", "kill more" | power curve: more spawns and lower time-to-kill, plus juice | Change waves, stats and cards together, then check with the bot (`autopilot.tscn`). |
