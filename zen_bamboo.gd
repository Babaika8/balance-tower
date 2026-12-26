extends "res://zen_landscape.gd"

const STRAW := Color("FFD383")
const CREAM := Color("FFF1CE")
const SKIN := Color("FFBA88")


func _draw() -> void:
	var drop := 100.0 * (1.0 - depth)
	var span := 1.4 * side
	var crest := 904.0 + drop
	_valley(drop)
	_river(crest, span)
	_bridge(crest, span)
	_walker(crest, span)
	for dir in [-1.0, 1.0]:
		_foreground(dir, span, crest + 404 + dir * 22)
	draw_set_transform(Vector2.ZERO)


func _shape(coords: PackedFloat32Array, fill: Color, stroke := 3.2) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	poly(points, fill, stroke)


func _valley(drop: float) -> void:
	var peaks := PackedVector2Array()
	var hills := PackedVector2Array()
	var grove := PackedVector2Array()
	var shore := PackedVector2Array()
	var count := ceili((edge + 24) / 22.0)
	for i in range(-count, count + 1):
		var x := i * 22.0
		var y := 547 + 63 * cos(x * 0.011 + 0.6) + 27 * sin(x * 0.024)
		peaks.append(Vector2(x, y))
		hills.append(Vector2(x, 641 + drop * 0.24 + 44 * cos(x * 0.015 - 1.2) + 26 * sin(x * 0.008)))
		var top := 728 + drop * 0.47 + 28 * cos(x * 0.018) + 14 * sin(i * 5.7)
		grove.append(Vector2(x, top))
		grove.append(Vector2(x + 5, top - 24 - 17 * sin(i * 2.4)))
		grove.append(Vector2(x + 10, top - 9))
		grove.append(Vector2(x + 18, top - 37 - 16 * cos(i * 3.7)))
		shore.append(Vector2(x, 806 + drop + 18 * sin(x * 0.016) + 9 * sin(x * 0.03)))
	bank(peaks, tint("97D9AD", "435D84"))
	bank(hills, tint("56BC88", "315878"), 860 + drop)
	bank(grove, tint("27856B", "233E57"), 864 + drop)
	for dir in [-1.0, 1.0]:
		var root := Vector2(dir * side, 846 + drop)
		_cane(root + Vector2(dir * 82, 0), 393 + dir * 58, dir * 31, 0.76)
		_cane(root - Vector2(dir * 17, 0), 286 - dir * 42, -dir * 36, 0.72)
		_cane(root + Vector2(dir * 28, 0), 452 - dir * 51, -dir * 49, 1.0)
		if edge > 640:
			var outer := maxf(900, edge * 0.82)
			_cane(Vector2(dir * outer, root.y), 414 + dir * 69, -dir * 83, 1.0)
	draw_set_transform(Vector2.ZERO)
	bank(shore, tint("A7D952", "476976"), 866 + drop)
	for i in shore.size():
		shore[i].y += 31
	bank(shore, tint("71DBCD", "386892"))


func _cane(root: Vector2, length: float, lean: float, size: float) -> void:
	var phase := root.x * 0.017
	var wind := sin(time * 1.53 + phase) + 0.45 * sin(time * 2.68 - phase)
	var stalk := PackedVector2Array()
	var rings := PackedVector2Array()
	var shine := PackedVector2Array()
	# All joints share the bending stem. At the root the wind displacement is zero.
	for i in 6:
		var t := i * 0.2
		var bend := t * lean + t * t * (lean * 0.3 + wind * 12)
		var p := root + Vector2(bend, -length * t * (0.78 + depth * 0.22))
		stalk.append(p)
		shine.append(p - Vector2(4 * size, 0))
		rings.append(p - Vector2(12 * size, 0))
		rings.append(p + Vector2(12 * size, 0))
	draw_set_transform(Vector2.ZERO)
	draw_polyline(stalk, INK, 17 * size + 6, true)
	draw_polyline(stalk, tint("65B747", "367069"), 17 * size, true)
	draw_polyline(shine, tint("C7E95A", "749977"), 4 * size, true)
	draw_multiline(rings, INK, 9 * size, true)
	draw_multiline(rings, tint("D5EB69", "85A776"), 3 * size, true)
	var leaf := tint("309350", "265D58")
	var sunlit := tint("A4D938", "568464")
	var tip := tint("75BF35", "41765B")
	for i in [2, 4, 5]:
		var facing := signf(lean) if i != 4 else -signf(lean)
		var angle := 0.11 * sin(time * 2.3 + phase + i) + wind * 0.06
		draw_set_transform(stalk[i], angle, Vector2(facing * size, size))
		_shape([0,0, 14,-24, 42,-40, 35,-21, 21,-7], leaf)
		_shape([0,0, -11,-15, -39,-22, -26,-5, -12,0], leaf)
		_shape([6,-4, 42,-18, 75,-16, 105,-3, 70,-3, 44,2], sunlit)
		_shape([6,-3, 40,-11, 64,2, 84,26, 50,12], leaf)
		_shape([0,0, 20,-5, 37,15, 44,42, 19,19], tip)


