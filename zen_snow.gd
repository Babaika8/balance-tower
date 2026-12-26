extends "res://zen_landscape.gd"

const HONEY := Color("FFDB83")
const VERMILION := Color("ED5840")

var _snow: Color
var _ice: Color
var _shade: Color
var _pine: Color
var _stone: Color


func _draw() -> void:
	_snow = tint("FFFDF0", "DBEDFF")
	_ice = tint("C7EFF9", "8FB7EE")
	_shade = tint("90C8E7", "576FAE")
	_pine = tint("287C80", "234469")
	_stone = tint("726D87", "464566")
	_alps()
	_village()
	_onsen()
	draw_set_transform(Vector2.ZERO)


func _shape(coords: PackedFloat32Array, fill: Color, stroke := 3.5) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	poly(points, fill, stroke)


func _alps() -> void:
	var pitch := side * 1.74
	var count := ceili((edge + 8) / pitch)
	var ridge := PackedVector2Array([Vector2(-count * pitch, 646)])
	for i in range(-count, count):
		var x := (i + 0.5) * pitch
		var y := 466.0 + 46 * cos(i * 2.2)
		ridge.append_array(PackedVector2Array([
			Vector2(x - pitch * 0.27, y + 100), Vector2(x - pitch * 0.12, y + 32),
			Vector2(x - 16, y), Vector2(x + 13, y + 3),
			Vector2(x + pitch * 0.21, y + 72), Vector2(x + pitch * 0.34, y + 117),
			Vector2(x + pitch * 0.5, 646),
		]))
	# One continuous backing, including the valleys between peaks.
	bank(ridge, tint("75BEEB", "4769AE"), 768)
	for i in range(count * 2):
		var k := i * 7
		var summit := ridge[k + 3]
		var face := ridge.slice(k + 4, k + 8)
		face.append(summit + Vector2(26, 241))
		face.append(summit + Vector2(52, 144))
		face.append(summit + Vector2(8, 166))
		poly(face, tint("589CD4", "394D89"), 0)
		var cap := ridge.slice(k + 1, k + 6)
		for offset in [Vector2(54, 60), Vector2(63, 107), Vector2(17, 61),
				Vector2(-19, 122), Vector2(-14, 76)]:
			cap.append(summit + offset)
		poly(cap, _ice, 0)
		poly(PackedVector2Array([ridge[k + 2], summit, ridge[k + 4],
				summit + Vector2(17, 61), summit + Vector2(-14, 76)]), _snow, 0)
	draw_polyline(ridge, INK, 3.5, true)
	var woods := PackedVector2Array()
	for i in range(-ceili(edge / 36) - 1, ceili(edge / 36) + 1):
		var y := 697 + 37 * sin(i * 0.29) + 17 * cos(i * 0.67)
		woods.append(Vector2(i * 36, y))
		woods.append(Vector2(i * 36 + 15, y - 51 - 23 * sin(i * 4.4)))
	bank(woods, _pine, 870)


func _slope(x: float) -> float:
	return 881 + 46 * sin(x / side * PI * 0.5) + 37 * (1 - depth)


func _village() -> void:
	var hill := PackedVector2Array()
	var drift := PackedVector2Array()
	var steps := ceili((edge + 10) / 42)
	for i in range(-steps, steps + 1):
		var x := i * 42.0
		hill.append(Vector2(x, _slope(x) - 121 + 14 * sin(x * 0.018)))
		drift.append(Vector2(x, _slope(x) + 6 * cos(x * 0.03)))
	bank(hill, _shade, 990)
	_fir(-side - 118, 1.13)
	_fir(-side + 109, 0.81)
	_fir(side - 99, 0.93)
	_fir(side + 95, 1.38)
	for sign_x in [-1.0, 1.0]:
		var x: float = sign_x * (side + 272)
		while absf(x) < edge + 115:
			_house(x, 0.75, false)
			_fir(x + sign_x * 139, 1.12)
			x += sign_x * 340
	_house(-side, 1.0, true)
	_house(side, 0.94, false)
	draw_set_transform(Vector2.ZERO)
	bank(drift, _ice, 1024)
	bank(PackedVector2Array([
		Vector2(-edge - 10, 958), Vector2(-side, 975), Vector2(-side * 0.63, 994),
		Vector2(0, 1012), Vector2(side * 0.6, 989), Vector2(side, 977),
		Vector2(edge + 10, 964),
	]), _snow)


