extends Node3D

const BOT_COUNT := 5
const ROUND_LENGTH := 100.0
const PLAYER_SPEED := 6.2
var look_sens := 0.0022
const SETTINGS_PATH := "user://restrike_settings.cfg"
const PROFILE_PATH := "user://restrike_profile.cfg"
var result_saved := false
var selected_map := "yard"
var graphics_preset := 1
var equipped_cosmetic := "urban_ops"
var hand_color := Color("#66818a")
var hand_scale := 1.0
var hand_offset_x := 0.0
var hand_offset_y := 0.0
var crosshair_size := 28
var crosshair_color := Color("#ffffff")
var crosshair_label: Label
var view_arms: Array[MeshInstance3D] = []

var player: CharacterBody3D
var camera: Camera3D
var player_capsule: CapsuleShape3D
var player_collision: CollisionShape3D
var hud: CanvasLayer
var health := 100
var ammo := 30
var reserve := 90
var score := 0
var wave := 1
var wave_pending := false
var wave_label: Label
var time_left := ROUND_LENGTH
var reloading := false
var joystick := Vector2.ZERO
var move_origin := Vector2.ZERO
var fire_cooldown := 0.0
var look_touch := -1
var move_touch := -1
var last_look := Vector2.ZERO
var bots: Array[CharacterBody3D] = []
var health_label: Label
var ammo_label: Label
var score_label: Label
var timer_label: Label
var message_label: Label
var fire_button: Button
var muzzle_light: OmniLight3D
var muzzle_timer: Timer
var weapon_model: MeshInstance3D
var weapon_rest_position := Vector3.ZERO
var weapon_bob_clock := 0.0
var weapon_recoil := 0.0
var fire_held := false
var crouch_held := false
var mobile_mode := false
var material_cache: Dictionary = {}

func _ready() -> void:
	mobile_mode = OS.has_feature("android") or OS.has_feature("web_android")
	_load_game_settings()
	_build_world()
	_build_player()
	_build_bots()
	_build_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not mobile_mode else Input.MOUSE_MODE_VISIBLE
	set_process(true)
	set_physics_process(true)

