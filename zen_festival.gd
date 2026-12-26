extends "res://zen_landscape.gd"

const GOLD := Color("FFDC7B")
const PAPER := Color("FFF1C2")
const RED := Color("F44544")
const FIREWORKS := [Color("F9B851"), Color("FF8392"), Color("8DE1D6")]


func celebrate(village: Node2D) -> void:
	height = village.height
	visible = height > 156.0 and height < 204.0
	if not visible:
		return
	time = village.time
	side = village.side
	edge = village.edge
	modulate.a = smoothstep(156.0, 165.0, height)
	queue_redraw()


func _draw() -> void:
	# Let the last lanterns rise away, while the cable stays with the village.
	var lift := smoothstep(160, 181, height)
	var clear := smoothstep(185.0, 194.0, height)
	var sky_offset := 900 * clear + 1600 * smoothstep(190.0, 207.0, height)
	draw_set_transform(Vector2(0, -sky_offset), 0)
	for i in 3:
		var age := fposmod(time / 7.5 + i * 0.348, 1.0)
		var center := Vector2(side * (-0.83 if i == 0 else (0.84 if i == 1 else -0.22)), 235 + 82 * i)
		_firework(center, age, FIREWORKS[i], 145 - i * 18)
	for i in ceili(edge / 45):
		var rise := fposmod(i * 0.38197 + time * (0.039 + i % 4 * 0.006) + lift * 0.48, 1.0)
		var x := edge * (1.9 * fposmod(i * 0.7236, 1.0) - 0.95) + 35 * sin(rise * TAU + i)
		var pos := Vector2(x, 650 - 745 * rise - sky_offset)
		var size := (0.52 + 0.14 * (i % 5)) * smoothstep(0, 0.18, rise)
		if size > 0.04:
			_sky_light(pos, size, i)
	draw_set_transform(Vector2.ZERO, 0)
	_garland()
	# The procession follows the near edge of the road.
	for i in 4:
		var pair := edge + 55.0 if i >= 2 else 0.0
		var x := wrapf(time * 20.0 + (i % 2) * 72.0 + pair - side, -edge - 55, edge + 55)
		_guest(Vector2(x, 1272 + 20 * (i % 2)), i)


func _firework(center: Vector2, age: float, color: Color, radius: float) -> void:
	if age > 0.35:
		return
	if age < 0.085:
		var y := lerpf(555, center.y, 1 - pow(1 - age / 0.085, 2))
		line(Vector2(center.x, y + 34), Vector2(center.x, y), Color(color, 0.65), 2)
		draw_circle(Vector2(center.x, y), 4, PAPER)
		return
	var t := (age - 0.085) / 0.265
	var fade := 1.0 - smoothstep(0.35, 1.0, t)
	var spread := 1 - pow(1 - t, 3)
	for i in 28:
		var ray := Vector2.from_angle(i * TAU / 28)
		var p := center + ray * radius * spread * (0.66 if i % 2 else 1.0) + Vector2.DOWN * 67 * t * t
		var spark := Color(color if i % 2 == 0 else PAPER, fade)
		line(p, p - ray * (16 * fade) - Vector2.DOWN * (12 * t), spark, 3)
		draw_circle(p, 3.8 * fade, spark)


func _sky_light(p: Vector2, size: float, i: int) -> void:
	draw_set_transform(p, sin(time * 1.24 + i) * 0.14, Vector2.ONE * size)
	draw_circle(Vector2.ZERO, 34, Color("FFAB4428"))
	poly(PackedVector2Array([Vector2(-13,-21),Vector2(12,-21),Vector2(16,-15),
		Vector2(10,18),Vector2(-10,18),Vector2(-16,-15)]), Color("FF984D"), 2.4)
	line(Vector2(-5,12), Vector2(5,12), GOLD, 7)
	draw_circle(Vector2(0,7), 5, PAPER)
	draw_set_transform(Vector2.ZERO)


func _garland() -> void:
	var count := ceili(edge / 47)
	var cable := PackedVector2Array()
	for i in range(-count, count + 1):
		var x := i * 47.0
		cable.append(Vector2(x, 506 + cos(x * 0.0054) * 81 + 3 * sin(time + x * 0.01)))
	draw_polyline(cable, INK, 4, true)
	for i in range(count % 2, cable.size(), 2):
		draw_set_transform(cable[i], sin(time * 1.65 + i * 0.28) * 0.115)
		line(Vector2.ZERO, Vector2(0, 77), INK)
		line(Vector2(0, 68), Vector2(0, 86), RED, 5)
		draw_circle(Vector2(0, 38), 41, Color("F858392C"))
		draw_rect(Rect2(-13,10,26,55), INK)
		draw_set_transform(cable[i], sin(time * 1.65 + i * 0.28) * 0.115, Vector2(1,1.15))
		draw_circle(Vector2(0, 32), 23, INK, true, -1, true)
		draw_circle(Vector2(0, 32), 20, RED, true, -1, true)
		draw_circle(Vector2(0, 32), 14, Color("FF873A"))
		for j in [-1,0,1]:
			line(Vector2(-16,32 + j * 9), Vector2(16,32 + j * 9), Color("B93642"), 2)
		draw_circle(Vector2(-7, 27), 4, GOLD)
	draw_set_transform(Vector2.ZERO)


func _guest(p: Vector2, i: int) -> void:
	var stride := sin(time * 3.8 + i * 2)
	draw_set_transform(p, 0)
	line(Vector2(-18,1), Vector2(18,1), Color(INK, 0.38), 5)
	for sign_x in [-1,1]:
		var x: float = stride * 10 * sign_x
		line(Vector2(x,-7), Vector2(x+8,-7), INK, 9)
	draw_set_transform(p - Vector2(0, absf(stride) * 3), stride * 0.025)
	var cloth: Color = [Color("DF5171"),Color("5297AE"),Color("C27EC8"),Color("E37B43")][i]
	poly(PackedVector2Array([Vector2(-14,-63), Vector2(10,-63),Vector2(19,-13), Vector2(-21,-13)]), cloth)
	line(Vector2(-12,-44),Vector2(12,-44), GOLD, 10)
	line(Vector2(-8,-61),Vector2(8,-48), PAPER, 4)
	line(Vector2(-6,-56),Vector2(13,-35+stride*3), INK, 16)
	line(Vector2(-6,-56),Vector2(13,-35+stride*3), cloth, 11)
	draw_circle(Vector2(-10,-94), 11, INK)
	draw_circle(Vector2(0,-77), 19, INK)
	draw_circle(Vector2(6,-75), 13, Color("FFB997"))
	draw_arc(Vector2(0,-77), 11, PI, TAU, 15, INK, 13)
	draw_circle(Vector2(12,-75),2.3,INK)
	draw_circle(Vector2(-8,-88),5,GOLD)
	if i % 2 == 0:
		line(Vector2(14,-35),Vector2(30,-58),INK)
		draw_circle(Vector2(31,-61),13, INK)
		draw_circle(Vector2(31,-61),10, Color("FF7145"))
		draw_circle(Vector2(31,-61),6,GOLD)
	draw_set_transform(Vector2.ZERO)
