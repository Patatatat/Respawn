class_name Gate
extends StaticBody2D
## Powered barrier controlled by a PressurePlate or RelaySwitch.
## Disables collision safely when open and clearly telegraphs its state.

signal gate_state_changed(gate_id: String, is_open: bool)

@export var gate_id: String = "gate"
@export var gate_width: float = 24.0
@export var gate_height: float = 200.0
@export var accent_color: Color = Color("#2dd4bf")
@export var label_text: String = "A"

var is_open: bool = false


func _ready() -> void:
	collision_layer = 1 # Layer 1: World
	collision_mask = 0
	_sync_shape()
	queue_redraw()


func _sync_shape() -> void:
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		return
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(gate_width, gate_height)
	cs.shape = rect


func set_open(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs != null:
		cs.set_deferred("disabled", is_open)
	gate_state_changed.emit(gate_id, is_open)
	queue_redraw()


func reset_state() -> void:
	is_open = false
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs != null:
		cs.set_deferred("disabled", false)
	queue_redraw()


func _draw() -> void:
	var half_w: float = gate_width * 0.5
	var half_h: float = gate_height * 0.5
	var rect: Rect2 = Rect2(Vector2(-half_w, -half_h), Vector2(gate_width, gate_height))

	if is_open:
		# Open frame outline so player sees the powered doorway
		draw_rect(rect, Color(accent_color.r, accent_color.g, accent_color.b, 0.08), true)
		draw_dashed_line(Vector2(-half_w, -half_h), Vector2(-half_w, half_h), Color(accent_color.r, accent_color.g, accent_color.b, 0.55), 1.5, 6.0)
		draw_dashed_line(Vector2(half_w, -half_h), Vector2(half_w, half_h), Color(accent_color.r, accent_color.g, accent_color.b, 0.55), 1.5, 6.0)
		# Retracted header cap
		draw_rect(Rect2(Vector2(-half_w - 2.0, -half_h - 2.0), Vector2(gate_width + 4.0, 12.0)), accent_color, true)
	else:
		# Closed solid energy/graybox barrier
		draw_rect(rect, Color("#1e293b"), true)
		draw_rect(rect, accent_color, false, 2.0)
		# Diagonal hazard stripes
		var y: float = -half_h + 10.0
		var stripe_col: Color = Color(accent_color.r, accent_color.g, accent_color.b, 0.35)
		while y < half_h - 6.0:
			draw_line(Vector2(-half_w + 3.0, y), Vector2(half_w - 3.0, y + 10.0), stripe_col, 2.0)
			y += 18.0

	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(-14.0, -half_h - 8.0), label_text, HORIZONTAL_ALIGNMENT_CENTER, 28.0, 11, accent_color)
