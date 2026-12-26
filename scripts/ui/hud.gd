class_name GameHUD
extends CanvasLayer
## Accessible HUD displaying REC status, echo slots, objective states,
## dismissible tutorial prompt, event toast banner, and F3 debug telemetry.

var show_debug: bool = false
var show_tutorial: bool = true
var reduced_motion: bool = false

const ICON_REC: Texture2D = preload("res://assets/ui/icon_rec.svg")
const ICON_PLATE: Texture2D = preload("res://assets/ui/icon_plate.svg")
const ICON_RELAY: Texture2D = preload("res://assets/ui/icon_relay.svg")
const ICON_EXIT: Texture2D = preload("res://assets/ui/icon_exit.svg")

var _toast_timer: float = 0.0
var _rec_pulse: float = 0.0

var _rec_label: Label
var _attempt_label: Label
var _obj_label: Label
var _echo_labels: Array[Label] = []
var _toast_panel: PanelContainer
var _toast_label: Label
var _tutorial_panel: PanelContainer
var _debug_panel: PanelContainer
var _debug_label: Label


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _make_box(bg: Color, border: Color, radius: int = 6) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(8)
	return s


func _build_ui() -> void:
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Top-left status bar (REC + Attempt + Echo slots)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.position = Vector2(16, 48)
	top_bar.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.16, 0.94), Color("#0284c7")))
	root.add_child(top_bar)

	var top_h: HBoxContainer = HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	top_bar.add_child(top_h)

	top_h.add_child(_make_icon(ICON_REC))

	_rec_label = Label.new()
	_rec_label.text = "REC 00.0s"
	_rec_label.add_theme_color_override("font_color", Color("#f87171"))
	_rec_label.add_theme_font_size_override("font_size", 14)
	top_h.add_child(_rec_label)

	_attempt_label = Label.new()
	_attempt_label.text = "ATTEMPT 1"
	_attempt_label.add_theme_color_override("font_color", Color("#f1f5f9"))
	_attempt_label.add_theme_font_size_override("font_size", 14)
	top_h.add_child(_attempt_label)

	for i in range(3):
		var el: Label = Label.new()
		el.text = "E%d: EMPTY" % (i + 1)
		el.add_theme_color_override("font_color", Color("#94a3b8"))
		el.add_theme_font_size_override("font_size", 13)
		top_h.add_child(el)
		_echo_labels.append(el)

	# Top-right Objective tracker + icons
	var obj_panel: PanelContainer = PanelContainer.new()
	obj_panel.position = Vector2(790, 48)
	obj_panel.custom_minimum_size = Vector2(474, 0)
	obj_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.16, 0.94), Color("#0f172a")))
	root.add_child(obj_panel)

	var obj_h: HBoxContainer = HBoxContainer.new()
	obj_h.alignment = BoxContainer.ALIGNMENT_CENTER
	obj_h.add_theme_constant_override("separation", 8)
	obj_panel.add_child(obj_h)

	obj_h.add_child(_make_icon(ICON_PLATE))
	obj_h.add_child(_make_icon(ICON_RELAY))

	_obj_label = Label.new()
	_obj_label.text = "Gate A: CLOSED  |  Gate B: CLOSED  |  Exit: LOCKED"
	_obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_obj_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_obj_label.add_theme_font_size_override("font_size", 13)
	obj_h.add_child(_obj_label)

	obj_h.add_child(_make_icon(ICON_EXIT))

	# Bottom control legend
	var controls_panel: PanelContainer = PanelContainer.new()
	controls_panel.position = Vector2(16, 676)
	controls_panel.custom_minimum_size = Vector2(1248, 0)
	controls_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.16, 0.94), Color("#1e293b"), 4))
	root.add_child(controls_panel)

	var controls_label: Label = Label.new()
	controls_label.text = "A/D or ←/→ Move   |   Space/W/↑ Jump   |   E/F Interact   |   K Sacrifice (Record Echo)   |   R Restart Attempt   |   C Clear Echoes   |   H Tutorial   |   F3 Debug   |   Esc Pause"
	controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	controls_label.add_theme_font_size_override("font_size", 12)
	controls_panel.add_child(controls_label)

	# Dismissible tutorial card
	_tutorial_panel = PanelContainer.new()
	_tutorial_panel.position = Vector2(16, 98)
	_tutorial_panel.custom_minimum_size = Vector2(370, 0)
	_tutorial_panel.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.10, 0.18, 0.94), Color("#38bdf8")))
	root.add_child(_tutorial_panel)

	var tut_v: VBoxContainer = VBoxContainer.new()
	tut_v.add_theme_constant_override("separation", 4)
	_tutorial_panel.add_child(tut_v)

	var tut_title: Label = Label.new()
	tut_title.text = "HOW ECHOES WORK  [Press H to hide]"
	tut_title.add_theme_color_override("font_color", Color("#38bdf8"))
	tut_title.add_theme_font_size_override("font_size", 13)
	tut_v.add_child(tut_title)

	var tut_body: Label = Label.new()
	tut_body.text = "1. Stand on Plate A, then press K (or hit spikes) to record Echo E1.\n2. With E1 holding Gate A open, cross to Plate B and record Echo E2.\n3. Jump onto the center platform, press E on the Relay (10s power), and escape through the Exit!"
	tut_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tut_body.add_theme_color_override("font_color", Color("#f1f5f9"))
	tut_body.add_theme_font_size_override("font_size", 12)
	tut_v.add_child(tut_body)

	# Event toast banner (top-center)
	_toast_panel = PanelContainer.new()
	_toast_panel.position = Vector2(400, 98)
	_toast_panel.custom_minimum_size = Vector2(480, 0)
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.16, 0.94), Color("#2dd4bf")))
	root.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_color_override("font_color", Color("#f8fafc"))
	_toast_label.add_theme_font_size_override("font_size", 13)
	_toast_panel.add_child(_toast_label)

	# F3 Debug telemetry panel
	_debug_panel = PanelContainer.new()
	_debug_panel.position = Vector2(936, 98)
	_debug_panel.custom_minimum_size = Vector2(328, 0)
	_debug_panel.visible = false
	_debug_panel.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.05, 0.10, 0.92), Color("#fbbf24")))
	root.add_child(_debug_panel)

	_debug_label = Label.new()
	_debug_label.add_theme_color_override("font_color", Color("#fde68a"))
	_debug_label.add_theme_font_size_override("font_size", 11)
	_debug_panel.add_child(_debug_label)


