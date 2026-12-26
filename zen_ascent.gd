extends Node2D

const Bamboo := preload("res://zen_bamboo.gd")
const Village := preload("res://zen_village.gd")
const Festival := preload("res://zen_festival.gd")
const Autumn := preload("res://zen_autumn.gd")
const Snow := preload("res://zen_snow.gd")
const Heavens := preload("res://zen_heavens.gd")

# Furthest first: the incoming valley rises behind the outgoing silhouette.
const STAGES := [
	[Heavens, 250.0, INF],
	[Snow, 220.0, 250.0],
	[Autumn, 190.0, 220.0],
	[Village, 130.0, 190.0],
	[Bamboo, 100.0, 130.0],
]
const CROSSING := 17.0
var _scenes: Array[Node2D] = []
var _festival := Festival.new()
var _snowfall := Node2D.new()
var _flakes := 0.0
var _seconds := 0.0
var _width := 0.0


func _ready() -> void:
	for stage in STAGES:
		var scene: Node2D = stage[0].new()
		scene.visible = false
		add_child(scene)
		_scenes.append(scene)
		if stage[0] == Village:
			scene.add_child(_festival)
	add_child(_snowfall)
	_snowfall.draw.connect(_draw_snow)


func travel(view: Vector2, height: float, seconds: float, night: float) -> void:
	visible = height > 100.0
	if not visible:
		return
	for i in STAGES.size():
		var start: float = STAGES[i][1]
		var finish: float = STAGES[i][2]
		var scene := _scenes[i]
		scene.visible = height > start and height < finish + CROSSING
		if scene.visible:
			var arrive := smoothstep(start, start + 14.0, height)
			var depart := smoothstep(finish, finish + CROSSING, height) if is_finite(finish) else 0.0
			var drift := smoothstep(start + CROSSING, minf(finish, 300.0), height)
			scene.travel(view, height, seconds, night, arrive, depart, drift)
			if STAGES[i][0] == Village:
				_festival.celebrate(scene)
	_flakes = smoothstep(224.0, 238.0, height) * (1.0 - smoothstep(248.0, 263.0, height))
	_snowfall.visible = _flakes > 0.0
	if _snowfall.visible:
		_seconds = seconds
		_snowfall.scale = Vector2.ONE * view.y / 1560.0
		_width = view.x / _snowfall.scale.x
		_snowfall.queue_redraw()


func _draw_snow() -> void:
	for i in ceili(0.20 * _width):
		var near := float(i % 5) / 4.0
		var y := fposmod(731.7 * i + _seconds * (37 + near * 68), 1600.0) - 20
		var wind := 26 * sin(0.7 * _seconds + i) + 52 * sin(_seconds * 0.24 + y * 0.002)
		var x := wrapf(207.31 * i + wind - _seconds * (12 + near * 21), -12, _width + 12)
		var opacity := smoothstep(0.0, 0.25, _flakes - (i % 7) * 0.12)
		if opacity > 0:
			_snowfall.draw_circle(Vector2(x, y), 1.4 + 3.5 * near, Color(1, 0.98, 0.94, opacity * 0.82), true, -1, true)
