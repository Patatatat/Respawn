class_name ExitPortal
extends Area2D
## Level completion portal. Only the live player can complete the level,
## and only when the portal is powered (if requires_power is true).

signal player_entered_unlocked()

@export var requires_power: bool = true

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
	var half_w: float = 28.0
	var half_h: float = 40.0
	var frame_rect: Rect2 = Rect2(Vector2(-half_w, -half_h), Vector2(half_w * 2.0, half_h * 2.0))
	var accent: Color = Color("#10b981") if is_powered else Color("#64748b")

	if is_powered:
		var glow_a: float = 0.25 if reduced_motion else (0.18 + 0.12 * sin(_pulse * 4.5))
		draw_rect(frame_rect.grow(6.0), Color(0.06, 0.73, 0.51, glow_a), true)
		draw_rect(frame_rect, Color(0.06, 0.73, 0.51, 0.42), true)
	else:
		draw_rect(frame_rect, Color(0.09, 0.12, 0.19, 0.85), true)

	draw_rect(frame_rect, accent, false, 3.0)

	# Inner diamond motif
	var r: float = 12.0 if not is_powered else (14.0 if reduced_motion else 13.0 + 2.0 * sin(_pulse * 5.0))
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, -r),
		Vector2(r, 0.0),
		Vector2(0.0, r),
		Vector2(-r, 0.0),
	])
	draw_colored_polygon(pts, Color(accent.r, accent.g, accent.b, 0.85 if is_powered else 0.35))

	var font: Font = ThemeDB.fallback_font
	var text: String = "EXIT OPEN" if is_powered else "LOCKED"
	draw_string(font, Vector2(-36.0, -half_h - 10.0), text, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 10, accent)