func _fir(x: float, size: float) -> void:
	draw_set_transform(Vector2(x, _slope(x) + 12), 0, Vector2.ONE * size)
	line(Vector2(0, -58), Vector2.ZERO, INK, 14)
	_shape([-66,-27, -35,-83, -51,-79, -21,-134, -34,-129, -4,-204,
			2,-208, 34,-130, 21,-133, 52,-78, 35,-82, 66,-28, 23,-39,
			0,-25, -25,-39], _pine)
	_shape([-61,-44, -30,-96, 29,-99, 61,-44, 44,-45, 28,-55, 24,-46,
			13,-45, -1,-55, -29,-48, -34,-57, -49,-44], _snow)
	_shape([-47,-94, -15,-151, 15,-151, 47,-94, 29,-96, 16,-105,
			12,-93, -1,-92, -19,-106, -34,-95], _ice)
	_shape([-36,-143, -8,-206, 0,-214, 8,-207, 35,-143, 17,-146,
			8,-155, -2,-141, -11,-141, -16,-151], _snow)


func _house(x: float, size: float, inn: bool) -> void:
	var base := _slope(x) + 18
	if inn:
		_storey(Vector2(x, base - 146 * size), size * 0.72)
	_storey(Vector2(x, base), size)
	draw_set_transform(Vector2(x, base), 0, Vector2.ONE * size)
	# Paper lanterns hang from the upturned tips of the lower eaves.
	for dx in [-93, 93]:
		line(Vector2(dx, -100), Vector2(dx, -50), INK, 4)
		draw_rect(Rect2(dx - 6, -62, 12, 8), VERMILION)
		draw_circle(Vector2(dx, -74), 13, INK)
		draw_circle(Vector2(dx, -74), 9.5, VERMILION)
		line(Vector2(dx - 3, -79), Vector2(dx - 3, -70), HONEY)


func _storey(origin: Vector2, size: float) -> void:
	draw_set_transform(origin, 0, Vector2.ONE * size)
	draw_rect(Rect2(-78, -99, 156, 100), INK)
	draw_rect(Rect2(-74, -91, 148, 88), tint("C76546", "87394A"))
	draw_rect(Rect2(-66, -81, 132, 54), INK)
	draw_rect(Rect2(-62, -77, 124, 46), HONEY)
	draw_rect(Rect2(-62, -77, 124, 12), Color("FFA04C"))
	for dx in [-48, -16, 16, 48]:
		line(Vector2(dx, -78), Vector2(dx, -29), INK)
	for dx in [-32, 0, 32]:
		line(Vector2(dx, -81), Vector2(dx, -27), INK, 6)
	line(Vector2(-65, -58), Vector2(65, -58), INK)
	line(Vector2(-81, -24), Vector2(81, -24), INK, 6)
	_shape([-117,-120, -91,-115, -43,-149, 43,-149, 88,-116, 117,-120,
			109,-104, 92,-97, 63,-93, -63,-93, -92,-97, -109,-104], _stone, 4)
	_shape([-119,-120, -114,-128, -96,-125, -76,-132, -49,-157, -39,-161,
			38,-161, 52,-156, 75,-133, 94,-125, 113,-129, 120,-121,
			111,-112, 88,-108, 72,-109, 65,-101, 55,-102, 51,-109,
			-28,-109, -34,-103, -45,-103, -51,-109, -88,-108, -109,-112], _snow, 4)
	_shape([45,-157, 73,-132, 97,-121, 57,-124, 14,-115], _ice, 0)


