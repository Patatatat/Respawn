class_name Hazard
extends Area2D
## Kills ONLY the live player (layer 2). Echoes are immune so they replay cleanly
## through lethal areas without prematurely interrupting recordings.

@export var hazard_id: String = "hazard_spikes"
@export var hazard_width: float = 56.0
@export var hazard_height: float = 16.0

const TEX_SPIKES: Texture2D = preload("res://assets/tilesets/hazard_plasma_spikes.svg")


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
	# Subtle heat glow rim behind spikes
	draw_rect(Rect2(Vector2(-half_w + 2.0, half_h - 5.0), Vector2(hazard_width - 4.0, 5.0)), Color(0.94, 0.27, 0.27, 0.42), true)
	# Option A1 cel-shaded plasma spike strip
	draw_texture_rect(TEX_SPIKES, Rect2(Vector2(-half_w, -half_h - 2.0), Vector2(hazard_width, hazard_height + 4.0)), false)
