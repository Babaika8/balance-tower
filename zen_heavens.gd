extends "res://zen_landscape.gd"

const Dragon := preload("res://zen_dragon.gd")
var _dragon := Dragon.new()
var _near := Node2D.new()


func _ready() -> void:
	add_child(_dragon)
	add_child(_near)
	_near.draw.connect(_peaks)


func animate() -> void:
	_dragon.visible = height > 270
	if _dragon.visible:
		_dragon.fly(time, edge, night)
	_near.queue_redraw()


func _draw() -> void:
	var rise := 152 * smoothstep(260, 297, height)
	for i in 2:
		var ridge := PackedVector2Array()
		for j in range(-ceili(edge / 18), ceili(edge / 18) + 1):
			var x := 18.0 * j
			var y := 615.0 + rise * 0.6 + i * 151.0 + 92 * cos(0.012 * x + i * 4.1) + 61 * sin(0.021 * x + i)
			ridge.append(Vector2(x,y))
		bank(ridge, tint("E5A998","6D668D") if i == 0 else tint("B58485","504C78"))
	_clouds(800 + rise * 0.45, 115, 0.34, tint("FFDCAB", "897EA5"))
	_clouds(930 + rise * 0.43, 136, 0.52, tint("FFF1C7", "B49FBC"))


func _clouds(y: float, size: float, speed: float, color: Color) -> void:
	# Scalloped cloud tops are continuous silhouettes, not individual sprites.
	var top := PackedVector2Array()
	var offset := time * speed * 36
	var left := floori((-edge - offset) / size)
	var right := ceili((edge - offset) / size)
	for i in range(left, right):
		var radius := size * (0.68 + 0.32 * sin(i * 3.82))
		for j in 10:
			var a := PI * j / 10.0
			var x := offset + size * (i + 0.5 - cos(a) * 0.5)
			top.append(Vector2(x, y - sin(a) * radius + 16 * sin(x * 0.011 + time * speed)))
	top.append(Vector2(offset + right * size, y + 16 * sin((offset + right * size) * 0.011 + time * speed)))
	bank(top, color, 1700)
	for i in range(left + posmod(left, 2), right, 2):
		var x := offset + size * (i + 0.5)
		var base := y + 51 + 14 * sin(i + time * speed)
		line(Vector2(x - 36, base), Vector2(x + 36, base), color.darkened(0.10), 4)


func _peaks() -> void:
	# Draw the lower bank and gates in front of the passing dragon.
	var rise := smoothstep(265, 300, height)
	_peak(Vector2(-side, 663 + 296 * rise), 0.86, 1)
	# Full-size kites take off behind the same moving cloud bank that hides the gates.
	for i in 2:
		var lift := smoothstep(257 + i * 6, 274 + i * 6, height)
		var x := (side + 43 * sin(time * 0.53 + i)) * (1 if i == 0 else -1)
		var y := 239 + 28 * sin(time * 0.89 + i) + 300 * i + 40 * (1.0 - rise)
		_kite(Vector2(x, lerpf(1090 + 176 * rise, y, lift)), 0.93 if i == 0 else 0.66, time + i)
	_near_cloud(968 + 176 * rise, 113, 0.7, tint("FFE4BC","A992AC"))
	_peak(Vector2(side, 1024 + rise * 92), 1.12, -1)
	_near_cloud(1280 + 115 * rise, 113, 1.0, tint("FFEFCB","B4B1CA"))
	_near_cloud(1492 + 25 * rise, 138, 1.29, tint("FFF8DC","C8CBE0"))


