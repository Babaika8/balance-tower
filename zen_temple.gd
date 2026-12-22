extends "res://zen_ink.gd"

func _draw() -> void:
	_temple_bank(1)
	pine(752, -283, 1.16, -1.0)
	pine(539, -278, 0.62)
	pine(897, -286, 0.85)
	_pagoda()
	_cherry(706, -263, 0.89)
	pine(744, -89, 0.93, -1.0)
	_cherry(601, -79, 0.82)
	pine(715, 108, 0.9)
	_cherry(610, 161, 1.05)
	_temple_steps(1, -276, 64)
	pine(735, 230, 0.7, -1.0)

	_temple_bank(-1)
	pine(-77, -170, 1.18)
	pine(12, -170, 0.78)
	pine(-253, -177, 0.94)
	_temple_steps(-1, -168, 63)
	_torii()
	pine(5, 210, 0.91)
	_cherry(36, 264, 1.22)
	_monastery()

func _trail_x(y: float, side: int) -> float:
	if side > 0:
		return 603.0 + 74.0 * sin((y + 276.0) * 0.025)
	return 112.0 + 53.0 * sin((y + 168.0) * 0.024)

func _temple_bank(side: int) -> void:
	var right: bool = side > 0
	var top: float = -286.0 if right else -176.0
	var foot: float = 240.0 if right else 464.0
	var end_y: float = 439.0 if right else 632.0
	var far_x: float = 1230.0 if right else -510.0
	var rim: Array[Vector2] = []
	for i in range(41):
		var y: float = lerpf(top, foot, i / 40.0)
		var x: float = _trail_x(y, side) - side * (55 + 9 * sin(i * 2.4))
		if right:
			x = minf(x, 497.0 + maxf(0, y + 262) * 3)
		else:
			x = maxf(maxf(x, 189.0 - (y - top)), clampf((y - 206) * 2, 0, 232) + 6 * sin(i))
		rim.append(Vector2(x, y))
	# Taper both slopes beyond the widest visible shore.
	for i in range(1, 10):
		var u: float = i / 9.0
		rim.append(Vector2(lerpf(rim[40].x, far_x, u * u), lerpf(foot, end_y, u)))
	var back: Array = [far_x, top - 8]
	for p in rim:
		back.append_array([p.x, p.y])
	poly(back, tone("536477", "202d51"))
	for i in range(40):
		var a: Vector2 = rim[i]
		var b: Vector2 = rim[i + 1]
		var d: float = side * (76 + 39 * sin(i * 1.8))
		poly([a.x,a.y, b.x,b.y, b.x+d,b.y, a.x+d,a.y], tone("435666","192440"))
		poly([a.x,a.y, b.x,b.y, b.x+side*25,b.y], tone("788299","35466d"))
		if i % 3 == 0:
			for k in range(6):
				oval(a.x+side*(k*8+4), a.y+sin(k*4)*4, 11, 6, tone("667854","284958"))
				oval(a.x+side*(k*8+4), a.y+sin(k*4)*4-4, 7, 2, tone("bcc175","6c866f"))

func _temple_steps(side: int, start: float, count: int) -> void:
	var half: float = 17.0 if side > 0 else 31.0
	for i in range(count):
		var y: float = start + i * 8
		var x: float = _trail_x(y, side)
		var nx: float = _trail_x(y + 8, side)
		box(nx-half, y+7, half*2, 7, tone("686777","394163"))
		poly([x-half,y, x+half,y, nx+half,y+8, nx-half,y+8], tone("c3b397","757b94"))
		stroke([nx-half,y+8, nx+half,y+8], tone("fbe0ad","c5b7a3"), 1.5)
		if i % 6 == 3:
			_path_light(x - half * side, y, 0.71 if side > 0 else 1.02)

