extends Node2D

const INK := Color("382338")
const BRASS := Color("ffd475")
const LAMP := Vector2(-78, -41)

# Each pair is a batten, from the loose trailing edge to the leading edge.
const MAIN := [
	Vector2(-44, -126), Vector2(1, -147),
	Vector2(-56, -114), Vector2(10, -133),
	Vector2(-63, -100), Vector2(16, -116),
	Vector2(-66, -85), Vector2(19, -97),
	Vector2(-65, -71), Vector2(20, -78),
	Vector2(-60, -57), Vector2(18, -58),
	Vector2(-52, -45), Vector2(13, -38),
]
const FORE := [
	Vector2(40, -105), Vector2(65, -117),
	Vector2(32, -94), Vector2(73, -104),
	Vector2(28, -81), Vector2(78, -89),
	Vector2(27, -67), Vector2(80, -73),
	Vector2(29, -53), Vector2(78, -57),
	Vector2(34, -39), Vector2(72, -43),
]

var _time := 0.0
var _night := 0.0
var _cloth := Color("f45342")
var _shade := Color("b82e48")


func sail(at: Vector2, factor: float, facing: float, time: float, night: float, gold: bool) -> void:
	transform = Transform2D(Vector2(facing * factor, 0), Vector2(0, factor), at)
	_time = time
	_night = clampf(night, 0.0, 1.0)
	var tint := Color.WHITE.lerp(Color("a594bc"), _night)
	_cloth = (Color("ffbf38") if gold else Color("f45342")) * tint
	_shade = (Color("e47925") if gold else Color("b82e48")) * tint
	queue_redraw()


func _draw() -> void:
	_water()
	var lift := 1.35 * sin(_time * 1.85)
	var roll := 0.021 * sin(_time * 1.52 + 0.6)
	draw_set_transform(Vector2(0, lift), roll)
	draw_multiline(PackedVector2Array([
		Vector2(-13, -162), Vector2(-13, -16),
		Vector2(58, -124), Vector2(58, -22),
	]), INK, 5.0)
	_flag()
	_sailcloth(MAIN, -13.0, 0.0)
	_sailcloth(FORE, 58.0, 0.85)
	_cabin()
	_hull()
	_lantern()
	draw_set_transform(Vector2.ZERO, 0.0)
	draw_line(Vector2(-56, 1), Vector2(56, 1), Color("fff7df95"), 2.5)


func _outlined(points: PackedVector2Array, fill: Color, width := 3.5) -> void:
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, INK, width, true)


func _sailcloth(pattern: Array, mast: float, phase: float) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var ribs := PackedVector2Array()
	var folds := PackedVector2Array()
	var trim := PackedVector2Array()
	var wind := _time * 2.7 + phase
	for i in range(0, pattern.size(), 2):
		var a: Vector2 = pattern[i]
		var b: Vector2 = pattern[i + 1]
		# Pivot each rib on the mast so the stitching follows the cloth.
		var pivot := a.lerp(b, (mast - a.x) / (b.x - a.x))
		var angle := 0.052 * sin(wind - i * 0.34)
		a = pivot + (a - pivot).rotated(angle)
		b = pivot + (b - pivot).rotated(angle)
		left.append(a)
		right.append(b)
		trim.append(b.move_toward(a, 5.5))
		folds.append(a.lerp(b, 0.23 + 0.045 * sin(wind - i * 0.34)))
		if i > 0 and i < pattern.size() - 2:
			ribs.append(a)
			ribs.append(b)

	right.reverse()
	folds.reverse()
	var cloth := left + right
	draw_colored_polygon(cloth, _cloth)
	draw_colored_polygon(left + folds, _shade)
	draw_colored_polygon(trim + right, Color("ffe6a5").lerp(Color("e5a56a"), _night))
	draw_multiline(ribs, INK, 3.0, true)
	cloth.append(cloth[0])
	draw_polyline(cloth, INK, 3.5, true)


func _flag() -> void:
	var crest := 2.0 * sin(_time * 4.8)
	var tip := 3.2 * sin(_time * 4.8 - 1.4)
	_outlined(PackedVector2Array([
		Vector2(-13, -162), Vector2(-29, -161 + crest), Vector2(-49, -159 + tip),
		Vector2(-41, -153 + tip), Vector2(-48, -147 + tip),
		Vector2(-29, -149 + crest), Vector2(-13, -151),
	]), _cloth, 3.0)
	draw_circle(Vector2(-13, -162), 3.0, BRASS)


