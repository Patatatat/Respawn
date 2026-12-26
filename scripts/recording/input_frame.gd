class_name InputFrame
extends RefCounted
## Single fixed-tick snapshot of quantized player intent, reference kinematics,
## and semantic interaction events.

const MAX_SEMANTIC_EVENTS: int = 16
const MAX_EVENT_LENGTH: int = 64

var tick: int = 0
var move_x: float = 0.0
var jump_pressed: bool = false
var jump_held: bool = false
var interact_pressed: bool = false
var position: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var semantic_events: PackedStringArray = PackedStringArray()


func _init(
	p_tick: int = 0,
	p_move_x: float = 0.0,
	p_jump_pressed: bool = false,
	p_jump_held: bool = false,
	p_interact_pressed: bool = false,
	p_position: Vector2 = Vector2.ZERO,
	p_velocity: Vector2 = Vector2.ZERO,
	p_events: PackedStringArray = PackedStringArray()
) -> void:
	tick = maxi(0, p_tick)
	move_x = CharacterMotor.quantize_axis(p_move_x)
	jump_pressed = p_jump_pressed
	jump_held = p_jump_held
	interact_pressed = p_interact_pressed
	position = p_position
	velocity = p_velocity
	semantic_events = p_events.duplicate()


func add_event(event_name: String) -> void:
	var cleaned: String = event_name.strip_edges().left(MAX_EVENT_LENGTH)
	if cleaned.is_empty():
		return
	if semantic_events.size() < MAX_SEMANTIC_EVENTS:
		semantic_events.append(cleaned)


func to_dict() -> Dictionary:
	var ev_array: Array[String] = []
	for ev in semantic_events:
		ev_array.append(ev)
	return {
		"tick": tick,
		"move_x": move_x,
		"jump_pressed": jump_pressed,
		"jump_held": jump_held,
		"interact_pressed": interact_pressed,
		"px": position.x,
		"py": position.y,
		"vx": velocity.x,
		"vy": velocity.y,
		"events": ev_array,
	}


static func _is_finite_number(value: Variant) -> bool:
	if not (value is int or value is float):
		return false
	var f: float = float(value)
	return (not is_nan(f)) and (not is_inf(f))


static func from_dict(data: Variant) -> Dictionary:
	if not (data is Dictionary):
		return {"ok": false, "frame": null, "error": "InputFrame must be a Dictionary."}

	var d: Dictionary = data
	var required_keys: Array[String] = ["tick", "move_x", "jump_pressed", "jump_held", "interact_pressed", "px", "py", "vx", "vy"]
	for key in required_keys:
		if not d.has(key):
			return {"ok": false, "frame": null, "error": "Missing required InputFrame field: %s" % key}

	if not (d["tick"] is int or d["tick"] is float) or int(d["tick"]) < 0:
		return {"ok": false, "frame": null, "error": "InputFrame 'tick' must be a non-negative integer."}

	for num_key in ["move_x", "px", "py", "vx", "vy"]:
		if not _is_finite_number(d[num_key]):
			return {"ok": false, "frame": null, "error": "InputFrame '%s' must be a finite number." % num_key}

	for bool_key in ["jump_pressed", "jump_held", "interact_pressed"]:
		if not (d[bool_key] is bool):
			return {"ok": false, "frame": null, "error": "InputFrame '%s' must be a boolean." % bool_key}

	var events: PackedStringArray = PackedStringArray()
	if d.has("events"):
		if not (d["events"] is Array):
			return {"ok": false, "frame": null, "error": "InputFrame 'events' must be an Array."}
		var raw_events: Array = d["events"]
		if raw_events.size() > MAX_SEMANTIC_EVENTS:
			return {"ok": false, "frame": null, "error": "InputFrame exceeds maximum semantic event count."}
		for ev in raw_events:
			if not (ev is String):
				return {"ok": false, "frame": null, "error": "InputFrame semantic events must be strings."}
			var cleaned: String = (ev as String).strip_edges().left(MAX_EVENT_LENGTH)
			if not cleaned.is_empty():
				events.append(cleaned)

	var frame: InputFrame = InputFrame.new(
		int(d["tick"]),
		float(d["move_x"]),
		bool(d["jump_pressed"]),
		bool(d["jump_held"]),
		bool(d["interact_pressed"]),
		Vector2(float(d["px"]), float(d["py"])),
		Vector2(float(d["vx"]), float(d["vy"])),
		events
	)
	return {"ok": true, "frame": frame, "error": ""}
