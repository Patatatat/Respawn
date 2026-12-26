class_name PauseMenu
extends CanvasLayer
## Fully keyboard-navigable pause overlay with visible high-contrast focus states,
## reduced-motion toggle, audio mute toggle, and room/echo reset actions.

signal resume_requested()
signal restart_attempt_requested()
signal clear_echoes_requested()
signal toggle_debug_requested()
signal reduced_motion_toggled(enabled: bool)
signal mute_toggled(muted: bool)
signal quit_requested()

var _resume_btn: Button
var _reduced_motion_btn: Button
var _mute_btn: Button
var _reduced_motion: bool = false
var _muted: bool = false

const TEX_LOGO: Texture2D = preload("res://assets/ui/logo_respawn.svg")


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()


func _style_button(btn: Button) -> void:
	btn.custom_minimum_size = Vector2(280, 40)
	btn.focus_mode = Control.FOCUS_ALL

	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color("#1e293b")
	normal.border_color = Color("#475569")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)

	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("#334155")
	hover.border_color = Color("#38bdf8")

	var focus: StyleBoxFlat = normal.duplicate()
	focus.bg_color = Color("#0c4a6e")
	focus.border_color = Color("#7dd3fc")
	focus.set_border_width_all(3)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", focus)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	btn.add_theme_font_size_override("font_size", 15)


func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.04, 0.09, 0.78)
	add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	var ps: StyleBoxFlat = StyleBoxFlat.new()
	ps.bg_color = Color("#0f172a")
	ps.border_color = Color("#38bdf8")
	ps.set_border_width_all(2)
	ps.set_corner_radius_all(10)
	ps.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 10)
	vbox.add_child(title_row)

	var logo: TextureRect = TextureRect.new()
	logo.texture = TEX_LOGO
	logo.custom_minimum_size = Vector2(36, 36)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_row.add_child(logo)

	var title: Label = Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#f8fafc"))
	title.add_theme_font_size_override("font_size", 24)
	title_row.add_child(title)

	var sub: Label = Label.new()
	sub.text = "Use Arrow Keys / Tab + Enter to navigate"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("#94a3b8"))
	sub.add_theme_font_size_override("font_size", 12)
	vbox.add_child(sub)

	_resume_btn = _add_btn(vbox, "Resume (Esc)", func() -> void: resume_requested.emit())
	_add_btn(vbox, "Restart Attempt (R)", func() -> void: restart_attempt_requested.emit())
	_add_btn(vbox, "Clear All Echoes (C)", func() -> void: clear_echoes_requested.emit())
	_add_btn(vbox, "Toggle Debug Telemetry (F3)", func() -> void: toggle_debug_requested.emit())

	_reduced_motion_btn = _add_btn(vbox, "Reduced Motion: OFF", _on_toggle_reduced_motion)
	_mute_btn = _add_btn(vbox, "Audio: ON", _on_toggle_mute)
	_add_btn(vbox, "Quit", func() -> void: quit_requested.emit())


func _add_btn(parent: Node, label: String, callback: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = label
	_style_button(btn)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn


func _on_toggle_reduced_motion() -> void:
	_reduced_motion = not _reduced_motion
	_reduced_motion_btn.text = "Reduced Motion: %s" % ("ON" if _reduced_motion else "OFF")
	reduced_motion_toggled.emit(_reduced_motion)


func _on_toggle_mute() -> void:
	_muted = not _muted
	_mute_btn.text = "Audio: %s" % ("MUTED" if _muted else "ON")
	mute_toggled.emit(_muted)


func open_menu() -> void:
	visible = true
	if _resume_btn != null:
		_resume_btn.grab_focus()


func close_menu() -> void:
	visible = false