func _build_world() -> void:
	var map_cfg := ConfigFile.new()
	if map_cfg.load("user://restrike_map.cfg") == OK:
		selected_map = str(map_cfg.get_value("map", "selected", "yard"))
	var ground_tint := Color("#59645c")
	var wall_tint := Color("#46525a")
	var cover_tint := Color("#777b72")
	if selected_map == "frost":
		ground_tint = Color("#8b9fa5")
		wall_tint = Color("#526c7b")
		cover_tint = Color("#aebfc2")
	elif selected_map == "ruins":
		ground_tint = Color("#927b60")
		wall_tint = Color("#665443")
		cover_tint = Color("#a38a68")
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#182d43")
	sky_mat.sky_horizon_color = Color("#a4a18d")
	if selected_map == "frost":
		sky_mat.sky_top_color = Color("#203c55")
		sky_mat.sky_horizon_color = Color("#c1d5d8")
	elif selected_map == "ruins":
		sky_mat.sky_top_color = Color("#493c34")
		sky_mat.sky_horizon_color = Color("#d0a879")
	sky_mat.ground_bottom_color = Color("#1b2528")
	sky_mat.ground_horizon_color = Color("#6c776d")
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#9bb4c7")
	environment.ambient_light_energy = 0.42 if graphics_preset == 0 else (0.78 if graphics_preset == 2 else 0.58)
	environment.ssao_enabled = graphics_preset >= 1
	environment.ssao_radius = 1.4 if graphics_preset == 2 else 0.8
	environment.ssao_intensity = 2.0 if graphics_preset == 2 else 1.0
	environment.glow_enabled = graphics_preset == 2
	environment.fog_enabled = true
	environment.fog_light_color = Color("#9aa9a6")
	environment.fog_density = (0.004 if graphics_preset == 0 else (0.008 if graphics_preset == 2 else 0.006)) if selected_map != "frost" else (0.008 if graphics_preset == 0 else 0.012)
	if selected_map == "frost":
		environment.fog_light_color = Color("#b9d0d9")
	elif selected_map == "ruins":
		environment.fog_light_color = Color("#c5a783")
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35 if selected_map != "ruins" else 1.55
	sun.light_color = Color("#c8e5f2") if selected_map == "frost" else (Color("#ffd3a0") if selected_map == "ruins" else Color("#fff1d4"))
	sun.shadow_enabled = graphics_preset >= 1
	sun.directional_shadow_max_distance = 85.0 if graphics_preset == 2 else 42.0
	sun.shadow_bias = 0.035 if graphics_preset == 2 else 0.055
	sun.shadow_normal_bias = 1.2 if graphics_preset == 2 else 1.8
	sun.light_angular_distance = 0.45 if graphics_preset == 2 else 0.0
	_build_map_lighting()
	add_child(sun)

	_box("Ground", Vector3(0, -0.5, 0), Vector3(54, 1, 54), ground_tint)
	_box("North wall", Vector3(0, 2, -27), Vector3(54, 4, 1), wall_tint)
	_box("South wall", Vector3(0, 2, 27), Vector3(54, 4, 1), Color("#46525a"))
	_box("West wall", Vector3(-27, 2, 0), Vector3(1, 4, 54), wall_tint)
	_box("East wall", Vector3(27, 2, 0), Vector3(1, 4, 54), Color("#46525a"))

	# Two-lane training yard with cover, passages and raised platforms.
	_box("Central divider", Vector3(0, 1.1, 0), Vector3(2.2, 2.2, 18), Color("#70746d"))
	_box("West container", Vector3(-12, 1.2, -7), Vector3(7, 2.4, 4), Color("#31586a"))
	_box("East container", Vector3(12, 1.2, 7), Vector3(7, 2.4, 4), Color("#76563e"))
	_box("North cover A", Vector3(-8, 0.8, -17), Vector3(4, 1.6, 2), cover_tint)
	_box("North cover B", Vector3(8, 0.8, -17), Vector3(4, 1.6, 2), Color("#777b72"))
	_box("South cover A", Vector3(-8, 0.8, 17), Vector3(4, 1.6, 2), Color("#777b72"))
	_box("South cover B", Vector3(8, 0.8, 17), Vector3(4, 1.6, 2), Color("#777b72"))
	_box("West barrier", Vector3(-19, 1.0, 2), Vector3(2, 2, 8), cover_tint)
	_box("East barrier", Vector3(19, 1.0, -2), Vector3(2, 2, 8), Color("#6d716a"))
	_box("West spawn pad", Vector3(-20, 0.025, 20), Vector3(9, 0.05, 8), Color("#344e57"))
	_box("East spawn pad", Vector3(20, 0.025, -20), Vector3(9, 0.05, 8), Color("#5b473a"))
	for lane in range(7):
		_box("Lane marking %d" % lane, Vector3(-3.8, 0.012, -21.0 + lane * 6.8), Vector3(0.12, 0.025, 2.2), Color("#b7b7a0"))
		_box("Lane marking B %d" % lane, Vector3(3.8, 0.012, -21.0 + lane * 6.8), Vector3(0.12, 0.025, 2.2), Color("#b7b7a0"))
	for i in range(6):
		var crate_x := -18.0 + float(i % 3) * 18.0
		var crate_z := -8.0 + float(i / 3) * 16.0
		_box("Supply crate %d" % i, Vector3(crate_x, 0.65, crate_z), Vector3(1.4, 1.3, 1.4), Color("#806b4d"))

	if selected_map == "frost":
		_box("Ice ridge A", Vector3(-18, 0.55, 0), Vector3(3, 1.1, 12), Color("#b7d3dc"))
		_box("Ice ridge B", Vector3(18, 0.55, 0), Vector3(3, 1.1, 12), Color("#a8c8d4"))
	elif selected_map == "ruins":
		_box("Broken ruin A", Vector3(-15, 1.1, 0), Vector3(2, 2.2, 13), Color("#8c7254"))
		_box("Broken ruin B", Vector3(15, 1.1, 0), Vector3(2, 2.2, 13), Color("#9a805e"))
	for i in range(12):
		var x := -21.0 + float(i % 4) * 14.0
		var z := -21.0 + float(i / 4) * 20.0
		_box("Pillar_%02d" % i, Vector3(x, 1.5, z), Vector3(1.2, 3, 1.2), Color("#343f46"))
	_build_map_details(ground_tint, cover_tint)
	_build_nature_and_sky()
	_build_street_lamps()


func _build_map_lighting() -> void:
	if graphics_preset < 2:
		return
	var light_color := Color("#9bdcf2") if selected_map == "frost" else (Color("#ffc58c") if selected_map == "ruins" else Color("#c5f2d5"))
	for i in range(3):
		var area_light := OmniLight3D.new()
		area_light.position = Vector3(-16.0 + float(i) * 16.0, 5.5, -15.0 if i % 2 == 0 else 15.0)
		area_light.light_color = light_color
		area_light.light_energy = 0.55
		area_light.omni_range = 11.0
		area_light.shadow_enabled = i == 1
		add_child(area_light)

