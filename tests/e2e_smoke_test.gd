extends Node
## Real-physics headless E2E smoke test for Respawn Level 01.
## Drives the live Player using injected inputs across 3 cooperative attempts
## (no teleporting!) and verifies:
##   1. Attempt 1 records Echo E1 holding Plate Alpha while dying on Hazard 1.
##   2. Attempt 2 uses E1 to open Gate A, holds Plate Beta, and dies on Hazard 2.
##   3. Attempt 3 uses E1 + E2 to open Gates A & B, presses interact on RelaySwitch,
##      and reaches the unlocked ExitPortal to complete the level.
##   4. Restart attempt & Clear all echoes reset state cleanly with no ghost inputs.
##   5. Echoes never recursively create new echoes and can replay relay interactions.

var _level: LevelController
var _failed: int = 0
var _passed: int = 0
var _level_completed_fired: bool = false
var _died_count: int = 0
var _echo_created_count: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("E2E FAIL: %s" % msg)
		print("E2E FAIL: %s" % msg)


func _ready() -> void:
	var level_scene: PackedScene = preload("res://scenes/levels/level_01.tscn")
	_level = level_scene.instantiate() as LevelController
	add_child(_level)
	_level.auto_step_physics = false

	_level.level_completed.connect(func(_stats: Dictionary) -> void: _level_completed_fired = true)
	_level.player_died.connect(func(_reason: String, _attempt: int) -> void: _died_count += 1)
	_level.echo_created.connect(func(_idx: int, _rec: RunRecording) -> void: _echo_created_count += 1)

	# Run coroutine after physics world registers initial bodies
	await get_tree().physics_frame
	await _run_tests()

	print("E2E SMOKE TEST SUMMARY: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _step(move_x: float, jump_pressed: bool = false, jump_held: bool = false, interact_pressed: bool = false, sacrifice_pressed: bool = false) -> void:
	_level.player.set_injected_input({
		"move_x": move_x,
		"jump_pressed": jump_pressed,
		"jump_held": jump_held,
		"interact_pressed": interact_pressed,
		"sacrifice_pressed": sacrifice_pressed,
	})
	_level.step_simulation_tick()
	await get_tree().physics_frame


func _step_many(ticks: int, move_x: float, jump_held: bool = false) -> void:
	for _i in range(ticks):
		await _step(move_x, false, jump_held, false, false)


func _run_tests() -> void:
	var player: Player = _level.player

	# ------------------------------------------------------------
	# ATTEMPT 1: Walk to Plate Alpha (x=280), hold it, die on Hazard 1 (x=380)
	# ------------------------------------------------------------
	var guard: int = 0
	while player.global_position.x < 276.0 and guard < 120:
		await _step(1.0)
		guard += 1
	_assert(_level.plate_alpha.is_active, "Attempt 1: Live player activates Plate Alpha")
	_assert(_level.gate_a.is_open, "Attempt 1: Gate A opens when Plate Alpha is active")

	# Hold Plate Alpha long enough for Attempt 2 & 3 to cross Gate A
	await _step_many(280, 0.0)
	_assert(_level.plate_alpha.is_active, "Attempt 1: Plate Alpha stays active while holding")

	# Walk right into Hazard 1 to die naturally and record Echo E1
	var died_before: int = _died_count
	guard = 0
	while _died_count == died_before and guard < 120:
		await _step(1.0)
		guard += 1
	_assert(_died_count == 1, "Attempt 1: Player dies on Hazard 1")
	_assert(_level.get_echo_count() == 1, "Attempt 1: Echo E1 spawned on respawn")
	_assert(player.global_position.distance_to(_level.spawn_point.global_position) < 4.0, "Attempt 1: Player respawned at SpawnPoint")
	_assert(not _level.plate_alpha.is_active, "Attempt 1: Plate Alpha reset cleanly on respawn")

	# ------------------------------------------------------------
	# ATTEMPT 2: Wait for E1 to hold Plate Alpha, jump Hazard 1, reach Plate Beta (x=760), hold, die on Hazard 2 (x=880)
	# ------------------------------------------------------------
	# Move toward Hazard 1 while E1 walks onto Plate Alpha
	guard = 0
	while player.global_position.x < 312.0 and guard < 120:
		await _step(1.0)
		guard += 1

	# Jump over Hazard 1 (x=352..408)
	await _step(1.0, true, true)
	await _step_many(32, 1.0, true)

	# Keep moving past Gate A (x=612) — Gate A MUST be open courtesy of Echo E1!
	guard = 0
	while player.global_position.x < 756.0 and guard < 240:
		await _step(1.0)
		guard += 1

	_assert(player.global_position.x > 640.0, "Attempt 2: Player crossed Gate A held open by Echo E1 (x=%.1f)" % player.global_position.x)
	_assert(_level.plate_beta.is_active, "Attempt 2: Live player activates Plate Beta")
	_assert(_level.gate_b.is_open, "Attempt 2: Gate B opens when Plate Beta is active")

	# Hold Plate Beta long enough for Attempt 3 to cross Gate B
	await _step_many(200, 0.0)

	# Walk right into Hazard 2 (x=880) to die naturally and record Echo E2
	died_before = _died_count
	guard = 0
	while _died_count == died_before and guard < 120:
		await _step(1.0)
		guard += 1
	_assert(_died_count == 2, "Attempt 2: Player dies on Hazard 2")
	_assert(_level.get_echo_count() == 2, "Attempt 2: Two overlapping echoes (E1 & E2) coexist")

	# ------------------------------------------------------------
	# ATTEMPT 3: Use E1 (Gate A) + E2 (Gate B), hit RelaySwitch on MidPlatform, exit!
	# ------------------------------------------------------------
	# Move to jump point before Hazard 1
	guard = 0
	while player.global_position.x < 312.0 and guard < 120:
		await _step(1.0)
		guard += 1
	await _step(1.0, true, true)
	await _step_many(32, 1.0, true)

	# Run under/over StepPlatform & through Gate A (opened by E1)
	guard = 0
	while player.global_position.x < 632.0 and guard < 240:
		await _step(1.0)
		guard += 1
	_assert(player.global_position.x >= 624.0, "Attempt 3: Passed Gate A with E1 + E2 active (x=%.1f)" % player.global_position.x)

	# If airborne after walking off StepPlatform, land on floor before jumping onto MidPlatform
	guard = 0
	while (not player.is_on_floor()) and guard < 30:
		await _step(0.0)
		guard += 1

	# Jump onto MidPlatform toward RelaySwitch (x=760, y=518)
	await _step(1.0, true, true)
	guard = 0
	while player.global_position.x < 756.0 and guard < 60:
		await _step(1.0, false, true)
		guard += 1

	# Wait a moment to ensure landed on MidPlatform, then press Interact on RelaySwitch
	await _step_many(10, 0.0)
	_assert(player.global_position.y < 540.0, "Attempt 3: Player landed on MidPlatform (x=%.1f, y=%.1f)" % [player.global_position.x, player.global_position.y])
	await _step(0.0, false, false, true)
	_assert(_level.relay_switch.is_active, "Attempt 3: RelaySwitch activated by live player interact")
	_assert(_level.exit_portal.is_powered, "Attempt 3: ExitPortal powered after RelaySwitch activation")

	# Run right off MidPlatform and jump over Hazard 2 (x=852..908)
	guard = 0
	while player.global_position.x < 828.0 and guard < 80:
		await _step(1.0)
		guard += 1
	await _step(1.0, true, true)
	await _step_many(28, 1.0, true)

	# Cross Gate B (opened by E2!) into ExitPortal (x=1140)
	guard = 0
	while (not _level_completed_fired) and guard < 260:
		await _step(1.0)
		guard += 1

	_assert(_level_completed_fired, "Attempt 3: Level completed via cooperative E1 + E2 + Relay + Exit (final x=%.1f, y=%.1f, gateB=%s, exit=%s)" % [
		player.global_position.x,
		player.global_position.y,
		str(_level.gate_b.is_open),
		str(_level.exit_portal.is_powered),
	])
	_assert(_echo_created_count == 2, "Echoes never recursively created additional echoes")

	# ------------------------------------------------------------
	# TEST 4: Echo-replayed relay interaction + Restart & Clear Echoes hygiene
	# ------------------------------------------------------------
	_level.clear_all_echoes()
	await get_tree().physics_frame
	_assert(_level.get_echo_count() == 0, "Clear echoes removes all echoes")
	_assert(not _level.plate_alpha.is_active and not _level.plate_beta.is_active, "Clear echoes resets pressure plates")
	_assert(not _level.relay_switch.is_active and not _level.exit_portal.is_powered, "Clear echoes resets relay and exit portal")
	_assert(not _level.gate_a.is_open and not _level.gate_b.is_open, "Clear echoes closes all gates")

	# Test restart_attempt clears current state without ghost input
	var start_pos: Vector2 = _level.spawn_point.global_position
	await _step_many(20, 1.0)
	_assert(player.global_position.x > start_pos.x + 40.0, "Player moved before restart")
	_level.restart_attempt()
	await get_tree().physics_frame
	_assert(player.global_position.distance_to(start_pos) < 4.0, "Restart returns player to spawn")
	_assert(_level.room_tick == 0, "Restart resets room_tick to 0")

	# Test synthetic Echo replaying interact_pressed on RelaySwitch
	var relay_rec: RunRecording = RunRecording.new(99, _level.relay_switch.global_position, 60, 10)
	relay_rec.add_frame(InputFrame.new(0, 0.0, false, false, true, _level.relay_switch.global_position, Vector2.ZERO))
	relay_rec.add_frame(InputFrame.new(1, 0.0, false, false, false, _level.relay_switch.global_position, Vector2.ZERO))
	_level.active_recordings.append(relay_rec)
	_level.restart_attempt()
	await get_tree().physics_frame
	_assert(_level.get_echo_count() == 1, "Synthetic relay echo spawned")
	await _step(0.0)
	_assert(_level.relay_switch.is_active, "Echo replay activates RelaySwitch via interact_pressed")
	_assert(_level.exit_portal.is_powered, "ExitPortal powers on from Echo interaction")
	await _step(0.0)
	await _step(0.0)
	_assert(_level.active_echoes[0].playback.is_finished, "Echo completes playback after recording ends")
	_assert(not _level.active_echoes[0].is_in_group("switch_activator"), "Completed echo leaves switch_activator group")
