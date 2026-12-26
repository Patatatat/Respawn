class_name Echo
extends CharacterBody2D
## Replays a recorded RunRecording using the shared deterministic CharacterMotor.
## Collides only with World (layer 1), passes through live player and other echoes,
## and never records new echoes (no recursive spawning).

signal interact_requested(actor: Node2D)
signal echo_desynced(echo_index: int, drift_px: float)
signal echo_completed(echo_index: int)

const BODY_WIDTH: float = 28.0
const BODY_HEIGHT: float = 44.0

const TEX_IDLE: Texture2D = preload("res://assets/sprites/echo_idle.svg")
const TEX_RUN_1: Texture2D = preload("res://assets/sprites/echo_run_1.svg")
const TEX_RUN_2: Texture2D = preload("res://assets/sprites/echo_run_2.svg")
const TEX_JUMP: Texture2D = preload("res://assets/sprites/echo_jump.svg")

const SLOT_COLORS: Array[Color] = [
	Color("#0d9488"), # E1 — High-contrast Teal on ceramic lab
	Color("#7c3aed"), # E2 — High-contrast Violet on ceramic lab
	Color("#d97706"), # E3 — High-contrast Amber on ceramic lab
]

var echo_index: int = 1
var slot_color: Color = SLOT_COLORS[0]
var motor: CharacterMotor = CharacterMotor.new()
var playback: EchoPlayback = EchoPlayback.new()
var manual_step: bool = false
var show_debug_label: bool = false
var reduced_motion: bool = false

var _is_fading: bool = false
var _fade_alpha: float = 1.0
var _pulse_time: float = 0.0
var _anim_time: float = 0.0
var _completion_emitted: bool = false


func _ready() -> void:
	collision_layer = 4 # Layer 3: Echo
	collision_mask = 1  # Layer 1: World only
	add_to_group("echo_actor")
	add_to_group("switch_activator")
	queue_redraw()


func setup(p_echo_index: int, recording: RunRecording) -> void:
	echo_index = maxi(1, p_echo_index)
	slot_color = SLOT_COLORS[(echo_index - 1) % SLOT_COLORS.size()]
	playback.load_recording(recording)
	motor.reset()
	_is_fading = false
	_fade_alpha = 1.0
	_completion_emitted = false
	if recording != null:
		global_position = recording.spawn_position
	velocity = Vector2.ZERO
	if not is_in_group("switch_activator"):
		add_to_group("switch_activator")
	visible = true
	queue_redraw()


func reset_playback() -> void:
	if playback.recording == null:
		return
	playback.reset()
	motor.reset()
	global_position = playback.recording.spawn_position
	velocity = Vector2.ZERO
	_is_fading = false
	_fade_alpha = 1.0
	_completion_emitted = false
	visible = true
	if not is_in_group("switch_activator"):
		add_to_group("switch_activator")
	queue_redraw()


func _process(delta: float) -> void:
	if not reduced_motion:
		_pulse_time += delta
		if is_on_floor() and absf(velocity.x) > 12.0:
			_anim_time += delta
		else:
			_anim_time = 0.0
	if _is_fading:
		if reduced_motion:
			_fade_alpha = 0.0
			visible = false
		else:
			_fade_alpha = maxf(0.0, _fade_alpha - delta * 2.5)
			if _fade_alpha <= 0.01:
				visible = false
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if manual_step:
		return
	step_tick()


func step_tick() -> Dictionary:
	if playback.is_finished:
		return {
			"active": false,
			"completed": false,
			"drift_px": playback.last_drift_px,
			"desynced": playback.is_desynced,
			"progress": 1.0,
		}

	var result: Dictionary = playback.step(global_position)
	var frame: InputFrame = result.get("frame") as InputFrame

	if bool(result.get("just_desynced", false)):
		echo_desynced.emit(echo_index, float(result.get("drift_px", 0.0)))

	if frame != null:
		motor.step_physics(self, frame.move_x, frame.jump_pressed, frame.jump_held)
		if frame.interact_pressed:
			interact_requested.emit(self)

	if bool(result.get("completed", false)) and not _completion_emitted:
		_completion_emitted = true
		_on_playback_finished()

	queue_redraw()
	return result


func _on_playback_finished() -> void:
	# Remove from switch_activator so completed echoes never hold plates indefinitely
	if is_in_group("switch_activator"):
		remove_from_group("switch_activator")
	velocity = Vector2.ZERO
	_is_fading = true
	if reduced_motion:
		_fade_alpha = 0.0
		visible = false
	echo_completed.emit(echo_index)


func get_status_string() -> String:
	if playback.is_finished:
		return "DONE"
	if playback.is_desynced:
		return "DESYNC"
	if playback.is_playing:
		return "REPLAYING"
	return "IDLE"