func _build_map_details(ground_tint: Color, cover_tint: Color) -> void:
	# Decorative perimeter, layered structures and landmark silhouettes.
	for i in range(8):
		var x := -21.0 + float(i) * 6.0
		_add_prop("Perimeter light %d" % i, Vector3(x, 2.5, -25.8), Vector3(0.16, 4.8, 0.16), Color("#26343a"), "box")
		_add_prop("Perimeter lamp %d" % i, Vector3(x, 4.95, -25.8), Vector3(0.42, 0.18, 0.42), Color("#f2d99b"), "box", true)
	if selected_map == "frost":
		# Frost Depot: loading bays, icy berms and cold industrial landmarks.
		for i in range(4):
			var x := -18.0 + float(i) * 12.0
			_box("Frost loading bay %d" % i, Vector3(x, 1.4, -22.5), Vector3(5.0, 2.8, 1.0), Color("#526f7e"))
			_add_prop("Frost roof beam %d" % i, Vector3(x, 2.95, -22.5), Vector3(5.4, 0.18, 1.3), Color("#9bb8c4"))
		for i in range(18):
			var x := -23.0 + float(i % 6) * 9.0
			var z := -14.0 + float(i / 6) * 13.0
			_add_prop("Ice shard %d" % i, Vector3(x, 0.65, z), Vector3(0.45, 1.3, 0.45), Color("#b9dce5"), "cone")
		_add_prop("Cold storage tower", Vector3(0, 5.0, -25.0), Vector3(4.0, 10.0, 4.0), Color("#435d6a"))
	elif selected_map == "ruins":
		# Dust Ruins: broken walls, pillars and weathered stone fragments.
		for i in range(5):
			var x := -20.0 + float(i) * 10.0
			_box("Ruins wall fragment %d" % i, Vector3(x, 1.0 + float(i % 2) * 0.45, -23.0), Vector3(3.2, 2.0 + float(i % 2), 0.7), Color("#8d7659"))
			_add_prop("Ruins column %d" % i, Vector3(x, 2.0, 22.5), Vector3(0.8, 4.0, 0.8), Color("#b09a78"))
		for i in range(14):
			var x := -22.0 + float(i % 7) * 7.0
			var z := -12.0 + float(i / 7) * 24.0
			_add_prop("Stone debris %d" % i, Vector3(x, 0.28, z), Vector3(1.0, 0.55, 0.8), Color("#927b60"), "rock")
		_add_prop("Ruins arch left", Vector3(-5.0, 2.2, -21.0), Vector3(0.7, 4.4, 0.7), Color("#aa9270"))
		_add_prop("Ruins arch right", Vector3(5.0, 2.2, -21.0), Vector3(0.7, 4.4, 0.7), Color("#aa9270"))
		_add_prop("Ruins arch top", Vector3(0.0, 4.3, -21.0), Vector3(10.7, 0.7, 0.8), Color("#aa9270"))
	else:
		# Training Yard: stacked containers, painted lane pads and metal gantries.
		for i in range(4):
			var x := -18.0 + float(i) * 12.0
			_box("Yard container stack %d" % i, Vector3(x, 2.55, 10.0), Vector3(5.0, 2.3, 2.6), Color("#315b70") if i % 2 == 0 else Color("#786047"))
			_add_prop("Yard container rib %d" % i, Vector3(x, 2.55, 8.65), Vector3(4.7, 1.9, 0.08), Color("#a6b1b0"))
		for i in range(10):
			var x := -22.0 + float(i) * 4.8
			_add_prop("Yard bollard %d" % i, Vector3(x, 0.55, -3.0), Vector3(0.28, 1.1, 0.28), Color("#d4b76c"))
	# Scattered low-profile props make the floor less empty without blocking paths.
	for i in range(16):
		var x := -22.0 + float((i * 7) % 11) * 4.2
		var z := -19.0 + float((i * 5) % 9) * 4.6
		if absf(x) > 5.0 or absf(z) > 5.0:
			_add_prop("Ground detail %d" % i, Vector3(x, 0.12, z), Vector3(0.55, 0.22, 0.42), ground_tint.darkened(0.22), "rock")


func _build_nature_and_sky() -> void:
	# Soft volumetric-looking cloud clusters above the arena.
	for i in range(7):
		var x := -34.0 + float(i) * 11.0
		var z := -30.0 if i % 2 == 0 else 30.0
		var y := 19.0 + float(i % 3) * 2.2
		_add_cloud(Vector3(x, y, z), 1.0 + float(i % 3) * 0.18)
	# Trees and shrubs stay near the outer boundary so combat lanes remain clear.
	for i in range(12):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -22.0 + float(i / 2) * 8.0
		var x := side * (23.0 + float(i % 3) * 0.8)
		if selected_map == "frost":
			_add_pine(Vector3(x, 0.0, z), 0.82 + float(i % 4) * 0.12, Color("#547b8b"))
		elif selected_map == "ruins":
			_add_desert_plant(Vector3(x, 0.0, z), 0.8 + float(i % 3) * 0.16)
		else:
			_add_tree(Vector3(x, 0.0, z), 0.85 + float(i % 4) * 0.12)
	# Smaller vegetation and ground cover.
	for i in range(26):
		var x := -23.0 + float((i * 9) % 13) * 3.7
		var z := -22.0 + float((i * 7) % 12) * 3.8
		if absf(x) > 19.0 or absf(z) > 20.0:
			if selected_map == "frost":
				_add_prop("Snow mound %d" % i, Vector3(x, 0.18, z), Vector3(0.7, 0.32, 0.65), Color("#c6dce1"), "rock")
			elif selected_map == "ruins":
				_add_desert_plant(Vector3(x, 0.0, z), 0.42)
			else:
				_add_shrub(Vector3(x, 0.0, z), 0.55 + float(i % 3) * 0.12)

func _build_street_lamps() -> void:
	var lamp_tint := Color("#e8d9a8") if selected_map != "frost" else Color("#b9e6f4")
	for i in range(8):
		var x := -21.0 + float(i % 4) * 14.0
		var z := -18.0 if i < 4 else 18.0
		_add_prop("Lamp post %d" % i, Vector3(x, 3.0, z), Vector3(0.14, 6.0, 0.14), Color("#202a30"))
		_add_prop("Lamp arm %d" % i, Vector3(x + 0.65, 5.75, z), Vector3(1.35, 0.12, 0.12), Color("#202a30"))
		_add_prop("Lamp shade %d" % i, Vector3(x + 1.18, 5.62, z), Vector3(0.55, 0.18, 0.42), Color("#303c42"))
		_add_prop("Lamp bulb %d" % i, Vector3(x + 1.18, 5.48, z), Vector3(0.28, 0.12, 0.28), lamp_tint, "box", true)
		if graphics_preset >= 1:
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(x + 1.18, 5.25, z)
			lamp.light_color = lamp_tint
			lamp.light_energy = 0.65 if graphics_preset == 1 else 1.0
			lamp.omni_range = 7.0 if graphics_preset == 1 else 10.0
			lamp.shadow_enabled = graphics_preset == 2 and i % 2 == 0
			add_child(lamp)

