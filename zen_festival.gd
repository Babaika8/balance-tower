extends "res://zen_ink.gd"

const KOI_SILK = Color("fff1cb")
const KOI_GOLD = Color("ffcd69")
const KOI_INK = Color("192039")

func _draw() -> void:
	_festival_kite()
	_festival_crane(70, -68, 0.78, 1.2)
	_festival_crane(134, -121, 1.0, 0.0)
	_festival_crane(194, -84, 0.69, 2.4)
	cliff(533, 384, 1.0, 126)
	pine(719, 380, 1.06, -1.0)
	_festival_mast()
	_festival_shrine()
	_festival_streamer(460, 103, 0.0, Color("f25a42"))
	_festival_streamer(405, 92, 0.6, KOI_GOLD)
	_festival_streamer(435, 136, 1.1, Color("59c5c6"))
	_festival_koi(631, -200, 1.0, 0.0, tone("eb5137", "df4241"), Color("89233a"))
	_festival_koi(636, -91, 0.79, 1.3, tone("ed9c26", "f7af3e"), Color("a2532c"))
	_festival_koi(645, 14, 0.61, 2.6, tone("2fb5b6", "44c2c9"), Color("1e607e"))

func _festival_mast() -> void:
	poly([671,-310, 680,-310, 712,384, 696,384], KOI_INK)
	poly([672,-310, 677,-310, 705,384, 698,384], Color("996336"))
	stroke([673,-310, 699,384], KOI_GOLD, 2.5)
	for i in range(13):
		var y: float = -302.0 + i * 55.0
		var x: float = 675.0 + i * 2.25
		box(x-7, y, 15, 7, Color("784134"))
		box(x-7, y, 15, 3, KOI_GOLD)
		stroke([x-6,y+4, x-2,y+4], KOI_SILK, 1.5)
	stroke([675,-300, 674,-343], KOI_GOLD, 4)
	var spin: float = t * 1.45 + sin(t * 1.8) * 0.28 + wind * 0.7
	for i in range(10):
		draw_set_transform(Vector2(674, -343), spin + i * TAU / 10.0)
		stroke([0,0, 0,-24], KOI_GOLD, 2)
		poly([-3,-20, -6,-29, 6,-27, 3,-21], Color("e99532"))
		poly([-6,-29, 6,-27, 3,-21], KOI_SILK.lerp(KOI_GOLD, 0.48))
	draw_set_transform(Vector2.ZERO)
	oval(674, -343, 10 + pulse*8, 10 + pulse*8, Color(1,0.7,0.2,0.18))
	oval(674, -343, 6, 6, KOI_GOLD)
	oval(672, -345, 2, 2, KOI_SILK)

func _festival_shrine() -> void:
	var wood: Color = tone("b23e29", "8c2f2c")
	box(566, 372, 112, 12, KOI_INK)
	box(580, 321, 83, 51, wood)
	box(590, 330, 63, 39, Color("ffb64f"))
	box(606, 332, 31, 37, KOI_SILK)
	for i in range(7):
		box(590 + i*10, 329, 2, 41, wood)
	for y in [331, 341, 357, 368]:
		box(585, y, 74, 2, wood)
	for x in [578, 600, 640, 660]:
		box(x, 318, 6, 55, KOI_INK)
		box(x, 321, 3, 50, Color("ed6334"))
	box(565, 320, 112, 6, wood)
	roof(621, 320, 143, 43)
	for x in [564, 677]:
		stroke([x,320, x,338], KOI_INK)
		lamp(x, 342, 0.58)
	stroke([561,373, 680,373], KOI_GOLD, 2)
	for i in range(6):
		var x: float = 601 - i * 8
		var y: float = 375 + i * 6
		box(x, y, 43, 6, Color("45425b"))
		box(x, y, 43, 2, Color("dba672"))