func get_debug_info() -> Dictionary:
	return {
		"index": echo_index,
		"status": get_status_string(),
		"tick": playback.current_tick,
		"total_ticks": playback.recording.get_total_ticks() if playback.recording != null else 0,
		"progress": playback.get_progress(),
		"drift_px": playback.last_drift_px,
		"max_drift_px": playback.max_drift_px,
		"desynced": playback.is_desynced,
		"position": global_position,
	}


func _draw_dashed_rect(rect: Rect2, color: Color, width: float = 2.0, dash: float = 5.0) -> void:
	var tl: Vector2 = rect.position
	var tr: Vector2 = Vector2(rect.end.x, rect.position.y)
	var br: Vector2 = rect.end
	var bl: Vector2 = Vector2(rect.position.x, rect.end.y)
	draw_dashed_line(tl, tr, color, width, dash)
	draw_dashed_line(tr, br, color, width, dash)
	draw_dashed_line(br, bl, color, width, dash)
	draw_dashed_line(bl, tl, color, width, dash)


func _draw() -> void:
	if _fade_alpha <= 0.01:
		return

	var half_w: float = BODY_WIDTH * 0.5
	var half_h: float = BODY_HEIGHT * 0.5
	var body_rect: Rect2 = Rect2(Vector2(-half_w - 2.0, -half_h - 3.0), Vector2(BODY_WIDTH + 4.0, BODY_HEIGHT + 4.0))

	var pulse: float = 0.0 if reduced_motion else (0.08 * sin(_pulse_time * 6.0))
	var tint: Color = Color("#f59e0b") if playback.is_desynced else slot_color
	var sprite_col: Color = Color(tint.r, tint.g, tint.b, clampf((0.72 + pulse) * _fade_alpha, 0.0, 1.0))
	var border_col: Color = Color(tint.r, tint.g, tint.b, 0.85 * _fade_alpha)

	# Soft holographic ground projection ring
	if is_on_floor():
		draw_rect(Rect2(Vector2(-16.0, half_h - 2.0), Vector2(32.0, 4.0)), Color(tint.r, tint.g, tint.b, 0.42 * _fade_alpha), true)

	# Pick matching Option A1 echo silhouette pose
	var tex: Texture2D = TEX_IDLE
	if not is_on_floor():
		tex = TEX_JUMP
	elif absf(velocity.x) > 12.0 and not reduced_motion:
		tex = TEX_RUN_1 if (int(_anim_time / 0.13) % 2 == 0) else TEX_RUN_2

	# Subtle dashed hologram perimeter
	_draw_dashed_rect(body_rect, Color(tint.r, tint.g, tint.b, 0.50 * _fade_alpha), 1.5, 5.0)

	# Draw translucent tinted holographic silhouette sprite
	var flip_x: float = -1.0 if motor.facing < 0.0 else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(flip_x, 1.0))
	draw_texture_rect(tex, Rect2(Vector2(-19.0, -28.0), Vector2(38.0, 50.0)), false, sprite_col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Overhead replay progress bar with dark high-contrast pill backing
	var bar_w: float = 32.0
	var bar_h: float = 5.0
	var bar_pos: Vector2 = Vector2(-bar_w * 0.5, -half_h - 14.0)
	draw_rect(Rect2(bar_pos - Vector2(2.0, 2.0), Vector2(bar_w + 4.0, bar_h + 4.0)), Color(0.06, 0.09, 0.16, 0.88 * _fade_alpha), true)
	var rem_frac: float = clampf(1.0 - playback.get_progress(), 0.0, 1.0)
	draw_rect(Rect2(bar_pos, Vector2(bar_w * rem_frac, bar_h)), border_col, true)

	# Slot label pill (E1, E2, E3) with crisp contrast over bright ceramic walls
	var font: Font = ThemeDB.fallback_font
	var tag: String = "E%d" % echo_index
	if playback.is_desynced:
		tag = "E%d!" % echo_index
	var bright_tag: Color = Color("#fde047") if playback.is_desynced else tint.lightened(0.32)
	bright_tag.a = 0.98 * _fade_alpha
	draw_rect(Rect2(Vector2(-16.0, -half_h - 32.0), Vector2(32.0, 14.0)), Color(0.06, 0.09, 0.16, 0.88 * _fade_alpha), true)
	draw_string(font, Vector2(-16.0, -half_h - 21.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 32.0, 10, bright_tag)

	if show_debug_label:
		var drift_text: String = "%.0fpx" % playback.last_drift_px
		draw_rect(Rect2(Vector2(-22.0, half_h + 4.0), Vector2(44.0, 13.0)), Color(0.06, 0.09, 0.16, 0.86 * _fade_alpha), true)
		draw_string(font, Vector2(-22.0, half_h + 14.0), drift_text, HORIZONTAL_ALIGNMENT_CENTER, 44.0, 9, bright_tag)