func _add_tree(pos: Vector3, scale_factor: float, leaf_color: Color = Color("#426b4b")) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = 3.0
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 1.5 * scale_factor, 0)
	trunk.scale = Vector3.ONE * scale_factor
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if graphics_preset >= 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("#594331")
	bark.roughness = 1.0
	trunk.material_override = bark
	add_child(trunk)
	for j in range(3):
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.25 - float(j) * 0.16
		crown_mesh.height = 2.0
		crown.mesh = crown_mesh
		crown.position = pos + Vector3(0, (2.8 + float(j) * 0.55) * scale_factor, 0)
		crown.scale = Vector3(1.0, 0.92, 1.0) * scale_factor
		crown.cast_shadow = trunk.cast_shadow
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = leaf_color.lightened(float(j) * 0.045)
		leaves.roughness = 0.94
		crown.material_override = leaves
		add_child(crown)

func _add_pine(pos: Vector3, scale_factor: float, leaf_color: Color) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.08
	trunk_mesh.bottom_radius = 0.2
	trunk_mesh.height = 2.0
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, scale_factor, 0)
	trunk.scale = Vector3.ONE * scale_factor
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("#4d5551")
	trunk.material_override = bark
	add_child(trunk)
	for j in range(3):
		_add_prop("Pine crown", pos + Vector3(0, (1.5 + float(j) * 0.85) * scale_factor, 0), Vector3((1.15 - float(j) * 0.2) * scale_factor, 1.65 * scale_factor, (1.15 - float(j) * 0.2) * scale_factor), leaf_color.lightened(float(j) * 0.05), "cone")

func _add_desert_plant(pos: Vector3, scale_factor: float) -> void:
	_add_prop("Desert scrub", pos + Vector3(0, 0.42 * scale_factor, 0), Vector3(0.24 * scale_factor, 0.85 * scale_factor, 0.24 * scale_factor), Color("#657044"))
	for side in [-1.0, 1.0]:
		_add_prop("Dry branch", pos + Vector3(side * 0.24 * scale_factor, 0.48 * scale_factor, 0), Vector3(0.12 * scale_factor, 0.62 * scale_factor, 0.12 * scale_factor), Color("#8d8656"), "cone")

func _add_shrub(pos: Vector3, scale_factor: float) -> void:
	for j in range(3):
		_add_prop("Leafy shrub", pos + Vector3((float(j) - 1.0) * 0.28 * scale_factor, 0.28 * scale_factor, 0), Vector3(0.42 * scale_factor, 0.62 * scale_factor, 0.42 * scale_factor), Color("#456b48").lightened(float(j) * 0.07), "rock")

func _add_cloud(pos: Vector3, scale_factor: float) -> void:
	for j in range(4):
		var cloud := MeshInstance3D.new()
		var cloud_mesh := SphereMesh.new()
		cloud_mesh.radius = 1.0
		cloud_mesh.height = 1.5
		cloud.mesh = cloud_mesh
		cloud.position = pos + Vector3((float(j) - 1.5) * 1.25 * scale_factor, sin(float(j) * 1.4) * 0.35, cos(float(j) * 1.2) * 0.32)
		cloud.scale = Vector3(1.8, 0.72, 0.92) * scale_factor
		var cloud_mat := StandardMaterial3D.new()
		cloud_mat.albedo_color = Color("#e4edf0") if selected_map != "ruins" else Color("#d7b995")
		cloud_mat.roughness = 1.0
		cloud.material_override = cloud_mat
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cloud)

func _add_prop(label: String, pos: Vector3, dimensions: Vector3, tint: Color, shape_kind: String = "box", emissive: bool = false) -> void:
	var prop := MeshInstance3D.new()
	prop.name = label
	if shape_kind == "cone":
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.0
		mesh.bottom_radius = dimensions.x
		mesh.height = dimensions.y
		prop.mesh = mesh
	elif shape_kind == "rock":
		var mesh := SphereMesh.new()
		mesh.radius = 0.5
		mesh.height = 0.55
		prop.mesh = mesh
	else:
		var mesh := BoxMesh.new()
		mesh.size = dimensions
		prop.mesh = mesh
	prop.position = pos
	prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if graphics_preset >= 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	prop.scale = Vector3.ONE if shape_kind != "rock" else Vector3(dimensions.x, dimensions.y, dimensions.z)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.88
	if emissive:
		mat.emission_enabled = true
		mat.emission = tint
		mat.emission_energy_multiplier = 1.4
	prop.material_override = mat
	add_child(prop)

