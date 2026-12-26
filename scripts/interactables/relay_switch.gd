class_name RelaySwitch
extends Area2D
## Timed interactable console that can be triggered by either the live Player or
## a replaying Echo pressing interact while inside its activation zone.
## Counts down deterministically in integer physics ticks.

signal activated(relay_id: String, actor_name: String)
signal deactivated(relay_id: String)
signal state_changed(is_active: bool)

@export var relay_id: String = "relay_switch"
@export var duration_ticks: int = 600 # 10 seconds at 60 Hz
@export var accent_color: Color = Color("#10b981")

const TEX_IDLE: Texture2D = preload("res://assets/tilesets/relay_console_idle.svg")
const TEX_ACTIVE: Texture2D = preload("res://assets/tilesets/relay_console_active.svg")

var is_active: bool = false
var remaining_ticks: int = 0
var manual_tick: bool = false
var _actors_in_range: Array[Node2D] = []


func _ready() -> void:
	collision_layer = 8 # Layer 4: Interactables
	collision_mask = 6  # Layers 2 (Player) | 3 (Echo)
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _on_body_entered(body: Node) -> void:
	if body is Node2D and body.is_in_group("switch_activator"):
		if not _actors_in_range.has(body):
			_actors_in_range.append(body as Node2D)
		queue_redraw()


func _on_body_exited(body: Node) -> void:
	if body is Node2D and _actors_in_range.has(body):
		_actors_in_range.erase(body as Node2D)
		queue_redraw()


func _physics_process(_delta: float) -> void:
	if manual_tick:
		return
	step_tick()


func step_tick() -> void:
	if not is_active:
		return
	if remaining_ticks > 0:
		remaining_ticks -= 1
	if remaining_ticks <= 0:
		is_active = false
		remaining_ticks = 0
		deactivated.emit(relay_id)
		state_changed.emit(false)
	queue_redraw()


func is_actor_in_range(actor: Node2D) -> bool:
	if not is_instance_valid(actor):
		return false
	if _actors_in_range.has(actor):
		return true
	# Generous horizontal/vertical fallback check for deterministic single-tick interacts
	var delta_pos: Vector2 = actor.global_position - global_position
	return absf(delta_pos.x) <= 44.0 and absf(delta_pos.y) <= 48.0


func try_interact(actor: Node2D) -> bool:
	if not is_instance_valid(actor):
		return false
	if not actor.is_in_group("switch_activator"):
		return false
	if not is_actor_in_range(actor):
		return false

	var was_active: bool = is_active
	is_active = true
	remaining_ticks = duration_ticks
	var actor_tag: String = "LIVE"
	if actor is Echo:
		actor_tag = "E%d" % (actor as Echo).echo_index
	activated.emit(relay_id, actor_tag)
	if not was_active:
		state_changed.emit(true)
	queue_redraw()
	return true


func reset_state() -> void:
	var was_active: bool = is_active
	is_active = false
	remaining_ticks = 0
	_actors_in_range.clear()
	if was_active:
		deactivated.emit(relay_id)
		state_changed.emit(false)
	queue_redraw()


func _has_live_player_nearby() -> bool:
	for a in _actors_in_range:
		if is_instance_valid(a) and a.is_in_group("live_player"):
			return true
	return false


func get_remaining_fraction() -> float:
	if duration_ticks <= 0:
		return 0.0
	return clampf(float(remaining_ticks) / float(duration_ticks), 0.0, 1.0)


func _draw() -> void:
	# Option A1 cel-shaded relay console sprite (grounded at y=+22 matching platform top)
	var tex: Texture2D = TEX_ACTIVE if is_active else TEX_IDLE
	draw_texture_rect(tex, Rect2(Vector2(-24.0, -32.0), Vector2(48.0, 54.0)), false)

	# High-contrast countdown bar & label pill
	var font: Font = ThemeDB.fallback_font
	if is_active:
		var bar_w: float = 48.0
		draw_rect(Rect2(Vector2(-bar_w * 0.5 - 2.0, -54.0), Vector2(bar_w + 4.0, 20.0)), Color(0.06, 0.09, 0.16, 0.92), true)
		var secs: float = float(remaining_ticks) / 60.0
		draw_string(font, Vector2(-bar_w * 0.5, -43.0), "%.1fs" % secs, HORIZONTAL_ALIGNMENT_CENTER, bar_w, 10, accent_color.lightened(0.25))
		draw_rect(Rect2(Vector2(-bar_w * 0.5, -40.0), Vector2(bar_w, 4.0)), Color("#334155"), true)
		draw_rect(Rect2(Vector2(-bar_w * 0.5, -40.0), Vector2(bar_w * get_remaining_fraction(), 4.0)), accent_color, true)
	elif _has_live_player_nearby():
		draw_rect(Rect2(Vector2(-32.0, -50.0), Vector2(64.0, 15.0)), Color(0.06, 0.09, 0.16, 0.92), true)
		draw_string(font, Vector2(-32.0, -39.0), "[E] RELAY", HORIZONTAL_ALIGNMENT_CENTER, 64.0, 10, Color("#fde047"))
	else:
		draw_rect(Rect2(Vector2(-24.0, -49.0), Vector2(48.0, 14.0)), Color(0.06, 0.09, 0.16, 0.86), true)
		draw_string(font, Vector2(-24.0, -39.0), "RELAY", HORIZONTAL_ALIGNMENT_CENTER, 48.0, 9, Color("#e2e8f0"))