func _near_cloud(y: float, size: float, speed: float, color: Color) -> void:
	var top := PackedVector2Array()
	for i in range(-ceili(edge / 9), ceili(edge / 9) + 1):
		var x := i * 9.0
		var t := x / size + time * speed * 0.25
		var bulge := sqrt(maxf(0, 0.5 + 0.5 * cos(4 * t + 0.82 * cos(t * 2.0))))
		top.append(Vector2(x, y + 15 * cos(t * 2.4) - bulge * size * (0.57 + 0.23 * sin(2.1 * t))))
	var body := top.duplicate()
	body.append(Vector2(top[-1].x, 1650))
	body.append(Vector2(top[0].x, 1650))
	_near.draw_colored_polygon(body, color)
	_near.draw_polyline(top, INK, 3.0, true)
	for i in range(-ceili(edge / 192.0), ceili(edge / 192.0) + 1):
		var x := i * 192.0 + 29 * sin(i * 2 + time * speed * 0.6)
		var p := Vector2(x, y + 42 + 15 * cos(x * 0.02))
		var accent := color.darkened(0.13)
		_near.draw_line(p - Vector2(48,0), p, accent, 4, true)
		_near.draw_arc(p - Vector2(0,15), 15, -PI, PI * 0.5, 15, accent, 4, true)


func _peak(p: Vector2, factor: float, facing: int) -> void:
	_near.draw_set_transform(p, 0, Vector2(factor * facing, factor))
	var red := tint("E74932", "C34350")
	var shade := tint("953648", "732D52")
	_form([-240,650,-184,195,-133,95,-101,10,-70,0,74,0,105,14,132,121,
		152,137,156,221,243,650],tint("645779","45385D"))
	_form([-240,650,-184,195,-133,95,-101,10,-70,0,0,0,-58,81,-29,84,-84,198,-78,399,-5,650],tint("443B60","373353"),0)
	_form([-100,10,-70,0,74,0,105,14,124,94,83,50,62,70,43,33,12,52,-9,24,-65,49],tint("F9C49C","AC86A6"))
	_form([-91,0,-78,-17,79,-17,92,0],INK)
	for sign_x in [-1,1]:
		var x: float = 65 * sign_x
		_form([x-9,-14,x-9,-160,x+9,-160,x+9,-14],red)
		_near.draw_line(Vector2(x-5,-16),Vector2(x-5,-158),shade,4)
		_near.draw_rect(Rect2(x-13,-36,26,23),INK)
	_form([-96,-118,96,-118,96,-104,-96,-104],red)
	_form([-106,-162, -56,-154,56,-154,106,-162,91,-139,-91,-139],red)
	_form([-115,-174,-69,-166,69,-166,115,-174,106,-161,55,-153,-55,-153,-106,-161],INK)
	_form([-11,-144,11,-144,11,-111,-11,-111],shade)
	_near.draw_rect(Rect2(-4,-136,8,17),Color("FFCC76"))
	var cord := PackedVector2Array()
	for i in range(-6,7):
		var a := Vector2(i * 10, -82 - i * i * 0.51)
		cord.append(a)
		if i % 2 == 0:
			var wave := sin(time * 2.7 + i) * 4
			_near.draw_polyline(PackedVector2Array([a,a+Vector2(wave,9),a+Vector2(wave-3,11),a+Vector2(wave*2,22)]),Color("FFF2C3"),5,true)
	_near.draw_polyline(cord, Color("FCB857"),4,true)
	_near.draw_set_transform(Vector2.ZERO)


func _form(coords: PackedFloat32Array, color: Color, width := 4.0) -> void:
	var p := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		p.append(Vector2(coords[i],coords[i+1]))
	_near.draw_colored_polygon(p,color)
	if width > 0:
		p.append(p[0])
		_near.draw_polyline(p,INK,width,true)


func _kite(p: Vector2, size: float, phase: float) -> void:
	_near.draw_set_transform(p, -0.29 + 0.2 * sin(phase * 1.35), Vector2.ONE * size)
	for sign_x in [-1,1]:
		var ribbon := PackedVector2Array()
		for j in 16:
			var flutter := j * sin(phase * 3.1 - j * 0.50) * 1.6
			ribbon.append(Vector2(sign_x * (9 + j) + flutter, 32 + j * 8))
		_near.draw_polyline(ribbon,INK,7,true)
		_near.draw_polyline(ribbon,Color("E95338"),4,true)
	_form([0,-66,46,-7,0,61,-46,-7],Color("F9B543"))
	_form([0,-66,0,61,-46,-7],Color("FFE09B"),2.5)
	_form([-33,-6,0,-30,33,-6,0,19],Color("E95535"),2.5)
	_near.draw_circle(Vector2(0,-6),10,Color("FFF1C8"))
	_near.draw_set_transform(Vector2.ZERO)
