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
		# Open laser frame guide
		draw_rect(rect, Color(accent_color.r, accent_color.g, accent_color.b, 0.10), true)
		draw_dashed_line(Vector2(-half_w + 3.0, -half_h + 12.0), Vector2(-half_w + 3.0, half_h - 8.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.55), 1.8, 6.0)
		draw_dashed_line(Vector2(half_w - 3.0, -half_h + 12.0), Vector2(half_w - 3.0, half_h - 8.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.55), 1.8, 6.0)
	else:
		# Closed cel-shaded energy barrier with dual beam cores
		draw_rect(rect, Color(accent_color.r, accent_color.g, accent_color.b, 0.24), true)
		draw_rect(Rect2(Vector2(-half_w + 4.0, -half_h + 10.0), Vector2(5.0, gate_height - 18.0)), accent_color, true)
		draw_rect(Rect2(Vector2(half_w - 9.0, -half_h + 10.0), Vector2(5.0, gate_height - 18.0)), accent_color, true)
		draw_rect(Rect2(Vector2(-half_w + 5.5, -half_h + 10.0), Vector2(2.0, gate_height - 18.0)), Color(1.0, 1.0, 1.0, 0.72), true)
		draw_rect(Rect2(Vector2(half_w - 7.5, -half_h + 10.0), Vector2(2.0, gate_height - 18.0)), Color(1.0, 1.0, 1.0, 0.72), true)
		# Horizontal energy lock rungs
		var y: float = -half_h + 26.0
		while y < half_h - 16.0:
			draw_line(Vector2(-half_w + 3.0, y), Vector2(half_w - 3.0, y), Color(accent_color.r, accent_color.g, accent_color.b, 0.85), 2.0)
			y += 26.0
		draw_rect(rect, Color("#0f172a"), false, 2.0)

	# Heavy emitter header & footer housings
	var header: Rect2 = Rect2(Vector2(-half_w - 4.0, -half_h - 2.0), Vector2(gate_width + 8.0, 14.0))
	var footer: Rect2 = Rect2(Vector2(-half_w - 4.0, half_h - 10.0), Vector2(gate_width + 8.0, 10.0))
	draw_rect(header, Color("#1e293b"), true)
	draw_rect(header, Color("#0f172a"), false, 2.2)
	draw_rect(Rect2(Vector2(-half_w, -half_h + 7.0), Vector2(gate_width, 3.0)), accent_color, true)
	draw_rect(footer, Color("#334155"), true)
	draw_rect(footer, Color("#0f172a"), false, 2.2)

	# High-contrast label badge
	var font: Font = ThemeDB.fallback_font
	draw_rect(Rect2(Vector2(-12.0, -half_h - 20.0), Vector2(24.0, 15.0)), Color(0.06, 0.09, 0.16, 0.92), true)
	draw_rect(Rect2(Vector2(-12.0, -half_h - 20.0), Vector2(24.0, 15.0)), accent_color, false, 1.5)
	draw_string(font, Vector2(-12.0, -half_h - 9.0), label_text, HORIZONTAL_ALIGNMENT_CENTER, 24.0, 10, accent_color.lightened(0.28))
