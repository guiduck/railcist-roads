extends "res://game/shopfront.gd"
# Um quarteirão entre a praça ferroviária e a rua comercial.
const Hall=preload("res://game/night_venue.gd")
var halls=[]
var town
var rng=RandomNumberGenerator.new()
var trim
var wall
var roof
var snow

func build_town(profile):
	town=profile
	rng.seed=town.city.hash()
	trim=town.theme[5]
	wall=town.theme[3]
	roof=town.theme[4]
	snow=town.style==3
	var paving=Color(town.theme[6])
	box(0,-.28,-10,91,.31,45,"242532")
	for j in range(40):
		var z=-25+j*.94
		for i in range(72):
			var x=-42.6+i*1.2+(j%2)*.48
			if absf(x)<22.9 and z> -3.7:
				continue
			var color=paving.lightened(rng.randf_range(0,.086))
			if absf(z+16.5)<2.6 or absf(absf(x)-20)<2.5:
				color=color.darkened(.29)
			box(x,-.102,z,1.186,.177,.928,color,1)
	for side in [-1,1]:
		for i in range(34):
			var x=(i+.5)*1.08*side
			for z in [-20,-13]:
				if absf(absf(x)-20)>2.5:
					box(x,.005,z,1.042,.076,.19,"b29e83")
			if absf(x)>3.4 and i%3==0:
				box(x,.013,-16.54,1.36,.029,.11,"bd9962")
		for i in range(25):
			var z=8-i*.82
			for dx in [17.22,22.78]:
				box(side*dx,.007,z,.19,.082,.79,"baa78f")
			if i%3==0:
				box(side*20,.022,z,.1,.034,1.03,"ddae60")
		for i in range(8):
			box(side*20,.021,-12.5+i*.46,4.69,.055,.22,"cebfa1")
		# Margem arborizada e fachadas fora do contorno caminhável.
		for i in range(6):
			var x=(32.7+i%2*.55)*side
			var z=-20+i*5.61
			tenement(x,z,5.41,4.2,2+rng.randi_range(0,3))
			if i%2==0:
				tree(side*29.32,z)
		for x in [7.1,13.75,25.7]:
			post(x*side,-10.71)
		for i in range(4):
			tree((27.4+i%2)*side,5-i*4)
		for i in range(6):
			var sx=(i+.5)*2.22*side
			box(sx,.36,-10.72,2.16,.76,.42,roof)
			box(sx,.78,-10.72,2.16,.09,.54,BRASS)
			box(sx,.58,-10.97,1.98,.14,.03,trim,2)
			for k in range(3):
				box(sx+.55*k-.55,.93,-10.72,.48,.29,.34,"365143" if not snow else "a9c3cd")
		booth(side*25.15,-4.2,side)
		post(side*16.37,2.41)
		for j in range(4):
			box(20*side+(-1.4+j*.95),.012,-.2,.44,.04,.44,trim,0,.785)
		# Banderolas e lâmpadas suspensas entre os prédios.
		for k in range(27):
			var y=4.36-.92*sin(PI*k/26.0)
			var x=side*(14.35+k*.564)
			box(x,y,-6,.576,.051,.046,DARK)
			if k%2==0:
				box(x,y-.29,-6,.23,.43,.19,trim if k%4 else BULB,2)
		for j in range(8):
			box(side*(28+j*.55),-.1,14,.54,.12,4,"232535")
	for side in [-1,1]:
		tenement(side*29.75,-28,7.55,6.42,3)
	for i in range(9):
		var x=(i-4)*9.35
		tenement(x,-38.32,9.19,5.9,3+rng.randi_range(0,3))
	for i in range(3):
		var venue=Hall.new()
		add_child(venue)
		var door=town.doors[i]
		venue.position=Vector3(door.x,0,door.y)
		venue.build_shop(town,i)
		halls.append(venue)
		for s in [-1,1]:
			post(door.x+s*5.69,-23.41)
			if s==1 and i<2:
				var mid=(door.x+town.doors[i+1].x)*.5
				tenement(mid,-27.8,town.doors[i+1].x-door.x-12.07,6.2,rng.randi_range(2,4))
				tree(mid,-24.1)
	for i in range(21):
		var x=-14+i*1.4
		box(x,.44,-6.07,1.39,.94,.78,wall)
		box(x,.97,-6.07,1.4,.18,.88,roof)
		box(x,.61,-6.48,.88,.29,.09,trim if i%3 else DARK,2)
	for j in range(10):
		box(0,.12+j*.038,-5.56+j*.38,30.2,.14,.44,roof if j%3 else wall)
	for side in [-1,1]:
		for i in range(3):
			var x=(4.8+i*5)*side
			box(x,.52,-4.81,1.8,.64,1.52,DARK)
			box(x,.88,-4.81,1.6,.09,1.26,BRASS)
			for j in range(5):
				box(x-.64+.32*j,.94,-4.81,.18,.072,1.2,roof)
			lamp(x,1.72,-10.75,trim,1.44,3.5)
	landmark()
	finish()

