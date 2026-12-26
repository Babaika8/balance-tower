extends Node2D

const INK := Color("292343")
const JADE := Color("238B88")
const GOLD := Color("FFC45D")
const CREAM := Color("FFF1BD")
const MANE := Color("E85C3D")
var _time: float
var _head: float
var _reverse: bool
var _last_time := -1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_last_time = -1.0


func fly(seconds: float, half_width: float, night: float) -> void:
	_time = seconds
	# Start outside the frame on each climb. Turn only after the entire tail clears it.
	if _last_time < 0.0:
		_head = -half_width - 140.0
		_reverse = false
	else:
		_head += (seconds - _last_time) * 91.0
		if _head > half_width + 860:
			_head = -half_width - 140.0
			_reverse = not _reverse
	_last_time = seconds
	scale = Vector2(-1, 1) if _reverse else Vector2.ONE
	modulate = Color.WHITE.lerp(Color("ACBCE7"), night * 0.7)
	queue_redraw()


func _spine(back: float) -> Vector2:
	# Propagate a travelling wave from the jaws through the tapering tail.
	var x := _head - back
	var wave := _time * 1.15 - back * 0.012
	return Vector2(x, 462 + 111 * sin(wave) + 55 * sin(x * 0.005 + 0.48 * _time))


func _shape(points: PackedVector2Array, color: Color, width := 3.0) -> void:
	draw_colored_polygon(points, color)
	points.append(points[0])
	draw_polyline(points, INK, width, true)


func _draw() -> void:
	var centers := PackedVector2Array()
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	var belly := PackedVector2Array()
	for i in 81:
		var b := i * 10.0
		var point := _spine(b)
		var normal := (_spine(b + 1) - _spine(b - 1)).normalized().orthogonal()
		var radius := 2.0 + 26 * (1.0 - smoothstep(335, 800, b))
		centers.append(point)
		upper.append(point - normal * radius)
		lower.append(point + normal * radius)
		belly.append(point + normal * radius * 0.38)
	for i in range(1, 78, 3):
		var tip := upper[i + 2] + (upper[i + 1] - centers[i + 1]) * 0.82
		_shape(PackedVector2Array([centers[i], upper[i], tip, upper[i+2], centers[i+2]]), MANE)
	var underside := lower.duplicate()
	underside.reverse()
	_shape(upper + underside, JADE, 4)
	_shape(belly + underside, GOLD, 2.5)
	for i in range(2, 77, 2):
		draw_line(belly[i], lower[i], INK, 2, true)
		if i < 61:
			draw_arc(centers[i], 6, 0.45, 2.85, 6, Color("98DEB1"), 2, true)
	for i in [13, 46]:
		draw_set_transform(centers[i], sin(_time*1.6+i) * 0.34)
		_shape(PackedVector2Array([Vector2(4,4),Vector2(-12,33),Vector2(8,51),
			Vector2(2,57),Vector2(-29,39),Vector2(-17,5)]), JADE)
		for j in 3:
			draw_line(Vector2(5,51), Vector2(14+j*3,45+j*6), CREAM, 4, true)
	draw_set_transform(centers[0], (centers[0]-centers[1]).angle() * 0.48)
	_face()


func _face() -> void:
	for i in 2:
		var root := Vector2(-18 + i * 28, -34)
		var antler := PackedVector2Array([root,root+Vector2(-20,-28),root+Vector2(-59,-39)])
		for width in [13,7]:
			var color := INK if width == 13 else GOLD
			draw_polyline(antler, color, width, true)
			draw_line(antler[1],root+Vector2(-32,-56),color,width,true)
	_shape(PackedVector2Array([Vector2(2,-23), Vector2(-56,-58), Vector2(-47,-38),
		Vector2(-99,-35),Vector2(-64,-14),Vector2(-92,6), Vector2(-52,10),
		Vector2(-68,47),Vector2(-28,37), Vector2(-11,60),Vector2(21,27)]), MANE, 4)
	_shape(PackedVector2Array([Vector2(-43,-9),Vector2(-21,-43), Vector2(20,-36),
		Vector2(42,-3),Vector2(79,-9),Vector2(91,5),Vector2(81,23),Vector2(30,26),
		Vector2(14,43),Vector2(-22,30)]), JADE, 4)
	_shape(PackedVector2Array([Vector2(0,14),Vector2(29,20),Vector2(82,17),
		Vector2(76,31),Vector2(38,35),Vector2(12,46)]), CREAM)
	draw_circle(Vector2(11,-11), 16, INK)
	draw_circle(Vector2(11,-11), 12, CREAM)
	draw_circle(Vector2(16,-10), 8, INK)
	draw_circle(Vector2(18,-13), 3, Color.WHITE)
	draw_line(Vector2(-9,-32), Vector2(30,-19), GOLD, 8, true)
	draw_circle(Vector2(73,5), 4, INK)
	for i in [-1,1]:
		var points := PackedVector2Array()
		for j in 25:
			var u := j / 24.0
			points.append(Vector2(65 - 189*u + 32*sin(u*PI), 14 + i*(26+11*sin(_time*2-u*6))*sin(u*PI)+u*25))
		draw_polyline(points, INK, 6, true)
		draw_polyline(points, CREAM, 3, true)