func _onsen() -> void:
	var rim := side + 140
	var y := 1182.0 + 68 * (1 - depth)
	draw_set_transform(Vector2(0, y))
	_shape([-rim,-19, -side,-89, -65,-115, 93,-104, side,-94, rim,-42,
			rim,93, side,178, 23,207, -side,176, -rim,99], tint("36B8CA", "24789E"))
	_shape([-rim+24,10, -side,-58, 12,-84, side,-54, rim-13,6, rim-25,74,
			side,131, 0,166, -side,133, -rim+28,76], tint("79EDE1", "3DB6C5"), 0)
	_lantern(Vector2(side + 46, y - 80))
	var bamboo := Vector2(-side - 65, y - 40)
	draw_set_transform(bamboo)
	line(Vector2(0, 24), Vector2(0, -106), INK, 23)
	line(Vector2(0, 24), Vector2(0, -103), Color("B4A654"), 15)
	_rock(Vector2(0, y - 77), 1.22)
	for s in [-1.0, 1.0]:
		_rock(Vector2(s * side * 0.59, y - 60), 0.91)
		_rock(Vector2(s * (side + 9), y - 41), 1.05)
		_rock(Vector2(s * (rim - 39), y + 17), 1.24)
		_rock(Vector2(s * rim, y + 103), 1.47)
	_spout(bamboo)
	for s in [-1.0, 1.0]:
		_ripples(Vector2(s * side, y + 37), s)
		_rock(Vector2(s * (side + 44), y + 186), 1.44)
		_rock(Vector2(s * (side - 86), y + 215), 1.29)
	_rock(Vector2(0, y + 224), 1.56)
	draw_set_transform(Vector2(0, y))
	bank(PackedVector2Array([
		Vector2(-edge - 10, 134), Vector2(-side, 171), Vector2(-side * 0.56, 192),
		Vector2(0, 206), Vector2(side * 0.58, 190), Vector2(side, 176),
		Vector2(edge + 10, 129),
	]), _ice, 1600 - y)
	bank(PackedVector2Array([
		Vector2(-edge - 10, 227), Vector2(-side, 240), Vector2(-side * 0.46, 281),
		Vector2(0, 292), Vector2(side * 0.6, 242), Vector2(side, 223),
		Vector2(edge + 10, 214),
	]), _snow, 1600 - y)
	for s in [-1.0, 1.0]:
		_steam(Vector2(s * (side - 34), y + 27), s)
		_steam(Vector2(s * (side + 51), y + 95), s + 0.24)


func _rock(foot: Vector2, size: float) -> void:
	draw_set_transform(foot, 0, Vector2.ONE * size)
	_shape([-62,-8, -54,-39, -28,-59, 29,-56, 54,-33, 61,-9,
			45,0, -42,0], _stone, 3)
	_shape([-55,-34, -45,-54, -25,-66, 13,-68, 34,-60, 53,-39,
			47,-32, 28,-35, 18,-26, 8,-26, -5,-36, -44,-29], _snow, 3)


func _lantern(foot: Vector2) -> void:
	draw_set_transform(foot)
	_shape([-24,0, -12,-25, -12,-71, 12,-71, 12,-25, 24,0], _stone)
	_shape([-27,-63, -27,-106, 27,-106, 27,-63], HONEY, 5)
	line(Vector2(0, -104), Vector2(0, -65), INK, 4)
	line(Vector2(-26, -86), Vector2(26, -86), INK, 4)
	draw_circle(Vector2(0, -143), 11, INK)
	_shape([-48,-105, -9,-138, 9,-138, 48,-105], _stone)
	_shape([-49,-113, -22,-137, 0,-141, 23,-137, 49,-113, 24,-116,
			16,-110, 4,-117, -30,-113], _snow)


func _spout(foot: Vector2) -> void:
	draw_set_transform(foot)
	_shape([-21,-102, 70,-79, 65,-56, -26,-80], Color("DDC46D"))
	line(Vector2(45, -85), Vector2(40, -62), INK, 5)
	var jet := PackedVector2Array([Vector2(68,-67), Vector2(84,-57),
			Vector2(93,-37), Vector2(95, 16), Vector2(95 + 2 * sin(time * 6), 77)])
	draw_polyline(jet, INK, 14, true)
	draw_polyline(jet, _snow, 8, true)


func _ripples(at: Vector2, s: float) -> void:
	draw_set_transform(at, 0, Vector2(s, 1))
	for i in range(6):
		var wave := sin(time * 1.8 + i * 4 + s)
		var x := 52 * sin(i * 4.1) + 11 * wave
		var y := i * 23 - 44
		var color := HONEY if s > 0 and i % 2 == 0 else _snow
		line(Vector2(x - 19, y), Vector2(x + 12 + wave * 9, y), color, 4)
	draw_set_transform(at + Vector2(-30, 0), 0, Vector2(1, 0.24))
	for i in range(2):
		var t := fposmod(time * 0.66 + 0.5 * i + s * 0.15, 1.0)
		draw_arc(Vector2.ZERO, 9 + 56 * t, 0, TAU, 26, Color(_snow, 1 - t), 5, true)


func _steam(at: Vector2, phase: float) -> void:
	for i in range(3):
		var t := fposmod(time * 0.24 + i / 3.0 + phase * 0.7, 1.0)
		var center := at + Vector2(21 * sin(t * TAU + phase) + 17 * t, -158 * t)
		draw_set_transform(center, 0, Vector2.ONE * (0.42 + t))
		_shape([-30,5, -38,-6, -37,-20, -27,-30, -15,-31, -8,-45,
				9,-50, 23,-42, 27,-28, 39,-21, 43,-7, 37,4, 17,11,
				6,23, 5,38, -7,28, -10,13], Color(_snow, 0.34 * sin(PI * t)), 0)
