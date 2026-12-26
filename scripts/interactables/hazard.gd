class_name Hazard
extends Area2D
## Kills ONLY the live player (layer 2). Echoes are immune so they replay cleanly
## through lethal areas without prematurely interrupting recordings.

@export var hazard_id: String = "hazard_spikes"
@export var hazard_width: float = 56.0
@export var hazard_height: float = 16.0


func _ready() -> void:
	collision_layer = 16 # Layer 5: Hazards
	collision_mask = 2   # Layer 2: Player only
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)
	_sync_shape()
	queue_redraw()


func _sync_shape() -> void:
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		return
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(hazard_width - 4.0, hazard_height + 2.0)
	cs.shape = rect


func _on_body_entered(body: Node) -> void:
	if body is Player and body.is_in_group("live_player"):
		(body as Player).trigger_death(hazard_id)


func _draw() -> void:
	var half_w: float = hazard_width * 0.5
	var half_h: float = hazard_height * 0.5
	var spike_count: int = maxi(2, int(hazard_width / 14.0))
	var step_w: float = hazard_width / float(spike_count)

	# Dark base bar
	draw_rect(Rect2(Vector2(-half_w, half_h - 4.0), Vector2(hazard_width, 4.0)), Color("#7f1d1d"), true)

	# Vivid red/orange spikes
	for i in range(spike_count):
		var x0: float = -half_w + float(i) * step_w
		var x1: float = x0 + step_w
		var xm: float = (x0 + x1) * 0.5
		var pts: PackedVector2Array = PackedVector2Array([
			Vector2(x0, half_h - 2.0),
			Vector2(xm, -half_h),
			Vector2(x1, half_h - 2.0),
		])
		draw_colored_polygon(pts, Color("#ef4444"))
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2]]), Color("#fca5a5"), 1.2)
