extends "res://zen_landscape.gd"

var _crown := _path([-65,14, -48,-6, -55,-9, -30,-21, -32,-31, -8,-32,
		7,-48, 23,-31, 40,-29, 38,-18, 62,-4, 52,0, 70,17,
		36,15, 41,25, 11,20, -8,31, -24,19, -53,24, -46,14])
var _lit := _path([-45,-10, -24,-19, -26,-27, -6,-28, 7,-42, 22,-26,
		34,-25, 29,-18, 42,-9, 12,-15, 2,-7, -13,-14])
var _trunk := _path([-18,0, -5,-27, -13,-76, 2,-118, 10,-111, 1,-75,
		10,-26, 21,0])
var _blade := _path([0,8, -12,10, -8,4, -18,-2, -6,-3, -12,-15,
		-3,-9, 0,-23, 4,-9, 13,-15, 7,-3, 18,-2, 9,4, 12,10])


func _draw() -> void:
	_ridges()
	var fall := Vector2(-side, 0)
	var court := Vector2(side + 6, 0)
	var rock := tint("85718B", "413D61")
	var shade := tint("625673", "343151")
	var water := tint("56C1C3", "39658A")
	_maple(fall + Vector2(-102, 706), 1.0, true)
	_maple(fall + Vector2(102, 734), 0.78, false)
	_maple(court + Vector2(98, 808), 1.08, false)
	_maple(court + Vector2(-89, 806), 0.75, true)
	for direction in [-1, 1]:
		var x := side + 256
		var golden: bool = direction < 0
		# Allow for the outer branch, wind and tilted crown at 1.16x scale.
		while x < edge + 180:
			_maple(Vector2(x * direction, 745), 1.16, golden)
			golden = not golden
			x += 181

	draw_set_transform(Vector2.ZERO)
	bank(_path([-edge,660, -side-70,697, -side+65,697, -side+115,730,
			0,799, side,763, side+117,720, edge,688]), rock)
	draw_set_transform(fall)
	_waterfall(water, shade)
	# The two projecting shelves carry the bridge posts.
	bank(_path([side-edge,885, -90,909, -82,948, -106,1038, -82,1150,
			-80,1180]), shade)
	bank(_path([84,1150, 98,1006, 83,951, 90,909, side,870, side+edge,846]), shade)
	_bridge()
	draw_set_transform(court)
	_monastery(rock, shade)
	draw_set_transform(Vector2.ZERO)
	bank(_path([-edge,1174, -side-78,1146, -side+81,1146, 0,1182,
			side,1150, edge,1170]), water)
	draw_set_transform(fall + Vector2(0, 1146))
	_spray()
	draw_set_transform(Vector2.ZERO)
	_foreground()
	_leaves()
	draw_set_transform(Vector2.ZERO)


