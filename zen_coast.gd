extends Node2D

# Same frame of reference as the portrait game, with extra coastline on wide screens.
const Junk := preload("res://zen_junk.gd")
const Pagoda := preload("res://zen_pagoda.gd")
const INK := Color("28243F")
const FRAME := 1560.0
var _edge := 0.0
var _sun := 0.0
var _time := 0.0
var _night := 0.0
var _water := 0.0
var _shore := 0.0
var _summit := 0.0
var _fields := 0.0
var _boats: Array[Junk] = []
var _temple := Pagoda.new()
var _front := Node2D.new()


func _ready() -> void:
	visible = false
	add_child(_temple)
	add_child(_front)
	_front.draw.connect(_foreground)


func travel(view: Vector2, height: float, seconds: float, night: float, moon_x: float) -> void:
	visible = height > 15.0
	if not visible:
		return
	# Once Fuji has left the bottom, draw the far shore over the GLB sky.
	# The water is below all clouds at the handoff; no crossfade is needed.
	z_index = 1 if height >= 41.0 else 0
	scale = Vector2.ONE * view.y / FRAME
	position.x = view.x * 0.5
	_edge = position.x / scale.x
	_sun = (moon_x - 0.5) * _edge * 2.0
	_time = seconds
	_night = night
	# Each bank crosses the same waterline. No timed scenery swaps on slow runs.
	var pass_open := smoothstep(15.0, 34.0, height)
	_shore = smoothstep(37.0, 83.0, height)
	_water = 1130.0 - 343.0 * pass_open + 848.0 * smoothstep(46.0, 88.0, height)
	var approach := smoothstep(41.0, 67.0, height)
	_summit = 1530.0 - 343.0 * pass_open - 558.0 * approach + 44.0 * smoothstep(67.0, 91.0, height)
	_fields = _summit + 50 + 164 * _shore - 78 * smoothstep(81.0, 101.0, height)
	var temple_size := 0.58 + 0.54 * _shore
	_temple.visible = _summit - 270.0 * temple_size < _water
	if _temple.visible:
		_temple.position = Vector2(_side() * 0.97, _summit)
		_temple.scale = Vector2.ONE * temple_size
		_temple.light(night, seconds)
	_fleet(pass_open)
	queue_redraw()
	_front.queue_redraw()


func _side() -> float:
	return minf(_edge * 0.63, 395.0)


func _color(day: String, dark: String) -> Color:
	return Color(day).lerp(Color(dark), _night)


func _fleet(opening: float) -> void:
	var used := 0
	# Repeat beyond the viewport, never turn a boat round mid-crossing.
	for lane in 2:
		var distant := lane == 0
		var factor := (0.51 if distant else 1.04) * lerpf(0.65, 1.0, opening)
		var y := _water + (126.0 if distant else 371.0) + 190.0 * _shore
		if y - 180.0 * factor - 105.0 > FRAME:
			continue
		var gap := minf(_edge * 2.12, 1140.0 if distant else 1390.0)
		var phase := _time * (5.6 if distant else 8.5) - gap * (0.33 if distant else 0.82)
		var index := floori((phase + _edge + 205) / gap)
		var x := fposmod(phase + _edge + 205.0, gap) - _edge - 205.0
		while x < _edge + 205.0:
			if used == _boats.size():
				var boat := Junk.new()
				add_child(boat)
				_boats.append(boat)
			_boats[used].visible = true
			var offset := sin(index * 2.11) * (29.0 if distant else 101.0)
			var size := factor + offset * 0.0018
			_boats[used].sail(Vector2(x, y + offset), size, 1.0, _time + 3.5 * lane + index, _night, distant)
			used += 1
			x += gap
			index -= 1
	for i in range(used, _boats.size()):
		_boats[i].visible = false


func _fill_below(c: Node2D, line: PackedVector2Array, bottom: float, color: Color) -> void:
	var poly := line.duplicate()
	poly.append(Vector2(line[-1].x, bottom))
	poly.append(Vector2(line[0].x, bottom))
	c.draw_colored_polygon(poly, color)
	c.draw_polyline(line, INK, 3.0, true)


