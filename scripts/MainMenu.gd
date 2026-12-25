extends Control

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111b")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var glow := ColorRect.new()
	glow.color = Color("#12344a")
	glow.size = Vector2(1280, 310)
	glow.modulate.a = 0.45
	add_child(glow)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 16)
	root.offset_left = 70
	root.offset_right = -70
	root.offset_top = 28
	root.offset_bottom = -28
	add_child(root)
	var title := Label.new()
	title.text = "RESTRIKE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 76)
	title.add_theme_color_override("font_color", Color("#f4f8ff"))
	root.add_child(title)
	var sub := Label.new()
	sub.text = "TACTICAL FPS • WINDOWS PC BUILD"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color("#7faec5"))
	root.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size.y = 18
	root.add_child(gap)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101e2b")
	style.border_color = Color("#35546a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 30
	style.content_margin_bottom = 30
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 13)
	panel.add_child(buttons)
	_add_button(buttons, "PLAY", _maps, true)
	_add_button(buttons, "MAP SELECT", _maps, false)
	_add_button(buttons, "COLLECTION", _collection, false)
	_add_button(buttons, "PROFILE", _profile, false)
	_add_button(buttons, "SETTINGS", _settings, false)
	_add_button(buttons, "ABOUT", _about, false)
	var status := Label.new()
	status.name = "Status"
	status.text = "EARLY DEVELOPMENT BUILD"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_color", Color("#8ba5b8"))
	root.add_child(status)

func _add_button(parent: VBoxContainer, caption: String, action: Callable, primary: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(360, 62)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 19)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#287ba2") if primary else Color("#182c3b")
	normal.border_color = Color("#64b9dc") if primary else Color("#3c5a70")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	var hover := normal.duplicate()
	hover.bg_color = Color("#3995bd") if primary else Color("#25445a")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.pressed.connect(action)
	parent.add_child(button)

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/MapSelect.tscn")

func _maps() -> void:
	get_tree().change_scene_to_file("res://scenes/MapSelect.tscn")

func _collection() -> void:
	get_tree().change_scene_to_file("res://scenes/Collection.tscn")

func _profile() -> void:
	get_tree().change_scene_to_file("res://scenes/Profile.tscn")

func _settings() -> void:
	get_tree().change_scene_to_file("res://scenes/Settings.tscn")

func _about() -> void:
	_set_status("RESTRIKE — independent tactical FPS prototype.")

func _set_status(value: String) -> void:
	var status := find_child("Status", true, false)
	if status:
		status.text = value
