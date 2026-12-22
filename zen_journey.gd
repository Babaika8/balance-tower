extends "res://zen_ink.gd"

const SECTIONS := {
	19: preload("res://zen_village.gd"),
	40: preload("res://zen_gorge.gd"),
	60: preload("res://zen_temple.gd"),
	77: preload("res://zen_festival.gd"),
	101: preload("res://zen_summit.gd"),
}
var sections := {}
var last_perfect := 0
var streak := 0
var birds_at := -100.0
var lights_at := -100.0
var milestone_at := -100.0
var milestone := 0
var hits: Array[Dictionary] = []
var gate := 0.0
var half_height := 0.0
var half_width := 0.0

func _ready() -> void:
	for level in SECTIONS:
		var section = SECTIONS[level].new()
		add_child(section)
		sections[level] = section

func reset_run() -> void:
	milestone = 0
	milestone_at = -100.0
	birds_at = -100.0
	lights_at = -100.0
	last_perfect = 0
	streak = 0
	gate = 0
	hits.clear()

func placed(height: int) -> void:
	if height%10 != 0:
		return
	milestone = height
	milestone_at = t
	match height:
		10, 50, 80: birds_at = t
		20, 40, 60, 70, 100: lights_at = t

func perfect(height: int, x: float, y: float) -> void:
	streak = streak+1 if last_perfect == height-1 else 1
	last_perfect = height
	hits.append({"x": x, "y": y, "time": t})
	if streak%5 == 3:
		birds_at = t
	elif streak%5 == 0:
		lights_at = t

func advance(delta: float, height: float, darkness: float, size: Vector2, score: int) -> void:
	t += delta
	h = height
	night = darkness
	var phase := t * TAU / 12.0
	wind = .62*sin(2*phase)+.28*sin(3*phase-.6)+.14*sin(7*phase+1)
	var age := t-milestone_at
	pulse = sin(PI*clampf(age/2.5,0.0,1.0))
	light_wave = (t-lights_at)/2.7 if t-lights_at < 2.7 else -1.0
	gate = move_toward(gate, 1.0 if score >= 100 else 0.0, delta*.61)
	half_width = size.x*.5
	half_height = size.y*.5
	position = size*.5 - Vector2(360,0)
	# Only draw sections near the viewport. Keep time continuous when they return.
	for level in sections:
		var section = sections[level]
		var y: float = (h-level)*64.0
		section.visible = absf(y) < half_height+900
		if not section.visible:
			continue
		section.position.y = y
		section.t = t
		section.h = h
		section.night = night
		section.wind = wind
		section.pulse = pulse
		section.light_wave = light_wave
		if level == 101:
			section.opening = gate
		section.queue_redraw()
	while not hits.is_empty() and t-hits[0].time > 1.25:
		hits.pop_front()
	queue_redraw()

func _draw() -> void:
	# Several distinct banks at different depths pass behind the nearer landmarks.
	for j in 7:
		var y: float = (h-[30,45,57,68,76,88,96][j])*38.0
		if absf(y) < half_height + 160:
			_mist(y,j)
	if h < 13:
		_butterflies()
	if h > 9 and h < 27:
		_sunbeams()
	if h > 42 and h < 77:
		_fireflies()
	if h > 77:
		_snow()
	_reactions()

func _mist(y: float, layer: int) -> void:
	var ink := tone("FFF1D8","7B86C6")
	var drift := t*(9+layer*2)
	# Long tapered vapour ribbons in the valley, denser rolling banks above it.
	for band in (2 if layer<3 else 3):
		var line := PackedVector2Array()
		var thickness := 15.0 if layer < 3 else 45.0
		var left := 360-half_width-20
		var span := 2*half_width+40
		for i in 98:
			var upper := i<49
			var x := left+span*(i if upper else 97-i)/48.0
			var u := (x-drift*(1.0+.12*band))*.014 + layer*7.0 + band*.65
			var v := y+band*35+sin(u*.52)*35+sin(u)*11
			var width := .4+.29*sin(u+.9)+.22*cos(u*1.7)
			if upper:
				v -= thickness*(width+absf(sin(u*2.9))*.48)
			else:
				v += thickness*(width*.55+.33)
			line.append(Vector2(x,v))
		draw_colored_polygon(line,Color(ink,0.075 if layer<3 else .22))