func _path(coords: PackedFloat32Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	return points


func _ridges() -> void:
	var far := PackedVector2Array()
	var near := PackedVector2Array()
	var count := ceili(edge / 36.0)
	for i in range(-count, count + 1):
		var x := i * 36.0
		var y := 555 + 67 * cos(x * 0.013 + 1.1) + 32 * sin(x * 0.023)
		far.append(Vector2(x, y))
		near.append(Vector2(x, 679 + 56 * cos(x * 0.016) + 23 * sin(x * 0.041)))
	bank(far, tint("DE99A0", "62577F"))
	bank(near, tint("AE7382", "504568"))


func _waterfall(water: Color, shade: Color) -> void:
	var white := tint("E0FFF4", "9CCBE8")
	poly(_path([-65,698, -38,709, -47,872, -64,1155, 65,1155, 46,884,
			39,709, 65,698]), shade)
	poly(_path([-50,698, 49,698, 39,717, 47,987, 66,1150, -64,1150,
			-43,959, -38,716]), water, 4)
	poly(_path([-46,700, 45,700, 38,714, 20,721, 13,708, -4,716,
			-19,711, -32,743, -37,715]), white, 0)
	poly(_path([-34,717, -21,788, -27,1050, -16,1148, -55,1148,
			-39,967]), white, 0)
	for i in range(10):
		var x := -19.0 + (i * 13) % 53
		var y := 712 + fposmod(time * (245 + i * 8) + i * 117, 438)
		line(Vector2(x, y), Vector2(x, minf(y + 28 + i * 4, 1150)), white, 4 + i % 4)


func _spray() -> void:
	var foam := tint("E0FFF4", "9CCBE8")
	for i in range(5):
		var p := Vector2((i - 2) * 28, -3 + 5 * sin(time * 5 + i * 2))
		draw_circle(p, 26 - absi(i - 2) * 4, foam)
		var t := fposmod(time * 1.6 + i * 0.37, 1.0)
		draw_circle(Vector2((i - 2) * (21 + 21 * t), -64 * sin(t * PI)), 4, foam)
	for i in range(4):
		var t := fposmod(time * 0.5 + i * 0.25, 1.0)
		var p := Vector2(27 * sin(i * 5), 14 + 108 * t)
		var span := Vector2(66 - 57 * t, 0)
		line(p - span, p + span, Color(foam, 1 - t), 4)


func _bridge() -> void:
	var wood := tint("E39B5F", "986071")
	var deck := PackedVector2Array()
	var rope := PackedVector2Array()
	var ties := PackedVector2Array()
	var boards := PackedVector2Array()
	for i in range(13):
		var u := i / 6.0 - 1
		var sag := 1 - u * u
		var p := Vector2(u * 106, 907 + sag * (41 + 4 * sin(time * 2.2)))
		var top := p + Vector2(4 * sag * sin(time * 1.7), -61 + 9 * sag)
		deck.append(p)
		rope.append(top)
		boards.append(p - Vector2(0, 7))
		boards.append(p + Vector2(0, 7))
		if i % 2 == 0:
			ties.append(p)
			ties.append(top)
	for x in [-106, 106]:
		line(Vector2(x, 832), Vector2(x, 917), INK, 16)
		line(Vector2(x, 835), Vector2(x, 914), wood, 9)
	draw_multiline(ties, INK, 3, true)
	draw_polyline(rope, INK, 7, true)
	draw_polyline(rope, wood, 2, true)
	draw_polyline(deck, INK, 21, true)
	draw_polyline(deck, wood, 14, true)
	draw_multiline(boards, INK, 3, true)


func _monastery(rock: Color, shade: Color) -> void:
	bank(_path([-130,1145, -99,1070, -120,970, -103,805, 139,805,
			161,960, 142,1024, 181,1174]), rock)
	poly(_path([-112,968, 49,968, -49,994, -96,1094]), shade, 0)
	poly(_path([60,972, 106,972, 70,1034, 87,1090, 35,1135]), shade, 0)
	poly(_path([-102,793, 135,793, 162,950, 146,969, -111,969, -125,951]),
			tint("F4C68D", "93809A"), 4)
	line(Vector2(-121, 950), Vector2(162, 950), INK)
	var red := tint("DB4535", "A23249")
	var paper := tint("FFF0C4", "FFC16A")
	for i in range(1, -1, -1):
		var y := 808 - i * 91
		var w := 78 - i * 23
		draw_rect(Rect2(-w, y - 64, w * 2, 64), INK)
		for x in [-w, 0, w]:
			line(Vector2(x, y - 60), Vector2(x, y), red, 10)
		for sign_x in [-1, 1]:
			for j in range(3):
				var x: float = sign_x * (0.25 + 0.24 * j) * w
				line(Vector2(x, y - 48), Vector2(x, y - 14), paper, w * 0.18)
		line(Vector2(-w-10, y), Vector2(w+10, y), INK, 14)
		line(Vector2(-w-8, y), Vector2(w+8, y), red, 7)
		_roof(y - 60, w + 35, 44 if i == 0 else 10)
	line(Vector2(0, 569), Vector2(0, 613), INK, 6)
	for i in range(3):
		var r := 5 + 4 * i
		var y := 578 + 13 * i
		line(Vector2(-r, y), Vector2(r, y), INK, 10)
		line(Vector2(2-r, y), Vector2(r-2, y), Color("FFD475"), 5)
	for x in [-99, 99]:
		line(Vector2(x, 740), Vector2(x, 791), INK)
		draw_circle(Vector2(x, 769), 13, INK)
		draw_circle(Vector2(x, 769), 10, red)
		line(Vector2(x, 763), Vector2(x, 775), paper, 5)
	poly(_path([-78,814, 78,814, 94,835, -94,835]), tint("D4AB98", "786681"))
	line(Vector2(-85, 824), Vector2(85, 824), INK)
	var beat := sin(time * 2.65)
	_monk(-53, 1, beat, tint("FF822D", "D04C35"))
	_monk(53, -1, -beat, tint("FFCA3E", "EA8834"))


func _roof(y: float, span: float, ridge: float) -> void:
	poly(_path([-span,y-26, 13-span,y-18, 31-span,y-20, -ridge,y-49,
			ridge,y-49, span-31,y-20, span-13,y-18, span,y-26, span-6,y-11,
			span-27,y, 27-span,y, 6-span,y-11]), tint("474362", "333156"), 4)
	draw_polyline(_path([12-span,y-13, 30-span,y-7, span-30,y-7, span-12,y-13]),
			tint("95819A", "646189"), 4, true)


func _monk(x: float, facing: float, beat: float, robe: Color) -> void:
	draw_set_transform(Vector2(side + 6 + x, 935), 0, Vector2(facing, 1))
	var thrust := smoothstep(0.18, 0.88, beat)
	var block := smoothstep(0.0, 0.8, -beat)
	var hip := Vector2(11 * thrust - 5 * block, -39 + 6 * absf(beat))
	var chest := hip + Vector2(5 * thrust, -28)
	var head := chest + Vector2(2, -17)
	var skin := tint("FFBD85", "D98973")
	line(Vector2(-36, 0), Vector2(36, 0), Color(INK, 0.26), 8)
	for foot in [Vector2(-28, -4), Vector2(24, -4)]:
		var knee: Vector2 = foot + Vector2(3 + 7 * thrust, -16)
		draw_polyline(PackedVector2Array([hip, knee, foot]), INK, 13, true)
		line(foot - Vector2(5, 0), foot + Vector2(10, 0), INK, 8)
		line(knee, foot - Vector2(0, 3), tint("FFF1CE", "AEA1B0"), 6)
	var guard := chest + Vector2(24 - 9 * thrust, 2 + thrust * 12)
	line(chest, guard, INK, 14)
	line(chest, guard, robe, 8)
	draw_circle(guard, 8, INK)
	draw_circle(guard, 5, skin)
	poly(PackedVector2Array([chest + Vector2(-12, -3), chest + Vector2(10, -3),
			hip + Vector2(20, 9), hip + Vector2(-23, 9)]), robe)
	line(chest + Vector2(9, -2), hip + Vector2(-11, -4), INK, 5)
	line(hip + Vector2(-17, -4), hip + Vector2(16, -4), INK, 7)
	draw_circle(head, 19, INK)
	draw_circle(head, 15.5, skin)
	draw_circle(head + Vector2(-13, 5), 5, skin)
	draw_circle(head + Vector2(9, 4), 2.4, INK)
	line(head + Vector2(3, -3), head + Vector2(12, 0), INK)
	var shoulder := chest + Vector2(-8, 6)
	var elbow := chest + Vector2(6 + 13 * thrust, 18 - 16 * thrust)
	var hand := chest + Vector2(25 + 29 * thrust + 12 * block, 8 - 7 * thrust - 18 * block)
	line(elbow, hand, INK, 13)
	line(elbow, hand, skin, 7)
	line(shoulder, elbow, INK, 21)
	line(shoulder, elbow, robe, 14)
	draw_circle(hand, 8, INK)
	draw_circle(hand, 5, skin)


func _maple(root: Vector2, size: float, golden: bool) -> void:
	var phase := root.x * 0.08
	var wind := 6 * sin(time * 1.65 + phase) + 3 * sin(time * 2.5)
	var leaf := tint("FFBD32", "C67B39") if golden else tint("F44532", "AB3048")
	var sun := tint("FFE577", "F29C42") if golden else tint("FF8040", "D64544")
	var bark := tint("74404A", "492D46")
	draw_set_transform(root, 0, Vector2.ONE * size)
	poly(_trunk, bark, 4)
	for i in range(3):
		var fork := Vector2(-4, -62 - i * 12)
		var tip := Vector2((i-1) * 57 + wind, -119 - 54 * (i % 2) - i * 8)
		var joint := fork.lerp(tip, 0.58) + Vector2(-7, 11)
		var branch := PackedVector2Array([fork, joint, tip])
		draw_polyline(branch, INK, 13, true)
		draw_polyline(branch, bark, 6, true)
		draw_set_transform(root + tip * size, wind * 0.009 + 0.04 * sin(time * 2 + i),
				Vector2.ONE * size)
		poly(_crown, leaf, 3.5)
		poly(_lit, sun, 0)
		draw_set_transform(root, 0, Vector2.ONE * size)


func _foreground() -> void:
	var left := Vector2(-side - 86, 1360)
	var right := Vector2(side + 49, 1306)
	bank(_path([-edge,1280, left.x,1336, -side+68,1351, 0,1438,
			side-100,1312, right.x,1283, edge,1214]), tint("BF5545", "693C58"))
	_maple(left, 1.26, false)
	_maple(right, 1.31, true)
	draw_set_transform(Vector2.ZERO)
	bank(_path([-edge,1302, left.x,1354, -side+58,1370, 0,1472,
			side-102,1344, right.x,1300, edge,1234]), tint("EE8A3D", "92475B"))
	bank(_path([-edge,1391, -side,1470, 0,1524, side,1411, edge,1441]),
			tint("953C49", "543354"))


func _leaves() -> void:
	for i in range(12):
		var t := fposmod(time * (0.12 + 0.013 * (i % 4)) + i * 0.381, 1.0)
		var x := (side if i % 2 else -side) + 95 * sin(i * 17 + 5 * t) + 28 * sin(t * 14)
		var y := (1050 if i % 2 else 600) + 820 * t
		var size := minf(1, sin(t * PI) * 5) * (0.78 + 0.17 * sin(i * 7))
		if size < 0.05:
			continue
		draw_set_transform(Vector2(x, y), i + 6 * t + sin(t * 11), Vector2.ONE * size)
		line(Vector2(0, 5), Vector2(1, 17), INK)
		poly(_blade, tint("FFD447", "E48C38") if i % 3 else tint("FC4930", "CA3945"))