func _draw() -> void:
	if _summit > _water + 350.0:
		return
	var ridge := PackedVector2Array()
	for i in range(-ceili(_edge / 14.0), ceili(_edge / 14.0) + 1):
		var x := i * 14.0
		var y := _summit - 197.0 + 59.0 * cos(x * 0.011) + 36.0 * sin(x * 0.024) + 27.0 * sin(x * 0.006)
		ridge.append(Vector2(x, y))
	_fill_below(self, ridge, _summit + 150.0, _color("DBA8A5", "495581"))
	var hill := PackedVector2Array()
	for i in range(-ceili(_edge / 15.0), ceili(_edge / 15.0) + 1):
		var x := i * 15.0
		hill.append(Vector2(x, _summit - 95 + 45 * cos((x - 50) * 0.013) + 23 * sin(x * 0.021)))
	_fill_below(self, hill, _summit + 170, _color("97B39F", "334971"))
	var forest := PackedVector2Array()
	for i in range(-ceili(_edge / 19.0), ceili(_edge / 19.0) + 1):
		var x := i * 19.0
		var base := _summit - 8 - 30 * sin(x * 0.027)
		forest.append(Vector2(x, base))
		forest.append(Vector2(x + 9, base - 52.0 - 41.0 * sin(i * 9.0)))
	_fill_below(self, forest, _summit + 150, _color("497471", "243657"))
	if _temple.visible:
		for i in [-1, 1]:
			var x: float = _temple.position.x + i * _temple.scale.x * 116
			# Bury the full base behind the curved ridge, including its downhill edge.
			var foot := maxf(_hill_y(x - 20), _hill_y(x + 20)) + 3.0
			_pine(self, Vector2(x, foot), 0.72)
	var rise := PackedVector2Array()
	for i in range(-ceili(_edge / 16.0), ceili(_edge / 16.0) + 1):
		var x := i * 16.0
		rise.append(Vector2(x, _hill_y(x)))
	_fill_below(self, rise, maxf(_fields + 400, _summit + 200), _color("91B46F", "355476"))


func _hill_y(x: float) -> float:
	return _summit + smoothstep(90.0, 340.0, absf(x - _side())) * 78


func _pine(c: Node2D, root: Vector2, size: float) -> void:
	var tip := root - Vector2(0, size * 175)
	var right := Vector2(27 * size, 0)
	c.draw_colored_polygon(PackedVector2Array([root - right, tip, root + right]), _color("424264", "20243E"))
	c.draw_colored_polygon(PackedVector2Array([root, tip, root + right]), _color("333552", "181E35"))


func _foreground() -> void:
	if _fields - 120 < _water:
		_mill()
		_terraces()
	if _water >= FRAME + 60:
		return
	var ocean := _color("409EAD", "34578B")
	var deep := _color("426485", "1C305A")
	_front.draw_rect(Rect2(-_edge, _water, _edge * 2, FRAME + 60 - _water), ocean)
	_shoreline()
	for j in range(1, 6):
		var level := _water + j * j * 24.0
		if level > FRAME + 20:
			break
		var wave := PackedVector2Array()
		for i in range(-ceili(_edge / 24), ceili(_edge / 24) + 1):
			var x := i * 24.0
			wave.append(Vector2(x, level + j * 2.1 * sin(x * 0.023 + _time * 0.71 + j)))
		wave.append(Vector2(wave[-1].x, FRAME + 40))
		wave.append(Vector2(wave[0].x, FRAME + 40))
		_front.draw_colored_polygon(wave, ocean.lerp(deep, j * 0.2))
	var light := _color("FFDF9E", "B0DEF2")
	# The far bank blocks the moon path. Keep a quiet strip next to the surf.
	var reflection := smoothstep(80.0, 355.0, _summit - _water)
	if reflection > 0.0:
		for i in 22:
			var depth := (i + 0.5) / 22.0
			var y := _water + 36 + 710 * depth + 3 * sin(_time * 1.1 + i)
			if y > FRAME:
				break
			var x := _sun + (16 + 84 * depth) * sin(i * 14.2 + _time * 0.54)
			var w := 17.0 + (24.0 + 14.0 * sin(_time * 1.6 + i)) * sin(depth * PI)
			var alpha := reflection * (1.0 - depth) * 0.74
			_front.draw_line(Vector2(x-w,y), Vector2(x+w,y), Color(light, alpha), 3 + depth * 4, true)
	for i in ceili(_edge * 0.17):
		var x := _edge * 2 * (fposmod(i * 0.7236, 1.0) - 0.5) + sin(i + _time) * 10
		var y := _water + 55 + fposmod(i * 0.451, 1.0) * 704
		var w := 16 + sin(_time * 1.6 + i) * 11
		_front.draw_line(Vector2(x-w,y), Vector2(x+w,y), Color(light,0.36), 2.8, true)


