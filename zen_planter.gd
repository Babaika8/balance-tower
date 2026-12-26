extends Node2D

const INK := Color("26233F")
const SUN := Color("FFD383")
const GOLD := Color("E99B46")
const SKIN := Color("FFBA88")
const MILK := Color("FFF1CE")

var _shirt: Color
var _cuff: Color
var _pose := 0.0


func _init(shirt: Color, cuff: Color) -> void:
	_shirt = shirt
	_cuff = cuff
	visible = false


func plant(feet: Vector2, size: float, facing: float, phase: float, night: float) -> void:
	transform = Transform2D(Vector2(facing * size, 0), Vector2(0, size), feet)
	modulate = Color.WHITE.lerp(Color("ACB5E5"), night)
	_pose = fposmod(phase, 1.0)
	queue_redraw()


func _poly(coords: PackedFloat32Array, fill: Color, width := 3.2) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	draw_colored_polygon(points, fill)
	if width > 0:
		points.append(points[0])
		draw_polyline(points, INK, width, true)


func _line(a: Vector2, b: Vector2, color: Color, width: float) -> void:
	draw_line(a, b, color, width, true)
	draw_circle(a, width * 0.5, color, true, -1, true)
	draw_circle(b, width * 0.5, color, true, -1, true)


func _leaf(p: Vector2, lean: float, h: float, color: Color) -> void:
	var end := p + Vector2(lean, -h)
	var mid := p.lerp(end, 0.6) + Vector2(-lean * 0.15, 0)
	draw_colored_polygon(PackedVector2Array([p, mid - Vector2(2.4, 0), end, mid + Vector2(2.4, 0)]), color)


func _sprout(p: Vector2, h: float) -> void:
	_leaf(p, -10, h * 0.88, Color("244441"))
	_leaf(p, 9, h, Color("305846"))
	_leaf(p, -1, h * 1.14, Color("487637"))
	_leaf(p, 6, h * 0.68, Color("93B842"))


func _draw() -> void:
	var cycle := _pose * TAU
	var lean := smoothstep(0.08, 0.50, _pose) * (1.0 - smoothstep(0.59, 0.98, _pose))
	var crouch := 0.5 - cos(cycle) * 0.5
	var waist := Vector2(-4 - crouch * 6, -47 + crouch * 14)
	var angle := 0.12 + lean * 0.93
	var chest := waist + Vector2(0, -33).rotated(angle)
	var head := chest + Vector2(5 + lean * 3, -15)
	var wrist := (chest + Vector2(23, 16)).lerp(Vector2(50, -10), lean)
	var back := chest + Vector2(26, 9 - lean * 4)

	# Both feet stay planted as the hips lower and the torso pivots.
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.12))
	draw_circle(Vector2(2, 5), 36, Color("23394A57"))
	draw_set_transform(Vector2.ZERO)
	for foot in [Vector2(-20, 0), Vector2(13, 0)]:
		var knee: Vector2 = foot + Vector2(5 + 10 * crouch, -19)
		_line(foot - Vector2(0, 3), knee, INK, 11)
		_line(foot + Vector2(-2, -3), foot + Vector2(7, -3), INK, 7)
		_line(knee, waist, INK, 15)
	_line(chest, back, INK, 11)
	_line(chest, back, SKIN, 5)
	_sprout(back + Vector2(1, 4), 20)
	draw_circle(back, 5, INK)
	draw_circle(back, 3.2, SKIN)

	draw_set_transform(waist, angle)
	_poly([-19,7, -12,-29, -6,-37, 8,-36, 14,-28, 18,8], _shirt)
	_poly([-16,5, -12,-19, -7,4], _cuff, 0)
	_poly([-13,-9, 14,-11, 15,-4, -14,-3], INK, 0)
	_poly([3,-10, 8,-11, 7,-5, 2,-5], SUN, 0)
	_poly([5,-36, 13,-30, 3,-20, -7,-34], MILK, 0)
	var flutter := 4 * sin(2 * cycle)
	_poly([-6,-34, -27,-32, -40,-36+flutter, -34,-28+flutter, -38,-25+flutter,
			-25,-24, -5,-29], MILK, 2.4)
	_line(Vector2(-8, -34), Vector2(10, -32), INK, 12)
	_line(Vector2(-8, -34), Vector2(10, -32), MILK, 7)

	draw_set_transform(head, 0.04 + lean * 0.28)
	_poly([-15,-8, 14,-6, 16,6, 6,16, -7,13, -13,7], INK)
	_poly([1,1, 14,1, 15,7, 6,13, 1,11], SKIN, 0)
	draw_circle(Vector2(8, 5), 1.8, INK)
	_poly([-36,-4, 0,-29, 36,-4, 10,2, -17,2], SUN)
	_poly([-31,-5, 0,-26, -12,-5], GOLD, 0)
	_line(Vector2(-30, -4), Vector2(30, -4), INK, 3)
	_poly([-9,-24, 0,-30, 9,-24], INK, 0)

	draw_set_transform(Vector2.ZERO)
	var shoulder := chest + Vector2(-7, 6)
	var elbow := (shoulder + wrist) * 0.5 + Vector2(-6, 5)
	_line(elbow, wrist, INK, 11)
	_line(elbow, wrist, SKIN, 5.5)
	_line(shoulder, elbow, INK, 19)
	_line(shoulder, elbow, _shirt, 14)
	_line(shoulder.lerp(elbow, 0.84), elbow, _cuff, 14)
	var planted := smoothstep(0.49, 0.54, _pose) * (1.0 - smoothstep(0.88, 0.995, _pose))
	if planted > 0.08:
		_sprout(Vector2(56, 0), 25 * planted)
	if _pose <= 0.54 or _pose > 0.87:
		var seed := wrist + Vector2(6, 9)
		if _pose > 0.87:
			seed = (back + Vector2(1, 4)).lerp(seed, smoothstep(0.87, 0.99, _pose))
		_line(seed, seed - Vector2(0, 12), Color("325839"), 3.5)
		_sprout(seed, 25)
	draw_circle(wrist, 6, INK)
	draw_circle(wrist, 4, SKIN)
	if lean > 0.78:
		var t := (lean - 0.78) / 0.22
		draw_set_transform(Vector2(56, 0), 0, Vector2(1, 0.2))
		draw_arc(Vector2.ZERO, 5 + t * 13, 0, TAU, 32, Color(MILK, t * 0.85), 2.6, true)
