extends Node2D
# All landmarks share a continuous, camera-relative vertical coordinate system.
var t := 0.0
var h := 0.0
var night := 0.0
var pulse := 0.0
var wind := 0.0
var light_wave := -1.0

func tone(day: String, dark: String) -> Color:
	return Color(day).lerp(Color(dark), night)

func poly(points: Array, ink: Color) -> void:
	var vertices := PackedVector2Array()
	for i in range(0, points.size(), 2):
		vertices.append(Vector2(points[i], points[i+1]))
	draw_colored_polygon(vertices, ink)

func stroke(points: Array, ink: Color, width: float = 2.0) -> void:
	var vertices := PackedVector2Array()
	for i in range(0, points.size(), 2):
		vertices.append(Vector2(points[i], points[i+1]))
	draw_polyline(vertices, ink, width, true)

func box(x: float, y: float, w: float, height: float, ink: Color) -> void:
	draw_rect(Rect2(x, y, w, height), ink)

func oval(x: float, y: float, rx: float, ry: float, ink: Color) -> void:
	if absf(rx) < 0.05 or absf(ry) < 0.05:
		return
	var vertices := PackedVector2Array()
	var steps := 12 if maxf(absf(rx), absf(ry)) < 14 else 28
	for i in steps:
		vertices.append(Vector2(x,y) + Vector2.from_angle(TAU*i/steps)*Vector2(rx,ry))
	draw_colored_polygon(vertices, ink)

func lamp(x: float, y: float, s: float = 1.0) -> void:
	var wave := maxf(0.0, 1.0-absf(light_wave-x/720.0)*5.0) if light_wave >= 0 else 0.0
	var glow := clampf(0.38 + night*0.45 + sin(t*2.7+x)*0.07 + wave*0.55 + pulse*0.2,0,1)
	var dark := Color("402536")
	for i in 3:
		draw_circle(Vector2(x,y), (46-i*11)*s, Color(1,0.58,0.16,glow*(0.045+i*0.03)))
	box(x-12*s,y-15*s,24*s,30*s,Color("E95729"))
	box(x-9*s,y-14*s,18*s,28*s,Color("FF9A32").lerp(Color("FFF5AD"),glow))
	for dy in [-18,14]:
		box(x-13*s,y+dy*s,26*s,4*s,dark)
	box(x-1*s,y-13*s,2*s,27*s,Color("CE5E32",0.6))
	stroke([x,y+18*s,x+wind*3*s,y+27*s], Color("DC552F"),3*s)

func roof(x: float, y: float, w: float, rise: float) -> void:
	var ink := tone("22273E","101931")
	var tile := tone("3C5066","29345B")
	var trim := tone("EF9658","C67B52")
	for side in [-1,1]:
		var d: float = side*w*0.5
		poly([x,y-rise,x+d*0.23,y-rise*0.52,x+d*0.54,y-rise*0.24,x+d*0.83,y-rise*0.1,
			x+d,y-rise*0.17,x+d*0.90,y+rise*0.09,x+d*0.82,y+rise*0.14,x,y+rise*0.14],ink)
		poly([x,y-rise,x+d*0.23,y-rise*0.52,x+d*0.54,y-rise*0.24,x+d*0.89,y-rise*0.08,x,y-rise*0.17],tile)
		for j in 6:
			var u := float(j)/7.0
			stroke([x+d*u*.33,y-rise*(.86-u*.5),x+d*u,y-rise*.13],ink.lightened(.11),maxf(1,w*.006))
		stroke([x,y+2,x+d*.85,y+3,x+d*.97,y-rise*.08],trim,maxf(1,w*.009))
	box(x-w*.085,y-rise-2,w*.17,4,ink)

func pine(x: float, y: float, s: float, flip: float = 1.0) -> void:
	var extent := get_viewport_rect().size*.5
	if absf(x-360) > extent.x+106*s or y+position.y < 0 or y+position.y-226*s > extent.y*2:
		return
	var bark := tone("443441","141C33")
	var needle := tone("25504F","11263E")
	var tips := tone("558067","305272")
	var d := s*flip
	stroke([x,y,x+12*d,y-65*s,x-10*d,y-106*s,x+9*d,y-155*s,x+25*d,y-179*s],bark,13*s)
	stroke([x+3*d,y,x+17*d,y-65*s,x-5*d,y-106*s],tone("89594D","48405A"),3*s)
	for i in 5:
		var side := 1.0 if i%2 == 0 else -1.0
		var bx := x+(side*(51-i*6)+wind*4)*d
		var by := y-(82+i*24+sin(t*1.3+i)*1.6)*s
		stroke([x+(8 if i==0 else -4)*d,by+26*s,bx-side*21*d,by+12*s,bx,by],bark,5*s)
		for k in 5:
			var u := bx+(k-2)*12*s
			var v := by+(absf(k-2)*5+sin(k*12+i)*3)*s
			oval(u,v,17*s,12*s,needle)
			oval(u,v-8*s,15*s,7*s,tips)
			oval(u+4*s,v-11*s,8*s,4*s,tips.lightened(0.12))

func cliff(x: float, y: float, side: float, depth: float) -> void:
	var d := side
	var edge := x+d*1050.0
	var rock := tone("675870","202B48")
	var face := tone("9B8180","3D4E72")
	var moss := tone("467065","183855")
	poly([edge,y-55,x+d*88,y-12,x,y,x-d*6,y+26,x+d*19,y+depth*.32,
		x+d*98,y+depth*.65,x+d*280,y+depth,edge,y+depth*1.6],rock)
	for i in 8:
		var a := x+d*(7+i*37)
		var b := y-i*3
		var len_y := depth*(.23+.065*i+.04*sin(i*7.0))
		poly([a,b,a+d*30,b-4,a+d*45,b+len_y*.58,a+d*82,b+len_y,a+d*19,b+len_y*.55],face.darkened(.05*(i%4)))
		stroke([a,b+3,a+d*5,b+len_y*.22,a+d*21,b+len_y*.49],face.lightened(.12),2)
	for i in 14:
		var bx := x+d*(12+i*25)
		var by := y-i*2.3
		oval(bx,by,25,11+sin(i)*4,moss)
		oval(bx,by-6,19,6,moss.lightened(.15))
		if i%2:
			oval(bx+13,by+12,9,16,moss)