func _box(label: String, pos: Vector3, size: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material_key := tint.to_html()
	if not material_cache.has(material_key):
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.frequency = 0.075
		noise.fractal_octaves = 3
		var texture := NoiseTexture2D.new()
		texture.width = 96
		texture.height = 96
		texture.seamless = true
		texture.noise = noise
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.albedo_texture = texture
		mat.roughness = 0.9
		material_cache[material_key] = mat
	mesh.material_override = material_cache[material_key]
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_player() -> void:
	var cosmetic_cfg := ConfigFile.new()
	if cosmetic_cfg.load("user://restrike_cosmetics.cfg") == OK:
		equipped_cosmetic = str(cosmetic_cfg.get_value("cosmetics", "equipped", "urban_ops"))
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.05, 20)
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.9
	capsule.shape = shape
	player_capsule = shape
	player_collision = capsule
	player.add_child(capsule)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.58, 0)
	camera.current = true
	camera.fov = 82
	player.add_child(camera)
	var weapon := MeshInstance3D.new()
	var weapon_mesh := BoxMesh.new()
	weapon_mesh.size = Vector3(0.16, 0.16, 0.62)
	weapon.mesh = weapon_mesh
	weapon.position = Vector3(0.28, -0.24, -0.52)
	weapon_model = weapon
	weapon_rest_position = weapon.position
	var weapon_mat := StandardMaterial3D.new()
	weapon_mat.albedo_color = Color("#202a32")
	weapon_mat.metallic = 0.72
	weapon_mat.roughness = 0.3
	weapon.material_override = weapon_mat
	camera.add_child(weapon)
	var glove_color := hand_color
	_add_view_arm(camera, Vector3(-0.30, -0.38, -0.48), glove_color, false)
	_add_view_arm(camera, Vector3(0.12, -0.39, -0.62), glove_color, true)
	var barrel := MeshInstance3D.new()
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.035
	barrel_mesh.bottom_radius = 0.035
	barrel_mesh.height = 0.34
	barrel.mesh = barrel_mesh
	barrel.rotation_degrees.x = 90
	barrel.position = Vector3(0.28, -0.22, -0.94)
	barrel.material_override = weapon_mat
	camera.add_child(barrel)
	var sight := MeshInstance3D.new()
	var sight_mesh := BoxMesh.new()
	sight_mesh.size = Vector3(0.08, 0.09, 0.12)
	sight.mesh = sight_mesh
	sight.position = Vector3(0.28, -0.12, -0.56)
	sight.material_override = weapon_mat
	camera.add_child(sight)
	muzzle_light = OmniLight3D.new()
	muzzle_light.position = Vector3(0.28, -0.22, -1.12)
	muzzle_light.light_color = Color("#ffcf83")
	muzzle_light.light_energy = 0.0
	muzzle_light.omni_range = 3.5
	camera.add_child(muzzle_light)
	muzzle_timer = Timer.new()
	muzzle_timer.one_shot = true
	muzzle_timer.wait_time = 0.055
	muzzle_timer.timeout.connect(func(): muzzle_light.light_energy = 0.0)
	add_child(muzzle_timer)
	add_child(player)

func _build_bots() -> void:
	var spots := [Vector3(-17, 1, -18), Vector3(17, 1, -18), Vector3(-17, 1, 16), Vector3(17, 1, 16), Vector3(0, 1, -21)]
	for i in range(BOT_COUNT):
		_spawn_bot(spots[i])