func _mill() -> void:
	var x := -_side()
	var y := _level(x, 0) - 9.0
	var beam := _color("AC5340", "734059")
	var plank := _color("FFD38A", "E69D6D")
	var pool := _color("64ABB0", "416589")
	# The irrigation mill is planted on the uppermost terrace.
	var base := Vector2(x - 81, y)
	_front.draw_set_transform(base, 0)
	_front.draw_rect(Rect2(-53,-103,109,106), INK)
	_front.draw_rect(Rect2(-48,-92,99,92), _color("E7B686", "91778A"))
	_front.draw_rect(Rect2(-48,-44,99,44), beam)
	for post in [-45,-14,17,48]:
		_front.draw_line(Vector2(post,-93), Vector2(post,0), INK, 6)
	for pane in [-30,1,32]:
		_front.draw_rect(Rect2(pane-10,-78,20,27), INK)
		_front.draw_rect(Rect2(pane-7,-75,14,21), _color("FFEEC3", "FFDA7C"))
		_front.draw_line(Vector2(pane,-77), Vector2(pane,-53), INK, 3)
	var roof := PackedVector2Array([Vector2(-75,-87), Vector2(-37,-139), Vector2(29,-139),
		Vector2(74,-87), Vector2(67,-82), Vector2(-67,-82)])
	_front.draw_colored_polygon(roof, _color("75566A", "47395C"))
	roof.append(roof[0])
	_front.draw_polyline(roof, INK, 5, true)
	_front.draw_line(Vector2(-41,-139), Vector2(34,-139), INK, 9, true)
	_front.draw_set_transform(Vector2.ZERO, 0)
	var channel := PackedVector2Array([Vector2(-_edge,y-3), Vector2(x,y-3), Vector2(x+42,y+14)])
	_front.draw_polyline(channel, INK, 21, true)
	_front.draw_polyline(channel, pool, 15, true)
	for i in 3:
		var p := Vector2(x - 130 + fposmod(i * 35 + _time * 41, 104), y - 3)
		_front.draw_line(p, p + Vector2(14,0), Color("CFEBCE"), 3)
	var hub := Vector2(x, y - 54)
	var spokes := PackedVector2Array()
	var paddles := PackedVector2Array()
	for i in 12:
		var arm := Vector2.from_angle(_time * 0.48 + i * TAU / 12)
		var tip := hub + arm * 54
		spokes.append(hub)
		spokes.append(tip)
		paddles.append(tip - arm * 7)
		paddles.append(tip + arm * 6)
	_front.draw_multiline(spokes, INK, 9, true)
	_front.draw_multiline(spokes, plank, 4, true)
	_front.draw_arc(hub, 49, 0, TAU, 48, INK, 15, true)
	_front.draw_arc(hub, 49, 0, TAU, 48, beam, 8, true)
	_front.draw_multiline(paddles, INK, 14, true)
	_front.draw_multiline(paddles, plank, 8, true)
	var stand := PackedVector2Array([Vector2(x-24,y), hub, Vector2(x+24,y)])
	_front.draw_polyline(stand, INK, 13, true)
	_front.draw_polyline(stand, beam, 7, true)
	_front.draw_circle(hub, 12, INK)
	_front.draw_circle(hub, 6, plank)
	for i in 4:
		var t := fposmod(i * 0.25 + _time * 1.1, 1.0)
		var foam := Vector2(x - 14 - t * 45, y - 7 - 11 * sin(t * PI))
		_front.draw_line(foam, foam + Vector2(6,1), Color("EFF9D2"), 3, true)


func _shoreline() -> void:
	var depth := smoothstep(-50.0, 160.0, _water - _summit)
	var rim := PackedVector2Array()
	for i in range(-ceili(_edge / 12), ceili(_edge / 12) + 1):
		var x := i * 12.0
		rim.append(Vector2(x, _water + depth * (17.0 * sin(x * 0.014) - 21.0)))
	_fill_below(_front, rim, _water + 10, _color("409EAD", "34578B"))
	if depth > 0.0:
		_front.draw_polyline(rim, INK, 3 + depth * 24, true)
		_front.draw_polyline(rim, _color("F8B477", "514973"), depth * 21, true)
		for i in rim.size():
			rim[i].y += depth * (17 + 3 * sin(_time * 1.7 + i * 0.2))
		_front.draw_polyline(rim, Color(0.8,0.97,0.97,depth * 0.73), 4, true)


func _level(x: float, row: int) -> float:
	var slope := (32 + row * 3) * sin(x * 0.009 + row * 0.76) + 18 * sin(x * 0.017 - row * 0.45)
	return _fields + 72 + row * (79 + 12 * row) + slope + 19 * sin(x * 0.0042)


