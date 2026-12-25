extends Control

const PROFILE_PATH := "user://restrike_profile.cfg"

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111b")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 54
	root.offset_right = -54
	root.offset_top = 32
	root.offset_bottom = -32
	root.add_theme_constant_override("separation", 18)
	add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var back := Button.new()
	back.text = "← BACK"
	back.custom_minimum_size = Vector2(140, 46)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	header.add_child(back)
	var heading := Label.new()
	heading.text = "PLAYER PROFILE"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 34)
	heading.add_theme_color_override("font_color", Color("#f1f6fa"))
	header.add_child(heading)
	var cfg := ConfigFile.new()
	cfg.load(PROFILE_PATH)
	var matches := int(cfg.get_value("stats", "matches", 0))
	var wins := int(cfg.get_value("stats", "wins", 0))
	var eliminations := int(cfg.get_value("stats", "eliminations", 0))
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	panel.add_child(body)
	var callsign := Label.new()
	callsign.text = "RESTRIKE OPERATIVE"
	callsign.add_theme_font_size_override("font_size", 27)
	callsign.add_theme_color_override("font_color", Color("#83d5ec"))
	body.add_child(callsign)
	var subtitle := Label.new()
	subtitle.text = "TRAINING RECORD  •  LOCAL PROFILE"
	subtitle.add_theme_color_override("font_color", Color("#8caabd"))
	body.add_child(subtitle)
	var stats := GridContainer.new()
	stats.columns = 3
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_theme_constant_override("h_separation", 16)
	stats.add_theme_constant_override("v_separation", 16)
	body.add_child(stats)
	_add_stat(stats, "MATCHES", str(matches))
	_add_stat(stats, "WINS", str(wins))
	_add_stat(stats, "ELIMINATIONS", str(eliminations))
	var divider := HSeparator.new()
	body.add_child(divider)
	var achievements := Label.new()
	achievements.text = "ACHIEVEMENTS"
	achievements.add_theme_font_size_override("font_size", 19)
	achievements.add_theme_color_override("font_color", Color("#eaf3f7"))
	body.add_child(achievements)
	_add_achievement(body, "FIRST SESSION", "Complete your first training match.", matches >= 1)
	_add_achievement(body, "GETTING STARTED", "Record 10 eliminations.", eliminations >= 10)
	_add_achievement(body, "FIELD RECORD", "Complete 5 training matches.", matches >= 5)

func _add_stat(parent: GridContainer, caption: String, value: String) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(180, 110)
	card.add_theme_stylebox_override("panel", _panel_style(Color("#172b3a")))
	parent.add_child(card)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var number := Label.new()
	number.text = value
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 30)
	number.add_theme_color_override("font_color", Color("#83d5ec"))
	box.add_child(number)
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#a8bbc7"))
	box.add_child(label)

func _add_achievement(parent: VBoxContainer, caption: String, detail: String, unlocked: bool) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var state := Label.new()
	state.text = "✓" if unlocked else "○"
	state.add_theme_font_size_override("font_size", 22)
	state.add_theme_color_override("font_color", Color("#72d9ad") if unlocked else Color("#71899a"))
	row.add_child(state)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_box)
	var name := Label.new()
	name.text = caption
	name.add_theme_color_override("font_color", Color("#eaf3f7"))
	text_box.add_child(name)
	var description := Label.new()
	description.text = detail
	description.add_theme_color_override("font_color", Color("#8caabd"))
	text_box.add_child(description)

func _panel_style(fill: Color = Color("#101e2b")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#35566b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style
