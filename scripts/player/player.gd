class_name Player
extends CharacterBody2D
## Live player actor. Supports real Input polling and deterministic injected inputs
## (used by automated headless tests). Emits semantic signals for recording and audio.

signal died(reason: String)
signal interact_requested(actor: Node2D)
signal jumped()
signal landed()

const BODY_WIDTH: float = 28.0
const BODY_HEIGHT: float = 44.0

var motor: CharacterMotor = CharacterMotor.new()
var is_alive: bool = true
var manual_step: bool = false
var show_debug_label: bool = false
var reduced_motion: bool = false

var _use_injected_input: bool = false
var _injected_input: Dictionary = {
	"move_x": 0.0,
	"jump_pressed": false,
	"jump_held": false,
	"interact_pressed": false,
	"sacrifice_pressed": false,
}
var _pulse_time: float = 0.0
var _jump_pressed_edge: bool = false
var _interact_pressed_edge: bool = false
var _sacrifice_pressed_edge: bool = false
var _jump_was_held: bool = false
var _interact_was_held: bool = false
var _sacrifice_was_held: bool = false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	add_to_group("live_player")
	add_to_group("switch_activator")
	queue_redraw()


func _process(delta: float) -> void:
	if not reduced_motion:
		_pulse_time += delta
	# Latch edge-triggered inputs between fixed physics ticks so quick taps are not dropped
	if not _use_injected_input and is_alive:
		if Input.is_action_just_pressed("jump"):
			_jump_pressed_edge = true
		if Input.is_action_just_pressed("interact"):
			_interact_pressed_edge = true
		if Input.is_action_just_pressed("sacrifice"):
			_sacrifice_pressed_edge = true
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if manual_step:
		return
	var input_data: Dictionary = consume_current_input()
	step_with_input(input_data)


func set_injected_input(input_data: Dictionary) -> void:
	_use_injected_input = true
	_injected_input = {
		"move_x": CharacterMotor.quantize_axis(float(input_data.get("move_x", 0.0))),
		"jump_pressed": bool(input_data.get("jump_pressed", false)),
		"jump_held": bool(input_data.get("jump_held", false)),
		"interact_pressed": bool(input_data.get("interact_pressed", false)),
		"sacrifice_pressed": bool(input_data.get("sacrifice_pressed", false)),
	}


func clear_injected_input() -> void:
	_use_injected_input = false
	_injected_input = {
		"move_x": 0.0,
		"jump_pressed": false,
		"jump_held": false,
		"interact_pressed": false,
		"sacrifice_pressed": false,
	}


func get_current_input() -> Dictionary:
	if _use_injected_input:
		return _injected_input.duplicate()
	var axis: float = Input.get_axis("move_left", "move_right")
	var j_held: bool = Input.is_action_pressed("jump")
	var i_held: bool = Input.is_action_pressed("interact")
	var s_held: bool = Input.is_action_pressed("sacrifice")
	return {
		"move_x": CharacterMotor.quantize_axis(axis),
		"jump_pressed": _jump_pressed_edge or (j_held and not _jump_was_held),
		"jump_held": j_held,
		"interact_pressed": _interact_pressed_edge or (i_held and not _interact_was_held),
		"sacrifice_pressed": _sacrifice_pressed_edge or (s_held and not _sacrifice_was_held),
	}


func consume_current_input() -> Dictionary:
	var data: Dictionary = get_current_input()
	if not _use_injected_input:
		_jump_pressed_edge = false
		_interact_pressed_edge = false
		_sacrifice_pressed_edge = false
		_jump_was_held = bool(data["jump_held"])
		_interact_was_held = Input.is_action_pressed("interact")
		_sacrifice_was_held = Input.is_action_pressed("sacrifice")
	return data


