extends Control

const SAVE_PATH := "user://restrike_settings.cfg"
var sensitivity_slider: HSlider
var volume_slider: HSlider
var music_slider: HSlider
var effects_slider: HSlider
var sensitivity_value: Label
var volume_value: Label
var music_value: Label
var effects_value: Label
var graphics_option: OptionButton
var hand_color_option: OptionButton
var hand_scale_slider: HSlider
var hand_x_slider: HSlider
var hand_y_slider: HSlider
var crosshair_color_option: OptionButton
var crosshair_size_slider: HSlider

func _ready() -> void:
	_ensure_audio_buses()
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
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var controls := VBoxContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 12)
	scroll.add_child(controls)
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
	controls.add_child(_heading("MUSIC VOLUME"))
	music_value = _value_label()
	controls.add_child(music_value)
	music_slider = _make_slider(0.0, 1.0, 0.01, 0.8)
	music_slider.value_changed.connect(_on_music_changed)
	controls.add_child(music_slider)
	controls.add_child(_heading("SOUND EFFECTS VOLUME"))
	effects_value = _value_label()
	controls.add_child(effects_value)
	effects_slider = _make_slider(0.0, 1.0, 0.01, 1.0)
	effects_slider.value_changed.connect(_on_effects_changed)
	controls.add_child(effects_slider)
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
	var graphics_head := _heading("GRAPHICS QUALITY")
	controls.add_child(graphics_head)
	graphics_option = OptionButton.new()
	graphics_option.add_item("MINIMUM", 0)
	graphics_option.add_item("MEDIUM", 1)
	graphics_option.add_item("MAXIMUM", 2)
	graphics_option.select(1)
	graphics_option.item_selected.connect(_on_graphics_changed)
	controls.add_child(graphics_option)
	var graphics_note := _value_label()
	graphics_note.text = "MINIMUM: без теней • MEDIUM: динамические тени • MAXIMUM: дальние тени, SSAO и свечение."
	graphics_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.add_child(graphics_note)
	controls.add_child(_heading("FIRST-PERSON HANDS"))
	hand_color_option = OptionButton.new()
	for item in ["COSMETIC COLOR", "OLIVE", "BLACK", "SAND", "BLUE", "RED"]:
		hand_color_option.add_item(item)
	hand_color_option.item_selected.connect(_on_any_setting_changed)
	controls.add_child(hand_color_option)
	hand_scale_slider = _make_slider(0.75, 1.4, 0.05, 1.0)
	hand_scale_slider.value_changed.connect(_on_any_setting_changed)
	controls.add_child(_heading("HAND SIZE"))
	controls.add_child(hand_scale_slider)
	hand_x_slider = _make_slider(-0.18, 0.18, 0.01, 0.0)
	hand_x_slider.value_changed.connect(_on_any_setting_changed)
	controls.add_child(_heading("HAND HORIZONTAL POSITION"))
	controls.add_child(hand_x_slider)
	hand_y_slider = _make_slider(-0.18, 0.18, 0.01, 0.0)
	hand_y_slider.value_changed.connect(_on_any_setting_changed)
	controls.add_child(_heading("HAND VERTICAL POSITION"))
	controls.add_child(hand_y_slider)
	controls.add_child(_heading("CROSSHAIR"))
	crosshair_color_option = OptionButton.new()
	for item in ["WHITE", "GREEN", "CYAN", "YELLOW", "RED"]:
		crosshair_color_option.add_item(item)
	crosshair_color_option.item_selected.connect(_on_any_setting_changed)
	controls.add_child(crosshair_color_option)
	crosshair_size_slider = _make_slider(16, 44, 1, 28)
	crosshair_size_slider.value_changed.connect(_on_any_setting_changed)
	controls.add_child(_heading("CROSSHAIR SIZE"))
	controls.add_child(crosshair_size_slider)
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
		music_slider.value = float(cfg.get_value("audio", "music", 0.8))
		effects_slider.value = float(cfg.get_value("audio", "effects", 1.0))
		sensitivity_slider.value = float(cfg.get_value("controls", "sensitivity", 0.0022))
		graphics_option.select(int(cfg.get_value("graphics", "preset", 1)))
		hand_color_option.select(int(cfg.get_value("hands", "color_index", 0)))
		hand_scale_slider.value = float(cfg.get_value("hands", "scale", 1.0))
		hand_x_slider.value = float(cfg.get_value("hands", "offset_x", 0.0))
		hand_y_slider.value = float(cfg.get_value("hands", "offset_y", 0.0))
		crosshair_color_option.select(int(cfg.get_value("crosshair", "color_index", 0)))
		crosshair_size_slider.value = float(cfg.get_value("crosshair", "size", 28))
	else:
		_on_volume_changed(volume_slider.value)
		_on_sensitivity_changed(sensitivity_slider.value)
	_apply_volume(volume_slider.value)
	_apply_bus_volume("Music", music_slider.value)
	_apply_bus_volume("SFX", effects_slider.value)
	_update_labels()

