extends "res://zen_landscape.gd"

const GOLD := Color("FFD373")
const HOT := Color("FFF1A4")
const SKIN := Color("FFB580")

var _wood: Color
var _plaster: Color
var _paper: Color
var _tiles: Color
var _vermilion: Color
var _grass: Color


func _draw() -> void:
	_wood = tint("B76347", "733A50")
	_plaster = tint("FFE4AD", "A28BA0")
	_paper = Color("AA6760").lerp(Color("FFDF84"), smoothstep(0.3, 1.0, night))
	_tiles = tint("526182", "383957")
	_vermilion = tint("E75038", "B83948")
	_grass = tint("A7CB69", "43686C")
	_hills()
	_hamlet()
	_workshop(Vector2(-side, 1040))
	_dye_house(Vector2(side, 1040))
	draw_set_transform(Vector2.ZERO)
	_street()
	var progress := fposmod(time / 13.0 + 0.27, 1.0)
	_cart(lerpf(-edge - 140, edge + 140, progress))
	draw_set_transform(Vector2.ZERO)


func _shape(coords: PackedFloat32Array, fill: Color, stroke := 3.5) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	poly(points, fill, stroke)


func _box(x: float, y: float, w: float, h: float, fill: Color) -> void:
	var rect := Rect2(x, y, w, h)
	draw_rect(rect, fill)
	draw_rect(rect, INK, false, 3.5)


func _beam(a: Vector2, b: Vector2, fill: Color, width := 8.0) -> void:
	line(a, b, INK, width + 6)
	line(a, b, fill, width)


func _shadow(origin: Vector2, radius: float) -> void:
	draw_set_transform(origin, 0, Vector2(1, 0.09))
	draw_circle(Vector2.ZERO, radius, Color("28243F48"))
	draw_set_transform(origin)


func _hills() -> void:
	var far := PackedVector2Array()
	var near := PackedVector2Array()
	var forest := PackedVector2Array()
	var count := ceili(edge / 18) + 1
	for i in range(-count, count + 1):
		var x := i * 18.0
		far.append(Vector2(x, 542 + 61 * cos(x * 0.012) + 23 * sin(x * 0.026)))
		near.append(Vector2(x, 629 + 45 * sin(x * 0.015 - 0.6) + 19 * cos(x * 0.029)))
		var y := 731 + 26 * sin(x * 0.018)
		forest.append(Vector2(x, y))
		forest.append(Vector2(x + 9, y - 40 - 23 * sin(i * 7.9) - 13 * cos(i * 3.3)))
	# Stop each fill just below the next contour's lowest point.
	bank(far, tint("ABA1BE", "4C476B"), 701)
	bank(near, tint("79A7AA", "39466A"), 765)
	bank(forest, tint("387574", "283654"), 794)
	bank([Vector2(-edge-4, 786), Vector2(edge+4, 786)], tint("70A65E", "36566A"), 888)


func _hamlet() -> void:
	# All back-row foundations sit inside the terrace, even during arrival.
	var count := ceili((edge + 80) / 176)
	for i in range(-count, count + 1):
		var x := i * 176.0 + 29 * sin(i * 2.4)
		if absf(x) > edge + 88:
			continue
		var base := 824 + 16 * sin(i * 4.1) + 23 * (1 - depth)
		draw_set_transform(Vector2(x, base), 0, Vector2.ONE * 0.68)
		if i % 3 == -1:
			_chimney(Vector2(-42, -180))
		_box(-85, -90, 170, 90, _plaster)
		_box(-18, -67, 36, 67, _wood)
		for sx in [-53, 53]:
			_window(sx, -64, 40, 42)
		_roof(-85, _tiles if i % 2 else _wood)
	draw_set_transform(Vector2.ZERO)
	bank([Vector2(-edge-4, 857), Vector2(-side, 874), Vector2(0, 856),
			Vector2(side, 880), Vector2(edge+4, 853)], _grass, 1108)
	_shape([-42,857, 42,857, 142,1110, -142,1110], tint("DD9F66", "815568"))
	for i in 5:
		var span := 44 + 9 * i
		line(Vector2(-span, 865 + i*23), Vector2(span, 865 + i*23), INK)
	# Continue the street beyond the two main shops on landscape displays.
	for sign_x in [-1, 1]:
		_tree(sign_x * (side - 116), 955)
		_tree(sign_x * (side + 127), 1010)
		var x := side + 286
		while x < edge + 140:
			_tree((x + 123) * sign_x, 989)
			var tall := sin(x * 0.012) > 0
			_shadow(Vector2(x * sign_x, 1015), 117)
			var eave := -172 if tall else -142
			_box(-100, eave, 200, -eave, _plaster)
			_box(-27, -108, 54, 108, _wood)
			for sx in [-63, 63]:
				_window(sx, -115, 48, 69)
			if tall:
				_box(-99, -147, 198, 11, _wood)
			_roof(eave, _tiles if tall else _wood)
			x += 285


