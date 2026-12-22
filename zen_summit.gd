extends "res://zen_ink.gd"

var opening := 0.0

func _draw() -> void:
	var gate := smoothstep(0.0,1.0,opening)
	for side: int in [-1,1]:
		var x := 360+side*278
		cliff(x,480.0+side*105,side,312)
		pine(x+side*48,474.0+side*105,1.35,-side)
		for j in 5:
			var px := x+side*(15+j*21)
			var py := 479+side*105-j*3
			oval(px,py,28,8,Color("E6EDFF"))
	# Narrow summit ridge anchored by two snow ledges. Fog hides the stair foot.
	poly([136,21,584,21,641,145,793,241,768,328,442,358,201,313,-76,356,-81,205,83,147],tone("8E8491","443D60"))
	for side: int in [-1,1]:
		var ridge := 360+side*209
		poly([ridge,22,ridge+side*96,149,ridge+side*221,213,ridge+side*245,292,ridge-side*30,247],tone("BAA799","68678B"))
		poly([ridge,22,ridge+side*96,149,ridge+side*221,213,ridge+side*81,168,ridge+side*44,154],Color("FFE1BC"))
		pine(360+side*285,143,.74,-side)
		pine(360+side*347,184,1.05,-side)
	for i in range(21):
		var y := 25+i*15
		var w := 150+i*4
		var fade := 1.0-smoothstep(10,21,i)
		box(360-w,y,2*w,15,Color(tone("A59A9E","394467"),fade))
		box(360-w,y,2*w,4,Color(tone("E5CDB8","899CC2"),fade))
		for j in range(-2,3):
			box(360+(j+.5*(i%2))*w/3,y+4,2,11,Color("493F55",0.38*fade))
		if i%5==1:
			for side: int in [-1,1]:
				var u := 360+side*(w-7)
				box(u-6,y-78,12,78,Color("66363C"))
				lamp(u,y-75,.9)
	for band in 3:
		var col := tone("F9E3C9","77799D").lerp(tone("BEB3BD","645780"),band*.29)
		for i in range(-10,11):
			var x := 360.0+94*i+sin(t*.27+band)*53
			var y := 289.0+band*51+41*sin(i*1.52+band+t*.33)
			oval(x,y,104,72,col)
			oval(x+41,y-11,61,55,col)
	var deep := Color("47233A")
	var red := Color("D84827")
	var gold := Color("FFD17A")
	# The inner sanctuary is revealed as the doors slide into the posts.
	oval(360,-195,137+100*gate,145+75*gate,Color(1,.83,.43,.22*gate))
	box(267,-138,186,161,deep)
	for i in 9:
		box(278+19*i,-110,16,130,Color("FFE1A6"))
	roof(360,-127,282,84)
	box(345,-55,30,78,red)
	for side: int in [-1,1]:
		var door := 360+side*gate*166
		var left: float = minf(door,door+side*174)
		draw_set_transform(Vector2(door,0),0,Vector2(1.0-gate*.85,1.0))
		left -= door
		box(left,-286,174,314,deep)
		box(left+6,-278,162,299,red.darkened(.17))
		for j in 6:
			box(left+13+j*26,-274,3,277,red)
		for j in 3:
			box(left,-252+j*110,174,14,deep)
			for k in 6:
				oval(left+15+k*28,-245+j*110,3.8,3.8,gold)
		oval(side*23,-112,11,11,gold)
		draw_set_transform(Vector2.ZERO)
		var x := 360+side*179
		box(x-20,-369,40,405,deep)
		box(x-15,-356,32,368,red)
		box(x-13,-356,6,368,Color("FF9851"))
		box(x-29,-22,58,66,deep)
		box(x-32,-27,64,8,gold)
		box(x-26,-353,52,24,deep)
		var lx := x+side*64
		stroke([lx,-352,lx+wind*5,-256],deep,3)
		lamp(lx+wind*5,-232,1.43)
	box(122,-303,476,21,red)
	box(122,-303,476,4,gold)
	poly([61,-404,182,-371,538,-371,659,-404,623,-354,501,-338,219,-338,97,-354],deep)
	stroke([68,-396,185,-365,535,-365,652,-396],gold,5)
	stroke([108,-349,221,-335,499,-335,612,-349],red,13)
	box(334,-353,52,79,gold)
	box(338,-349,44,71,deep)
	for i in 8:
		var a := i*TAU/8
		oval(360+sin(a)*11,-314+cos(a)*11,4,4,gold)
	oval(360,-314,6,6,gold)
	if gate > 0.0:
		for i in 32:
			var a := fposmod(t*.24+i*.618,1)
			var x := 360+sin(i*48.0)*(120+a*210)
			oval(x,-a*440,3,5,Color(1,.94,.55,gate*sin(a*PI)))