func _on_volume_changed(value: float) -> void:
	_apply_volume(value)
	_save_settings()
	_update_labels()

func _apply_volume(value: float) -> void:
	_apply_bus_volume("Master", value)

func _on_music_changed(value: float) -> void:
	_apply_bus_volume("Music", value)
	_save_settings()
	_update_labels()

func _on_effects_changed(value: float) -> void:
	_apply_bus_volume("SFX", value)
	_save_settings()
	_update_labels()

func _apply_bus_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(value, 0.001)))
	AudioServer.set_bus_mute(bus_index, value <= 0.001)

func _ensure_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			var bus_index := AudioServer.bus_count
			AudioServer.add_bus(bus_index)
			AudioServer.set_bus_name(bus_index, bus_name)
			AudioServer.set_bus_send(bus_index, "Master")

func _on_any_setting_changed(_value: Variant) -> void:
	_save_settings()

func _on_graphics_changed(_index: int) -> void:
	_save_settings()

func _on_sensitivity_changed(_value: float) -> void:
	_save_settings()
	_update_labels()

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", volume_slider.value)
	cfg.set_value("audio", "music", music_slider.value)
	cfg.set_value("audio", "effects", effects_slider.value)
	cfg.set_value("controls", "sensitivity", sensitivity_slider.value)
	cfg.set_value("graphics", "preset", graphics_option.selected)
	cfg.set_value("hands", "color_index", hand_color_option.selected)
	cfg.set_value("hands", "scale", hand_scale_slider.value)
	cfg.set_value("hands", "offset_x", hand_x_slider.value)
	cfg.set_value("hands", "offset_y", hand_y_slider.value)
	cfg.set_value("hands", "color", ["cosmetic", "olive", "black", "sand", "blue", "red"][hand_color_option.selected])
	cfg.set_value("crosshair", "color_index", crosshair_color_option.selected)
	cfg.set_value("crosshair", "color", ["white", "green", "cyan", "yellow", "red"][crosshair_color_option.selected])
	cfg.set_value("crosshair", "size", int(crosshair_size_slider.value))
	cfg.save(SAVE_PATH)

func _update_labels() -> void:
	if is_instance_valid(volume_value):
		volume_value.text = "%d%%" % int(volume_slider.value * 100.0)
	if is_instance_valid(sensitivity_value):
		sensitivity_value.text = "%.4f" % sensitivity_slider.value
	if is_instance_valid(music_value):
		music_value.text = "%d%%" % int(music_slider.value * 100.0)
	if is_instance_valid(effects_value):
		effects_value.text = "%d%%" % int(effects_slider.value * 100.0)

func _reset_defaults() -> void:
	volume_slider.value = 0.8
	music_slider.value = 0.8
	effects_slider.value = 1.0
	sensitivity_slider.value = 0.0022
	graphics_option.select(1)
	hand_color_option.select(0)
	hand_scale_slider.value = 1.0
	hand_x_slider.value = 0.0
	hand_y_slider.value = 0.0
	crosshair_color_option.select(0)
	crosshair_size_slider.value = 28
	_on_volume_changed(volume_slider.value)
	_on_music_changed(music_slider.value)
	_on_effects_changed(effects_slider.value)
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


func _make_slider(minimum: float, maximum: float, increment: float, initial: float) -> HSlider:
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = increment
	slider.value = initial
	return slider
