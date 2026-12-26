extends Node2D
## Draws the clean graybox chamber architecture, subtle spatial grid, spawn pad,
## and live signal conduit lines connecting switches to gates and the exit portal.

var gate_a_powered: bool = false
var gate_b_powered: bool = false
var exit_powered: bool = false


func set_wire_states(p_gate_a: bool, p_gate_b: bool, p_exit: bool) -> void:
	if gate_a_powered == p_gate_a and gate_b_powered == p_gate_b and exit_powered == p_exit:
		return
	gate_a_powered = p_gate_a
	gate_b_powered = p_gate_b
	exit_powered = p_exit
	queue_redraw()


func _draw() -> void:
	# Background chamber fill
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#0f172a"), true)

	# Subtle graybox grid (40px cells)
	var grid_col: Color = Color("#1e293b")
	var x: float = 40.0
	while x < 1240.0:
		draw_line(Vector2(x, 40.0), Vector2(x, 620.0), grid_col, 1.0)
		x += 40.0
	var y: float = 40.0
	while y < 620.0:
		draw_line(Vector2(40.0, y), Vector2(1240.0, y), grid_col, 1.0)
		y += 40.0

	# Chamber zone subtle labels
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(64, 88), "CHAMBER 01 // ECHO CALIBRATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#475569"))
	draw_string(font, Vector2(64, 108), "PLACEHOLDER GRAYBOX GEOMETRY (PLANVISUAL SELECTION PENDING)", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#334155"))

	# Live signal conduit wires (behind actors)
	_draw_wire(PackedVector2Array([
		Vector2(280, 624),
		Vector2(280, 646),
		Vector2(612, 646),
		Vector2(612, 620),
	]), gate_a_powered, Color("#2dd4bf"))

	_draw_wire(PackedVector2Array([
		Vector2(760, 624),
		Vector2(760, 658),
		Vector2(972, 658),
		Vector2(972, 620),
	]), gate_b_powered, Color("#a78bfa"))

	_draw_wire(PackedVector2Array([
		Vector2(760, 518),
		Vector2(760, 448),
		Vector2(1140, 448),
		Vector2(1140, 540),
	]), exit_powered, Color("#10b981"))

	# Solid architectural blocks (matching StaticBody2D colliders)
	var solid_blocks: Array[Rect2] = [
		Rect2(0, 620, 1280, 100),   # Floor
		Rect2(0, 0, 1280, 40),      # Ceiling
		Rect2(0, 0, 40, 720),       # Left Wall
		Rect2(1240, 0, 40, 720),    # Right Wall
		Rect2(470, 550, 90, 20),    # StepPlatform
		Rect2(600, 40, 24, 320),    # WallAboveGateA
		Rect2(700, 540, 140, 18),   # MidPlatform
		Rect2(960, 40, 24, 380),    # WallAboveGateB
	]
	for block in solid_blocks:
		draw_rect(block, Color("#1e293b"), true)
		draw_rect(block, Color("#475569"), false, 2.0)

	# Floor top edge trim for high figure-ground readability
	draw_line(Vector2(40, 620), Vector2(1240, 620), Color("#64748b"), 2.0)
	draw_line(Vector2(470, 550), Vector2(560, 550), Color("#94a3b8"), 2.0)
	draw_line(Vector2(700, 540), Vector2(840, 540), Color("#94a3b8"), 2.0)

	# Spawn pad marker
	draw_rect(Rect2(Vector2(86, 616), Vector2(48, 6)), Color("#38bdf8"), true)
	draw_string(font, Vector2(82, 638), "SPAWN", HORIZONTAL_ALIGNMENT_CENTER, 56.0, 9, Color("#38bdf8"))


func _draw_wire(points: PackedVector2Array, powered: bool, active_col: Color) -> void:
	var base_col: Color = Color("#334155")
	draw_polyline(points, base_col, 4.0)
	if powered:
		draw_polyline(points, Color(active_col.r, active_col.g, active_col.b, 0.95), 2.5)
	else:
		draw_polyline(points, Color("#475569"), 1.5)
