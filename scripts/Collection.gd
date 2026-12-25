extends Control

const SAVE_PATH := "user://restrike_cosmetics.cfg"
const ITEMS := [
	{"id":"urban_ops","name":"URBAN OPS","kind":"OUTFIT","rarity":"COMMON","color":Color("#66818a"),"description":"Сдержанная городская форма."},
	{"id":"arctic_guard","name":"ARCTIC GUARD","kind":"OUTFIT","rarity":"RARE","color":Color("#b7cbd0"),"description":"Светлая экипировка для холодных карт."},
	{"id":"desert_wanderer","name":"DESERT WANDERER","kind":"OUTFIT","rarity":"EPIC","color":Color("#b58a58"),"description":"Песочная цветовая схема."},
	{"id":"forest_line","name":"FOREST LINE","kind":"OUTFIT","rarity":"UNCOMMON","color":Color("#54745a"),"description":"Камуфляжные оттенки леса."},
	{"id":"neon_grid","name":"NEON GRID","kind":"GLOVES","rarity":"LEGENDARY","color":Color("#56d6c8"),"description":"Яркие бирюзовые акценты."},
	{"id":"carbon_weave","name":"CARBON WEAVE","kind":"GLOVES","rarity":"RARE","color":Color("#343c49"),"description":"Тёмная текстура с графитовым оттенком."},
	{"id":"signal_red","name":"SIGNAL RED","kind":"BACKPACK","rarity":"UNCOMMON","color":Color("#bd5550"),"description":"Красный сигнальный акцент."},
	{"id":"night_kit","name":"NIGHT KIT","kind":"BACKPACK","rarity":"EPIC","color":Color("#313b61"),"description":"Тёмный комплект с синими деталями."},
	{"id":"storm_gloves","name":"STORM GRIP","kind":"GLOVES","rarity":"UNCOMMON","color":Color("#536b83"),"description":"Перчатки с холодными серо-синими акцентами."},
	{"id":"ember_gloves","name":"EMBER TOUCH","kind":"GLOVES","rarity":"EPIC","color":Color("#b95d42"),"description":"Перчатки с тёплыми огненными оттенками."},
	{"id":"field_agent","name":"FIELD SPECIALIST","kind":"AGENT","rarity":"RARE","color":Color("#526c5b"),"description":"Практичная полевая форма агента."},
	{"id":"urban_agent","name":"URBAN OPERATIVE","kind":"AGENT","rarity":"LEGENDARY","color":Color("#586779"),"description":"Городской образ с контрастными деталями."}
]

var selected_id := "urban_ops"
var equipped_id := "urban_ops"
var info_label: Label
var equip_button: Button
var preview: ColorRect
var title_label: Label
var description_label: Label
var grid: GridContainer

func _ready() -> void:
	_load_equipped()
	_build_ui()
	_select_item(selected_id)