func tenement(x,z,w,d,floors):
	var paint=[wall,roof,"573b3a","425362","846045"][rng.randi_range(0,4)]
	var h=floors*2.62
	box(x,h*.5,z,w,h,d,paint)
	for j in range(floors):
		var y=j*2.62+1.25
		var n=maxi(1,floori(w/1.74))
		for i in range(n):
			var px=x-w*.5+w*(i+.5)/n
			box(px,y,z+d*.5,1.46,1.9,.33,DARK)
			box(px,y,z+d*.5+.18,1.13,1.52,.13,"ffad67" if rng.randf()<.49 else "353344",2)
			box(px,y,z+d*.5+.29,.065,1.62,.08,WOOD)
			box(px,y+.36,z+d*.5+.29,1.22,.081,.08,WOOD)
		for side in [-1,1]:
			for k in [-1,1]:
				box(x+side*w*.5,y,z+k, .11,1.5,1.27,BULB if rng.randf()<.34 else DARK,2)
		box(x,y+1.16,z,w+.29,.21,d+.43,roof)
	for j in range(4):
		box(x,h+j*.23,z,w+.52-j*.25,.26,d+.5-j*.81,"d6e1e6" if snow else roof)
	if town.style==2:
		box(x,h+1.97,z,.64,3.89,.81,wall)
		box(x,h+3.92,z,1,.27,1,BRASS)

func tree(x,z):
	box(x,.13,z,1.64,.4,1.69,WOOD)
	box(x,1.58,z,.27,3.12,.31,"593629")
	for j in range(5):
		var w=2.37-j*.36
		box(x,2.39+j*.39,z,w,.55,w*.94,"2b5745" if town.style!=0 else "437243")
		if snow:
			box(x,2.7+j*.39,z,w,.13,w,"bbcdd4")
		elif town.style==1:
			box(x+w*.52,2+j*.23,z,.27,.44,.31,"ff5831",2)

func booth(x,z,side):
	box(x,.53,z,2.7,1.1,3.6,WOOD)
	for k in [-1,1]:
		for n in [-1,1]:
			box(x+1.17*k,1.7,z+n*1.54,.13,3.3,.13,BRASS)
		for i in range(4):
			box(x+k*(.3*i+.15),3.38-.13*i,z,.31,.27,3.98,trim if i%2 else roof)
	for i in range(5):
		for j in range(6):
			box(x-.95+i*.45,1.24,z-1.3+j*.49,.35,.34,.38,["9a372c","6c8839","ea953f"][(i*4+j)%3])
	lamp(x-1.44*side,2.3,z,"ffb64e",2,5.72)

func landmark():
	var z=-16.32
	for i in range(3):
		box(0,.11+.2*i,z,4.5-i*.33,.22,4.48-i*.33,"826756" if i!=1 else trim)
	match town.style:
		0:
			# Mercado de frutas coberto por um toldo em degraus.
			for i in [-1,1]:
				for j in [-1,1]:
					box(i*1.5,1.9,z+j*1.5,.16,3,.16,BRASS)
			for i in range(13):
				box((i-6)*.35,3.84-absf(i-6)*.12,z,.37,.27,4.42,wall if i%2==0 else "edb553")
			for i in range(7):
				for j in range(7):
					box((i-3)*.44,1.29,z+(j-3)*.44,.38,.48,.38,["ca4927","8b9e38","f49a30"][i%3])
			box(0,.83,z,3.37,.5,3.37,WOOD)
		1:
			for i in range(3):
				box(0,1.16+i*1.49,z,2.64-i*.43,1.52,2.64-i*.43,wall)
				box(0,1.26+i*1.49,z,2.72-i*.43,.67,2.72-i*.43,"ff944a",2)
				for j in range(4):
					var w=4.81-.82*i-.55*j
					box(0,1.85+1.49*i+.13*j,z,w,.15,w,roof)
			box(0,5.97,z,.16,1.55,.16,BRASS)
		2:
			box(0,2.11,z,1.19,3.24,1.24,DARK)
			for i in range(24):
				var a=TAU*i/24
				box(sin(a)*1.76,2.69+cos(a)*1.76,z,.54,.54,.72,BRASS)
				if i%2==0:
					box(sin(a)*2.12,2.69+cos(a)*2.12,z,.49,.48,.62,BRASS)
			box(0,2.38,z+.44,.76,.78,.33,"ff8434",2)
		3:
			for j in range(8):
				var w=3.87-.43*j
				box(0,1.15+j*.57,z,w,.71,w,"2f5b52")
				box(0,1.52+j*.57,z,w,.18,w,"dee5ea")
				for s in [-1,1]:
					box(s*w*.27,1.23+j*.57,z+w*.52,.21,.23,.22,BULB,2)
			box(0,5.98,z,.91,.19,.19,BULB,2)
			box(0,5.98,z,.19,.91,.19,BULB,2)
		4:
			for j in range(10):
				var w=3.26-.26*absf(j-5)
				box(0,1+j*.32,z,w,.34,w,roof)
			for j in range(36):
				var a=TAU*j/36
				box(2.26*cos(a),2.61+.71*sin(a),z+2*sin(a),.39,.16,.39,trim,2)
		5:
			for i in range(10):
				var w=2.51-.13*i
				box(0,.86+i*.43,z,w,.44,w,"d35137" if i%4<2 else "ded5be")
			box(0,5.04,z,2.31,.23,2.31,DARK)
			box(0,5.59,z,1.19,1.08,1.19,BULB,2)
			for i in range(4):
				box(0,6.22+i*.18,z,2.3-i*.48,.2,2.3-i*.48,roof)
	for s in [-1,1]:
		lamp(s*1.63,2.7,z+1.86,trim,2.65,5.9)

func animate(dt,clock):
	for hall in halls:
		if hall.host.visible:
			hall.host.pose(dt,clock,0,.11,0)
			hall.relic.rotation.y=sin(clock*.84)*.38
