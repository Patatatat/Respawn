extends Node
## Main application shell wiring Level01, SfxManager, HUD, PauseMenu,
## and LevelCompleteOverlay via signals.

@onready var level: LevelController = $Level01
@onready var sfx: SfxManager = $SfxManager
@onready var hud: GameHUD = $HUD
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var complete_overlay: LevelCompleteOverlay = $LevelCompleteOverlay

var _is_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Level -> SFX + HUD feedback
	level.player_jumped.connect(func() -> void: sfx.play_sfx("jump"))
	level.player_landed.connect(func() -> void: sfx.play_sfx("land"))
	level.switch_activated.connect(func(sid: String, _actor: String) -> void:
		if sid == "relay_exit":
			sfx.play_sfx("relay_on")
		else:
			sfx.play_sfx("plate_on")
	)
	level.gate_state_changed.connect(func(_gid: String, is_open: bool) -> void:
		if is_open:
			sfx.play_sfx("gate_open")
	)
	level.player_died.connect(func(_reason: String, _attempt: int) -> void: sfx.play_sfx("death_record"))
	level.echo_completed.connect(func(_idx: int) -> void: sfx.play_sfx("echo_done"))
	level.echoes_cleared.connect(func() -> void: sfx.play_sfx("clear_echoes"))
	level.status_message.connect(func(text: String, tone: String) -> void: hud.show_toast(text, tone))
	level.level_completed.connect(_on_level_completed)

	# Pause menu signals
	pause_menu.resume_requested.connect(_toggle_pause)
	pause_menu.restart_attempt_requested.connect(func() -> void:
		_set_paused(false)
		level.restart_attempt()
	)
	pause_menu.clear_echoes_requested.connect(func() -> void:
		_set_paused(false)
		level.clear_all_echoes()
	)
	pause_menu.toggle_debug_requested.connect(_toggle_debug)
	pause_menu.reduced_motion_toggled.connect(_on_reduced_motion_toggled)
	pause_menu.mute_toggled.connect(func(muted: bool) -> void: sfx.set_muted(muted))
	pause_menu.quit_requested.connect(func() -> void: get_tree().quit())

	# Completion modal signals
	complete_overlay.play_again_requested.connect(func() -> void:
		complete_overlay.hide_overlay()
		_set_paused(false)
		level.clear_all_echoes()
	)
	complete_overlay.quit_requested.connect(func() -> void: get_tree().quit())

	hud.show_toast("Welcome to Respawn! Stand on Plate A and press K to record your first Echo.", "info")


func _process(_delta: float) -> void:
	hud.update_from_snapshot(level.get_debug_snapshot())


func _unhandled_input(event: InputEvent) -> void:
	if complete_overlay.visible:
		return
	if event.is_action_pressed("pause_game"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_debug"):
		_toggle_debug()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_tutorial"):
		hud.set_tutorial_visible(not hud.show_tutorial)
		get_viewport().set_input_as_handled()
	elif not _is_paused and event.is_action_pressed("restart_attempt"):
		level.restart_attempt()
		get_viewport().set_input_as_handled()
	elif not _is_paused and event.is_action_pressed("clear_echoes"):
		level.clear_all_echoes()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	_set_paused(not _is_paused)


func _set_paused(paused: bool) -> void:
	_is_paused = paused
	get_tree().paused = paused
	if paused:
		pause_menu.open_menu()
	else:
		pause_menu.close_menu()


func _toggle_debug() -> void:
	var next_val: bool = not hud.show_debug
	hud.set_debug_visible(next_val)
	level.set_debug_labels(next_val)


func _on_reduced_motion_toggled(enabled: bool) -> void:
	hud.reduced_motion = enabled
	level.set_reduced_motion(enabled)


func _on_level_completed(stats: Dictionary) -> void:
	sfx.play_sfx("level_complete")
	complete_overlay.show_stats(stats)