func _river(crest: float, span: float) -> void:
	var water := tint("36BFC4", "305982")
	var light := tint("EDFFD8", "92CFE2")
	for j in 3:
		var wave := PackedVector2Array()
		var count := ceili(edge / 36.0) + 1
		for i in range(-count, count + 1):
			var y := crest + 38 + j * 192 + (9 + j * 4) * sin(i * 0.63 + j + time * 0.63)
			wave.append(Vector2(36 * i, y))
		wave.append(Vector2(count * 36, 1600))
		wave.append(Vector2(-count * 36, 1600))
		poly(wave, water.lerp(tint("247CAB", "203459"), j * 0.38), 0)
	for dir in [-1.0, 1.0]:
		# The top of each grassy landing meets the last deck plank.
		draw_set_transform(Vector2(dir * span, crest + 136), 0, Vector2(dir, 1))
		var end := edge - span + 32
		_shape([-25,6, 12,-15, end,-65, end,95, 13,108, -67,91, -55,58], tint("487B60", "293E58"))
		_shape([-25,6, 12,-15, end,-65, end,34, 41,56, -55,58], tint("A7D952", "476976"))
		_shape([-21,6, 10,-3, end,-38, end,-14, 17,19, -26,24], tint("FFE29B", "827388"), 0)
		for i in 5:
			var p := Vector2(-110 + 11 * sin(i * 3 + time * 1.7), 92 + i * 12)
			line(p, p + Vector2(50 - i * 5, 0), Color("B141555F"), 6)
	draw_set_transform(Vector2.ZERO)
	var glints := PackedVector2Array()
	for i in 40:
		var t := (i + 0.5) / 40.0
		var x := (span - 85) * sin(i * 2.41) + 17 * sin(time * 0.87 + i)
		var p := Vector2(x, crest + 80 + 552 * t + 5 * sin(time * 1.24 + i))
		var w := (11 + t * 20) * (1 + 0.72 * sin(time * 1.93 + i * 7))
		glints.append(p - Vector2(w, 0))
		glints.append(p + Vector2(w, 0))
	draw_multiline(glints, Color(light, 0.81), 4, true)


func _deck(x: float, crest: float, span: float) -> float:
	var u := clampf(x / span, -1.0, 1.0)
	return crest + 136 * u * u


func _bridge(crest: float, span: float) -> void:
	var red := tint("F24831", "AC354B")
	var wood := tint("A52F40", "642B48")
	var arch := PackedVector2Array()
	var rail := PackedVector2Array()
	var curb := PackedVector2Array()
	var posts := PackedVector2Array()
	var bays := 5
	for i in range(-bays * 4, bays * 4 + 1):
		var x := span * i / (bays * 4)
		var p := Vector2(x, _deck(x, crest, span))
		arch.append(p)
		rail.append(p - Vector2(0, 53))
		curb.append(p + Vector2(0, 18))
		if i % 4 == 0:
			posts.append(p)
			posts.append(p - Vector2(0, 68))
	for i in range(arch.size() - 1, -1, -1):
		var p := arch[i]
		arch.append(p + Vector2(0, 41 + 42 * pow(p.x / span, 4)))
	poly(arch, wood, 4)
	draw_polyline(curb, INK, 23, true)
	draw_polyline(curb, red, 16, true)
	draw_multiline(posts, INK, 18, true)
	draw_multiline(posts, red, 11, true)
	draw_polyline(rail, INK, 17, true)
	draw_polyline(rail, red, 10, true)
	for i in rail.size():
		rail[i].y += 27
	draw_polyline(rail, INK, 11, true)
	draw_polyline(rail, red, 5, true)
	for i in range(1, posts.size(), 2):
		draw_circle(posts[i], 10, INK)
		draw_circle(posts[i], 6.5, STRAW)
	for i in curb.size():
		curb[i].y -= 17
	draw_polyline(curb, INK, 14, true)
	draw_polyline(curb, STRAW, 7, true)