func _tree(x: float, y: float) -> void:
	draw_set_transform(Vector2(x, y))
	_shape([-12,0, -6,-66, -41,-99, -34,-105, -4,-84, 5,-132,
			10,-65, 36,-85, 40,-80, 9,-48, 12,0], _wood)
	_shape([-72,-98, -65,-121, -44,-127, -46,-146, -22,-159, -13,-179,
			17,-184, 39,-163, 38,-146, 60,-135, 57,-116, 73,-106, 67,-85,
			41,-75, 12,-81, -7,-97, -27,-87, -53,-86], tint("478853", "2B505D"))
	_shape([-67,-100, -62,-118, -40,-125, -42,-143, -19,-156, -10,-176,
			16,-180, 34,-162, 34,-146, 8,-136, -11,-140, -23,-115, -48,-114],
			tint("8FBD52", "3D746F"), 0)


func _window(x: float, y: float, w: float, h: float) -> void:
	_box(x - w/2, y, w, h, _paper)
	line(Vector2(x, y), Vector2(x, y+h), INK)
	line(Vector2(x-w/2, y+h*0.4), Vector2(x+w/2, y+h*0.4), INK)


func _roof(y: float, tile: Color) -> void:
	_shape([-134,y-23, -116,y-19, -94,y-29, -76,y-45, -63,y-63,
			63,y-63, 76,y-45, 94,y-29, 116,y-19, 134,y-23,
			124,y-10, 106,y-4, 79,y, -79,y, -106,y-4, -124,y-10], tile, 4)
	_shape([-60,y-60, 60,y-60, 78,y-38, 103,y-17, -103,y-17, -78,y-38],
			tile.lightened(0.16), 0)
	for i in range(-2, 3):
		line(Vector2(i*24, y-60), Vector2(i*38, y-18), tile, 4)
	_beam(Vector2(-70, y-64), Vector2(70, y-64), tile.lightened(0.28), 6)
	draw_polyline([Vector2(-122,y-15), Vector2(-88,y-9), Vector2(88,y-9),
			Vector2(122,y-15)], INK, 3, true)


func _chimney(p: Vector2) -> void:
	for i in 4:
		var age := fposmod(time * 0.31 + i * 0.25 + p.x, 1.0)
		var drift := Vector2(age * (42 + 14 * sin(time * 2 - age * 6)), -96 * age)
		draw_circle(p + drift, 8 + 16 * age, Color(Color("FFF1DA"), 0.72 * (1 - age)))
	_box(p.x-11, p.y, 22, 87, _wood)
	_box(p.x-15, p.y, 30, 11, _plaster)


func _dye_house(origin: Vector2) -> void:
	_shadow(origin, 127)
	_box(-95, -250, 190, 250, _plaster)
	for x in [-59, 0, 59]:
		_window(x, -237, 43, 32)
	_box(-105, -146, 210, 146, _wood)
	_box(-82, -127, 164, 127, tint("784350", "413450"))
	for x in [-72, -36, 0, 36, 72]:
		line(Vector2(x, -126), Vector2(x, 0), INK, 4)
	_box(-111, -10, 222, 14, _plaster)
	_roof(-246, _tiles)
	_roof(-129, _vermilion)
	var cord := PackedVector2Array()
	for i in range(-2, 3):
		cord.append(Vector2(49 * i, -100 - 6 * i * i))
	draw_polyline(cord, INK, 4, true)
	for i in 3:
		var wind := sin(time * 2.8 - i) + 0.32 * sin(time * 4.6 + i)
		var hem := 57 + 3 * wind
		var sway := 9 * wind
		draw_set_transform(origin + cord[i+1])
		if i == 1:
			_shape([-17,0, 17,0, 34,10, 32,30, 19,27, 21+sway,hem,
					-19+sway,hem, -18,27, -31,30, -34,10], tint("4699BF", "4774A1"))
			draw_polyline([Vector2(-12,1), Vector2(0,19), Vector2(12,1)], HOT, 4, true)
		else:
			_shape([-15,0, 15,0, 16+sway,hem-8, -15+sway,hem-5],
					_plaster if i == 0 else _vermilion)
			line(Vector2(sway-13,hem-14), Vector2(sway+13,hem-17), GOLD, 4)