func _spawn_bot(pos: Vector3) -> void:
	var bot := CharacterBody3D.new()
	bot.name = "TrainingBot"
	bot.position = pos
	bot.set_meta("hp", 100)
	bot.set_meta("attack_clock", randf_range(1.0, 3.0))
	var shape_node := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	shape_node.shape = capsule
	bot.add_child(shape_node)
	var outfit_color := _equipped_color()
	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.34
	mesh.height = 1.25
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.25
	var mat := StandardMaterial3D.new()
	mat.albedo_color = outfit_color
	mat.roughness = 0.82
	body_mesh.material_override = mat
	bot.add_child(body_mesh)
	_add_bot_part(bot, Vector3(0.0, 0.78, 0.0), Vector3(0.62, 0.34, 0.34), Color("#26333d"))
	_add_bot_part(bot, Vector3(-0.43, 0.28, 0.0), Vector3(0.18, 0.72, 0.2), outfit_color.darkened(0.18))
	_add_bot_part(bot, Vector3(0.43, 0.28, 0.0), Vector3(0.18, 0.72, 0.2), outfit_color.darkened(0.18))
	_add_bot_part(bot, Vector3(-0.16, -0.58, 0.0), Vector3(0.22, 0.68, 0.24), Color("#26333d"))
	_add_bot_part(bot, Vector3(0.16, -0.58, 0.0), Vector3(0.22, 0.68, 0.24), Color("#26333d"))
	_add_bot_part(bot, Vector3(0.0, 0.45, 0.22), Vector3(0.42, 0.52, 0.18), Color("#344d5b"))
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position.y = 1.02
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color("#d4ad8c")
	head.material_override = head_mat
	bot.add_child(head)
	add_child(bot)
	bots.append(bot)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)

	var top := Panel.new()
	top.position = Vector2(18, 16)
	top.size = Vector2(370, 54)
	top.add_theme_stylebox_override("panel", _panel_style(Color("#101b28dd")))
	root.add_child(top)
	score_label = _label("ELIMINATIONS  0", 17, Color("#e8f2f7"))
	score_label.position = Vector2(16, 12)
	top.add_child(score_label)
	timer_label = _label("01:40", 19, Color("#d8e8ef"))
	timer_label.position = Vector2(285, 12)
	top.add_child(timer_label)
	wave_label = _label("WAVE 1 / 3", 14, Color("#7fd4e8"))
	wave_label.position = Vector2(150, 17)
	top.add_child(wave_label)

	var bottom := Panel.new()
	bottom.position = Vector2(18, 650)
	bottom.size = Vector2(280, 62)
	bottom.add_theme_stylebox_override("panel", _panel_style(Color("#101b28dd")))
	root.add_child(bottom)
	health_label = _label("♥  100", 22, Color("#79e0a4"))
	health_label.position = Vector2(18, 16)
	bottom.add_child(health_label)
	ammo_label = _label("30 / 90", 22, Color("#f0d58b"))
	ammo_label.position = Vector2(160, 16)
	bottom.add_child(ammo_label)

	var restart_btn := _make_button("RESTART", Vector2(-132, 18), Vector2(112, 42), root)
	restart_btn.anchor_left = 1.0
	restart_btn.anchor_right = 1.0
	restart_btn.pressed.connect(func(): get_tree().reload_current_scene())

	message_label = _label("TRAINING YARD  •  ELIMINATE THE HOSTILES", 16, Color("#e6eef4"))
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-220, 82)
	message_label.size = Vector2(440, 32)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(message_label)

	crosshair_label = _label("+", crosshair_size, crosshair_color)
	crosshair_label.set_anchors_preset(Control.PRESET_CENTER)
	crosshair_label.position = Vector2(-10, -23)
	crosshair_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	crosshair_label.add_theme_constant_override("shadow_offset_x", 1)
	crosshair_label.add_theme_constant_override("shadow_offset_y", 1)
	root.add_child(crosshair_label)

	var fire := _make_button("FIRE", Vector2(-148, -148), Vector2(118, 118), root)
	fire.anchor_left = 1.0
	fire.anchor_right = 1.0
	fire.anchor_top = 1.0
	fire.anchor_bottom = 1.0
	fire.button_down.connect(func(): fire_held = true)
	fire.button_up.connect(func(): fire_held = false)
	fire_button = fire
	fire.visible = mobile_mode

	var reload_btn := _make_button("RELOAD", Vector2(-285, -86), Vector2(112, 54), root)
	reload_btn.anchor_left = 1.0
	reload_btn.anchor_right = 1.0
	reload_btn.anchor_top = 1.0
	reload_btn.anchor_bottom = 1.0
	reload_btn.pressed.connect(_reload)
	reload_btn.visible = mobile_mode

	var jump_btn := _make_button("JUMP", Vector2(-150, -275), Vector2(100, 54), root)
	jump_btn.anchor_left = 1.0
	jump_btn.anchor_right = 1.0
	jump_btn.anchor_top = 1.0
	jump_btn.anchor_bottom = 1.0
	jump_btn.pressed.connect(_jump)
	jump_btn.visible = mobile_mode

	var crouch_btn := _make_button("CROUCH", Vector2(-270, -210), Vector2(100, 48), root)
	crouch_btn.anchor_left = 1.0
	crouch_btn.anchor_right = 1.0
	crouch_btn.anchor_top = 1.0
	crouch_btn.anchor_bottom = 1.0
	crouch_btn.button_down.connect(func(): crouch_held = true)
	crouch_btn.button_up.connect(func(): crouch_held = false)
	crouch_btn.visible = mobile_mode

	var hint_text := "LEFT TOUCH: MOVE   RIGHT TOUCH: LOOK" if mobile_mode else "WASD: MOVE   SHIFT: QUIET WALK   CTRL: CROUCH   MOUSE: AIM / FIRE   R: RELOAD   SPACE: JUMP"
	var hint := _label(hint_text, 12, Color("#93a9b9"))
	hint.position = Vector2(18, 728)
	root.add_child(hint)

func _panel_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("#456176")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	return style

