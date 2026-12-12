extends Control

var status_label: Label
var menu_buttons: Array[Button] = []

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#080f1c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var glow := ColorRect.new()
	glow.color = Color("#102b43")
	glow.position = Vector2(0, 0)
	glow.size = Vector2(1280, 260)
	glow.modulate.a = 0.42
	add_child(glow)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 18)
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.offset_left = 72
	root.offset_right = -72
	root.offset_top = 34
	root.offset_bottom = -34
	add_child(root)

	var top := Label.new()
	top.text = "COUNTER-FORCE"
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_theme_font_size_override("font_size", 54)
	top.add_theme_color_override("font_color", Color("#f4f8ff"))
	root.add_child(top)

	var subtitle := Label.new()
	subtitle.text = "TACTICAL EXPERIENCE  •  MENU PREVIEW"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color("#7fa4bf"))
	root.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 20
	root.add_child(spacer)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#101d2b")
	panel_style.border_color = Color("#28445b")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 30
	panel_style.content_margin_right = 30
	panel_style.content_margin_top = 28
	panel_style.content_margin_bottom = 28
	panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(panel)

	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	panel.add_child(buttons)

	_add_button(buttons, "НАЧАТЬ", _on_start_pressed, true)
	_add_button(buttons, "НАСТРОЙКИ", _on_settings_pressed, false)
	_add_button(buttons, "ОБ ИГРЕ", _on_about_pressed, false)

	status_label = Label.new()
	status_label.text = "Добро пожаловать."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color("#9bb2c5"))
	root.add_child(status_label)

	var footer := Label.new()
	footer.text = "ANDROID MENU BUILD  •  PREVIEW"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color("#4d6a80"))
	root.add_child(footer)

func _add_button(parent: VBoxContainer, caption: String, callback: Callable, primary: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(360, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 18)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#2d789e") if primary else Color("#172b3b")
	normal.border_color = Color("#62b8dc") if primary else Color("#35536a")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12
	var hover := normal.duplicate()
	hover.bg_color = Color("#398eb7") if primary else Color("#203b50")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.pressed.connect(callback)
	parent.add_child(button)
	menu_buttons.append(button)

func _on_start_pressed() -> void:
	status_label.text = "Это сборка главного меню. Игровой режим пока не включён."

func _on_settings_pressed() -> void:
	status_label.text = "Настройки: звук и управление появятся в следующей версии."

func _on_about_pressed() -> void:
	status_label.text = "COUNTER-FORCE — предварительный просмотр интерфейса."
