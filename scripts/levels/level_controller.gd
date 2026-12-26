class_name LevelController
extends Node2D
## Orchestrates the fixed-tick simulation for Level 01:
## steps the live player, action recorder, echo actors, and timed mechanisms
## in a deterministic order so recording and playback share exact room ticks.

signal player_died(reason: String, attempt_number: int)
signal echo_created(echo_index: int, recording: RunRecording)
signal echo_removed(echo_index: int, reason: String)
signal echo_completed(echo_index: int)
signal echo_desynced(echo_index: int, drift_px: float)
signal echoes_cleared()
signal room_restarted(attempt_number: int)
signal switch_activated(switch_id: String, actor_tag: String)
signal gate_state_changed(gate_id: String, is_open: bool)
signal level_completed(stats: Dictionary)
signal status_message(text: String, tone: String)
signal player_jumped()
signal player_landed()

@export var max_echoes: int = 3
@export var echo_scene: PackedScene = preload("res://scenes/echoes/echo.tscn")

var room_tick: int = 0
var attempt_number: int = 1
var is_level_complete: bool = false
var reduced_motion: bool = false
var show_debug_labels: bool = false
var auto_step_physics: bool = true

var active_recordings: Array[RunRecording] = []
var active_echoes: Array[Echo] = []
var _next_recording_id: int = 1
var _death_pending: bool = false
var _pending_death_reason: String = ""

@onready var backdrop: Node2D = $Backdrop
@onready var spawn_point: Marker2D = $SpawnPoint
@onready var player: Player = $Player
@onready var recorder: ActionRecorder = $ActionRecorder
@onready var echoes_container: Node2D = $Echoes
@onready var plate_alpha: PressurePlate = $Interactables/PlateAlpha
@onready var plate_beta: PressurePlate = $Interactables/PlateBeta
@onready var relay_switch: RelaySwitch = $Interactables/RelaySwitch
@onready var gate_a: Gate = $Interactables/GateA
@onready var gate_b: Gate = $Interactables/GateB
@onready var exit_portal: ExitPortal = $Interactables/ExitPortal


func _ready() -> void:
	player.manual_step = true
	relay_switch.manual_tick = true

	# Connect player signals
	player.died.connect(_on_player_died)
	player.interact_requested.connect(_on_actor_interact_requested)
	player.jumped.connect(func() -> void: player_jumped.emit())
	player.landed.connect(func() -> void: player_landed.emit())

	# Connect interactable signals
	plate_alpha.activated.connect(_on_plate_activated)
	plate_alpha.deactivated.connect(_on_plate_deactivated)
	plate_beta.activated.connect(_on_plate_activated)
	plate_beta.deactivated.connect(_on_plate_deactivated)
	relay_switch.activated.connect(_on_relay_activated)
	relay_switch.deactivated.connect(_on_relay_deactivated)
	gate_a.gate_state_changed.connect(func(gid: String, open: bool) -> void: gate_state_changed.emit(gid, open))
	gate_b.gate_state_changed.connect(func(gid: String, open: bool) -> void: gate_state_changed.emit(gid, open))
	exit_portal.player_entered_unlocked.connect(_on_exit_reached)

	_begin_attempt(false)


func _physics_process(_delta: float) -> void:
	if not auto_step_physics:
		return
	step_simulation_tick()


func step_simulation_tick() -> void:
	if is_level_complete:
		return

	if _death_pending:
		_finalize_death_and_respawn()
		return

	# 1. Step all active echoes deterministically on the current room_tick
	for echo in active_echoes:
		if is_instance_valid(echo):
			echo.step_tick()

	# 2. Consume live player input for this exact tick and record it before physics step
	var input_data: Dictionary = player.consume_current_input()
	var pre_pos: Vector2 = player.global_position
	var pre_vel: Vector2 = player.velocity

	recorder.capture_tick(
		room_tick,
		float(input_data.get("move_x", 0.0)),
		bool(input_data.get("jump_pressed", false)),
		bool(input_data.get("jump_held", false)),
		bool(input_data.get("interact_pressed", false)),
		pre_pos,
		pre_vel
	)

	# 3. Step live player physics
	player.step_with_input(input_data)

	# 4. Step timed mechanisms deterministically
	relay_switch.step_tick()
	plate_alpha.force_refresh()
	plate_beta.force_refresh()

	# 5. Synchronize gates, exit portal, and backdrop conduit lines
	_sync_power_network()

	# 6. Handle death triggered during this tick (e.g. sacrifice or hazard)
	if _death_pending:
		_finalize_death_and_respawn()
		return

	room_tick += 1


func _sync_power_network() -> void:
	gate_a.set_open(plate_alpha.is_active)
	gate_b.set_open(plate_beta.is_active)
	exit_portal.set_powered(relay_switch.is_active)
	if backdrop != null and backdrop.has_method("set_wire_states"):
		backdrop.set_wire_states(plate_alpha.is_active, plate_beta.is_active, relay_switch.is_active)


func _on_player_died(reason: String) -> void:
	if is_level_complete or _death_pending:
		return
	_death_pending = true
	_pending_death_reason = reason


func _finalize_death_and_respawn() -> void:
	var reason: String = _pending_death_reason
	_death_pending = false
	_pending_death_reason = ""

	var finished: RunRecording = recorder.stop_recording(reason)
	player_died.emit(reason, attempt_number)

	if finished != null and finished.get_total_ticks() > 0:
		if active_recordings.size() >= max_echoes:
			active_recordings.remove_at(0)
			echo_removed.emit(1, "evicted_by_limit")
			status_message.emit("Max echoes (%d) reached — oldest echo replaced." % max_echoes, "warn")
		active_recordings.append(finished)
		echo_created.emit(active_recordings.size(), finished)
		status_message.emit("Echo E%d recorded (%d ticks, cause: %s)." % [active_recordings.size(), finished.get_total_ticks(), reason], "info")

	attempt_number += 1
	_begin_attempt(true)