func _process(delta: float) -> void:
	if not reduced_motion:
		_rec_pulse += delta
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func show_toast(message: String, tone: String = "info") -> void:
	_toast_label.text = message
	var border_col: Color = Color("#2dd4bf")
	if tone == "warn":
		border_col = Color("#f59e0b")
	elif tone == "success":
		border_col = Color("#10b981")
	_toast_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.16, 0.95), border_col))
	_toast_panel.visible = true
	_toast_timer = 3.2


func _make_icon(tex: Texture2D) -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(18, 18)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return tr


func set_tutorial_visible(value: bool) -> void:
	show_tutorial = value
	if _tutorial_panel != null:
		_tutorial_panel.visible = value


func set_debug_visible(value: bool) -> void:
	show_debug = value
	if _debug_panel != null:
		_debug_panel.visible = value


func update_from_snapshot(snap: Dictionary) -> void:
	if _rec_label == null:
		return

	var tick: int = int(snap.get("room_tick", 0))
	var secs: float = float(tick) / 60.0
	var dot: String = "●" if (reduced_motion or int(_rec_pulse * 2.0) % 2 == 0) else "○"
	_rec_label.text = "%s REC %04.1fs" % [dot, secs]

	_attempt_label.text = "ATTEMPT %d" % int(snap.get("attempt", 1))

	var gate_a: String = "OPEN" if bool(snap.get("gate_a_open", false)) else "CLOSED"
	var gate_b: String = "OPEN" if bool(snap.get("gate_b_open", false)) else "CLOSED"
	var exit_str: String = "OPEN (%.1fs)" % (float(int(snap.get("relay_remaining_ticks", 0))) / 60.0) if bool(snap.get("exit_powered", false)) else "LOCKED"
	_obj_label.text = "Gate A: %s  |  Gate B: %s  |  Exit: %s" % [gate_a, gate_b, exit_str]

	var echoes: Array = snap.get("echoes", [])
	for i in range(_echo_labels.size()):
		var lbl: Label = _echo_labels[i]
		if i < echoes.size():
			var info: Dictionary = echoes[i]
			var status: String = String(info.get("status", "IDLE"))
			var pct: int = int(round(float(info.get("progress", 0.0)) * 100.0))
			lbl.text = "E%d: %s %d%%" % [i + 1, status, pct]
			if status == "DESYNC":
				lbl.add_theme_color_override("font_color", Color("#fbbf24"))
			elif status == "DONE":
				lbl.add_theme_color_override("font_color", Color("#94a3b8"))
			else:
				lbl.add_theme_color_override("font_color", Echo.SLOT_COLORS[i % Echo.SLOT_COLORS.size()].lightened(0.32))
		else:
			lbl.text = "E%d: EMPTY" % (i + 1)
			lbl.add_theme_color_override("font_color", Color("#94a3b8"))

	if show_debug and _debug_label != null:
		var p_pos: Vector2 = snap.get("player_pos", Vector2.ZERO)
		var p_vel: Vector2 = snap.get("player_vel", Vector2.ZERO)
		var lines: PackedStringArray = PackedStringArray([
			"DEBUG TELEMETRY (F3)",
			"Tick: %d  |  RecTicks: %d" % [tick, int(snap.get("recording_ticks", 0))],
			"Player Pos: (%.1f, %.1f)" % [p_pos.x, p_pos.y],
			"Player Vel: (%.1f, %.1f)" % [p_vel.x, p_vel.y],
			"Plates: A=%s  B=%s  Relay=%s" % [
				str(bool(snap.get("plate_alpha", false))),
				str(bool(snap.get("plate_beta", false))),
				str(bool(snap.get("relay_active", false))),
			],
		])
		for info in echoes:
			var d: Dictionary = info
			lines.append(
				"E%d [%s] t=%d/%d drift=%.1fpx (max %.1fpx)" % [
					int(d.get("index", 0)),
					String(d.get("status", "?")),
					int(d.get("tick", 0)),
					int(d.get("total_ticks", 0)),
					float(d.get("drift_px", 0.0)),
					float(d.get("max_drift_px", 0.0)),
				]
			)
		_debug_label.text = "\n".join(lines)
