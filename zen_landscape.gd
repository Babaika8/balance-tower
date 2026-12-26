extends Node2D

# Shared portrait coordinates; drawing past the sides keeps wide screens filled.
const INK := Color("28243F")
var edge: float
var side: float
var time: float
var night: float
var height: float
var depth: float


func travel(view: Vector2, level: float, seconds: float, darkness: float,
		arrival: float, departure: float, drift: float) -> void:
	height = level
	time = seconds
	night = darkness
	depth = arrival
	var zoom := lerpf(0.82, 1.0, arrival) + 0.045 * drift
	scale = Vector2.ONE * (view.y / 1560.0) * zoom
	edge = view.x * 0.5 / scale.x
	side = minf(edge * 0.62, 410.0)
	position = Vector2(view.x * 0.5, (600 * (1 - arrival) - 48 * drift + 1600 * departure) * view.y / 1560)
	animate()
	queue_redraw()


func animate() -> void:
	pass


func tint(day: String, dark: String) -> Color:
	return Color(day).lerp(Color(dark), night)


func poly(points: PackedVector2Array, fill: Color, stroke: float = 3.0) -> void:
	draw_colored_polygon(points, fill)
	if stroke > 0.0:
		var outline := points.duplicate()
		outline.append(points[0])
		draw_polyline(outline, INK, stroke, true)


func line(a: Vector2, b: Vector2, color: Color, width: float = 3.0) -> void:
	draw_line(a, b, color, width, true)


func bank(points: PackedVector2Array, fill: Color, bottom: float = 1600.0) -> void:
	var shape := points.duplicate()
	shape.append(Vector2(points[-1].x, bottom))
	shape.append(Vector2(points[0].x, bottom))
	draw_colored_polygon(shape, fill)
	draw_polyline(points, INK, 3.0, true)
