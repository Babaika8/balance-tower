extends "res://zen_ink.gd"


func _draw() -> void:
	_gorge_banks()
	_gorge_falls()
	_gorge_bridge()
	pine(21, 475, 0.94, 1.0)
	pine(706, 464, 1.19, -1.0)
	pine(650, 504, 0.57, -1.0)
	_gorge_station()
	_gorge_tram()


func _gorge_banks() -> void:
	var shade: Color = tone("405875", "192846")
	var rock: Color = tone("637992", "30416b")
	var face: Color = tone("8999a5", "475887")
	var rim: Color = tone("c6b59b", "8a7c87")
	var moss: Color = tone("517660", "24445a")
	for i in range(8):
		pine(-461 + i * 67, 68 - i * 4, 0.73 + 0.29 * sin(i * 4.1))
		pine(764 + i * 67, -351 + i * 14, 0.8 + 0.21 * cos(i * 3.8), -1.0)
	# Broken ridges recede into the outer margins below the bridge.
	poly([-500,56,-328,12,-187,51,-65,3,37,32,89,26,155,69,178,171,161,261,184,354,152,441,169,572,40,561,-182,605,-500,636], rock)
	poly([-500,146,-292,34,-333,190,-208,91,-178,362,-89,143,-8,49,61,72,77,265,50,398,127,566,40,561,-182,605,-500,636], shade)
	poly([85,40,151,73,170,170,143,127,122,249,129,114], face)
	poly([156,153,154,299,178,365,145,332,125,407], shade)
	poly([17,56,60,67,49,137,37,118,10,287,-4,207], face)
	poly([-500,56,-322,3,-189,41,-63,-5,29,21,79,21,133,47,158,78,96,55,43,59,-91,32,-185,88,-339,48,-500,86], moss)
	poly([1220,-225,1050,-285,927,-272,754,-373,695,-389,645,-351,617,-256,580,-209,541,-59,556,58,516,228,537,351,557,449,713,544,932,576,1220,627], shade)
	poly([695,-389,645,-351,617,-256,580,-209,541,-59,556,58,516,228,553,171,604,-50,656,-162,666,-271,747,-357], rock)
	poly([655,-349,615,-228,586,-199,551,-71,591,-153,605,-150,636,-214,632,-230,679,-331], face)
	poly([653,-348,629,-265,646,-308,678,-340,695,-386], rim)
	poly([558,43,534,246,560,202,587,53,574,85,607,-68], face)
	poly([778,-342,715,-164,748,-196,693,17,804,-167,847,-299], rock)
	poly([1220,-225,1048,-305,924,-288,759,-395,693,-397,650,-362,626,-307,693,-349,778,-317,946,-220,1065,-254,1220,-182], moss)
	for i in range(12):
		var x: float = 571 + i * 47
		var y: float = 230 - 22 * i + 65 * sin(i * 2.8)
		poly([x,y,x+12,y-90,x+35,y-126,x+28,y-69,x+49,y-114,x+13,y+54], rock)
		pine(x + 16, y - 78, 0.36 + 0.12 * sin(i * 1.4), -1.0)
	pine(667, -323, 0.78, -1.0)
	pine(597, -175, 0.49, -1.0)
	pine(31, 34, 1.18)
	pine(-47, 28, 1.73)


