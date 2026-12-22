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

# Centre lines of the hand-lettered wordmark. Lay down the whole outline
# first, so strokes can meet without seams at crossbars and round joins.
const GLYPHS := {
	"P": [[0,30, 0,0, 12,0, 17,2, 19,5, 19,11, 16,15, 12,16, 0,16]],
	"E": [[17,0, 0,0, 0,30, 18,30], [0,15, 14,15]],
	"R": [[0,30, 0,0, 12,0, 17,2, 19,5, 19,10, 16,14, 12,15, 0,15], [8,15, 20,30]],
	"F": [[0,30, 0,0, 17,0], [0,15, 13,15]],
	"C": [[20,4, 16,1, 11,0, 5,2, 1,7, 0,15, 1,23, 5,28, 11,30, 16,29, 20,26]],
	"T": [[0,0, 21,0], [10,0, 10,30]],
	"!": [[1,0, 0,17], [0,29, 0,30]],
	"+": [[0,15, 18,15], [9,6, 9,24]],
	"5": [[18,0, 2,0, 1,14, 8,12, 14,12, 19,16, 20,22, 17,28, 10,30, 4,29, 0,26]]
}
const ADVANCE := [-143, -111, -80, -47, -17, 14, 46, 81, 103, 128]
const WORD := "PERFECT!+5"

var age := 0.0
var precise := false


func _ready() -> void:
	# Stay behind the next falling stone, above the landscape.
	z_index = -1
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
	var paths: Array[PackedVector2Array] = []
	var bonus_start := 0
	for i in WORD.length():
		if i == 8:
			bonus_start = paths.size()
		var x: float = ADVANCE[i]
		var lift := 5.0*pow(x/143.0, 2) - 4.0*sin(PI*clampf((age-i*.012)/.15, 0, 1))
		for stroke in GLYPHS[WORD[i]]:
			var line := PackedVector2Array()
			for j in range(0, stroke.size(), 2):
				var point := Vector2(stroke[j], stroke[j+1]-15)
				point.x -= point.y*.12
				line.append(Vector2(x, lift) + point*(.76 if i >= 8 else 1.0))
			paths.append(line)
	for layer in 4:
		for i in paths.size():
			var bonus := i >= bonus_start
			var width: float = [15.0, 13.0, 8.0, 8.0][layer] * (.82 if bonus else 1.0)
			var color: Color = [INK, INK, Color("EC98A2"), GOLD if bonus else PAPER][layer]
			var line := paths[i]
			if layer == 0 or layer == 2:
				line = Transform2D(0.0, Vector2(0, 3.5 if layer == 0 else 2.5)) * line
			draw_polyline(line, color, width, true)
			for p in [line[0], line[-1]]:
				draw_circle(p, width*.5, color, true, -1.0, true)
