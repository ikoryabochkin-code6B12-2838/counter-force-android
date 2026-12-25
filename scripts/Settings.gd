extends Control

const SAVE_PATH := "user://restrike_settings.cfg"
var sensitivity_slider: HSlider
var volume_slider: HSlider
var sensitivity_value: Label
var volume_value: Label
var graphics_option: OptionButton

func _ready() -> void:
	_build_ui()
	_load_settings()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111b")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 90
	root.offset_right = -90
	root.offset_top = 42
	root.offset_bottom = -42
	root.add_theme_constant_override("separation", 18)
	add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var back := _button("← BACK")
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	header.add_child(back)
	var title := Label.new()
	title.text = "SETTINGS"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#f1f6fa"))
	header.add_child(title)
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(panel)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 20)
	panel.add_child(controls)
	var volume_head := _heading("MASTER VOLUME")
	controls.add_child(volume_head)
	volume_value = _value_label()
	controls.add_child(volume_value)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.value = 0.8
	volume_slider.value_changed.connect(_on_volume_changed)
	controls.add_child(volume_slider)
	var sensitivity_head := _heading("MOUSE SENSITIVITY")
	controls.add_child(sensitivity_head)
	sensitivity_value = _value_label()
	controls.add_child(sensitivity_value)
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.001
	sensitivity_slider.max_value = 0.005
	sensitivity_slider.step = 0.0001
	sensitivity_slider.value = 0.0022
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	controls.add_child(sensitivity_slider)
	var graphics_head := _heading("GRAPHICS PRESET")
	controls.add_child(graphics_head)
	graphics_option = OptionButton.new()
	graphics_option.add_item("PERFORMANCE", 0)
	graphics_option.add_item("BALANCED", 1)
	graphics_option.add_item("QUALITY", 2)
	graphics_option.select(1)
	graphics_option.item_selected.connect(_on_graphics_changed)
	controls.add_child(graphics_option)
	var hint := _value_label()
	hint.text = "Настройки сохраняются автоматически."
	controls.add_child(hint)
	var reset := _button("RESET TO DEFAULTS")
	reset.pressed.connect(_reset_defaults)
	controls.add_child(reset)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		volume_slider.value = float(cfg.get_value("audio", "master", 0.8))
		sensitivity_slider.value = float(cfg.get_value("controls", "sensitivity", 0.0022))
		graphics_option.select(int(cfg.get_value("graphics", "preset", 1)))
	else:
		_on_volume_changed(volume_slider.value)
		_on_sensitivity_changed(sensitivity_slider.value)
	_apply_volume(volume_slider.value)
	_update_labels()

func _on_volume_changed(value: float) -> void:
	_apply_volume(value)
	_save_settings()
	_update_labels()

func _apply_volume(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(value, 0.001)))
	AudioServer.set_bus_mute(0, value <= 0.001)

func _on_graphics_changed(_index: int) -> void:
	_save_settings()

func _on_sensitivity_changed(_value: float) -> void:
	_save_settings()
	_update_labels()

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", volume_slider.value)
	cfg.set_value("controls", "sensitivity", sensitivity_slider.value)
	cfg.set_value("graphics", "preset", graphics_option.selected)
	cfg.save(SAVE_PATH)

func _update_labels() -> void:
	if is_instance_valid(volume_value):
		volume_value.text = "%d%%" % int(volume_slider.value * 100.0)
	if is_instance_valid(sensitivity_value):
		sensitivity_value.text = "%.4f" % sensitivity_slider.value

func _reset_defaults() -> void:
	volume_slider.value = 0.8
	sensitivity_slider.value = 0.0022
	graphics_option.select(1)
	_on_volume_changed(volume_slider.value)
	_on_sensitivity_changed(sensitivity_slider.value)

func _heading(value: String) -> Label:
	var label := _value_label()
	label.text = value
	label.add_theme_color_override("font_color", Color("#d8e8ef"))
	label.add_theme_font_size_override("font_size", 17)
	return label

func _value_label() -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", Color("#80cde4"))
	label.add_theme_font_size_override("font_size", 14)
	return label

func _button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(170, 48)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style())
	button.add_theme_stylebox_override("hover", _panel_style(Color("#28516a")))
	return button

func _panel_style(fill: Color = Color("#101e2b")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#35566b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style