func _load_equipped() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		equipped_id = str(cfg.get_value("cosmetics", "equipped", "urban_ops"))
	selected_id = equipped_id

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111b")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 42
	root.offset_right = -42
	root.offset_top = 28
	root.offset_bottom = -28
	root.add_theme_constant_override("separation", 18)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back := _button("←  BACK", Vector2(140, 46))
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	header.add_child(back)
	var heading := Label.new()
	heading.text = "COLLECTION"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 34)
	heading.add_theme_color_override("font_color", Color("#f1f6fa"))
	header.add_child(heading)
	var free_tag := Label.new()
	free_tag.text = "ALL ITEMS FREE"
	free_tag.add_theme_color_override("font_color", Color("#72d9ad"))
	free_tag.add_theme_font_size_override("font_size", 14)
	header.add_child(free_tag)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 20)
	root.add_child(content)

	var left := PanelContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_theme_stylebox_override("panel", _panel_style(Color("#101e2b"), Color("#29465a")))
	content.add_child(left)
	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 12)
	left.add_child(left_box)
	var subtitle := Label.new()
	subtitle.text = "COSMETIC ITEMS  •  %d UNLOCKED" % ITEMS.size()
	subtitle.add_theme_color_override("font_color", Color("#8caabd"))
	subtitle.add_theme_font_size_override("font_size", 13)
	left_box.add_child(subtitle)
	grid = GridContainer.new()
	grid.columns = 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	left_box.add_child(grid)
	for item in ITEMS:
		grid.add_child(_make_item_card(item))

	var right := PanelContainer.new()
	right.custom_minimum_size.x = 310
	right.add_theme_stylebox_override("panel", _panel_style(Color("#101e2b"), Color("#29465a")))
	content.add_child(right)
	var detail := VBoxContainer.new()
	detail.add_theme_constant_override("separation", 12)
	right.add_child(detail)
	var detail_head := Label.new()
	detail_head.text = "ITEM PREVIEW"
	detail_head.add_theme_color_override("font_color", Color("#8caabd"))
	detail_head.add_theme_font_size_override("font_size", 13)
	detail.add_child(detail_head)
	preview = ColorRect.new()
	preview.custom_minimum_size = Vector2(0, 210)
	preview.color = Color("#66818a")
	detail.add_child(preview)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 22)
	title_label.add_theme_color_override("font_color", Color("#f2f7fb"))
	detail.add_child(title_label)
	info_label = Label.new()
	info_label.add_theme_font_size_override("font_size", 13)
	info_label.add_theme_color_override("font_color", Color("#75c9e5"))
	detail.add_child(info_label)
	description_label = Label.new()
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.custom_minimum_size.y = 58
	description_label.add_theme_color_override("font_color", Color("#a9bac6"))
	detail.add_child(description_label)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(spacer)
	equip_button = _button("EQUIP", Vector2(0, 54))
	equip_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equip_button.pressed.connect(_equip_selected)
	detail.add_child(equip_button)
	var note := Label.new()
	note.text = "Выбор сохраняется автоматически."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", Color("#71899a"))
	detail.add_child(note)

func _make_item_card(item: Dictionary) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(190, 122)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.text = ""
	var style := _panel_style(Color("#172b3a"), Color("#34566b"))
	card.add_theme_stylebox_override("normal", style)
	var hover := _panel_style(Color("#203d50"), Color("#62b8d5"))
	card.add_theme_stylebox_override("hover", hover)
	card.add_theme_stylebox_override("pressed", hover)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 5)
	card.add_child(box)
	var swatch := ColorRect.new()
	swatch.color = item.color
	swatch.custom_minimum_size = Vector2(0, 42)
	box.add_child(swatch)
	var name := Label.new()
	name.text = item.name
	name.add_theme_font_size_override("font_size", 13)
	name.add_theme_color_override("font_color", Color("#f0f5f8"))
	box.add_child(name)
	var meta := Label.new()
	meta.text = "%s  •  %s" % [item.kind, item.rarity]
	meta.add_theme_font_size_override("font_size", 10)
	meta.add_theme_color_override("font_color", Color("#82b6ca"))
	box.add_child(meta)
	if item.id == equipped_id:
		var equipped := Label.new()
		equipped.text = "EQUIPPED"
		equipped.add_theme_font_size_override("font_size", 10)
		equipped.add_theme_color_override("font_color", Color("#72d9ad"))
		box.add_child(equipped)
	card.pressed.connect(func(): _select_item(str(item.id)))
	return card

func _select_item(item_id: String) -> void:
	selected_id = item_id
	for item in ITEMS:
		if str(item.id) == item_id:
			preview.color = item.color
			title_label.text = item.name
			info_label.text = "%s  •  %s  •  FREE" % [item.kind, item.rarity]
			description_label.text = item.description
			equip_button.text = "EQUIPPED" if equipped_id == item_id else "EQUIP"
			equip_button.disabled = equipped_id == item_id
			break

func _equip_selected() -> void:
	equipped_id = selected_id
	var cfg := ConfigFile.new()
	cfg.set_value("cosmetics", "equipped", equipped_id)
	cfg.save(SAVE_PATH)
	_select_item(selected_id)
	_rebuild_grid()

func _rebuild_grid() -> void:
	for child in grid.get_children():
		child.queue_free()
	for item in ITEMS:
		grid.add_child(_make_item_card(item))

func _button(caption: String, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = dimensions
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#1b3547"), Color("#41647a")))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#28516a"), Color("#65bad7")))
	return button

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style