func _cabin() -> void:
	draw_rect(Rect2(-68, -53, 38, 34), INK)
	draw_multiline(PackedVector2Array([
		Vector2(-60, -47), Vector2(-60, -31),
		Vector2(-49, -47), Vector2(-49, -31),
		Vector2(-38, -47), Vector2(-38, -31),
	]), Color("c97549").lerp(BRASS, _night), 7.0)
	_outlined(PackedVector2Array([
		Vector2(-86, -60), Vector2(-69, -58), Vector2(-56, -65),
		Vector2(-41, -65), Vector2(-29, -57), Vector2(-18, -59),
		Vector2(-26, -50), Vector2(-76, -50),
	]), Color("418483").lerp(Color("36445c"), _night))


func _hull() -> void:
	var wood := Color("bc5540").lerp(Color("73384b"), _night)
	_outlined(PackedVector2Array([
		Vector2(-90.5, -36), Vector2(-64, -31), Vector2(-39, -23),
		Vector2(22, -21), Vector2(58, -27), Vector2(90.5, -40),
		Vector2(83, -23), Vector2(67, -8), Vector2(48, -1),
		Vector2(-55, -1), Vector2(-76, -12),
	]), wood, 4.0)
	draw_polyline(PackedVector2Array([
		Vector2(-83, -29), Vector2(-64, -25), Vector2(-40, -17),
		Vector2(23, -15), Vector2(59, -21), Vector2(84, -31),
	]), BRASS.lerp(Color("dd8c57"), _night), 3.5, true)
	draw_line(Vector2(-56, -7), Vector2(45, -7), INK, 3.0)
	var eye := Vector2(69, -17)
	draw_circle(eye, 6.5, INK)
	draw_circle(eye, 4.5, BRASS)
	draw_circle(eye + Vector2.RIGHT, 2.5, INK)


func _lantern() -> void:
	var glow := _night * (0.93 + 0.07 * sin(_time * 5.0))
	if glow > 0.0:
		draw_circle(LAMP, 20.0, Color(1.0, 0.56, 0.12, 0.16 * glow))
		draw_circle(LAMP, 13.0, Color(1.0, 0.72, 0.22, 0.28 * glow))
	draw_line(LAMP + Vector2(0, -13), LAMP + Vector2(0, 12), INK, 5.0)
	draw_circle(LAMP, 9.0, INK)
	draw_circle(LAMP, 6.0, Color("ff753c").lerp(Color("fff29c"), glow))
	draw_line(LAMP + Vector2(0, -4), LAMP + Vector2(0, 4), Color("fff7cf"), 2.5)


func _water() -> void:
	# Keep the broken reflections horizontal, independently of the hull's roll.
	var shadow := PackedVector2Array()
	var sails := PackedVector2Array()
	var foam := PackedVector2Array()
	for i in range(6):
		var dx := 5.0 * sin(_time * 2.2 + i * 2.4)
		var row := Vector2(dx, 5 + i * 5)
		var strip := shadow if i < 2 else sails
		strip.append(row + Vector2(-58 + i * 5, 0))
		strip.append(row + Vector2(12 - i * 2, 0))
		strip.append(row + Vector2(22 + i * 3, 0))
		strip.append(row + Vector2(67 - i * 3, 0))
		var t := fposmod(_time * 0.56 + i / 6.0, 1.0)
		var wake := Vector2(-53 - 95 * t, 3 + (i % 3 - 1) * (2 + 5 * t))
		foam.append(wake)
		foam.append(wake + Vector2.LEFT * (1 + 18 * sin(PI * t)))
	draw_multiline(shadow, Color(INK, 0.32), 3.5)
	draw_multiline(sails, Color(_cloth, 0.29), 2.5)
	var shimmer := 4.0 * sin(_time * 2.5)
	foam.append_array(PackedVector2Array([
		Vector2(44, 2), Vector2(79 + shimmer, 2),
		Vector2(69, -3), Vector2(85 - shimmer, -3),
		Vector2(-24 + shimmer, 12), Vector2(-12 + shimmer, 12),
	]))
	draw_multiline(foam, Color("edfffa").lerp(Color("8ebcd6"), _night), 2.0, true)
	if _night > 0.0:
		draw_multiline(PackedVector2Array([
			Vector2(-86, 7), Vector2(-70, 7),
			Vector2(-84 + shimmer, 13), Vector2(-73 + shimmer, 13),
			Vector2(-81, 19), Vector2(-75, 19),
		]), Color(BRASS, _night * 0.76), 2.5)