func _gorge_falls() -> void:
	var water: Color = tone("83c3cb", "7197cf")
	var foam: Color = tone("ecffff", "cfebff")
	cliff(214,643,-1,261)
	oval(54,627,174,27,tone("427D89","375780"))
	for j in 9:
		var u := fposmod(t*.6+j*.358,1)
		var x := 97+cos(j*61.0)*96+wind*3
		var y := 620+u*27
		oval(x,y,6+u*25,1.25,Color(foam,.6*sin(u*PI)))
	pine(8,624,.85)
	poly([52,34,93,35,111,51,122,87,130,295,143,317,166,337,184,390,202,606,165,628,101,610,124,413,116,362,86,327,81,132,77,65], water)
	poly([59,35,81,37,101,63,109,270,120,319,151,349,163,391,178,609,135,614,142,424,129,365,98,319,90,241,86,88], Color(foam, 0.66))
	stroke([49,34,79,38,92,55,98,93,100,208], foam, 3.0)
	stroke([89,35,107,51,117,84,124,228], Color(foam, 0.72), 2.0)
	for i in range(40):
		var lane: float = fmod(i * 0.618, 1.0)
		var u: float = fmod(t * (0.44 + 0.19 * lane) + i * 0.371, 1.0)
		var y: float = 61 + u * u * 568
		var bend: float = smoothstep(288.0, 400.0, y)
		var x: float = 83 + lane * 27 + u * 19 + bend * (22 + lane * 33) + wind * u * 5
		var length_px: float = 9 + 45 * u
		stroke([x,y,x+1+bend*3,y+length_px*(1.0-u*u)], Color(foam, 0.67 * sin(PI * u)), 1.0 + lane * 2)
	for i in range(7):
		var swell: float = sin(t * 2.4 + i * 1.7)
		oval(85 + i * 22, 615 + swell * 4, 33, 17 + swell * 3, Color(foam, 0.48))
	for i in range(18):
		var drift: float = sin(t * 0.72 + i * 4.1)
		var x: float = 153 + cos(i * 2.4) * 65 + drift * 12 + wind * 22
		var y: float = 619 - absf(drift) * 35
		oval(x, y, 31 + 11 * drift, 14 + drift * 3, Color(foam, 0.25))
		oval(111 + (x - 153) * 0.51, 330 + drift * 9, 23, 8, Color(foam, 0.1))
	for i in range(34):
		var u: float = fmod(t * 1.15 + i * 0.313, 1.0)
		var x: float = 150 + (26 + u * (71+30*pulse)) * sin(i * 8.3) + wind * u * 26
		oval(x, 618 - u * (1.0 - u) * (196 + 132 * cos(i)+175*pulse), 1.6+pulse, 2.6, Color(foam, 1.0 - u))


func _gorge_bridge() -> void:
	var rope: Color = tone("59433c", "211f36")
	var edge: Color = tone("bb8c65", "836267")
	var deck: Array = []
	var rail: Array = []
	for i in range(41):
		var u: float = i / 40.0
		var x: float = 71 + i * 14
		var sag: float = 4.0 * u * (1.0 - u)
		var y: float = 427 + 22 * u + sag * (65 + 1.5 * sin(t * 1.8))
		deck.append_array([x, y])
		rail.append_array([x, y - 53 + sag * 17])
		if i % 2 == 0:
			stroke([x,y-53+sag*17,x,y+5], rope, 1.6)
		stroke([x-4,y-4,x+5,y+4], edge, 5)
	stroke(deck, rope, 6)
	stroke(rail, rope, 2.5)
	for i in range(2):
		var x: float = 71 + 560 * i
		var y: float = 427 + 22 * i
		box(x-5, y-62, 10, 78, rope)
		box(x-5, y-59, 2, 63, edge)
		lamp(x, y-66, 0.46)


func _gorge_station() -> void:
	var wood: Color = tone("684339", "302338")
	var trim: Color = tone("db9554", "bb6742")
	var glass: Color = tone("ffcf78", "ffb046")
	for i in range(3):
		var x: float = 548 + 42 * i
		var piling: float = 321.0 if i == 0 else 185.0 - 44.0 * (i - 1)
		box(x, -385, 11, piling, wood)
		box(x, -382, 2, piling - 6, trim)
		stroke([x+4,-371,x+47,-308,x+4,-255], wood, 7)
		stroke([x+5,-368,x+45,-310,x+5,-258], trim, 1.4)
	stroke([553,-250,596,-193,553,-139,578,-139], wood, 7)
	stroke([555,-246,595,-193,555,-141], trim, 1.5)
	box(522, -384, 233, 13, wood)
	box(522, -384, 233, 3, trim)
	box(590, -470, 147, 86, wood)
	oval(654, -428, 99, 67, Color(glass, 0.09 + 0.08 * pulse))
	for i in range(6):
		var x: float = 596 + 23 * i
		box(x, -455, 19, 53, glass)
		box(x+2, -443, 15, 38, Color("ffe6a1"))
		box(x, -445, 19, 2, wood)
		box(x+9, -455, 1.5, 53, trim)
		box(x-3, -462, 1.5, 74, trim)
	roof(657, -461, 197, 72)
	for i in range(10):
		box(528 + 24 * i, -411, 4, 28, wood)
	box(523, -410, 229, 5, wood)
	box(523, -410, 229, 1.5, trim)
	stroke([539,-384,539,-522,593,-522,578,-468], wood, 5)
	stroke([522,-448,563,-448,539,-426], wood, 4)
	lamp(526, -432, 0.72)


