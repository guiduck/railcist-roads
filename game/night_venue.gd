extends "res://game/shopfront.gd"
const Walker=preload("res://game/walker.gd")
var front
var host
var relic
var kind
var accent
var samples=[]

func build_shop(town,slot):
	kind=town.row[2][slot]
	accent=town.theme[5]
	var paint=town.theme[3+slot%2]
	var shade=town.theme[4-slot%2]
	var t=town.style
	var f=preload("res://game/shopfront.gd").new()
	add_child(f)
	front=f
	f.position.z=1.32
	var levels=1+(slot+t)%2
	var h=4.44+levels*2.34
	f.box(0,h*.5+1.83,-5.33,11.87,h-3.68,8.44,paint)
	f.box(0,2,-1.86,11.91,4.25,.56,shade)
	for j in range(levels):
		var y=5.24+j*2.34
		for i in range(5):
			var x=(i-2)*2.19
			f.box(x,y,-.75,1.77,1.93,.24,DARK)
			f.box(x,y,-.6,1.43,1.55,.08,BULB if (i+slot+j)%3 else "445267",2)
			for k in [-1,0,1]:
				f.box(x+k*.55,y,-.53,.06,1.62,.1,WOOD)
			f.box(x,y+.15,-.49,1.61,.09,.16,WOOD)
			f.box(x,y-.96,-.47,1.98,.14,.55,shade)
			if t in [0,5]:
				for k in range(6):
					f.box(x-.7+.28*k,y-.77,-.3,.29,.33,.32,"346442")
					f.box(x-.7+.28*k,y-.6,-.26,.14,.14,.13,accent)
	for side in [-1,1]:
		f.box(side*3.47,1.5,-1.49,4.28,2.61,.21,BRASS)
		f.box(side*3.47,1.5,-1.34,4.03,2.38,.15,"f79d54",2)
		for n in range(6):
			f.box(side*(1.5+n*.775),1.5,-1.2,.087,2.49,.11,WOOD)
		f.box(side*3.47,2.12,-1.14,4.15,.083,.13,WOOD)
		for n in range(2):
			var sample=preload("res://game/blocks.gd").new()
			f.add_child(sample)
			sample.position=Vector3(side*(2.47+1.94*n),.44,-.91)
			sample.scale=Vector3.ONE*(.69 if n==1 else .91)
			display(sample,kind)
			sample.finish()
		f.box(side*3.47,.31,-1,4.3,.28,.66,WOOD)
		f.box(side*1.03,1.37,-1.33,.18,2.78,.39,BRASS)
		f.box(side*1.27,2.07,-1,.32,.66,.39,accent,2)
		f.lamp(side*1.28,2,-.64,accent,1.5,4.7)
		for i in range(17):
			f.box(side*(1.38+i*.27),2.94,-1.45,.28,.22,1.74,paint if i%3 else "edc583")
	f.box(0,1.39,-1.46,1.85,2.82,.19,DARK)
	f.box(0,1.85,-1.33,1.53,1.42,.12,BULB,2)
	f.box(0,1.85,-1.22,.1,1.51,.14,WOOD)
	f.box(.58,.87,-1.21,.14,.14,.17,BRASS)
	f.signboard(0,town.places[slot][1],paint)
	for tier in range(7):
		var w=12.7-tier*(.1 if t in [1,3] else .6)
		f.box(0,h-.38+tier*.26,-5,w,.28,10.2-tier*1.41,"c9d8dd" if t==3 else shade)
		if t==1:
			for side in [-1,1]:
				f.box(side*w*.5,h+tier*.26,-5,.55,.37,10.4-tier*1.41,BRASS)
	if t==2:
		for i in range(3):
			for j in range(8):
				f.box(-3+i*2,h+.49*j,-5,1.1,.52,1.1,paint if j%3 else "cca681")
	f.finish()
	# Piso aberto e parede de fundo. A fachada sai de vista ao cruzar a soleira.
	for i in range(20):
		for j in range(9):
			box((i-9.5)*.594,-.085,-.5-j,.585,.17,.99,["865132","70432c","75482e"][(j+i*2)%3])
	box(0,2.35,-8.88,12,4.8,.29,paint)
	for side in [-1,1]:
		box(side*5.92,1.46,-4.55,.19,3,8.92,shade)
		box(side*5.04,.66,-5.44,1.42,1.32,4.9,WOOD)
		for i in range(7):
			box(side*5.04,1.54,-7.23+i*.62,.79,.44+i%2*.3,.5,paint if i%2 else accent)
		box(side*4.45,2.82,-6.6,.6,1,.6,BULB,2)
		lamp(side*4.2,2.8,-6,"ffa964",1.36,6.8)
	for i in range(3):
		box(0,.02+i*.014,-3.03,6.8-i*.25,.012,4.97-i*.25,[shade,BRASS,shade][i])
	for i in range(-6,7):
		box(i*.48,.066,-1.13,.19,.016,.19,accent,0,.785)
	stock()
	box(0,.48,-5.75,8.44,.98,1.1,WOOD)
	box(0,1.04,-5.75,8.68,.15,1.27,"d09354")
	for i in range(19):
		box((i-9)*.45,.47,-5.15,.375,.85,.15,paint)
	box(0,.7,-5.05,8.4,.085,.08,BRASS,1)
	for i in range(2):
		var sample=preload("res://game/blocks.gd").new()
		add_child(sample)
		sample.position=Vector3(-2.56 if i==0 else 2.47,1.12,-5.76)
		sample.scale=Vector3.ONE*(.84 if i==0 else .6)
		display(sample,kind)
		sample.finish()
		samples.append(sample)
	# Mostruário lateral que o jogador pode examinar.
	box(3.16,.57,-3.38,1.35,1.16,1.42,WOOD)
	box(3.16,1.16,-3.38,1.52,.1,1.52,BRASS,1)
	relic=preload("res://game/blocks.gd").new()
	add_child(relic)
	relic.position=Vector3(3.16,1.22,-3.38)
	display(relic,kind)
	relic.finish()
	lamp(2.82,2.89,-2.73,"ffd99d",1.08,4.2)
	lamp(-.7,2.69,-4.92,"ffd797",.84,5.9)
	host=Walker.new()
	add_child(host)
	var outfit=["cozinha","artista","florista","feira","foto","livros","mecanica","musica","punk","artista","executivo","marujo"][kind]
	host.build(slot,1,false,"none",4+kind+posmod(town.city.hash(),19),31+2*kind,"",outfit)
	host.position=Vector3(-.39,.05,-6.93)
	host.start_angle=.13
	finish()
	reveal(false)