func _festival_streamer(length_px: float, drop: float, offset: float, dye: Color) -> void:
	var upper: Array = []
	var lower: Array = []
	for i in range(41):
		var u: float = i / 40.0
		var x: float = 674 - u * length_px
		var y: float = -293 + drop*u + u*wind*15 + sin(u*14 - t*2.7 + offset)*u*24
		y += sin(u*23 - t*3.4 + offset)*u*8
		var r: float = (2 + 5*sin(u*PI) + 2*sin(u*13 - t*3)) * minf(1, (1-u)*10)
		upper.append_array([x, y-r])
		if i < 40:
			lower.push_front(y+r)
			lower.push_front(x)
	poly(upper + lower, dye)
	stroke(upper, KOI_SILK, 1.1)

# Distance from the mouth runs left. All the dyed details share the same fold.
func _koi_fold(d: float, phase: float) -> float:
	var swell: float = sin(d*0.026 - phase) * minf(d*0.076, 15)
	return d*(0.19 + wind*0.045) + swell + d*0.016*sin(d*0.043 - phase*1.6)

func _koi_warp(points: Array, phase: float) -> Array:
	var result: Array = []
	for i in range(0, points.size(), 2):
		var d: float = points[i]
		result.append_array([-d, points[i+1] + _koi_fold(d, phase)])
	return result

func _koi_radius(d: float) -> float:
	return 16 + 12*sin(PI*d/250.0) - 0.035*d

func _festival_koi(x: float, y: float, s: float, offset: float, dye: Color, shade: Color) -> void:
	var phase: float = t*2.65 + offset + wind*0.6
	var pole_x: float = 675 + (y+302)*0.041
	stroke([pole_x-3,y-46, x+25,y-18, x,y-14*s], KOI_SILK, 1.3)
	stroke([pole_x,y+10, x+24,y+14, x,y+14*s], KOI_GOLD, 1.3)
	draw_set_transform(Vector2(x,y), 0.0, Vector2(s,s))
	var tail: Array = [246,-9, 270,-7, 295,-14, 319,-26, 351,-33, 381,-35, 405,-30,
		374,-24, 354,-12, 334,0, 357,8, 390,22, 400,32, 372,27, 343,26, 313,18, 282,8, 246,9]
	poly(_koi_warp(tail, phase), dye.lerp(KOI_SILK, 0.46))
	stroke(_koi_warp(tail, phase), KOI_SILK, 1.6)
	for side in [-1, 1]:
		var fin: Array = [246,0, 276,side*6, 306,side*15, 339,side*22, 368,side*25,
			341,side*14, 320,side*6, 278,0]
		poly(_koi_warp(fin, phase), dye)
		stroke(_koi_warp([248,0, 277,0, 305,side*7, 343,side*15], phase), KOI_SILK, 1.5)
	poly(_koi_warp([119,-18, 157,-34, 178,-36, 211,-23, 235,-9, 211,-5, 178,-8, 157,-9], phase), dye)
	stroke(_koi_warp([119,-18, 157,-34, 178,-36, 211,-23, 235,-9], phase), KOI_SILK, 2)
	var rim: Array = []
	var belly: Array = []
	for i in range(34):
		var d: float = i * 8.0
		var r: float = _koi_radius(d)
		rim.append_array([d, -r])
		belly.append_array([d, r*0.46])
	for i in range(33, -1, -1):
		var d: float = i * 8.0
		rim.append_array([d, _koi_radius(d)])
		belly.append_array([d, _koi_radius(d)])
	poly(_koi_warp(rim, phase), dye)
	poly(_koi_warp(belly, phase), dye.lerp(KOI_SILK, 0.44))
	for row in range(4):
		for col in range(8):
			var start: float = 81 + col*21 + (row%2)*10
			var arc: Array = []
			for j in range(7):
				var d: float = start + sin(j*PI/6)*10
				arc.append_array([d, _koi_radius(d)*(-1 + row*0.5 + j/12.0)])
			var glint: float = maxf(0, 1 - absf(light_wave*260 - start)/42)
			var scale_arc: Array = _koi_warp(arc, phase)
			poly(scale_arc, shade.lerp(KOI_GOLD, glint))
			stroke(scale_arc, KOI_SILK, 1.9)
	stroke(_koi_warp(rim, phase), KOI_SILK, 1.8)
	poly(_koi_warp([82,4, 117,8, 101,18, 89,17], phase), KOI_GOLD)
	stroke(_koi_warp([69,-18, 74,-8, 73,4, 65,14, 49,19], phase), shade, 5)
	stroke(_koi_warp([73,-19, 78,-8, 77,4, 69,15, 53,20], phase), KOI_SILK, 2)
	var eye_y: float = _koi_fold(47, phase) - 3
	oval(-47, eye_y, 14, 13, KOI_SILK)
	oval(-47, eye_y, 11, 10, KOI_GOLD)
	oval(-46, eye_y, 8, 8, KOI_INK)
	oval(-43, eye_y-3, 3, 3, Color.WHITE)
	stroke(_koi_warp([14,-17, 18,-8, 17,8, 13,16], phase), KOI_SILK, 5)
	oval(0, 0, 7, 17, KOI_SILK)
	oval(1, 0, 4, 14, shade)
	draw_set_transform(Vector2.ZERO)