func _begin_attempt(emit_restart_signal: bool) -> void:
	room_tick = 0
	is_level_complete = false
	_death_pending = false
	_pending_death_reason = ""

	# Reset mechanisms cleanly so no stale power carries over
	plate_alpha.reset_state()
	plate_beta.reset_state()
	relay_switch.reset_state()
	gate_a.reset_state()
	gate_b.reset_state()
	exit_portal.reset_state()
	_sync_power_network()

	# Rebuild echo actors from active recordings in exact slot order
	_rebuild_echo_actors()

	# Reset live player and begin fresh recording
	player.reset_to(spawn_point.global_position)
	player.show_debug_label = show_debug_labels
	player.reduced_motion = reduced_motion
	exit_portal.reduced_motion = reduced_motion

	recorder.start_recording(_next_recording_id, spawn_point.global_position)
	_next_recording_id += 1

	if emit_restart_signal:
		room_restarted.emit(attempt_number)


func _rebuild_echo_actors() -> void:
	for echo in active_echoes:
		if is_instance_valid(echo):
			echo.queue_free()
	active_echoes.clear()

	for child in echoes_container.get_children():
		child.queue_free()

	for i in range(active_recordings.size()):
		var rec: RunRecording = active_recordings[i]
		var echo_node: Echo = echo_scene.instantiate() as Echo
		echo_node.manual_step = true
		echo_node.show_debug_label = show_debug_labels
		echo_node.reduced_motion = reduced_motion
		echoes_container.add_child(echo_node)
		echo_node.setup(i + 1, rec)
		echo_node.interact_requested.connect(_on_actor_interact_requested)
		echo_node.echo_desynced.connect(_on_echo_desynced)
		echo_node.echo_completed.connect(_on_echo_completed)
		active_echoes.append(echo_node)


func _on_actor_interact_requested(actor: Node2D) -> void:
	if relay_switch.try_interact(actor):
		if actor is Player:
			recorder.record_semantic_event("relay_activated")


func _on_plate_activated(plate_id: String) -> void:
	if recorder.is_recording:
		recorder.record_semantic_event("plate_on:%s" % plate_id)
	switch_activated.emit(plate_id, "plate")
	_sync_power_network()


func _on_plate_deactivated(_plate_id: String) -> void:
	_sync_power_network()


func _on_relay_activated(relay_id: String, actor_tag: String) -> void:
	switch_activated.emit(relay_id, actor_tag)
	status_message.emit("Exit relay activated by %s (10s window)." % actor_tag, "success")
	_sync_power_network()


func _on_relay_deactivated(_relay_id: String) -> void:
	status_message.emit("Exit relay timed out.", "warn")
	_sync_power_network()


func _on_echo_desynced(echo_index: int, drift_px: float) -> void:
	echo_desynced.emit(echo_index, drift_px)
	status_message.emit("Echo E%d desynced (drift %.0fpx)." % [echo_index, drift_px], "warn")


func _on_echo_completed(echo_index: int) -> void:
	echo_completed.emit(echo_index)


func _on_exit_reached() -> void:
	if is_level_complete or not player.is_alive:
		return
	is_level_complete = true
	recorder.stop_recording("level_completed")
	var stats: Dictionary = {
		"attempts": attempt_number,
		"active_echoes": active_echoes.size(),
		"clear_ticks": room_tick,
		"clear_seconds": float(room_tick) / 60.0,
	}
	level_completed.emit(stats)
	status_message.emit("Level 01 complete in %d attempts!" % attempt_number, "success")


func restart_attempt() -> void:
	recorder.cancel_recording()
	_begin_attempt(true)
	status_message.emit("Attempt restarted (echoes preserved).", "info")


func clear_all_echoes() -> void:
	recorder.cancel_recording()
	active_recordings.clear()
	attempt_number = 1
	echoes_cleared.emit()
	_begin_attempt(true)
	status_message.emit("All echoes cleared. Fresh room ready.", "info")


func set_reduced_motion(enabled: bool) -> void:
	reduced_motion = enabled
	player.reduced_motion = enabled
	exit_portal.reduced_motion = enabled
	for echo in active_echoes:
		if is_instance_valid(echo):
			echo.reduced_motion = enabled


func set_debug_labels(enabled: bool) -> void:
	show_debug_labels = enabled
	player.show_debug_label = enabled
	for echo in active_echoes:
		if is_instance_valid(echo):
			echo.show_debug_label = enabled


func get_echo_count() -> int:
	return active_echoes.size()


func get_debug_snapshot() -> Dictionary:
	var echo_list: Array[Dictionary] = []
	for echo in active_echoes:
		if is_instance_valid(echo):
			echo_list.append(echo.get_debug_info())
	return {
		"room_tick": room_tick,
		"attempt": attempt_number,
		"recording_ticks": recorder.get_recorded_ticks(),
		"player_pos": player.global_position,
		"player_vel": player.velocity,
		"player_alive": player.is_alive,
		"plate_alpha": plate_alpha.is_active,
		"plate_beta": plate_beta.is_active,
		"relay_active": relay_switch.is_active,
		"relay_remaining_ticks": relay_switch.remaining_ticks,
		"gate_a_open": gate_a.is_open,
		"gate_b_open": gate_b.is_open,
		"exit_powered": exit_portal.is_powered,
		"max_echoes": max_echoes,
		"echoes": echo_list,
		"level_complete": is_level_complete,
	}
