extends "res://zen_ink.gd"

func _draw() -> void:
	# Two banks, staggered along the trail. The upper grove catches the wind first.
	cliff(534, 286, 1, 295)
	pine(705,262,1.3,-1)
	_house(613,270,0.92)
	_house(730,248,0.69)
	cliff(184, 94, -1, 270)
	pine(16,87,1.3)
	_house(98,80,0.82)
	_house(-52,62,1.0)
	for i in 12:
		var x := 542+i*10.0
		var y := 288+i*5.0
		box(x,y,55,7,tone("785458","262541"))
		box(x,y,55,2,Color("EAB27D"))
	for i in 4:
		var x := 531.0+i*35
		var y := 287.0+i*18
		box(x,y-38,4,43,Color("392942"))
		lamp(x,y-42,0.57)
	for side: int in [-1,1]:
		var y: float = -178 if side==1 else -268
		var x: float = 360+side*220
		cliff(x,y,side,258)
		for j in 9:
			_bamboo(x+side*(j*27), y-5*j, 281+sin(j*3.7)*76+j*9, side, j)
	for i in 10:
		var a := t*(1.9+0.12*i)+i*17.0
		var u := fposmod(t/7+i*0.382,1.0)
		var x := (78 if i%2 else 510)+u*135+14*sin(a)
		var y := -494+355*u+11*sin(a*1.7)
		var tip := Vector2(18,3+6*wind).rotated(a)
		var base := Vector2(x,y)
		draw_colored_polygon(PackedVector2Array([base-tip,base+tip.orthogonal()*.22,base+tip,base-tip.orthogonal()*.22]), Color(0.85,0.92,0.42,0.85*sin(PI*u)))

func _house(x: float, y: float, s: float) -> void:
	draw_set_transform(Vector2(x,y),0,Vector2(s,s))
	var wood := tone("7D4539","432835")
	var paper := tone("FFE3A0","FFAD44").lightened(.15+.1*sin(t*2.6))
	box(-77,-140,18,76,wood)
	for i in 9:
		var u := fposmod(i/9.0+t*.21,1)
		oval(-68+u*wind*21+u*56,-145-u*95,6+u*13,8+u*11,Color(1,.9,.85,.39*(1-u)))
	box(-98,-7,196,10,Color("35273B"))
	box(-87,-88,174,80,wood)
	for floor_idx in 2:
		var base := -40.0-floor_idx*43
		for i in 4:
			var u := -78.0+i*40
			box(u,base,34,30,paper)
			box(u+16,base,2,30,wood)
			box(u,base+12,34,2,wood)
			var shutter := 15.0*(.5+.5*cos(t*.65+x+i*.32))
			box(u,base,shutter,30,wood.lightened(.13))
		roof(0,base-3,211-floor_idx*28,22+floor_idx*33)
	for side: int in [-1,1]:
		stroke([side*96,-42,side*(96+wind*3),-24],wood)
		lamp(side*(96+wind*3),-22,.54)
	draw_set_transform(Vector2.ZERO)

func _bamboo(x: float, y: float, size: float, side: float, seed_idx: int) -> void:
	var jade := tone("276955","164259").lightened((seed_idx%3)*.06)
	var tip := tone("89B666","4E8889")
	var bend := sin(seed_idx*5.1)*61+wind*17
	var prev := Vector2(x,y)
	for i in range(1,9):
		var u := i/8.0
		var p := Vector2(x+bend*u*u,y-u*size)
		draw_line(prev,p,jade,15-6*u,true)
		draw_line(prev+Vector2(3,0),p+Vector2(3,0),tip,2,true)
		oval(p.x,p.y,9-3*u,2.4,tip)
		if i>=5 or i==3:
			var sign_x := side if i%2 else -side
			var end := p+Vector2(sign_x*47,-27+5*wind)
			draw_line(p,end,jade,2.4,true)
			for k in 5:
				var origin := p.lerp(end,.39+.15*k)
				var d := Vector2(sign_x*(33+k*3),14*sin(k*2.2+seed_idx)+wind*9+5)
				var m := origin+d*.48
				draw_colored_polygon(PackedVector2Array([origin,m+Vector2(0,-8),origin+d,m+Vector2(0,3)]),tip if k%2 else jade)
		prev=p
