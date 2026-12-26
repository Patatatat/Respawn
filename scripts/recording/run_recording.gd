class_name RunRecording
extends RefCounted
## Fixed-tick recording of one live player attempt, including metadata and strict
## serialization/validation helpers.

const DEFAULT_TICK_RATE: int = 60
const DEFAULT_MAX_TICKS: int = 3600

var recording_id: int = 0
var spawn_position: Vector2 = Vector2.ZERO
var tick_rate: int = DEFAULT_TICK_RATE
var frames: Array[InputFrame] = []
var death_reason: String = ""
var max_ticks: int = DEFAULT_MAX_TICKS


func _init(
	p_id: int = 0,
	p_spawn: Vector2 = Vector2.ZERO,
	p_tick_rate: int = DEFAULT_TICK_RATE,
	p_max_ticks: int = DEFAULT_MAX_TICKS
) -> void:
	recording_id = maxi(0, p_id)
	spawn_position = p_spawn
	tick_rate = clampi(p_tick_rate, 15, 240)
	max_ticks = clampi(p_max_ticks, 1, 18000)


func add_frame(frame: InputFrame) -> bool:
	if frame == null:
		return false
	if frames.size() >= max_ticks:
		return false
	frames.append(frame)
	return true


func get_frame_at(tick: int) -> InputFrame:
	if tick < 0 or tick >= frames.size():
		return null
	return frames[tick]


func get_total_ticks() -> int:
	return frames.size()


func get_duration_seconds() -> float:
	if tick_rate <= 0:
		return 0.0
	return float(frames.size()) / float(tick_rate)


func is_empty() -> bool:
	return frames.is_empty()


func to_dict() -> Dictionary:
	var raw_frames: Array[Dictionary] = []
	for f in frames:
		raw_frames.append(f.to_dict())
	return {
		"version": 1,
		"recording_id": recording_id,
		"spawn_x": spawn_position.x,
		"spawn_y": spawn_position.y,
		"tick_rate": tick_rate,
		"max_ticks": max_ticks,
		"death_reason": death_reason,
		"frames": raw_frames,
	}


static func _is_finite_number(value: Variant) -> bool:
	if not (value is int or value is float):
		return false
	var f: float = float(value)
	return (not is_nan(f)) and (not is_inf(f))


static func from_dict(data: Variant) -> Dictionary:
	if not (data is Dictionary):
		return {"ok": false, "recording": null, "error": "RunRecording must be a Dictionary."}

	var d: Dictionary = data
	var required: Array[String] = ["recording_id", "spawn_x", "spawn_y", "tick_rate", "frames"]
	for key in required:
		if not d.has(key):
			return {"ok": false, "recording": null, "error": "Missing required RunRecording field: %s" % key}

	if not _is_finite_number(d["recording_id"]) or int(d["recording_id"]) < 0:
		return {"ok": false, "recording": null, "error": "RunRecording 'recording_id' must be a non-negative integer."}
	if not _is_finite_number(d["spawn_x"]) or not _is_finite_number(d["spawn_y"]):
		return {"ok": false, "recording": null, "error": "RunRecording spawn coordinates must be finite numbers."}
	if not _is_finite_number(d["tick_rate"]) or int(d["tick_rate"]) < 15 or int(d["tick_rate"]) > 240:
		return {"ok": false, "recording": null, "error": "RunRecording 'tick_rate' must be between 15 and 240."}
	if not (d["frames"] is Array):
		return {"ok": false, "recording": null, "error": "RunRecording 'frames' must be an Array."}

	var max_t: int = DEFAULT_MAX_TICKS
	if d.has("max_ticks"):
		if not _is_finite_number(d["max_ticks"]):
			return {"ok": false, "recording": null, "error": "RunRecording 'max_ticks' must be a number."}
		max_t = clampi(int(d["max_ticks"]), 1, 18000)

	var raw_frames: Array = d["frames"]
	if raw_frames.size() > max_t:
		return {"ok": false, "recording": null, "error": "RunRecording frame count exceeds max_ticks (%d)." % max_t}

	var rec: RunRecording = RunRecording.new(
		int(d["recording_id"]),
		Vector2(float(d["spawn_x"]), float(d["spawn_y"])),
		int(d["tick_rate"]),
		max_t
	)

	if d.has("death_reason") and d["death_reason"] is String:
		rec.death_reason = (d["death_reason"] as String).strip_edges().left(64)

	for i in range(raw_frames.size()):
		var parsed: Dictionary = InputFrame.from_dict(raw_frames[i])
		if not bool(parsed["ok"]):
			return {
				"ok": false,
				"recording": null,
				"error": "Invalid frame at index %d: %s" % [i, String(parsed["error"])],
			}
		rec.add_frame(parsed["frame"] as InputFrame)

	return {"ok": true, "recording": rec, "error": ""}