func _festival_crane(x: float, y: float, s: float, offset: float) -> void:
	var beat: float = t*3.3 + offset
	var pos: Vector2 = Vector2(x + 48*sin(t*0.46 + offset*.15), y + 10*sin(beat*0.5)-32*pulse)
	draw_set_transform(pos, -0.22, Vector2(s,s))
	var tip: float = -10 + 19*sin(beat)
	stroke([-9,2, -37,7], KOI_GOLD, 1.4)
	stroke([-9,3, -34,10], KOI_GOLD, 1.1)
	poly([4,0, -3,tip*0.5-6, -15,tip-5, -12,tip+1, -3,tip*0.5+2], Color("d4c6bf"))
	poly([-19,2, -5,-4, 11,-2, 22,-6, 28,-5, 23,-3, 12,1, -4,5], KOI_SILK)
	poly([25,-6, 41,-5, 26,-4], KOI_GOLD)
	oval(24,-6,3,1.6,Color("f45135"))
	poly([5,0, -6,tip*0.4-5, -26,tip-3, -19,tip*0.8+2, -28,tip+3,
		-14,tip*0.6+6, -6,tip*0.4+5], KOI_SILK)
	stroke([-25,tip+3, -15,tip*0.65+3, -8,tip*0.4+3], Color("bba9ac"), 1.6)
	draw_set_transform(Vector2.ZERO)

func _festival_kite() -> void:
	var pos: Vector2 = Vector2(89 + 16*sin(t*0.7), -320 + 9*cos(t*1.1))
	draw_set_transform(pos, 0.32 + wind*0.17 + sin(t*1.3)*0.12)
	var thread: Array = []
	for i in range(31):
		var x: float = i*0.36*sin(i*0.39 - t*3)
		var y: float = 21 + i*3
		thread.append_array([x,y])
		if i%8 == 5:
			poly([x-6,y-4, x,y, x-6,y+4], Color("f37558"))
			poly([x+6,y-3, x,y, x+6,y+3], Color("f37558"))
	stroke(thread, KOI_GOLD, 1.2)
	poly([0,-21, 17,-4, 0,23, -17,-4], Color("e94736"))
	poly([0,-21, 0,-4, -17,-4], KOI_SILK)
	poly([0,-4, 17,-4, 0,23], Color("288c9d"))
	stroke([0,-21, 17,-4, 0,23, -17,-4, 0,-21], KOI_GOLD, 1.4)
	stroke([-17,-4, 17,-4], KOI_GOLD, 1.3)
	draw_set_transform(Vector2.ZERO)