func _gorge_track(u: float) -> float:
	return lerpf(-80.0, -522.0, u) + 88.0 * u * (1.0 - u)


func _gorge_tram() -> void:
	var iron: Color = Color("191c31")
	var brass: Color = Color("e6ad68")
	var cable: Array = []
	var glint: Array = []
	stroke([45,32,45,-80,66,-80,66,34,45,-58,66,-9,45,11], iron, 6)
	for i in range(41):
		var u: float = i / 40.0
		cable.append_array([44+540*u, _gorge_track(u)])
		glint.append_array([44+540*u, _gorge_track(u)-2])
	stroke(cable, iron, 4)
	stroke(glint, Color(brass, 0.74), 1.2)
	if light_wave >= 0.0:
		oval(44 + 540 * light_wave, _gorge_track(light_wave), 9, 6, Color(brass, 0.42))
	var travel: float = 0.5 - 0.46 * cos(t * 0.41 + 1.8)
	var hub: float = 44 + 540 * travel
	var top: float = _gorge_track(travel)
	var x: float = hub + 3.0 * wind + sin(t * 2.1) * 1.6
	var y: float = top + 55
	stroke([x-12,y-10,hub,top, x+12,y-10], iron, 5)
	stroke([hub,top+5,x+11,y-10], brass, 1.5)
	for i in range(-1, 2):
		var cx: float = hub + i * 15
		var cy: float = _gorge_track(travel + i * 15.0 / 540.0)
		oval(cx, cy, 7, 8, iron)
		oval(cx, cy, 4.5, 5.5, brass)
		oval(cx, cy, 3, 4, iron)
	poly([x-46,y,x-13,y-8,x+46,y,x+46,y+55,x+16,y+62,x-46,y+56], iron)
	poly([x-43,y+3,x-12,y-3,x-12,y+48,x-43,y+53], Color("fa6036"))
	poly([x-10,y-3,x+43,y+3,x+43,y+52,x-10,y+47], Color("b82e29"))
	for i in range(5):
		var wx: float = x - 40 + i * 16.5
		var wy: float = y + 6 + absf(i - 1.5) * 1.9
		box(wx-2, wy-2, 17, 29, iron)
		box(wx, wy, 13, 25, Color("ffb64b"))
		box(wx+1, wy+6, 11, 18, Color("ffe7a2"))
		box(wx, wy+5, 13, 1, Color("a65a31"))
	oval(x+18, y+24, 4, 5, Color("975041"))
	oval(x+18, y+32, 6, 5, Color("975041"))
	stroke([x-44,y+36,x-11,y+32,x+44,y+36], iron, 3)
	stroke([x-44,y+51,x-11,y+46,x+44,y+51], brass, 1.4)
	stroke([x-11,y-3,x-11,y+48], iron, 3)
	poly([x-49,y+4,x-26,y-11,x-13,y-16,x+24,y-12,x+49,y+4,x-12,y-1], iron)
	stroke([x-48,y+4,x-12,y-2,x+48,y+4], brass, 2)
	stroke([x-35,y-5,x-14,y-13,x+22,y-10], Color("69739a"), 2)
