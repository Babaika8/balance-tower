extends Node2D

# Zen artwork only. Timing and the award itself belong to the game.
const INK := Color("293044")
const BLUSH := Color("EACDE9")
const GOLD := Color("FFD475")
const PAPER := Color("FFF7DF")
const PETAL := [
	Vector2(-1, 0), Vector2(-.64, -.4), Vector2(-.15, -.64), Vector2(.35, -.66),
	Vector2(.72, -.47), Vector2(.9, -.17), Vector2(.59, 0), Vector2(.9, .18),
	Vector2(.7, .5), Vector2(.24, .65), Vector2(-.26, .57), Vector2(-.68, .32)
]

# One pre-rendered atlas keeps the letter wave without tessellating each
# stroke, cap and shadow again on every frame of every perfect hit.
const LETTERS := preload("res://assets/skins/zen/perfect.svg")
const CELL := Vector2(48, 60)
const PEN := Vector2(13, 28)
const ADVANCE := [-143, -111, -80, -47, -17, 14, 46, 81, 103, 128]

var age := 0.0
var precise := false


func _ready() -> void:
	# Stay behind the next falling stone, above the landscape.
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	clear()


func clear() -> void:
	hide()
	set_process(false)


func play(at: Vector2, perfect: bool) -> void:
	position = at
	modulate.a = 1.0
	precise = perfect
	age = 0.0
	show()
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	age += delta
	if age >= (0.82 if precise else 0.26):
		clear()
	else:
		if precise:
			modulate.a = 1.0 - smoothstep(.57, .81, age)
		queue_redraw()


static func petal(canvas: Node2D, at: Vector2, angle: float, size: float, fold: float, opacity: float) -> void:
	var along := Vector2.from_angle(angle) * size
	var across := along.orthogonal() * fold
	var points := PackedVector2Array()
	for v in PETAL:
		points.append(at + along*v.x + across*v.y)
	canvas.draw_colored_polygon(points, Color(BLUSH, opacity))
	points.append(points[0])
	canvas.draw_polyline(points, Color(INK, opacity), size*.15, true)


func _draw() -> void:
	if not precise:
		var t := age / .26
		for side in [-1, 1]:
			var p := Vector2(side*(73 + 34*t), -5 - 10*sin(PI*t))
			draw_line(p, p + Vector2(side*13, -4), Color(INK, sin(t*PI)), 3.5, true)
		return

	var t := minf(1.0, age / .52)
	for side in [-1, 1]:
		var burst := sin(PI*pow(t, .7))
		var p := Vector2(side*(84 + 51*t), 23 - sin(t*PI*.8)*48)
		_spark(p, 17*burst, GOLD)
		_spark(p + Vector2(side*22, 20), 10*burst, PAPER)
		if burst > .05:
			petal(self, Vector2(side*(78 + 95*t), 23 - 60*sin(PI*t)), side*(3*t-1), 10, .85, burst)
	_wordmark()


func _spark(p: Vector2, radius: float, fill: Color) -> void:
	if radius < 2:
		return
	var star := PackedVector2Array()
	for i in 8:
		var v := Vector2.from_angle(i*PI/4) * radius * (1.0 if i%2 == 0 else .44)
		star.append(p + v*Vector2(.8, 1.15))
	draw_colored_polygon(star, fill)
	star.append(star[0])
	draw_polyline(star, INK, 2.4, true)


func _wordmark() -> void:
	var pop := smoothstep(0, .12, age)
	var scale_up := .56 + .44*pop + .08*sin(PI*minf(1, age/.23))
	var center := Vector2(clampf(position.x, 183, 537)-position.x, -79-20*pop-12*(1-modulate.a))
	draw_set_transform(center, -.045, Vector2.ONE*scale_up)
	var source_size := Vector2(LETTERS.get_width() / float(ADVANCE.size()), LETTERS.get_height())
	for i in ADVANCE.size():
		var x: float = ADVANCE[i]
		var lift := 5.0*pow(x/143.0, 2) - 4.0*sin(PI*clampf((age-i*.012)/.15, 0, 1))
		var region := Rect2(Vector2(i * source_size.x, 0), source_size)
		draw_texture_rect_region(LETTERS, Rect2(Vector2(x, lift) - PEN, CELL), region)