func _butterflies() -> void:
	for i in 4:
		var x := 119+470*(i%2)+72*sin(t*.71+i*4.4)
		var y := 209+h*54+82*cos(t*.86+i*2.7)+18*sin(t*2+i)
		var wing := 3+7*absf(sin(t*10+i))
		for s in [-1,1]:
			oval(x+s*wing*.65,y-4,wing*.67,8,Color("FFCC7D") if i<2 else Color("FDF8E0"))
			oval(x+s*wing*.39,y+3,wing*.43,5,Color("F39B6C"))
		stroke([x,y-6,x+2,y+5],Color("593456"),2)

func _sunbeams() -> void:
	var lit := smoothstep(9,17,h)*(1-smoothstep(21,27,h))
	for i in 6:
		var x := 552+36*i+15*wind
		poly([x,-half_height,x+10,-half_height,x-310,380,x-405,380],Color(1,.82,.52,lit*(.04+sin(t+i)*.014)))

func _fireflies() -> void:
	var amount := smoothstep(42,53,h)*(1-smoothstep(69,77,h))
	for i in 46:
		var x := 355+(-1 if i%2 else 1)*(155+fposmod(i*121.7,197)+34*sin(t*.63+i))
		var y := fposmod(i*437.8+h*47-t*19,1640)-820+16*cos(t+i)
		var glow := (.5+.5*sin(t*(1.8+i%3*.33)+i))*amount
		oval(x,y,10,10,Color(1,.8,.23,glow*.11))
		oval(x,y,2.6,2.6,Color(1,.95,.48,glow))

func _snow() -> void:
	var amount := smoothstep(77,84,h)*(1-smoothstep(94,103,h))
	for i in 84:
		var x := fposmod(i*913.2+t*19+18*sin(t+i),half_width*2) + 360-half_width
		var y := fposmod(i*375.2+t*(50+i%5*11)+h*42,half_height*2)-half_height
		draw_circle(Vector2(x,y),1.1+(i%4)*.64,Color(1,1,1,.76*amount))
	var u := fposmod(t,5.7)/1.35
	if milestone == 90 and t-milestone_at < 1.35:
		u = (t-milestone_at)/1.35
	if u < 1.0:
		var x := 700-620*u
		var y := -half_height*.52+280*u
		for i in 20:
			stroke([x+6*i,y-i*2.7,x+6*i+6,y-i*2.7-2.7],Color(1,.96,.8,sin(u*PI)*amount*(1-i*.05)),2.8)
		oval(x,y,5,4,Color(1,1,1,sin(u*PI)*amount))

func _reactions() -> void:
	for hit in hits:
		var u: float = (t-hit.time)/1.25
		for i in 14:
			var x: float = hit.x+sin(7.7*i)*(76+u*134)
			var y: float = hit.y+h*56 - sin(u*PI)*(63+6*i)+96*u
			var a := Vector2.from_angle(9*u+i)*8
			var b := a.orthogonal()*.44
			var p := Vector2(x,y)
			draw_colored_polygon(PackedVector2Array([p-a,p+b,p+a,p-b]),Color(1,.72,.74,1-u))
	var fly := (t-birds_at)/5.5
	if fly < 1:
		for i in 7:
			var x := -144+1160*fly-i*37
			var y := 110-560*fly+43*sin(i*8.6)
			var dy := sin(t*6+i)*16
			stroke([x-21,y+dy,x-8,y+dy*.45-3,x,y,x+12,y+dy*.65-4,x+21,y+dy],tone("3E3853","F6E6BC"),3)
	if light_wave >= 0:
		for i in 12:
			var glow := maxf(0,1-absf(light_wave*16-i-2)*.58)
			if glow>0:
				var p := Vector2(360+sin(i*.79)*248,250-i*57)
				draw_circle(p,12,Color(1,.68,.21,.23*glow))
				draw_circle(p,4,Color(1,.86,.46,glow))