func stock():
	box(0,2.36,-8.59,11.46,4.68,.2,DARK)
	if kind==10:
		# Carta celeste em latão.
		for i in range(78):
			box(sin(i*17.7)*5.25,2.76+cos(i*9.23)*1.6,-8.4,.06,.06,.04,BULB,2)
		for i in range(40):
			var a=i*TAU/40
			box(3.24+1.43*cos(a),2.27+.88*sin(a),-8.34,.2,.09,.09,BRASS)
		box(3.24,2.27,-8.33,.66,.66,.12,accent,2)
		return
	for i in range(3):
		var y=1.05+i*1.11
		box(0,y,-8.23,11.33,.12,.77,WOOD)
		for k in range(12):
			var x=(k-5.5)*.9
			var tone=[accent,"ce5338","459892","d9a576","e2caa6","7e3130"][(k+i*3+kind)%6]
			match kind:
				0:
					box(x,y+.27,-8.22,.79,.4,.58,"c77033")
					for s in [-1,0,1]:
						box(x+.23*s,y+.5,-8.22,.14,.12,.48,"eeb461")
				2:
					box(x,y+.19,-8.21,.55,.34,.52,"a1472e")
					for s in [-1,0,1]:
						var h=.63+.11*((k+s+i)%3)
						box(x+s*.21,y+.43,-8.24,.13,h,.13,"418052")
						box(x+s*.21,y+h,-8.24,.24,.23,.28,tone)
				3:
					box(x,y+.4,-8.25,.6,.63,.57,tone)
					box(x,y+.74,-8.25,.66,.09,.61,BRASS)
					box(x,y+.4,-7.96,.26,.29,.06,"f3d6a7")
				4:
					box(x,y+.47,-8.12,.78,.8,.05,"eee2cb")
					box(x,y+.55,-8.08,.66,.56,.04,tone)
					box(x,y+.45,-8.05,.32,.36,.03,DARK)
				6,7,8:
					box(x,y+.5,-8.22,.8,.83,.28,"492929" if kind==6 else "1a222e")
					for j in range(12):
						box(x+.31*sin(j*PI/6),y+.5+.31*cos(j*PI/6),-8.05,.14,.14,.1,BRASS if kind==6 else "425770")
					box(x,y+.5,-8.01,.25,.25,.09,tone)
				1,9,11:
					for j in range(3):
						box(x,y+.21+j*.27,-8.22,.86,.22,.51,(WOOD if j%2 else BRASS) if kind==11 else (accent if j==1 else tone))
				_:
					for j in [-1,0,1]:
						var h=.58+.13*((i+k+j)%3)
						box(x+j*.26,y+.05+h*.5,-8.23,.23,h,.42,tone if j else accent)
						box(x+j*.26,y+.24,-8.01,.21,.06,.04,BULB)