func step_with_input(input_data: Dictionary) -> Dictionary:
	if not is_alive:
		return {
			"jumped": false,
			"landed": false,
			"on_floor": is_on_floor(),
			"interacted": false,
			"sacrificed": false,
		}

	if bool(input_data.get("sacrifice_pressed", false)):
		trigger_death("manual_sacrifice")
		return {
			"jumped": false,
			"landed": false,
			"on_floor": is_on_floor(),
			"interacted": false,
			"sacrificed": true,
		}

	var move_x: float = float(input_data.get("move_x", 0.0))
	var jump_pressed: bool = bool(input_data.get("jump_pressed", false))
	var jump_held: bool = bool(input_data.get("jump_held", false))
	var interact_pressed: bool = bool(input_data.get("interact_pressed", false))

	var step_res: Dictionary = motor.step_physics(self, move_x, jump_pressed, jump_held)

	if bool(step_res["jumped"]):
		jumped.emit()
	if bool(step_res["landed"]):
		landed.emit()
	if interact_pressed:
		interact_requested.emit(self)

	queue_redraw()
	return {
		"jumped": bool(step_res["jumped"]),
		"landed": bool(step_res["landed"]),
		"on_floor": bool(step_res["on_floor"]),
		"interacted": interact_pressed,
		"sacrificed": false,
	}


func trigger_death(reason: String = "hazard") -> void:
	if not is_alive:
		return
	is_alive = false
	velocity = Vector2.ZERO
	died.emit(reason)


func reset_to(spawn_pos: Vector2) -> void:
	global_position = spawn_pos
	velocity = Vector2.ZERO
	is_alive = true
	motor.reset()
	_jump_pressed_edge = false
	_interact_pressed_edge = false
	_sacrifice_pressed_edge = false
	_jump_was_held = false
	_interact_was_held = false
	_sacrifice_was_held = false
	queue_redraw()


func _draw() -> void:
	var half_w: float = BODY_WIDTH * 0.5
	var half_h: float = BODY_HEIGHT * 0.5
	var body_rect: Rect2 = Rect2(Vector2(-half_w, -half_h), Vector2(BODY_WIDTH, BODY_HEIGHT))

	# Subtle ground contact shadow when grounded
	if is_on_floor():
		draw_rect(Rect2(Vector2(-half_w - 2.0, half_h - 2.0), Vector2(BODY_WIDTH + 4.0, 4.0)), Color(0.22, 0.74, 0.97, 0.35))

	# Outer glow frame (static when reduced_motion is active)
	var glow_alpha: float = 0.28 if reduced_motion else (0.22 + 0.10 * sin(_pulse_time * 4.0))
	draw_rect(body_rect.grow(3.0), Color(0.22, 0.74, 0.97, glow_alpha), false, 2.0)

	# Solid crisp live-player body (distinct from translucent echoes)
	draw_rect(body_rect, Color("#f8fafc"), true)
	draw_rect(body_rect, Color("#0f172a"), false, 2.0)

	# Visor strip indicating facing direction
	var visor_x: float = 2.0 if motor.facing >= 0.0 else -half_w + 2.0
	var visor_rect: Rect2 = Rect2(Vector2(visor_x, -half_h + 7.0), Vector2(10.0, 7.0))
	draw_rect(visor_rect, Color("#0ea5e9"), true)
	draw_rect(visor_rect, Color("#0c4a6e"), false, 1.0)

	# Belt / core accent
	draw_rect(Rect2(Vector2(-half_w + 4.0, 4.0), Vector2(BODY_WIDTH - 8.0, 4.0)), Color("#334155"), true)

	# Overhead marker chevron to distinguish live player at a glance
	var tri: PackedVector2Array = PackedVector2Array([
		Vector2(-5.0, -half_h - 11.0),
		Vector2(5.0, -half_h - 11.0),
		Vector2(0.0, -half_h - 5.0),
	])
	draw_colored_polygon(tri, Color("#38bdf8"))

	if show_debug_label:
		var font: Font = ThemeDB.fallback_font
		draw_string(font, Vector2(-14.0, -half_h - 16.0), "LIVE", HORIZONTAL_ALIGNMENT_CENTER, 28.0, 10, Color("#38bdf8"))