func _path_light(x: float, y: float, s: float) -> void:
	var reach: float = smoothstep(-1.3, 0.0, h - (60.0 - y / 64.0))
	var wave: float = 0.0 if light_wave < 0 else maxf(0, 1.0 - absf(light_wave * 800 + y - 440) / 95)
	var glow: float = clampf(reach * (0.85 + 0.07 * sin(3*t+x)) + pulse * 0.36 + wave, 0, 1)
	box(x-3*s,y-30*s,6*s,32*s,Color("342439"))
	box(x-11*s,y-39*s,22*s,22*s,Color("4a2934"))
	box(x-9*s,y-37*s,18*s,17*s,Color("946052").lerp(Color("ffdd83"),glow))
	for j in [-1, 1]:
		box(x+j*5*s,y-37*s,s,17*s,Color("ac5029"))
	roof(x,y-38*s,36*s,12*s)
	oval(x,y-28*s,33*s,30*s,Color(1,0.56,0.16,0.12*glow))
	oval(x,y-28*s,4*s,8*s,Color(1,1,0.82,glow))

func _hall(x: float, y: float, span: float, tall: float, rise: float = 0.0) -> void:
	var left: float = x - span * 0.5
	box(left,y-tall,span,tall,Color("552738"))
	box(left+3,y-tall+5,span-6,tall-11,tone("f2bb79","ffbf60"))
	for i in range(13):
		var post: float = left + span * i / 12.0
		box(post-1,y-tall,5 if i%3 == 0 else 1.5,tall,Color("732b2c"))
		if i % 3 == 0:
			box(post,y-tall,1.5,tall,Color("ed7242"))
			box(post-4,y-tall,11,6,Color("a64330"))
	for dy in [0, -9, -17]:
		box(left-7,y+dy,span+14,3,Color("391e34"))
		box(left-7,y+dy,span+14,1,Color("ff9454"))
	roof(x,y-tall,span*1.72,rise if rise > 0 else span*0.36)

func _pagoda() -> void:
	var gold: Color = Color("f5bd70")
	stroke([611,-476,611,-560],Color("241d36"),4)
	for i in range(9):
		oval(611,-550+i*5,2+i*0.69,2,Color("30223c"))
		oval(610,-551+i*5,1+i*0.45,0.8,gold)
	oval(611,-561,2,4,gold)
	for i in range(3, -1, -1):
		_hall(611,-281-i*49,118-i*13,48)
	for x in [542, 680]:
		stroke([x,-326,x,-317],gold,1.5)
		lamp(x,-307,0.63)

func _monastery() -> void:
	pine(-82,356,1.09)
	_hall(-82,326,120,67)
	roof(52,277,157,48)
	box(4,277,96,29,Color("712e30"))
	box(10,278,84,7,Color("ffae54"))
	_hall(52,385,132,79,33)
	for x in [9, 96, 143, 218]:
		box(x-4,318,9,71,Color("692237"))
		box(x-2,318,3,71,Color("dc5933"))
	for x in [24,80,127]:
		stroke([x,308,x,323],Color("d49653"),2)
		lamp(x,337,0.88)
	roof(181,316,117,43)
	var swing: float = sin(t*2.7) * (5 + pulse*4)
	var bx: float = 180 + swing
	var tilt: float = swing * 0.42
	stroke([180,315,bx,339],Color("c39357"),4)
	oval(bx,346,15,14,Color("466059"))
	poly([bx-15,345,bx+15,345,bx+19,365-tilt,bx-19,365+tilt],Color("284045"))
	for dy in [343,350,363]:
		stroke([bx-16,dy+tilt,bx+16,dy-tilt],Color("dda856"),2)
	stroke([bx-20,366+tilt,bx+20,366-tilt],Color("162438"),5)
	oval(bx+swing,370,3,5,Color("eeaf59"))
	poly([-510,385,216,385,228,409,207,448,-510,459],tone("c9ac85","65627a"))
	for i in range(3):
		box(-510,440+i*7,728-i*7,6,tone("947b6d","433f59"))
		box(-510,440+i*7,728-i*7,2,Color("ce9967"))
	for i in range(3):
		var phase: float = t*0.55 + i*0.45
		var x: float = 54 + 43*i + 19*sin(phase)
		var gait: float = sin(x*0.32)*cos(phase)
		var y: float = 415 + i*7 + absf(gait)*2
		oval(x,y,13,3,Color("42394e"))
		for foot in [-1, 1]:
			oval(x+foot*(3+4*gait),y+1,4,2,Color("d99a58"))
		poly([x-6,y-29,x+5,y-29,x+11,y,x-11,y],Color("492438"))
		poly([x-6,y-28,x+5,y-25,x+9,y-4,x-2,y-8],Color("ec632f"))
		stroke([x-6,y-27,x+6,y-14,x+12,y-19],Color("ffc060"),3)
		oval(x,y-33,6,7,Color("ffc38d"))
		stroke([x+13,y,x+12,y-41],Color("462735"),2)
		draw_arc(Vector2(x+12,y-41),3,0,TAU,10,Color("ffd676"),1.5)
	_path_light(210,441,1.08)