func _label(text_value: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	return label

func _make_button(caption: String, pos: Vector2, dimensions: Vector2, parent: Control) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = dimensions
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#24475ddd")))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#32658add")))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#477da0ee")))
	parent.add_child(button)
	return button

func _process(delta: float) -> void:
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	time_left = maxf(0.0, time_left - delta)
	if is_instance_valid(timer_label):
		timer_label.text = "%02d:%02d" % [int(time_left) / 60, int(time_left) % 60]
	if fire_held:
		_try_fire()
	_update_hud()
	if time_left <= 0.0:
		if not result_saved:
			message_label.text = "ROUND COMPLETE  •  ELIMINATIONS: %d" % score
			_save_match_result(false)
			_show_results("TIME EXPIRED")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var input_dir := Vector2.ZERO
	if mobile_mode:
		input_dir = joystick
	else:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := PLAYER_SPEED
	var crouching := crouch_held or Input.is_key_pressed(KEY_CTRL)
	var quiet_walking := Input.is_key_pressed(KEY_SHIFT)
	player_capsule.height = 1.25 if crouching else 1.9
	player_collision.position.y = -0.28 if crouching else 0.0
	camera.position.y = 0.28 if crouching else 0.58
	if crouching:
		speed *= 0.55
	elif quiet_walking:
		speed *= 0.62
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = -0.5
	player.move_and_slide()
	var movement_amount := Vector2(player.velocity.x, player.velocity.z).length()
	if movement_amount > 0.2:
		weapon_bob_clock += delta * (14.0 if speed > PLAYER_SPEED else 9.0)
	var bob := Vector3(sin(weapon_bob_clock) * 0.012, absf(cos(weapon_bob_clock)) * 0.014, 0.0) if movement_amount > 0.2 else Vector3.ZERO
	weapon_recoil = move_toward(weapon_recoil, 0.0, delta * 0.48)
	if is_instance_valid(weapon_model):
		var weapon_target := weapon_rest_position + bob + Vector3(0, 0, weapon_recoil)
		weapon_model.position = weapon_model.position.lerp(weapon_target, delta * 10.0)
	for arm in view_arms:
		if is_instance_valid(arm):
			arm.scale = Vector3.ONE * hand_scale
			arm.position.x = float(arm.get_meta("base_x")) + hand_offset_x
			arm.position.y = float(arm.get_meta("base_y")) + hand_offset_y
	_update_bots(delta)

func _update_bots(delta: float) -> void:
	for bot in bots:
		if not is_instance_valid(bot):
			continue
		var to_player := player.global_position - bot.global_position
		var distance := to_player.length()
		if distance > 5.0:
			var dir := to_player.normalized()
			bot.velocity.x = dir.x * 1.35
			bot.velocity.z = dir.z * 1.35
			bot.look_at(Vector3(player.global_position.x, bot.global_position.y, player.global_position.z))
		else:
			bot.velocity.x = move_toward(bot.velocity.x, 0.0, 3.0 * delta)
			bot.velocity.z = move_toward(bot.velocity.z, 0.0, 3.0 * delta)
			var clock := float(bot.get_meta("attack_clock")) - delta
			if clock <= 0.0:
				health = maxi(0, health - 5)
				clock = 2.2
				if health == 0:
					message_label.text = "YOU ARE DOWN"
				_show_results("MATCH FAILED")
			bot.set_meta("attack_clock", clock)
		bot.velocity.y = -0.5
		bot.move_and_slide()

func _try_fire() -> void:
	if fire_cooldown > 0.0:
		return
	if reloading or ammo <= 0 or time_left <= 0.0:
		if ammo <= 0 and not reloading:
			_reload()
		return
	ammo -= 1
	weapon_recoil = 0.055
	if is_instance_valid(muzzle_light):
		muzzle_light.light_energy = 2.0
		muzzle_timer.start()
	fire_cooldown = 0.115
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 120.0)
	query.exclude = [player]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		for bot in bots:
			if is_instance_valid(bot) and bot == hit.collider:
				_damage_bot(bot)
				break
	_update_hud()

func _damage_bot(bot: CharacterBody3D) -> void:
	var hp := int(bot.get_meta("hp")) - 34
	if hp <= 0:
		bots.erase(bot)
		bot.queue_free()
		score += 1
		message_label.text = "TARGET ELIMINATED"
		if bots.is_empty():
			if wave < 3:
				message_label.text = "WAVE CLEARED  •  PREPARE FOR NEXT WAVE"
				_start_next_wave()
			else:
				message_label.text = "ALL WAVES CLEARED  •  ROUND COMPLETE"
				_save_match_result(true)
				_show_results("VICTORY")
	else:
		bot.set_meta("hp", hp)
		message_label.text = "HIT  •  %d HP LEFT" % hp

func _start_next_wave() -> void:
	if wave_pending:
		return
	wave_pending = true
	await get_tree().create_timer(3.0).timeout
	if time_left <= 0.0 or not is_instance_valid(player):
		wave_pending = false
		return
	wave += 1
	wave_label.text = "WAVE %d / 3" % wave
	var spots := [Vector3(-17, 1, -18), Vector3(17, 1, -18), Vector3(-17, 1, 16), Vector3(17, 1, 16), Vector3(0, 1, -21)]
	for spot in spots:
		_spawn_bot(spot)
	wave_pending = false
	message_label.text = "WAVE %d  •  HOSTILES INBOUND" % wave

func _reload() -> void:
	if reloading or ammo >= 30 or reserve <= 0:
		return
	reloading = true
	message_label.text = "RELOADING..."
	await get_tree().create_timer(1.35).timeout
	var needed := 30 - ammo
	var loaded := mini(needed, reserve)
	ammo += loaded
	reserve -= loaded
	reloading = false
	_update_hud()

func _jump() -> void:
	if player.is_on_floor():
		player.velocity.y = 7.2

func _update_hud() -> void:
	if is_instance_valid(health_label):
		health_label.text = "♥  %d" % health
	if is_instance_valid(ammo_label):
		ammo_label.text = "%02d / %02d" % [ammo, reserve]
	if is_instance_valid(score_label):
		score_label.text = "ELIMINATIONS  %d" % score

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		fire_held = event.pressed
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_R:
			_reload()
		elif event.keycode == KEY_SPACE:
			_jump()
	elif event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and move_touch == -1:
				move_touch = event.index
				move_origin = event.position
			elif look_touch == -1:
				look_touch = event.index
				last_look = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				joystick = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			joystick = ((event.position - move_origin) / 82.0).limit_length(1.0)
		elif event.index == look_touch:
			_rotate_view(event.relative)