func display(r,id):
	match id:
		0:
			for n in range(3):
				r.box((n-1)*.49,.24,0,.46,.44,1.18,"d57427")
				for i in range(4):
					r.box((n-1)*.49,.47,-.42+.28*i,.39,.08,.18,"ffc56a")
		1,9:
			for i in range(5):
				r.box(0,.12+i*.22,0,1.36,.2,.97,[accent,"ae372c","497368","e5c888","3a3f57"][i])
				r.box(.25,.12+i*.22,.51,.09,.21,.07,"edd799")
		2:
			r.box(0,.31,0,.86,.61,.86,"c96d41")
			for i in range(14):
				var h=.98+.2*(i%3)
				var p=Vector2.from_angle(i*2.4)*(.2+.18*(i%3))
				r.box(p.x,h*.5,p.y,.073,h,.073,"38834a")
				r.box(p.x,h,p.y,.3,.32,.3,["ed6043","fcc661","eb7ca5"][i%3])
		3:
			r.box(0,.36,0,.88,.7,.92,"529694")
			r.box(0,.78,0,1,.12,1,BULB)
			r.box(0,.92,0,.23,.19,.23,BRASS)
			for i in range(4):
				r.box(.46+i*.13,.39+i*.12,.0,.16,.23,.19,"529694")
			r.box(-.6,.4,0,.29,.18,.15,"529694")
		4,7,8:
			r.box(0,.51,0,1.58,.96,.73,"533630")
			r.box(0,.95,0,1.56,.12,.76,"b99c67")
			if id==7:
				for i in range(7):
					r.box(-.5+i*.105,.5,.41,.053,.59,.05,BRASS)
				r.box(.42,.65,.4,.37,.29,.09,BULB,2)
				r.box(.56,1.41,0,.045,.93,.05,"ababab")
			else:
				for i in range(4):
					r.box(0,.53,.38+i*.08,.85-i*.14,.85-i*.14,.13,DARK if i%2==0 else "b79862",1,.0)
				if id==8:
					r.box(0,.53,.74,.22,.22,.12,"d14632")
		5:
			for i in range(7):
				r.box((i-3)*.182,.48,0,.161,1.06-i%3*.12,.7,["964231","2d6268","ac823d"][i%3])
				r.box((i-3)*.182,.29,.36,.16,.064,.034,BULB)
		6:
			r.box(0,.29,0,1.78,.31,.58,"9f2f20")
			r.box(-.49,.78,0,.61,.7,.63,"a42927")
			r.box(-.49,1.14,0,.83,.12,.77,DARK)
			r.box(.39,.75,0,.23,.61,.28,DARK)
			for x in [-.57,-.21,.33,.67]:
				r.box(x,.16,0,.22,.23,.71,DARK)
		10:
			for i in range(7):
				r.box(0,.11+i*.14,0,1.47-i*.18,.15,1.47-i*.18,"387582")
			r.box(0,1.17,0,.72,.15,.16,BULB,2)
			r.box(0,1.17,0,.16,.7,.16,BULB,2)
		11:
			for i in range(4):
				r.box(0,.094+i*.11,0,1.12+.21*i,.15,.54+.14*i,"86422a")
			r.box(0,1.11,0,.07,1.48,.07,BRASS)
			for i in range(7):
				r.box(-.35+i*.05,.64+i*.16,0,.61-i*.08,.17,.05,BULB)

func reveal(inside):
	front.visible=not inside
	host.visible=inside
	relic.visible=inside
	for obj in get_children():
		if obj is MultiMeshInstance3D or obj is OmniLight3D or obj in samples:
			obj.visible=inside
