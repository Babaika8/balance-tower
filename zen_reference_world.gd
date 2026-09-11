extends Node2D

# Visual-only adapter. The complete game's Camera2D and RigidBody2D remain owners.
const WORLD := preload("res://assets/skins/zen/reference/zen_scene.glb")
const WORLD_PER_PIXEL := 2.6 / 180.0
const PHASES := [
	[0.0, Color("92B2AC"), Color("CFD9CA"), Color("E8D9CF"), Color("FFF6E9")],
	[100.0, Color("9DAFC0"), Color("CBC4D0"), Color("E5D4CA"), Color("FBF3E0")],
	[200.0, Color("5E6796"), Color("9A7E9E"), Color("D98E72"), Color("FF9A5A")],
	[300.0, Color("141B33"), Color("23264A"), Color("3A3560"), Color("E7E9F6")],
]
const PAINT := {"mtn_fuji": Color("D5B9C4"), "mtn_far": Color("E1C9C8"),
	"mtn_near": Color("AAA1B5"), "ground_near": Color("91AA9E")}

var _viewport: SubViewport
var _camera: Camera3D
var _gradient: Gradient
var _materials: Array[Dictionary] = []
var _clouds: Array[Dictionary] = []
var _fuji: Node3D
var _sun: Node3D
var _fuji_y := 0.0
var _sun_y := 0.0
var _time := 0.0


func _ready() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = -20
	add_child(canvas)
	_gradient = Gradient.new()
	_gradient.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	_gradient.colors = PackedColorArray([PHASES[0][1], PHASES[0][2], PHASES[0][3]])
	var sky_texture := GradientTexture2D.new()
	sky_texture.gradient = _gradient
	sky_texture.width = 4
	sky_texture.height = 512
	sky_texture.fill_from = Vector2(0.5, 0.0)
	sky_texture.fill_to = Vector2(0.5, 1.0)
	var sky := TextureRect.new()
	sky.texture = sky_texture
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(sky)

	_viewport = SubViewport.new()
	_viewport.name = "ReferenceZenViewport"
	_viewport.size = Vector2i(720, 1280)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment_node.environment = environment
	_viewport.add_child(environment_node)
	var world := WORLD.instantiate()
	_viewport.add_child(world)
	_prepare_world(world)
	_play_animations(world)
	_camera = Camera3D.new()
	_camera.fov = 24.0
	_camera.near = 1.0
	_camera.far = 1200.0
	_camera.position = Vector3(0, 4, 40)
	_viewport.add_child(_camera)
	_camera.look_at(Vector3(0, 1, 0))
	_camera.make_current()
	var view := TextureRect.new()
	view.texture = _viewport.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(view)
	var credit := Label.new()
	credit.text = "Art: Freepik"
	credit.add_theme_font_size_override("font_size", 12)
	credit.modulate = Color(0.20, 0.25, 0.24, 0.65)
	credit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	credit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	credit.position = Vector2(-100, -22)
	canvas.add_child(credit)


func _prepare_world(node: Node, authored: bool = false) -> void:
	var node_name := String(node.name)
	authored = authored or node_name.begins_with("ref_")
	if node is Node3D:
		if node_name.begins_with("ref_bank_") or node_name.begins_with("ref_ripple_") or node_name == "fuji_snow":
			node.visible = false
		if node_name == "mtn_fuji":
			_fuji = node
			_fuji_y = node.position.y
		if node_name == "sun":
			_sun = node
			_sun_y = node.position.y
		if node_name.begins_with("cloudhi_") or node_name.begins_with("cloudlo_"):
			var high := node_name.begins_with("cloudhi_")
			_clouds.append({"node": node, "x": node.position.x,
				"span": 45.0 if high else 36.0, "speed": (0.22 if high else 0.36) * randf_range(0.7, 1.3),
				"phase": randf() * TAU, "breathe": randf_range(0.10, 0.19)})
	if node is MeshInstance3D:
		for surface in node.mesh.get_surface_count():
			var source := node.get_active_material(surface) as StandardMaterial3D
			var mat := source.duplicate() as StandardMaterial3D if source else StandardMaterial3D.new()
			var day := mat.albedo_color
			if authored and mat.emission_enabled:
				day = mat.emission
			elif PAINT.has(node_name):
				day = PAINT[node_name]
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.emission_enabled = false
			mat.vertex_color_use_as_albedo = false
			mat.albedo_color = day
			node.set_surface_override_material(surface, mat)
			_materials.append({"mat": mat, "day": day, "name": node_name, "authored": authored})
	for child in node.get_children():
		_prepare_world(child, authored)


func _play_animations(world: Node) -> void:
	var players := world.find_children("*", "AnimationPlayer", true, false)
	for original in players:
		for animation_name in original.get_animation_list():
			if animation_name == "RESET":
				continue
			var animation: Animation = original.get_animation(animation_name).duplicate()
			animation.loop_mode = Animation.LOOP_LINEAR
			var library := AnimationLibrary.new()
			library.add_animation("motion", animation)
			var player := AnimationPlayer.new()
			player.root_node = original.root_node
			original.get_parent().add_child(player)
			player.add_animation_library("", library)
			player.play("motion")


func _process(delta: float) -> void:
	if not is_instance_valid(_camera):
		return
	_time += delta
	var game := get_parent()
	if not is_instance_valid(game.camera):
		return
	var view_size := get_viewport().get_visible_rect().size
	var render_scale := minf(1.0, 1280.0 / maxf(view_size.x, view_size.y))
	var target_size := Vector2i(view_size * render_scale)
	if _viewport.size != target_size:
		_viewport.size = target_size
	var climb := maxf(0.0, float(game.start_cam_y) - game.camera.position.y) * WORLD_PER_PIXEL
	_camera.position.y = 4.0 + climb
	_camera.look_at(Vector3(0, _camera.position.y - 3.0, 0))
	if _fuji:
		_fuji.position.y = _fuji_y + 20.0 * smoothstep(16.0, 32.0, climb)
	if _sun:
		_sun.position.y = _sun_y + 122.0 * smoothstep(22.4, 48.0, climb)
	var height := clampf(climb / 0.16, 0.0, 300.0)
	var phase := mini(int(height / 100.0), 2)
	var blend := (height - float(PHASES[phase][0])) / 100.0
	var sky_mid: Color = PHASES[phase][2].lerp(PHASES[phase + 1][2], blend)
	for index in 3:
		_gradient.set_color(index, PHASES[phase][index + 1].lerp(PHASES[phase + 1][index + 1], blend))
	for ink in _materials:
		var color: Color = ink.day
		if ink.name == "sun":
			color = PHASES[phase][4].lerp(PHASES[phase + 1][4], blend)
		elif String(ink.name).begins_with("cloud"):
			color = sky_mid.lightened(0.34)
		else:
			color = color.lerp(Color("4B5479"), maxf(0.0, height - 130.0) / (280.0 if ink.authored else 240.0))
		ink.mat.albedo_color = color
	for cloud in _clouds:
		cloud.node.position.x = wrapf(cloud.x + _time * cloud.speed, -cloud.span * 0.5, cloud.span * 0.5)
		cloud.node.scale.x = 1.0 + cloud.breathe * sin(_time * 0.21 + cloud.phase)
		cloud.node.scale.z = 1.0 + cloud.breathe * 0.45 * sin(_time * 0.17 + cloud.phase * 1.7)
