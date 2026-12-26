class_name PressurePlate
extends Area2D
## Activated while at least one valid body in group "switch_activator" (Player or active Echo)
## overlaps the plate. Automatically prunes freed or completed echoes each tick.

signal activated(plate_id: String)
signal deactivated(plate_id: String)
signal state_changed(is_active: bool)

@export var plate_id: String = "plate"
@export var plate_width: float = 72.0
@export var plate_height: float = 12.0
@export var accent_color: Color = Color("#2dd4bf")
@export var label_text: String = "A"

var is_active: bool = false
var _occupants: Array[Node2D] = []


func _ready() -> void:
	collision_layer = 8 # Layer 4: Interactables
	collision_mask = 6  # Layers 2 (Player) | 3 (Echo)
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_sync_shape()
	queue_redraw()


func _sync_shape() -> void:
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		return
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(plate_width, plate_height + 16.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -6.0)


func _on_body_entered(body: Node) -> void:
	if body is Node2D and body.is_in_group("switch_activator"):
		if not _occupants.has(body):
			_occupants.append(body as Node2D)
		_refresh_state()


func _on_body_exited(body: Node) -> void:
	if body is Node2D and _occupants.has(body):
		_occupants.erase(body as Node2D)
		_refresh_state()


func _physics_process(_delta: float) -> void:
	_prune_and_refresh()


func force_refresh() -> void:
	_prune_and_refresh()


func _prune_and_refresh() -> void:
	var valid: Array[Node2D] = []
	for body in _occupants:
		if is_instance_valid(body) and body.is_in_group("switch_activator") and body.visible:
			if body is Player and not (body as Player).is_alive:
				continue
			valid.append(body)
	_occupants = valid
	_refresh_state()


func _refresh_state() -> void:
	var next_active: bool = not _occupants.is_empty()
	if next_active == is_active:
		return
	is_active = next_active
	if is_active:
		activated.emit(plate_id)
	else:
		deactivated.emit(plate_id)
	state_changed.emit(is_active)
	queue_redraw()


func reset_state() -> void:
	_occupants.clear()
	if is_active:
		is_active = false
		deactivated.emit(plate_id)
		state_changed.emit(false)
	queue_redraw()


func get_occupant_count() -> int:
	return _occupants.size()


func _draw() -> void:
	var half_w: float = plate_width * 0.5
	# Base housing recessed into floor
	draw_rect(Rect2(Vector2(-half_w - 4.0, 0.0), Vector2(plate_width + 8.0, 6.0)), Color("#334155"), true)
	draw_rect(Rect2(Vector2(-half_w - 4.0, 0.0), Vector2(plate_width + 8.0, 6.0)), Color("#0f172a"), false, 1.5)

	# Moving top plate (depressed when active)
	var top_y: float = -3.0 if is_active else -9.0
	var top_h: float = 4.0 if is_active else 9.0
	var fill_col: Color = accent_color if is_active else accent_color.darkened(0.55)
	draw_rect(Rect2(Vector2(-half_w, top_y), Vector2(plate_width, top_h)), fill_col, true)
	draw_rect(Rect2(Vector2(-half_w, top_y), Vector2(plate_width, top_h)), accent_color if is_active else Color("#475569"), false, 1.5)

	# Glow strip when active
	if is_active:
		draw_rect(Rect2(Vector2(-half_w + 4.0, top_y - 3.0), Vector2(plate_width - 8.0, 3.0)), Color(accent_color.r, accent_color.g, accent_color.b, 0.45), true)

	# Label badge on base
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(-20.0, 22.0), "PLATE %s" % label_text, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 9, accent_color if is_active else Color("#94a3b8"))