func _terraces() -> void:
	var crops := _color("537C52", "243C55")
	var grass := _color("B6CF66", "588587")
	var pond := _color("87C6B7", "54809C")
	var gold := _color("F6D97D", "78979D")
	var rim := _color("55765A", "254157")
	for row in 7:
		if _level(0, row) > minf(FRAME, _water) + 120:
			break
		var level := PackedVector2Array()
		for i in range(-ceili(_edge/12), ceili(_edge/12) + 1):
			var x := i * 12.0
			level.append(Vector2(x, _level(x, row)))
		var pond_row := row % 3 != 0
		_fill_below(_front, level, _fields + 1600, pond if pond_row else grass)
		_front.draw_polyline(level, INK, 23.0 + row * 4, true)
		_front.draw_polyline(level, rim, 18.0 + row * 4, true)
		var ridge := level.duplicate()
		for i in ridge.size():
			ridge[i].y -= 6 + row
		_front.draw_polyline(ridge, gold if pond_row else grass, 8 + row * 2, true)
		var spacing := 26.0 + row * 7.0
		var rice := PackedVector2Array()
		var gleam := PackedVector2Array()
		for i in range(-ceili(_edge/spacing), ceili(_edge/spacing) + 1):
			var x := i * spacing + row * 3
			var p := Vector2(x, _level(x, row) + 32 + row * 14)
			var sway := sin(_time * 1.7 + x * 0.02 + row) * 3
			var shoot := Vector2(sway, -13 - row * 2)
			for blade in [-1, 0, 1]:
				rice.append(p)
				rice.append(p + shoot + Vector2(blade * (7 + row), absf(blade) * 5))
			if pond_row:
				gleam.append(p + Vector2(-10, 3))
				gleam.append(p + Vector2(12 + sway, 3))
		_front.draw_multiline(rice, crops, 3 + 0.6 * row, true)
		if not gleam.is_empty():
			_front.draw_multiline(gleam, _color("E1E6AB", "749FB0"), 3.0, true)
		if row == 1 or row == 3 or row == 4:
			var x := _side() * (1.0 if row == 3 else -1.0)
			var feet := Vector2(x, _level(x, row) + 36 + row * 15)
			var distance := smoothstep(55.0, 150.0, _water - feet.y)
			if distance > 0.0:
				_planter(feet, 0.54 + row * 0.15, row, distance)


func _planter(feet: Vector2, size: float, row: int, distance: float) -> void:
	var bend := 0.5 - 0.5 * cos(_time * (1.4 + row * 0.09) + row * 2.3)
	var facing := -1 if row == 3 else 1
	_front.draw_set_transform(feet, 0, Vector2(size * facing, size) * maxf(0.01,distance))
	var hip := Vector2(-6, -46 + 9 * bend)
	var neck := hip + Vector2(0,-42).rotated(0.20 + 1.1 * bend)
	var hand := neck.lerp(Vector2(51, -6), 0.42 + 0.58 * bend)
	var coat := _color("D55245", "C46658") if row != 3 else _color("51539A", "687CB0")
	var skin := _color("EB9766", "BC7E66")
	var straw := _color("F7C760", "E3AC69")
	var head := neck + Vector2(4, -13)
	_front.draw_line(Vector2(-23,3), Vector2(33,3), Color(INK,0.36), 5)
	for dx in [-12,16]:
		_front.draw_polyline(PackedVector2Array([hip, Vector2(dx + bend * 9, -23), Vector2(dx,0)]), INK, 11, true)
	_front.draw_line(hip, neck, INK, 36, true)
	_front.draw_line(hip, neck, coat, 29, true)
	_front.draw_line(neck, hand, INK, 13, true)
	_front.draw_line(neck, hand, skin, 7, true)
	_front.draw_line(neck, neck.lerp(hand,0.57), coat, 16, true)
	_front.draw_circle(head, 16, INK, true,-1,true)
	_front.draw_circle(head + Vector2(6,2), 9, skin)
	_front.draw_circle(head + Vector2(10,1), 2, INK)
	var brim := Vector2(31, 0).rotated(bend * 0.25)
	var hat := PackedVector2Array([head - brim, head + Vector2(3,-23), head + brim, head + Vector2(0,4)])
	_front.draw_colored_polygon(hat, straw)
	hat.append(hat[0])
	_front.draw_polyline(hat, INK, 4.0, true)
	for i in [-1,1]:
		_front.draw_line(hand + Vector2(0,6), hand + Vector2(i * 7,-11), Color("406344"), 3.0)
	_front.draw_set_transform(Vector2.ZERO, 0)
