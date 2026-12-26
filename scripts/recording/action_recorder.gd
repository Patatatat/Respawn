class_name ActionRecorder
extends Node
## Captures fixed-tick live player input frames and semantic events into a RunRecording.
## Only the live player is attached to this recorder; echoes never record new runs.

signal recording_started(recording_id: int)
signal recording_stopped(recording: RunRecording)

@export var tick_rate: int = RunRecording.DEFAULT_TICK_RATE
@export var max_ticks: int = RunRecording.DEFAULT_MAX_TICKS

var is_recording: bool = false
var current_recording: RunRecording = null
var _pending_events: PackedStringArray = PackedStringArray()


func start_recording(recording_id: int, spawn_pos: Vector2) -> void:
	current_recording = RunRecording.new(recording_id, spawn_pos, tick_rate, max_ticks)
	_pending_events = PackedStringArray()
	is_recording = true
	recording_started.emit(recording_id)


func record_semantic_event(event_name: String) -> void:
	if not is_recording:
		return
	var cleaned: String = event_name.strip_edges().left(InputFrame.MAX_EVENT_LENGTH)
	if cleaned.is_empty():
		return
	if _pending_events.size() < InputFrame.MAX_SEMANTIC_EVENTS:
		_pending_events.append(cleaned)


func capture_tick(
	tick: int,
	move_x: float,
	jump_pressed: bool,
	jump_held: bool,
	interact_pressed: bool,
	pos: Vector2,
	vel: Vector2
) -> bool:
	if not is_recording or current_recording == null:
		return false

	var events_copy: PackedStringArray = _pending_events.duplicate()
	_pending_events = PackedStringArray()

	if jump_pressed:
		events_copy.append("jump")
	if interact_pressed:
		events_copy.append("interact")

	var frame: InputFrame = InputFrame.new(
		tick,
		move_x,
		jump_pressed,
		jump_held,
		interact_pressed,
		pos,
		vel,
		events_copy
	)
	return current_recording.add_frame(frame)


func stop_recording(death_reason: String = "hazard") -> RunRecording:
	if not is_recording or current_recording == null:
		return null
	current_recording.death_reason = death_reason.strip_edges().left(64)
	var finished: RunRecording = current_recording
	is_recording = false
	current_recording = null
	_pending_events = PackedStringArray()
	recording_stopped.emit(finished)
	return finished


func cancel_recording() -> void:
	is_recording = false
	current_recording = null
	_pending_events = PackedStringArray()


func get_recorded_ticks() -> int:
	if current_recording == null:
		return 0
	return current_recording.get_total_ticks()
