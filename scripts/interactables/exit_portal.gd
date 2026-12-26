class_name ExitPortal
extends Area2D
## Level completion portal. Only the live player can complete the level,
## and only when the portal is powered (if requires_power is true).

signal player_entered_unlocked()

@export var requires_power: bool = true

const TEX_LOCKED: Texture2D = preload("res://assets/tilesets/exit_portal_locked.svg")
const TEX_OPEN: Texture2D = preload("res://assets/tilesets/exit_portal_open.svg")

var is_powered: bool = false
var reduced_motion: bool = false
var _pulse: float = 0.0
var _player_inside: bool = false


func _ready() -> void:
	collision_layer = 8 # Layer 4: Interactables
	collision_mask = 2  # Layer 2: Player only
	monitoring = true
	monitorable = false
	is_powered = not requires_power
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _process(delta: float) -> void:
	if not reduced_motion:
		_pulse += delta
	queue_redraw()


func set_powered(powered: bool) -> void:
	var next_val: bool = powered if requires_power else true
	if next_val == is_powered:
		return
	is_powered = next_val
	queue_redraw()
	if is_powered and _player_inside:
		player_entered_unlocked.emit()


func reset_state() -> void:
	is_powered = not requires_power
	_player_inside = false
	queue_redraw()


func _on_body_entered(body: Node) -> void:
	if body is Player and body.is_in_group("live_player"):
		_player_inside = true
		if is_powered and (body as Player).is_alive:
			player_entered_unlocked.emit()


func _on_body_exited(body: Node) -> void:
	if body is Player and body.is_in_group("live_player"):
		_player_inside = false


func _draw() -> void:
	var half_h: float = 40.0
	var accent: Color = Color("#34d399") if is_powered else Color("#cbd5e1")
	var tex: Texture2D = TEX_OPEN if is_powered else TEX_LOCKED

	if is_powered:
		var glow_a: float = 0.28 if reduced_motion else (0.20 + 0.12 * sin(_pulse * 4.5))
		draw_rect(Rect2(Vector2(-36.0, -48.0), Vector2(72.0, 90.0)), Color(0.06, 0.73, 0.51, glow_a), true)

	# Option A1 cel-shaded calibration doorway arch & portal
	draw_texture_rect(tex, Rect2(Vector2(-32.0, -44.0), Vector2(64.0, 84.0)), false)

	var font: Font = ThemeDB.fallback_font
	var text: String = "EXIT OPEN" if is_powered else "LOCKED"
	draw_rect(Rect2(Vector2(-36.0, -half_h - 23.0), Vector2(72.0, 16.0)), Color(0.06, 0.09, 0.16, 0.92), true)
	draw_rect(Rect2(Vector2(-36.0, -half_h - 23.0), Vector2(72.0, 16.0)), Color("#10b981") if is_powered else Color("#475569"), false, 1.5)
	draw_string(font, Vector2(-36.0, -half_h - 11.0), text, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 10, accent)
