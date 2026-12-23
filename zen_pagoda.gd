extends Node2D

const INK := Color("382338")
const GOLD := Color("ffd475")

var _roof := Color("454460")
var _tile := Color("777590")
var _red := Color("dc4935")
var _wall := Color("ffedc9")
var _window := Color("99645b")
var _stone := Color("aaa1a9")
var _paper := Color("f54335")
var _time := 0.0


func light(night: float, time: float) -> void:
	var dusk := clampf(night, 0.0, 1.0)
	_time = time
	_roof = Color("454460").lerp(Color("292843"), dusk)
	_tile = Color("777590").lerp(Color("565579"), dusk)
	_red = Color("dc4935").lerp(Color("923044"), dusk)
	_wall = Color("ffedc9").lerp(Color("a096ab"), dusk)
	_stone = Color("aaa1a9").lerp(Color("625b77"), dusk)
	_window = Color("99645b").lerp(Color("ffe094"), smoothstep(0.08, 0.6, dusk))
	_paper = Color("f54335").lerp(Color("ff702e"), dusk)
	queue_redraw()


func _draw() -> void:
	_foundation()
	_spire()
	# Eave height, floor height, half wall, half roof, half ridge, roof rise.
	_tier(-58, -16, 66, 103, 51, 30, true)
	_tier(-118, -86, 53, 87, 40, 28)
	_tier(-176, -144, 41, 71, 5, 35)


func _outline(points: PackedVector2Array, fill: Color, width := 3.5) -> void:
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, INK, width, true)


func _foundation() -> void:
	_outline(PackedVector2Array([
		Vector2(-76, -17), Vector2(76, -17), Vector2(83, -2), Vector2(-83, -2),
	]), _stone, 4.0)
	draw_line(Vector2(-77, -13), Vector2(77, -13), INK, 4.0)
	_outline(PackedVector2Array([
		Vector2(-21, -16), Vector2(21, -16), Vector2(29, -2), Vector2(-29, -2),
	]), _wall)
	draw_line(Vector2(-25, -9), Vector2(25, -9), INK, 3.0)


func _spire() -> void:
	draw_line(Vector2(0, -250), Vector2(0, -206), INK, 6.0)
	draw_circle(Vector2(0, -249), 6.0, INK)
	draw_circle(Vector2(0, -249), 3.0, GOLD)
	var rings := PackedVector2Array()
	for i in range(3):
		var y := -237 + 10 * i
		var radius := 7 + 3 * i
		rings.append(Vector2(-radius, y))
		rings.append(Vector2(radius, y))
	draw_multiline(rings, INK, 8.0, true)
	draw_multiline(rings, GOLD, 4.0, true)


func _tier(eave: float, base: float, wall: float, span: float, ridge: float,
		rise: float, entrance := false) -> void:
	draw_set_transform(Vector2(0, eave), 0.0)
	var h := base - eave
	var inner := wall * 0.32
	draw_rect(Rect2(-wall, 0, wall * 2, h), _wall)
	var columns := PackedVector2Array()
	var panes := PackedVector2Array()
	for side in [-1.0, 1.0]:
		for x in [inner, wall]:
			columns.append(Vector2(side * x, 0))
			columns.append(Vector2(side * x, h))
		var center: float = side * (wall + inner) * 0.5
		panes.append(Vector2(center, 10))
		panes.append(Vector2(center, h - 8))
	draw_multiline(panes, INK, 19.0 if entrance else 15.0)
	draw_multiline(panes, _window, 13.0 if entrance else 9.0)
	draw_multiline(columns, INK, 13.0)
	draw_multiline(columns, _red, 7.0)
	var opening := inner - 5.0
	draw_rect(Rect2(-opening, 4, opening * 2, h - 5), INK)
	var inset := Rect2(-opening + 2, 9, 2 * opening - 4, h - 15)
	draw_rect(inset, _red if entrance else _window)
	draw_line(Vector2(0, 8), Vector2(0, h - 3), INK, 3.0)
	if entrance:
		draw_line(Vector2(-6, h - 16), Vector2(6, h - 16), GOLD, 4.0)
	draw_line(Vector2(-wall - 8, 3), Vector2(wall + 8, 3), INK, 8.0)
	draw_line(Vector2(-wall - 8, 4), Vector2(wall + 8, 4), _red, 3.5)
	draw_line(Vector2(-wall - 9, h), Vector2(wall + 9, h), INK, 8.0)
	draw_line(Vector2(-wall - 7, h), Vector2(wall + 7, h), _red, 3.5)
	_canopy(span, ridge, rise)
	if span > 80:
		_lantern(Vector2(15 - span, eave - 6), 0.4 + span)
		_lantern(Vector2(span - 15, eave - 6), 1.6 + span)


func _canopy(span: float, ridge: float, rise: float) -> void:
	# Mirror one swept roof profile, keeping a blunt, inked tip at each end.
	var run := span - ridge
	var half := PackedVector2Array([
		Vector2(ridge, -rise),
		Vector2(ridge + run * 0.26, -rise * 0.68),
		Vector2(ridge + run * 0.50, -rise * 0.48),
		Vector2(span - 15, -12), Vector2(span - 6, -14),
		Vector2(span, -19), Vector2(span, -14),
		Vector2(span - 7, -7), Vector2(span - 19, -3),
		Vector2(span - 37, 0),
	])
	var shape := half.duplicate()
	for i in range(half.size() - 1, -1, -1):
		shape.append(Vector2(-half[i].x, half[i].y))
	draw_colored_polygon(shape, _roof)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-ridge, -rise), Vector2(ridge, -rise),
		Vector2(span - 35, -7), Vector2(35 - span, -7),
	]), _roof.lerp(_tile, 0.32))
	draw_polyline(PackedVector2Array([
		Vector2(5 - span, -12), Vector2(19 - span, -7), Vector2(37 - span, -4),
		Vector2(span - 37, -4), Vector2(span - 19, -7), Vector2(span - 5, -12),
	]), _tile, 3.5, true)
	shape.append(shape[0])
	draw_polyline(shape, INK, 4.0, true)


func _lantern(anchor: Vector2, phase: float) -> void:
	var swing := sin(_time * 2.4 + phase) * 0.115 + sin(_time * 1.3) * 0.055
	draw_set_transform(anchor, swing)
	draw_line(Vector2.ZERO, Vector2(0, 31), INK, 3.5)
	draw_line(Vector2(0, 26), Vector2(0, 32), _red, 4.0)
	_outline(PackedVector2Array([
		Vector2(-5, 7), Vector2(5, 7), Vector2(8, 12), Vector2(8, 20),
		Vector2(5, 25), Vector2(-5, 25), Vector2(-8, 20), Vector2(-8, 12),
	]), _paper, 3.0)
	draw_line(Vector2(-2, 11), Vector2(-2, 20), GOLD, 3.0)
