extends Control

const SAVE_PATH := "user://space_shooter_save.cfg"

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.04, 0.12, 1.0)
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	add_child(bg)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 390)
	panel.position = Vector2(45, 100)
	add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)

	var title := Label.new()
	title.text = "SPACE SHOOTER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Survive waves, collect powerups, beat your high score."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 16)
	box.add_child(subtitle)

	var high_score_label := Label.new()
	high_score_label.text = "High Score: " + str(load_high_score())
	high_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	high_score_label.add_theme_font_size_override("font_size", 22)
	box.add_child(high_score_label)

	var play_button := Button.new()
	play_button.text = "Play Game"
	play_button.custom_minimum_size = Vector2(230, 46)
	play_button.pressed.connect(_play_game)
	box.add_child(play_button)

	var quit_button := Button.new()
	quit_button.text = "Quit"
	quit_button.custom_minimum_size = Vector2(230, 46)
	quit_button.pressed.connect(_quit_game)
	box.add_child(quit_button)

	var hint := Label.new()
	hint.text = "Mobile: drag to move and shoot\nDesktop: WASD + Space"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	box.add_child(hint)

func _play_game() -> void:
	get_tree().change_scene_to_file("res://MainScenes/gameplay.tscn")

func _quit_game() -> void:
	get_tree().quit()

func load_high_score() -> int:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		return int(config.get_value("player", "high_score", 0))
	return 0
