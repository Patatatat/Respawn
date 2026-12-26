extends Node2D
## Renders the Option A1 Bright Sci-Fi Calibration Facility chamber backdrop:
## tiled off-white ceramic panels, recessed ceiling lights, cobalt signal conduits,
## beveled concrete/steel walls with amber caution stripes, and spawn pad.
## (Filename retained for scene compatibility; zero physics impact.)

const TEX_CERAMIC_TILE: Texture2D = preload("res://assets/tilesets/ceramic_wall_tile.svg")
const TEX_PLATFORM_BEAM: Texture2D = preload("res://assets/tilesets/platform_beam.svg")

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
	# Bright ceramic calibration facility interior fill
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#e2e8f0"), true)

	# Seamless modular ceramic wall panels (64x64 grid across interior)
	var x: float = 40.0
	while x < 1240.0:
		var y: float = 40.0
		while y < 620.0:
			draw_texture_rect(TEX_CERAMIC_TILE, Rect2(Vector2(x, y), Vector2(64.0, 64.0)), false)
			y += 64.0
		x += 64.0

	# Subtle recessed architectural dado rail across lower chamber wall
	draw_rect(Rect2(Vector2(40.0, 468.0), Vector2(1200.0, 152.0)), Color("#dbe4ee"), true)
	draw_line(Vector2(40.0, 468.0), Vector2(1240.0, 468.0), Color("#94a3b8"), 2.0)
	draw_line(Vector2(40.0, 470.0), Vector2(1240.0, 470.0), Color("#f8fafc"), 1.5)

	# Recessed ceiling fluorescent light fixtures
	var light_xs: Array[float] = [180.0, 420.0, 740.0, 1060.0]
	for lx in light_xs:
		draw_rect(Rect2(Vector2(lx, 40.0), Vector2(120.0, 10.0)), Color("#94a3b8"), true)
		draw_rect(Rect2(Vector2(lx + 4.0, 42.0), Vector2(112.0, 6.0)), Color("#f8fafc"), true)
		draw_rect(Rect2(Vector2(lx + 10.0, 50.0), Vector2(100.0, 18.0)), Color(1.0, 1.0, 1.0, 0.22), true)

	# Clean industrial chamber stencil header
	var font: Font = ThemeDB.fallback_font
	draw_rect(Rect2(Vector2(58.0, 102.0), Vector2(6.0, 26.0)), Color("#0284c7"), true)
	draw_string(font, Vector2(72.0, 118.0), "CHAMBER 01 // ECHO CALIBRATION LAB", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#1e293b"))
	draw_string(font, Vector2(72.0, 132.0), "SECTOR A · CO-OP REPLAY TEST RIG", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#475569"))

	# Recessed cobalt signal conduit channels (behind walls/actors)
	_draw_wire(PackedVector2Array([
		Vector2(280, 624),
		Vector2(280, 646),
		Vector2(612, 646),
		Vector2(612, 620),
	]), gate_a_powered, Color("#14b8a6"))

	_draw_wire(PackedVector2Array([
		Vector2(760, 624),
		Vector2(760, 658),
		Vector2(972, 658),
		Vector2(972, 620),
	]), gate_b_powered, Color("#8b5cf6"))

	_draw_wire(PackedVector2Array([
		Vector2(760, 518),
		Vector2(760, 448),
		Vector2(1140, 448),
		Vector2(1140, 540),
	]), exit_powered, Color("#10b981"))

	# Solid architectural blocks (matching StaticBody2D colliders strictly)
	var wall_blocks: Array[Rect2] = [
		Rect2(0, 620, 1280, 100),   # Floor
		Rect2(0, 0, 1280, 40),      # Ceiling
		Rect2(0, 0, 40, 720),       # Left Wall
		Rect2(1240, 0, 40, 720),    # Right Wall
		Rect2(600, 40, 24, 320),    # WallAboveGateA
		Rect2(960, 40, 24, 380),    # WallAboveGateB
	]
	for block in wall_blocks:
		draw_rect(block, Color("#cbd5e1"), true)
		# Inner crisp bevel highlight
		draw_rect(Rect2(block.position + Vector2(2.0, 2.0), Vector2(maxf(0.0, block.size.x - 4.0), 6.0)), Color("#f1f5f9"), true)
		draw_rect(block, Color("#0f172a"), false, 2.5)

	# Caution stripe trim along floor lip & divider pillar bases
	_draw_caution_strip(Rect2(Vector2(40.0, 620.0), Vector2(1200.0, 10.0)))
	_draw_caution_strip(Rect2(Vector2(600.0, 350.0), Vector2(24.0, 10.0)))
	_draw_caution_strip(Rect2(Vector2(960.0, 410.0), Vector2(24.0, 10.0)))

	# Floating platform beams (exact collider bounds)
	draw_texture_rect(TEX_PLATFORM_BEAM, Rect2(470.0, 550.0, 90.0, 20.0), false)
	draw_texture_rect(TEX_PLATFORM_BEAM, Rect2(700.0, 540.0, 140.0, 18.0), false)

	# Cobalt calibration spawn pad marker
	draw_rect(Rect2(Vector2(82.0, 616.0), Vector2(56.0, 6.0)), Color("#0f172a"), true)
	draw_rect(Rect2(Vector2(86.0, 617.0), Vector2(48.0, 4.0)), Color("#0284c7"), true)
	draw_rect(Rect2(Vector2(82.0, 634.0), Vector2(56.0, 14.0)), Color(0.06, 0.09, 0.16, 0.90), true)
	draw_string(font, Vector2(82.0, 644.0), "SPAWN", HORIZONTAL_ALIGNMENT_CENTER, 56.0, 9, Color("#38bdf8"))


func _draw_caution_strip(rect: Rect2) -> void:
	draw_rect(rect, Color("#1e293b"), true)
	var sx: float = rect.position.x
	var step: float = 16.0
	while sx < rect.end.x:
		var w: float = minf(8.0, rect.end.x - sx)
		var pts: PackedVector2Array = PackedVector2Array([
			Vector2(sx, rect.end.y),
			Vector2(minf(sx + 6.0, rect.end.x), rect.position.y),
			Vector2(minf(sx + 6.0 + w, rect.end.x), rect.position.y),
			Vector2(minf(sx + w, rect.end.x), rect.end.y),
		])
		draw_colored_polygon(pts, Color("#f59e0b"))
		sx += step
	draw_rect(rect, Color("#0f172a"), false, 1.8)


func _draw_wire(points: PackedVector2Array, powered: bool, active_col: Color) -> void:
	draw_polyline(points, Color("#0f172a"), 8.0)
	if powered:
		draw_polyline(points, active_col, 4.5)
		draw_polyline(points, Color(1.0, 1.0, 1.0, 0.72), 1.5)
	else:
		draw_polyline(points, Color("#94a3b8"), 4.0)
		draw_polyline(points, Color("#cbd5e1"), 1.5)
