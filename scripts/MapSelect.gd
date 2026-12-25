extends Control

const MAPS := [
	{"id":"yard","name":"TRAINING YARD","tag":"BALANCED • DAY","description":"Открытая тренировочная площадка с контейнерами и укрытиями.","color":Color("#426b78")},
	{"id":"frost","name":"FROST DEPOT","tag":"COLD • INDUSTRIAL","description":"Холодная промышленная зона с ледяной палитрой и туманом.","color":Color("#8aaebc")},
	{"id":"ruins","name":"DUST RUINS","tag":"DRY • ABANDONED","description":"Заброшенный комплекс в песочных и каменных оттенках.","color":Color("#a77d53")}
]
const SAVE_PATH := "user://restrike_map.cfg"
var selected := "yard"
var preview: ColorRect
var title_label: Label
var desc_label: Label

func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		selected = str(cfg.get_value("map", "selected", "yard"))
	_build_ui()
	_select(selected)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111b")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 48
	root.offset_right = -48
	root.offset_top = 28
	root.offset_bottom = -28
	root.add_theme_constant_override("separation", 18)
	add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var back := Button.new()
	back.text = "← BACK"
	back.custom_minimum_size = Vector2(130, 48)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	header.add_child(back)
	var heading := Label.new()
	heading.text = "SELECT LOCATION"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 32)
	heading.add_theme_color_override("font_color", Color("#f1f6fa"))
	header.add_child(heading)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	body.add_child(list)
	for item in MAPS:
		var b := Button.new()
		b.text = "%s\n%s" % [item.name, item.tag]
		b.custom_minimum_size = Vector2(0, 112)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_select.bind(str(item.id)))
		list.add_child(b)
	preview = ColorRect.new()
	preview.custom_minimum_size = Vector2(360, 260)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(preview)
	var details := VBoxContainer.new()
	root.add_child(details)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 24)
	title_label.add_theme_color_override("font_color", Color("#f1f6fa"))
	details.add_child(title_label)
	desc_label = Label.new()
	desc_label.add_theme_color_override("font_color", Color("#9bb4c7"))
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(desc_label)
	var start := Button.new()
	start.text = "START MATCH"
	start.custom_minimum_size = Vector2(0, 54)
	start.pressed.connect(_start_match)
	root.add_child(start)

func _select(map_id: String) -> void:
	selected = map_id
	for item in MAPS:
		if str(item.id) == map_id:
			preview.color = item.color
			title_label.text = item.name + "  •  " + item.tag
			desc_label.text = item.description
			break

func _start_match() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("map", "selected", selected)
	cfg.save(SAVE_PATH)
	get_tree().change_scene_to_file("res://scenes/Game.tscn")