func _workshop(origin: Vector2) -> void:
	_shadow(origin, 127)
	_chimney(Vector2(-73, -300))
	_box(-103, -198, 206, 198, tint("BB735B", "6E455A"))
	_box(-101, -195, 202, 17, _wood)
	for x in [-102, 102]:
		_box(x-8, -195, 16, 195, _wood)
		_box(x-12, -22, 24, 25, _tiles)
	_roof(-192, _tiles)
	# Kiln and coals behind the smith.
	_shape([-94,-51, -94,-121, -83,-136, -62,-136, -50,-121, -50,-51], INK)
	var flame := -105 + 9 * sin(time * 9)
	_shape([-91,-53, -90,-90, -79,-79, -73,flame-9, -64,-84, -56,-96, -53,-53],
			Color("FF6533"), 0)
	_shape([-87,-53, -81,flame+20, -74,-69, -65,-87, -58,-53], GOLD, 0)
	_box(-97, -55, 53, 55, _wood)
	_box(-98, -56, 59, 10, _tiles)
	_box(26, -32, 47, 32, _wood)
	_shape([12,-56, 91,-56, 80,-45, 63,-42, 60,-36, 71,-30,
			24,-30, 34,-37, 31,-43, 15,-44], tint("727995", "58587C"))
	_smith(origin)


func _smith(origin: Vector2) -> void:
	var phase := fposmod(time / 1.45, 1.0)
	var lift := smoothstep(0.08, 0.65, phase) * (1 - smoothstep(0.72, 0.89, phase))
	var lean := 1 - lift
	var head := Vector2(-34 + 14 * lean, -120 + 17 * lean)
	var indigo := tint("4355A2", "464889")
	for x in [-52, -10]:
		_beam(Vector2(x, -4), Vector2(-31, -48), indigo, 13)
		line(Vector2(x-8, -3), Vector2(x+13, -3), INK, 9)
	_beam(head + Vector2(3, 25), Vector2(4, -54), SKIN, 10)
	line(Vector2(0,-53), Vector2(36,-61), INK, 6)
	line(Vector2(28,-61), Vector2(71,-61), INK, 11)
	line(Vector2(28,-61), Vector2(71,-61), Color("FF6B32"), 7)
	line(Vector2(41,-61), Vector2(65,-61), HOT, 5)
	var neck := head + Vector2(-5, 16)
	_shape([-56,-35, neck.x-15,neck.y+4, neck.x,neck.y-5, neck.x+17,neck.y+5,
			-9,-33], indigo)
	_shape([neck.x-7,neck.y+3, neck.x+13,neck.y+4, -8,-27, -42,-28], _vermilion)
	line(Vector2(-50,-45), Vector2(-10,-45), INK, 7)
	draw_set_transform(origin + head)
	draw_circle(Vector2(-8,-20), 10, INK)
	draw_circle(Vector2.ZERO, 21, INK)
	_shape([-9,-4, 17,-6, 21,6, 15,7, 11,15, -3,12, -5,6, -11,5], SKIN, 0)
	line(Vector2(5,-1), Vector2(14,2), INK, 3)
	draw_circle(Vector2(10,4), 2, INK)
	_shape([-18,-15, 20,-12, 20,-5, -17,-7, -34,-2, -28,-11, -34,-19],
			Color("FFF1CE"), 3)

	# The hammer face meets the top of the hot bar at (49, -65).
	draw_set_transform(origin)
	var wrist := Vector2(11 + 5 * lift, -78 - 36 * lift)
	var angle := -1.42 * lift
	var axis := Vector2.RIGHT.rotated(angle)
	var hammer := wrist + 38 * axis
	_beam(wrist - 10 * axis, hammer, GOLD, 6)
	var elbow := Vector2(-27 + 8 * lift, -60 - 18 * lift)
	_beam(elbow, wrist, SKIN, 12)
	_beam(neck + Vector2(-9, 8), elbow, indigo, 17)
	draw_circle(elbow, 11, INK)
	draw_circle(elbow, 8, indigo)
	draw_circle(wrist, 10, INK)
	draw_circle(wrist, 7, SKIN)
	draw_set_transform(origin + hammer, angle)
	_box(-10, -13, 20, 26, tint("8292AE", "767499"))
	line(Vector2(-9,-7), Vector2(9,-7), Color("DBE8ED"), 4)
	draw_set_transform(origin + Vector2(49, -65))
	var age := fposmod(phase - 0.89, 1.0) / 0.17
	if age < 1:
		for i in 7:
			var ray := Vector2.RIGHT.rotated(-0.25 - i * 0.44)
			var tip := ray * (12 + age * (42 + (i % 3) * 13)) + Vector2(0, 32 * age * age)
			line(tip - ray * 14 * (1 - age), tip, HOT if i % 2 else GOLD, 4)