func _cherry(x: float, y: float, s: float) -> void:
	var sway: float = (wind*5 + 2*sin(1.7*t+x))*s
	var bark: Color = Color("322139")
	stroke([x,y,x+7*s,y-35*s,x-6*s,y-67*s,x+sway,y-98*s],bark,9*s)
	for i in range(7):
		var dx: float = (i-3)*20*s
		var cx: float = x + dx + sway
		var cy: float = y - (98 - absf(dx)*0.46 + 9*sin(i*8))*s
		stroke([x+4*s,y-42*s,cx-dx*0.36,cy+21*s,cx,cy],bark,4*s)
		for j in range(9):
			var px: float = cx + 21*s*cos(j*2.4)
			var py: float = cy + 10*s*sin(j*2.4)
			oval(px,py,12*s,9*s,tone("d57d91","995581"))
			oval(px,py-5*s,10*s,6*s,tone("ffbdba","df91b0"))
			oval(px-4*s,py-9*s,4*s,3*s,Color("ffd3c8"))
	for j in range(8):
		var f: float = fposmod(t*0.16 + j*0.127, 1.0)
		oval(x+55*s*sin(j*8+f*3)+29*wind*f,y-88*s+106*s*f,3*s,1.4*s,Color(1,0.68,0.75,1-f))

func _torii() -> void:
	var red: Color = tone("e84620","bf321f")
	var gold: Color = Color("ffac51")
	for x in [32,152]:
		box(x-14,-387,28,216,Color("702237"))
		box(x-10,-386,19,212,red)
		box(x+6,-376,3,179,gold)
		box(x-18,-203,36,35,Color("23243b"))
		box(x-17,-203,34,3,Color("987164"))
	box(-5,-336,194,16,red)
	box(-5,-336,194,3,gold)
	box(81,-372,22,41,Color("8b2524"))
	poly([-21,-396,92,-380,205,-396,197,-368,92,-357,-13,-368],red)
	var crest: Array = [-31,-413,15,-398,91,-391,170,-398,215,-413]
	poly(crest + [203,-390,155,-381,92,-377,16,-383,-21,-390],Color("1c1d34"))
	stroke(crest,gold,2)
	stroke([32,-349,57,-322,91,-304,125,-296,155,-302],Color("9e572a"),8)
	stroke([32,-351,57,-324,91,-306,125,-298,155,-304],Color("ffcd75"),5)
	for i in range(3):
		var x: float = 63 + i*25
		var y: float = -320 + i*(19-4*i)
		var d: float = 6*wind+3*sin(3*t+i)
		stroke([x,y,x+d,y+9,x-3+d,y+13,x+5+2*d,y+24],Color("ffe7b0"),5)
	for k in range(2):
		var silk: Array = []
		for j in range(22):
			var u: float = j/21.0
			var x: float = 152 + u*(92+19*wind)
			var y: float = -303 + u*(45+k*33-19*wind) + 13*u*sin(10*u-3*t+k)
			silk.append_array([x,y])
		stroke(silk,Color("fff0b7") if k == 0 else Color("ff5629"),6)
	_path_light(6,-166,1.17)