func _rotate_view(relative: Vector2) -> void:
	player.rotate_y(-relative.x * look_sens)
	camera.rotate_x(-relative.y * look_sens)

func _load_game_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		look_sens = float(cfg.get_value("controls", "sensitivity", 0.0022))
		graphics_preset = int(cfg.get_value("graphics", "preset", 1))
		hand_scale = float(cfg.get_value("hands", "scale", 1.0))
		hand_offset_x = float(cfg.get_value("hands", "offset_x", 0.0))
		hand_offset_y = float(cfg.get_value("hands", "offset_y", 0.0))
		var palette := str(cfg.get_value("hands", "color", "cosmetic"))
		hand_color = _hand_palette(palette)
		crosshair_size = int(cfg.get_value("crosshair", "size", 28))
		crosshair_color = _crosshair_palette(str(cfg.get_value("crosshair", "color", "white")))

func _save_match_result(won: bool) -> void:
	if result_saved:
		return
	result_saved = true
	var cfg := ConfigFile.new()
	cfg.load(PROFILE_PATH)
	cfg.set_value("stats", "matches", int(cfg.get_value("stats", "matches", 0)) + 1)
	cfg.set_value("stats", "wins", int(cfg.get_value("stats", "wins", 0)) + (1 if won else 0))
	cfg.set_value("stats", "eliminations", int(cfg.get_value("stats", "eliminations", 0)) + score)
	cfg.save(PROFILE_PATH)
	camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-82), deg_to_rad(82))


func _equipped_color() -> Color:
	var colors := {
		"urban_ops": Color("#66818a"), "arctic_guard": Color("#b7cbd0"),
		"desert_wanderer": Color("#b58a58"), "forest_line": Color("#54745a"),
		"neon_grid": Color("#56d6c8"), "carbon_weave": Color("#343c49"),
		"signal_red": Color("#bd5550"), "night_kit": Color("#313b61"),
		"storm_gloves": Color("#536b83"), "ember_gloves": Color("#b95d42"),
		"field_agent": Color("#526c5b"), "urban_agent": Color("#586779")
	}
	return colors.get(equipped_cosmetic, Color("#66818a"))

func _add_view_arm(parent: Node3D, pos: Vector3, tint: Color, right_side: bool) -> void:
	var sleeve := MeshInstance3D.new()
	var sleeve_mesh := CapsuleMesh.new()
	sleeve_mesh.radius = 0.105
	sleeve_mesh.height = 0.62
	sleeve.mesh = sleeve_mesh
	sleeve.rotation.x = deg_to_rad(90)
	sleeve.position = pos
	sleeve.set_meta("base_x", pos.x)
	sleeve.set_meta("base_y", pos.y)
	var sleeve_mat := StandardMaterial3D.new()
	sleeve_mat.albedo_color = tint.darkened(0.18)
	sleeve_mat.roughness = 0.92
	sleeve.material_override = sleeve_mat
	parent.add_child(sleeve)
	view_arms.append(sleeve)
	var glove := MeshInstance3D.new()
	var glove_mesh := SphereMesh.new()
	glove_mesh.radius = 0.115
	glove_mesh.height = 0.22
	glove.mesh = glove_mesh
	glove.position = pos + Vector3(0.0, -0.015, -0.30)
	var glove_mat := StandardMaterial3D.new()
	glove_mat.albedo_color = tint
	glove_mat.roughness = 0.78
	glove.material_override = glove_mat
	parent.add_child(glove)
	view_arms.append(glove)
	glove.set_meta("base_x", glove.position.x)
	glove.set_meta("base_y", glove.position.y)

func _add_bot_part(parent: Node3D, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	part.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.86
	part.material_override = mat
	parent.add_child(part)

func _show_results(result_title: String) -> void:
	if hud.get_node_or_null("MatchResults") != null:
		return
	var overlay := Control.new()
	overlay.name = "MatchResults"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.04, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 280)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-215, -140)
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#102131ee")))
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var heading := _label(result_title, 30, Color("#f2f7fb"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	var stats := _label("ELIMINATIONS  %d     WAVE  %d / 3" % [score, wave], 17, Color("#83d5ec"))
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(stats)
	var retry := _make_button("PLAY AGAIN", Vector2.ZERO, Vector2(350, 52), box)
	retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	retry.pressed.connect(func(): get_tree().reload_current_scene())
	var menu := _make_button("MAIN MENU", Vector2.ZERO, Vector2(350, 52), box)
	menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_physics_process(false)
	fire_held = false


func _hand_palette(key: String) -> Color:
	var palette := {
		"cosmetic": _equipped_color(), "olive": Color("#65734d"),
		"black": Color("#252b32"), "sand": Color("#b08c61"),
		"blue": Color("#4c718e"), "red": Color("#9d4e4b")
	}
	return palette.get(key, _equipped_color())

func _crosshair_palette(key: String) -> Color:
	var palette := {"white": Color.WHITE, "green": Color("#63f28a"), "cyan": Color("#55e5ff"), "yellow": Color("#ffe36e"), "red": Color("#ff6b6b")}
	return palette.get(key, Color.WHITE)