func _street() -> void:
	var verge := PackedVector2Array()
	var stones := PackedVector2Array()
	var count := ceili(edge / 86) + 1
	var dust := PackedVector2Array()
	var blades := PackedVector2Array()
	for i in range(-count, count + 1):
		var x := i * 86.0
		var offset := 13 * sin(i * 1.7)
		verge.append(Vector2(x, 1306 + offset))
		stones.append(Vector2(x, 1420 + 26 * sin(i * 0.63)))
		for row in 3:
			var p := Vector2(x + 33 * sin(i * 2.4 + row), 1128 + row*66 + offset)
			dust.append(p)
			dust.append(p + Vector2(18 + offset, 0))
			if row == 0 and absf(x) < 144:
				continue
			var root := Vector2(x + 25 * row, 1072 + offset if row == 0 else 1312 + row*24 + offset)
			blades.append(root + Vector2(-8, -9))
			blades.append(root)
			blades.append(root)
			blades.append(root + Vector2(7, -13))
	bank([Vector2(-edge-4,1100), Vector2(edge+4,1100)], tint("F3C080", "95677A"), 1327)
	draw_multiline(dust, tint("CF8759", "714F69"), 5, true)
	bank(verge, _grass, 1454)
	draw_multiline(blades, tint("457846", "2A4656"), 5, true)
	bank(stones, tint("828196", "4C4969"))
	draw_polyline(stones, INK, 16, true)
	draw_polyline(stones, tint("689053", "355869"), 10, true)
	for i in range(1, stones.size(), 2):
		var p := stones[i]
		line(p + Vector2(0,8), p + Vector2(-17,88), INK)
		line(p + Vector2(-17,88), stones[i+1] + Vector2(0,88), INK)
		line(stones[i+1] + Vector2(0,88), stones[i+1] + Vector2(18,220), INK)
		if i >= 2:
			line(stones[i-1] + Vector2(0,88), p + Vector2(-17,88), INK)


func _cart(x: float) -> void:
	var axle := Vector2(x, 1210)
	_shadow(axle, 86)
	_beam(Vector2(51,-35), Vector2(126,-54), _wood)
	# Straw-wrapped cargo, bound with two rope bands per bale.
	for pos in [Vector2(-36,-79), Vector2(28,-79), Vector2(-5,-111)]:
		draw_set_transform(axle + pos)
		_shape([-32,-9, -23,-18, 22,-18, 31,-10, 31,10, 22,18, -23,18, -32,9],
				tint("F4BE59", "BE7D57"))
		for dx in [-16, 16]:
			line(Vector2(dx,-18), Vector2(dx,18), INK, 5)
	draw_set_transform(axle)
	_shape([-78,-69, 78,-69, 65,-32, -65,-32], _wood, 4)
	line(Vector2(-71,-51), Vector2(71,-51), INK)
	_box(-81,-72,162,10,tint("F29B4C", "BD6951"))
	for dx in [-46, 46]:
		_beam(Vector2(dx,-74), Vector2(dx,-22), _wood)
		draw_set_transform(axle + Vector2(dx,-24), x / 24)
		draw_circle(Vector2.ZERO, 24, INK)
		draw_circle(Vector2.ZERO, 20, tint("DD8D46", "AA5E4D"))
		draw_circle(Vector2.ZERO, 16, INK)
		for i in 4:
			var spoke := Vector2(18,0).rotated(i * PI / 4)
			line(-spoke, spoke, GOLD, 3)
		draw_circle(Vector2.ZERO, 7, INK)
		draw_circle(Vector2.ZERO, 4, GOLD)
		draw_set_transform(axle)
