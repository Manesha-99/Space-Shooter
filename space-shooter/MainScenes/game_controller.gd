extends Node

const SAVE_PATH := "user://space_shooter_save.cfg"

var score: int = 0
var high_score: int = 0
var wave: int = 1
var game_over: bool = false
var is_paused: bool = false

var ui_layer: CanvasLayer
var overlay: ColorRect
var overlay_title: Label
var overlay_message: Label
var pause_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	high_score = load_high_score()
	Signals.on_score_increment.connect(_on_score_increment)
	Signals.on_player_died.connect(_on_player_died)
	_build_extra_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not game_over:
		toggle_pause()

func _on_score_increment(amount: int) -> void:
	score += amount
	var new_wave := int(score / 10) + 1
	if new_wave != wave:
		wave = new_wave
		_show_small_message("Wave " + str(wave))

func _on_player_died() -> void:
	if game_over:
		return
	game_over = true
	if score > high_score:
		high_score = score
		save_high_score(high_score)
	show_game_over()

func _build_extra_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.name = "GameExtraUI"
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)

	pause_button = Button.new()
	pause_button.text = "Pause"
	pause_button.size = Vector2(90, 36)
	pause_button.position = Vector2(350, 12)
	pause_button.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_button.pressed.connect(toggle_pause)
	ui_layer.add_child(pause_button)

	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.72)
	overlay.anchor_right = 1.0
	overlay.anchor_bottom = 1.0
	overlay.visible = false
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	ui_layer.add_child(overlay)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 260)
	panel.position = Vector2(55, 150)
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	overlay_title = Label.new()
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.add_theme_font_size_override("font_size", 34)
	box.add_child(overlay_title)

	overlay_message = Label.new()
	overlay_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_message.add_theme_font_size_override("font_size", 18)
	box.add_child(overlay_message)

	var restart_button := Button.new()
	restart_button.text = "Restart"
	restart_button.custom_minimum_size = Vector2(220, 42)
	restart_button.pressed.connect(_restart_game)
	box.add_child(restart_button)

	var menu_button := Button.new()
	menu_button.text = "Main Menu"
	menu_button.custom_minimum_size = Vector2(220, 42)
	menu_button.pressed.connect(_go_to_menu)
	box.add_child(menu_button)

func toggle_pause() -> void:
	if game_over:
		return
	is_paused = not is_paused
	get_tree().paused = is_paused
	pause_button.text = "Resume" if is_paused else "Pause"
	overlay_title.text = "Paused"
	overlay_message.text = "Take a break, then continue the fight."
	overlay.visible = is_paused

func show_game_over() -> void:
	get_tree().paused = true
	overlay_title.text = "Game Over"
	overlay_message.text = "Score: %d\nHigh Score: %d\nWave Reached: %d" % [score, high_score, wave]
	overlay.visible = true
	pause_button.visible = false

func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://MainScenes/main_menu.tscn")

func _show_small_message(text: String) -> void:
	# Lightweight feedback without interrupting gameplay.
	print(text)

func load_high_score() -> int:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		return int(config.get_value("player", "high_score", 0))
	return 0

func save_high_score(value: int) -> void:
	var config := ConfigFile.new()
	config.set_value("player", "high_score", value)
	config.save(SAVE_PATH)
