class_name LevelCompleteOverlay
extends CanvasLayer
## Accessible completion modal displayed when the live player reaches the powered Exit Portal.

signal play_again_requested()
signal quit_requested()

var _stats_label: Label
var _replay_btn: Button

const TEX_LOGO: Texture2D = preload("res://assets/ui/logo_respawn.svg")


func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()


func _style_button(btn: Button, primary: bool) -> void:
	btn.custom_minimum_size = Vector2(260, 42)
	btn.focus_mode = Control.FOCUS_ALL

	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color("#059669") if primary else Color("#1e293b")
	normal.border_color = Color("#34d399") if primary else Color("#475569")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)

	var focus: StyleBoxFlat = normal.duplicate()
	focus.border_color = Color("#a7f3d0") if primary else Color("#38bdf8")
	focus.set_border_width_all(3)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", focus)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_stylebox_override("pressed", focus)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	btn.add_theme_font_size_override("font_size", 15)


func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.05, 0.08, 0.80)
	add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	var ps: StyleBoxFlat = StyleBoxFlat.new()
	ps.bg_color = Color("#0f172a")
	ps.border_color = Color("#10b981")
	ps.set_border_width_all(2)
	ps.set_corner_radius_all(10)
	ps.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 12)
	vbox.add_child(title_row)

	var logo: TextureRect = TextureRect.new()
	logo.texture = TEX_LOGO
	logo.custom_minimum_size = Vector2(38, 38)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_row.add_child(logo)

	var title: Label = Label.new()
	title.text = "CHAMBER 01 COMPLETE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#34d399"))
	title.add_theme_font_size_override("font_size", 26)
	title_row.add_child(title)

	_stats_label = Label.new()
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_stats_label.add_theme_font_size_override("font_size", 15)
	vbox.add_child(_stats_label)

	_replay_btn = Button.new()
	_replay_btn.text = "Play Again (Fresh Room)"
	_style_button(_replay_btn, true)
	_replay_btn.pressed.connect(func() -> void: play_again_requested.emit())
	vbox.add_child(_replay_btn)

	var quit_btn: Button = Button.new()
	quit_btn.text = "Quit"
	_style_button(quit_btn, false)
	quit_btn.pressed.connect(func() -> void: quit_requested.emit())
	vbox.add_child(quit_btn)


func show_stats(stats: Dictionary) -> void:
	var attempts: int = int(stats.get("attempts", 1))
	var echoes: int = int(stats.get("active_echoes", 0))
	var secs: float = float(stats.get("clear_seconds", 0.0))
	_stats_label.text = "Attempts: %d   |   Active Echoes: %d   |   Final Run: %.1fs" % [attempts, echoes, secs]
	visible = true
	if _replay_btn != null:
		_replay_btn.grab_focus()


func hide_overlay() -> void:
	visible = false
