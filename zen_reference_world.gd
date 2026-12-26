extends Node2D

# Visual-only adapter. The complete game's Camera2D and RigidBody2D remain owners.
const WORLD := preload("res://assets/skins/zen/reference/zen_scene.glb")
const Feedback := preload("res://zen_feedback.gd")
const Coast := preload("res://zen_coast.gd")
const Ascent := preload("res://zen_ascent.gd")
var _ascent := Ascent.new()
var _coast := Coast.new()
var feedback := Feedback.new()
const WORLD_PER_PIXEL := 2.6 / 180.0
const STONE_HEIGHT := 56.0
const NIGHT_PAINT := {"mtn_fuji": Color("394263"), "mtn_far": Color("454B68"),
	"mtn_near": Color("30394F"), "ground_near": Color("2D4544")}
const PHASES := [
	# Camera height in level stones, sky inks, disc, and night lighting.
	[0.0, Color("7BBBC2"), Color("D9E7D1"), Color("FFE0BC"), Color("FFF9D5"), 0.0],
	[10.0, Color("88ADC2"), Color("FFCE94"), Color("FFB18A"), Color("FFF2A5"), 0.0],
	[18.0, Color("806C9F"), Color("F39B89"), Color("FFBE88"), Color("FFDA96"), 0.19],
	[25.0, Color("393660"), Color("916C97"), Color("F19988"), Color("FFE2C1"), 0.60],
	[33.0, Color("111937"), Color("303467"), Color("725384"), Color("FFF6E0"), 1.0],
	[60.0, Color("0F1938"), Color("223D69"), Color("537B95"), Color("DEF5FA"), 1.0],
	[79.0, Color("5F6495"), Color("ED9E9B"), Color("FFD7A0"), Color("FFF2CC"), 0.34],
	[100.0, Color("6CA9C0"), Color("FBE5BF"), Color("FFD397"), Color("FFF9D5"), 0.0],
	[122.0, Color("75BDCA"), Color("D5EED0"), Color("FFDB91"), Color("FFFBD4"), 0.0],
	[145.0, Color("9983B0"), Color("FFB28C"), Color("F78168"), Color("FFECA6"), 0.15],
	[163.0, Color("362A61"), Color("AD6091"), Color("F28272"), Color("FFE4BF"), 0.68],
	[178.0, Color("111937"), Color("383963"), Color("653E6A"), Color("FFF9DD"), 1.0],
	[190.0, Color("182649"), Color("514E81"), Color("995E84"), Color("E0EBFF"), 0.92],
	[205.0, Color("8885AE"), Color("FFD89E"), Color("FA9D69"), Color("FFECC2"), 0.13],
	[214.0, Color("7BAFC3"), Color("FFE1AC"), Color("F3B582"), Color("FFF2C1"), 0.03],
	[224.0, Color("53668E"), Color("BEAED5"), Color("FDC9BE"), Color("FDF4D8"), 0.45],
	[242.0, Color("1D3358"), Color("6385AF"), Color("A4C9DA"), Color("E9F8FF"), 0.82],
	[257.0, Color("242345"), Color("745982"), Color("E38C91"), Color("FBDFD5"), 0.78],
	[277.0, Color("846597"), Color("F8A289"), Color("FFCF91"), Color("FFE59C"), 0.31],
	[300.0, Color("68AAC2"), Color("FFE4AF"), Color("FFD4A0"), Color("FFF8C6"), 0.0],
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
var _stars: Node2D
var _petals: Node2D
var _flowers: Array[Node3D] = []
var _night := 0.0
var _last_height := -1.0
var _lamps: Array[Dictionary] = []
var _grass: ShaderMaterial
var _moon_material: StandardMaterial3D
var _time := 0.0


func _ready() -> void:
	add_child(feedback)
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
	_stars = Node2D.new()
	canvas.add_child(_stars)
	_stars.draw.connect(_draw_stars)
	_ascent.z_index = 1
	canvas.add_child(_ascent)
	# The opaque GLB silhouettes naturally mask the bay as the camera rises.
	canvas.add_child(_coast)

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
	_add_moon_details()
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
	view.material = _landscape_ink()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(view)
	_petals = Node2D.new()
	canvas.add_child(_petals)
	_petals.draw.connect(_draw_petals)


# Outline only the rendered landscape. UI, sky gradient, petals and stones
# are separate canvas items and keep their original treatment.
func _landscape_ink() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform vec4 ink : source_color = vec4(0.161, 0.188, 0.267, 1.0);

float border(vec4 a, vec4 b) {
	vec3 diff = abs(a.rgb - b.rgb);
	return max(abs(a.a - b.a), max(diff.r, max(diff.g, diff.b)));
}

void fragment() {
	vec2 d = TEXTURE_PIXEL_SIZE * 0.68;
	vec2 cross_d = vec2(d.x, -d.y);
	float x = border(texture(TEXTURE, UV - d), texture(TEXTURE, UV + d));
	float y = border(texture(TEXTURE, UV - cross_d), texture(TEXTURE, UV + cross_d));
	float line = smoothstep(0.025, 0.18, max(x, y));
	COLOR = mix(COLOR, ink, 0.61 * line);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _grass_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float seconds;
uniform vec4 grass_color : source_color;

void vertex() {
	float phase = seconds - VERTEX.x * 0.21 - VERTEX.z * 0.1;
	float wind = 0.19 * sin(phase * 1.05) + 0.07 * sin(phase * 1.58 - 0.6);
	VERTEX.x += max(VERTEX.y, 0.0) * wind;
}

void fragment() {
	ALBEDO = grass_color.rgb;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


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
		if node_name.begins_with("ref_blossom_joint_"):
			_flowers.append(node)
		if node_name == "mtn_far":
			node.scale.y *= 0.39
		if node_name == "mtn_near":
			node.scale.y *= 0.82
		if node_name.begins_with("cloudhi_") or node_name.begins_with("cloudlo_"):
			var high := node_name.begins_with("cloudhi_")
			var index := node_name.get_slice("_", 1).to_int()
			# Keep each cloud and its ink in front of the previous pair.
			node.position.z += index * 0.12
			if high:
				# A second, higher cloud bank comes into view above Fuji.
				node.position.y = [62.0, 40.0, 79.0, 17.0, 45.0, 72.0, 15.0, 59.0, 32.0][index % 9]
				node.scale.y = 0.54
			else:
				node.position.y = [11.0, 5.2, 8.0, 10.1, 4.0, 12.0, 5.0, 9.0][index % 8]
				node.scale = Vector3(0.76, 0.48, 1.0)
			_clouds.append({"node": node, "x": node.position.x, "y": node.position.y,
				"altitude": (index * 5 % 8) * 2.6 - (1.0 if high else 4.0),
				"span": 45.0 if high else 36.0, "speed": (0.34 if high else 0.55) * (0.90 + index % 4 * 0.08)})
	if node_name == "ref_grass":
		_grass = _grass_material()
		node.material_override = _grass
	elif node is MeshInstance3D:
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
			var ink := {"mat": mat, "day": day, "name": node_name}
			if node_name.begins_with("ref_shoji"):
				_lamps.append(ink)
			else:
				_materials.append(ink)
	for child in node.get_children():
		_prepare_world(child, authored)


func _play_animations(world: Node) -> void:
	var players := world.find_children("*", "AnimationPlayer", true, false)
	for original in players:
		for animation_name in original.get_animation_list():
			if animation_name == "RESET":
				continue
			var animation: Animation = original.get_animation(animation_name).duplicate()
			# Imported clips include single-key rest poses for the other objects.
			# Playing those together would reset the branch after each wind update.
			for track in range(animation.get_track_count() - 1, -1, -1):
				if animation.track_get_key_count(track) <= 1:
					animation.remove_track(track)
			if animation.get_track_count() == 0:
				continue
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
	if _grass:
		_grass.set_shader_parameter("seconds", _time)
	var game := get_parent()
	if not is_instance_valid(game.camera):
		return
	var view_size := get_viewport().get_visible_rect().size
	var render_scale := minf(1.0, 1280.0 / maxf(view_size.x, view_size.y))
	var target_size := Vector2i(view_size * render_scale)
	if _viewport.size != target_size:
		_viewport.size = target_size
	var climb := maxf(0.0, float(game.start_cam_y) - game.camera.position.y) * WORLD_PER_PIXEL
	var height := climb / (WORLD_PER_PIXEL * STONE_HEIGHT)
	_camera.position.y = 4.0 + climb
	_camera.look_at(Vector3(0, _camera.position.y - 3.0, 0))
	if _fuji:
		_fuji.position.y = _fuji_y - 128.0 * smoothstep(15.0, 42.0, height)
	if _sun:
		# The same disc stays above the ridge, even on very tall towers.
		var rise := smoothstep(0.0, 27.0, climb)
		_sun.position.y = climb + lerpf(14.0, 25.0, rise) + 10.0 * sin(rise * PI)
		_sun.position.x = lerpf(29.0, 18.0, rise)
		_sun.scale = Vector3.ONE * lerpf(0.54, 0.66, rise)
		if height > 100.0:
			# Set behind the village; let the disc rise again over the last cloud bank.
			var sunset := smoothstep(122.0, 153.0, height) - smoothstep(153.0, 176.0, height)
			var dawn := smoothstep(235.0, 260.0, height) - smoothstep(260.0, 300.0, height)
			_sun.position.y += 15 * smoothstep(100.0, 122.0, height) - 74 * sunset - 90 * dawn
			_sun.position.x -= 51 * smoothstep(156.0, 225.0, height)
	_apply_atmosphere(climb / WORLD_PER_PIXEL)
	var moon_x := _camera.unproject_position(_sun.global_position).x / _viewport.size.x
	_coast.travel(view_size, height, _time, _night, moon_x)
	_ascent.travel(view_size, height, _time, _night)
	_stars.visible = _night > 0.08
	if _stars.visible:
		_stars.queue_redraw()
	_petals.visible = climb < 22.0
	if _petals.visible:
		_petals.scale = view_size / Vector2(_viewport.size)
		_petals.queue_redraw()
	for lamp in _lamps:
		var light := smoothstep(2.5, 10.0, climb) * (0.94 + 0.06 * sin(_time*2.7 + lamp.name.length()))
		lamp.mat.albedo_color = lamp.day.lerp(Color("FFE29B"), light)
	for cloud in _clouds:
		var edge: float = maxf(cloud.span * 0.5, 8.0 + view_size.x / view_size.y * 31.0)
		cloud.node.position.x = wrapf(cloud.x + _time * cloud.speed, -edge, edge)
		# Above the pass the banks ride with the camera, clear of the water.
		var lift := maxf(0.0, climb + cloud.altitude - cloud.y)
		var clear_sky := 14.0 * smoothstep(251.0, 275.0, height)
		cloud.node.position.y = cloud.y + lift * smoothstep(15.0, 32.0, height) + clear_sky


func _draw_stars() -> void:
	var size := get_viewport().get_visible_rect().size
	for i in 74:
		var p := size * Vector2(fposmod(i * 0.75487766, 1.0), fposmod(i * 0.56984029, 0.83))
		var strength := _night * _night * (0.66 + 0.28 * sin(i * 37.2 + _time * (1.0 + (i % 5) * 0.26)))
		var ink := Color(1.0, 0.94, 0.79, strength)
		_stars.draw_circle(p, 0.9 + (i % 4) * 0.48, ink)
		if i % 9 == 3:
			_stars.draw_line(p - Vector2(0, 6), p + Vector2(0, 6), ink, 1.3, true)
			_stars.draw_line(p - Vector2(4, 0), p + Vector2(4, 0), ink, 1.3, true)


func _draw_petals() -> void:
	# Spawn at the animated flower joints, then fall in world space with the camera.
	for i in _flowers.size() * 2:
		var t := fposmod(_time / (7.5 + i % 4) + i * 0.41421356, 1.0)
		var origin := _flowers[i % _flowers.size()].global_position
		var wind := t * (2.5 + i % 3) + 0.42 * sin(t * 19.0 + i) * sin(t * PI)
		var point := origin + Vector3(wind, (-1.5 - origin.y)*t, t*3.0)
		var p := _camera.unproject_position(point)
		var angle := i*2.4 + t*5.0 + .62*sin(t*TAU*1.7 + i)
		var radius := (.0059 + .0011*(i%3)) * _viewport.size.y
		var fold := .74 + .26*cos(t*TAU*2.0 + i)
		var alpha := smoothstep(0.0, .08, t) * (1.0 - smoothstep(.83, 1.0, t))
		Feedback.petal(_petals, p, angle, radius, fold, alpha)


func _apply_atmosphere(climb_pixels: float) -> void:
	# The accepted camera controls dusk and night, not a wall-clock timer.
	var height := minf(climb_pixels / STONE_HEIGHT, PHASES[-1][0])
	if height == _last_height:
		return
	_last_height = height
	var phase := 0
	while phase < PHASES.size() - 2 and height > PHASES[phase + 1][0]:
		phase += 1
	var next := phase + 1
	var blend := smoothstep(PHASES[phase][0], PHASES[next][0], height)
	var night := lerpf(PHASES[phase][5], PHASES[next][5], blend)
	_night = night
	if _grass:
		_grass.set_shader_parameter("grass_color", Color("597E72").lerp(Color("25393C"), night))
	if _moon_material:
		_moon_material.albedo_color = Color(0.49, 0.57, 0.70, smoothstep(0.27, 1.0, night) * 0.20)
	var sky_mid: Color = PHASES[phase][2].lerp(PHASES[next][2], blend)
	for index in 3:
		_gradient.set_color(index, PHASES[phase][index + 1].lerp(PHASES[next][index + 1], blend))
	for ink in _materials:
		var color: Color = ink.day
		if ink.name == "sun":
			color = PHASES[phase][4].lerp(PHASES[next][4], blend)
		elif String(ink.name).begins_with("cloud"):
			var far := String(ink.name).begins_with("cloudhi")
			color = sky_mid.lightened(lerpf(0.56 if far else 0.38, 0.12 if far else 0.04, night))
		else:
			var night_color: Color = NIGHT_PAINT.get(ink.name, color * Color(0.40, 0.46, 0.66))
			if ink.name == "mtn_far":
				color = sky_mid.lerp(Color("C68D9E"), 0.48)
			color = color.lerp(night_color, night)
		ink.mat.albedo_color = color
	get_tree().call_group("zen_reference_stone_faces", "set_light", night)


func _add_moon_details() -> void:
	if not _sun:
		return
	_moon_material = StandardMaterial3D.new()
	_moon_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_moon_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_moon_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_moon_material.albedo_color = Color(0.49, 0.57, 0.70, 0.0)
	for patch in [Vector3(-21, 12, 7), Vector3(-12, 19, 3.8), Vector3(-25, 1, 2.8),
			Vector3(14, -21, 4.5), Vector3(20, -14, 2.2)]:
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _moon_material)
		for i in 32:
			var a := TAU * i / 32.0
			var b := TAU * (i + 1) / 32.0
			mesh.surface_add_vertex(Vector3.ZERO)
			mesh.surface_add_vertex(Vector3(cos(a), sin(a), 0) * patch.z)
			mesh.surface_add_vertex(Vector3(cos(b), sin(b), 0) * patch.z)
		mesh.surface_end()
		var crater := MeshInstance3D.new()
		crater.mesh = mesh
		crater.position = Vector3(patch.x, patch.y, 0.2)
		_sun.add_child(crater)
