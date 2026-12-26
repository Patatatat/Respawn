class_name EchoPlayback
extends RefCounted
## Pure playback state machine for stepping a RunRecording tick by tick.
## Detects positional drift relative to the recorded reference trajectory.

const DRIFT_THRESHOLD_PX: float = 24.0
const SEVERE_DRIFT_PX: float = 96.0

var recording: RunRecording = null
var current_tick: int = 0
var is_playing: bool = false
var is_finished: bool = false
var is_desynced: bool = false
var is_severely_desynced: bool = false
var last_drift_px: float = 0.0
var max_drift_px: float = 0.0


func _init(p_recording: RunRecording = null) -> void:
	if p_recording != null:
		load_recording(p_recording)


func load_recording(p_recording: RunRecording) -> void:
	recording = p_recording
	reset()


func reset() -> void:
	current_tick = 0
	is_finished = recording == null or recording.is_empty()
	is_playing = not is_finished
	is_desynced = false
	is_severely_desynced = false
	last_drift_px = 0.0
	max_drift_px = 0.0


func get_progress() -> float:
	if recording == null or recording.is_empty():
		return 1.0
	return clampf(float(current_tick) / float(recording.get_total_ticks()), 0.0, 1.0)


func step(actual_position: Vector2) -> Dictionary:
	if not is_playing or recording == null:
		return {
			"active": false,
			"frame": null,
			"completed": false,
			"drift_px": last_drift_px,
			"desynced": is_desynced,
			"just_desynced": false,
			"severely_desynced": is_severely_desynced,
			"progress": get_progress(),
		}

	var frame: InputFrame = recording.get_frame_at(current_tick)
	if frame == null:
		is_playing = false
		is_finished = true
		return {
			"active": false,
			"frame": null,
			"completed": true,
			"drift_px": last_drift_px,
			"desynced": is_desynced,
			"just_desynced": false,
			"severely_desynced": is_severely_desynced,
			"progress": 1.0,
		}

	var drift: float = actual_position.distance_to(frame.position)
	last_drift_px = drift
	if drift > max_drift_px:
		max_drift_px = drift

	var just_desynced: bool = false
	if drift > DRIFT_THRESHOLD_PX and not is_desynced:
		is_desynced = true
		just_desynced = true
	if drift > SEVERE_DRIFT_PX:
		is_severely_desynced = true

	current_tick += 1
	var completed_now: bool = false
	if current_tick >= recording.get_total_ticks():
		is_playing = false
		is_finished = true
		completed_now = true

	return {
		"active": true,
		"frame": frame,
		"completed": completed_now,
		"drift_px": drift,
		"desynced": is_desynced,
		"just_desynced": just_desynced,
		"severely_desynced": is_severely_desynced,
		"progress": get_progress(),
	}