func _walker(crest: float, span: float) -> void:
	# Zoom changes the stride, never the walk phase or direction.
	var steps := 24
	var stride := (span - 34) * 2 / steps
	var travel := fposmod(time * 2.4 + 3, steps * 2)
	var facing := 1.0 if travel < steps else -1.0
	var step := fposmod(travel, steps)
	var x := facing * (34 - span + step * stride)
	var y := _deck(x, crest, span)
	var bob := 3 * sin(PI * fposmod(step, 1.0))
	var waist := Vector2(0, -43 - bob)
	draw_set_transform(Vector2(x, y), 0, Vector2(facing, 1))
	for i in 2:
		var phase := fposmod(step + i, 2.0)
		var swing := maxf(0, phase - 1)
		var dx := stride * (0.5 - phase + 2 * smoothstep(0, 1, swing))
		var sole := Vector2(dx, -4 - 10 * sin(PI * swing))
		var foot := sole + Vector2(0, _deck(x + facing * dx, crest, span) - y)
		var knee := waist.lerp(foot, 0.5) + Vector2(4 + 9 * sin(PI * swing), 0)
		draw_polyline(PackedVector2Array([waist, knee, foot]), INK, 11, true)
		var heel := _deck(x + facing * (dx - 5), crest, span) - y
		var toe := _deck(x + facing * (dx + 9), crest, span) - y
		line(sole + Vector2(-5, heel), sole + Vector2(9, toe), INK, 8)
	draw_set_transform(Vector2(x, y + waist.y), 0, Vector2(facing, 1))
	var coat := tint("5364C6", "454B91")
	var flutter := 4 * sin(time * 5)
	_shape([-21,8, -9,-30, 2,-37, 15,-29, 18,8], coat)
	_shape([-16,-9, 15,-11, 16,-4, -18,-2], INK, 0)
	_shape([-3,-32, -25,-30, -44,-36+flutter, -37,-27+flutter, -42,-23+flutter, -22,-21, 4,-25], CREAM)
	_shape([-6,-34, 0,-59, 23,-55, 24,-39, 15,-32, 6,-31], INK)
	_shape([9,-47, 23,-47, 23,-40, 16,-35, 9,-37], SKIN, 0)
	draw_circle(Vector2(17,-42), 2, INK)
	_shape([-10,-36, 19,-33, 15,-23, 1,-26, -9,-29], CREAM)
	_shape([-29,-54, 9,-78, 47,-50, 25,-46, -8,-47], STRAW, 3.6)
	_shape([-23,-54, 9,-75, -4,-52], Color("E99B46"), 0)
	line(Vector2(-23,-53), Vector2(41,-50), INK, 3)
	_shape([0,-73, 9,-79, 18,-72], INK, 0)
	var arm := -14 * cos(step * PI)
	var elbow := Vector2(-7 + arm, -6)
	var wrist := elbow + Vector2(12, 8)
	line(elbow, wrist, INK, 12)
	line(elbow, wrist, SKIN, 6)
	line(Vector2(-3,-25), elbow, INK, 19)
	line(Vector2(-3,-25), elbow, coat, 13)
	draw_circle(elbow, 8, INK)
	draw_circle(elbow, 5, coat)
	draw_circle(wrist, 6, INK)
	draw_circle(wrist, 3.5, SKIN)


func _foreground(dir: float, span: float, y: float) -> void:
	var end := edge - side + 30
	var root := Vector2(dir * (span + 28), y + 22)
	_cane(root, 418 + dir * 50, dir * 24, 1.33)
	_cane(root + Vector2(dir * 43, 0), 316 - dir * 54, -dir * 64, 1.12)
	draw_set_transform(Vector2(side * dir, y), 0, Vector2(dir, 1))
	var bottom := 1600 - y
	_shape([-side,bottom, -side, bottom-25, -141,113, -102,41, -52,-12, 37,-23,
			end,-107, end,bottom], tint("408E58", "254959"), 4)
	_shape([-102,41, -52,-12, 37,-23, end,-107, end,23, 87,53, -7,71], tint("96CB42", "466D65"))
	var stone := tint("AAA7B1", "656481")
	_shape([34,33, 49,-6, 80,-21, 113,-14, 137,24, 104,46, 60,46], stone)
	_shape([44,6, 49,-6, 80,-21, 113,-14, 121,0, 90,-3, 58,8], tint("C0DC50", "608072"))
	_lantern()
	_shape([-88,38, -71,10, -48,7, -29,20, -23,43, -63,49], stone)
	_shape([17,32, 6,5, 24,17, 37,-3, 36,21, 59,8, 46,34], tint("65B747", "367069"))


func _lantern() -> void:
	var stone := tint("C2BDC0", "7B7891")
	var shade := tint("787993", "484768")
	_shape([-48,12, -38,-6, 38,-6, 48,12, 46,21, -47,21], shade, 4)
	_shape([-29,4, -17,-59, 17,-59, 29,4], stone, 4)
	_shape([8,2, 7,-56, 16,-56, 26,2], shade, 0)
	_shape([-43,-73, 43,-73, 43,-63, 24,-51, -24,-51, -43,-63], stone, 4)
	_shape([-31,-120, 31,-120, 31,-74, -31,-74], shade, 4)
	_shape([-21,-111, 21,-111, 21,-82, -21,-82], tint("FFE297", "FFBB53"))
	line(Vector2(0,-111), Vector2(0,-82), INK, 4)
	_shape([-60,-121, -35,-132, -12,-155, 12,-155, 35,-132, 60,-121,
			55,-114, -55,-114], stone, 4)
	_shape([-43,-123, -21,-132, -9,-152, 9,-152, 20,-132, 44,-123], shade, 0)
	_shape([-13,-155, -16,-165, 0,-185, 16,-165, 13,-155], stone, 4)
