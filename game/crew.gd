extends RefCounted
const Corridor=preload("res://game/corridor.gd")
var stops=[]
var sign_dir=1
var shelter
var life
var start_d=0.0
var arrival_d=0.0
var duration=0.0
var position_d=0.0
var current_lane=0
var focus=Vector3.ZERO
var segment=0
var opposing=[]
var freights=[]
var freight_path
var freight_start=0.0
var freight_end=0.0
var origin_d=0.0

func measure(d):
	var layout=Corridor.new()
	var length=layout.measure(d)
	layout.free()
	return length

func build(w,d,book):
	w.approach={}
	if is_instance_valid(shelter):
		shelter.hide()
		shelter.queue_free()
	shelter=Corridor.new()
	shelter.region_id=book.biome()
	shelter.towns=book.STOPS
	w.add_child(shelter)
	shelter.build(w,d)
	life=preload("res://game/track_life.gd").new()
	shelter.add_child(life)
	life.setup(w)
	city_models(w)
	freights=[]
	for n in range(3):
		var pair=[]
		for j in range(2):
			var car=preload("res://game/train.gd").new()
			shelter.add_child(car)
			car.build(j==0,true,0,"C%d"%(12+n*2))
			car.hide()
			pair.append(car)
		freights.append(pair)

func key(w,k):
	return w.approach.keys_at[k]

func place(w,k,d):
	position_d=d
	current_lane=k
	w.set_cars(w.approach.paths[k],key(w,k)+sign_dir*d,k,sign_dir)

func access(b,leg):
	var section=mini(b.station(leg),b.station(leg+1))
	return shelter.sections[section][int(b.station(leg)<b.station(leg+1))]

func view_access(w,b):
	if w.approach:
		for i in range(4):
			w.active_lights()[i].visible=i%2==0
	w.approach=access(b,b.day)
	focus=w.approach.focus
	w.set_signals(b.selected)

func start(w,b):
	sign_dir=b.direction()
	var src=b.station(b.day)
	var dst=b.station(b.day+1)
	segment=mini(src,dst)
	if b.day==0:
		for pair in freights:
			for car in pair:
				car.hide()
	opposing=freights[segment]
	for car in opposing:
		car.show()
	view_access(w,b)
	stops=w.approach.stops
	var k=b.selected
	origin_d=(stops[k][src]-key(w,k))*sign_dir+7.47
	start_d=origin_d
	duration=clampf(-start_d/21,9.0,19.0) if shelter.charter else clampf(-start_d/17,9.0,16.0)
	place(w,k,start_d)
	# O cargueiro usa o mesmo trecho singelo, depois entra no desvio de saída.
	freight_path=shelter.sections[segment][int(sign_dir<0)].paths[1]
	freight_end=freight_path.get_closest_offset(shelter.centers[src])-3.74*sign_dir
	freight_start=freight_end+sign_dir*103
	freight(0)

func freight(f):
	var distance=lerpf(freight_start,freight_end,smoothstep(0,.57,f))
	for i in range(opposing.size()):
		var d=distance+7.47*i*sign_dir
		var v=(freight_path.sample_baked(d-2)-freight_path.sample_baked(d+2))*sign_dir
		opposing[i].position=freight_path.sample_baked(d)+Vector3.UP*.171
		opposing[i].rotation.y=-atan2(v.z,v.x)

func trip_progress(w,b):
	var k=b.selected
	var end=(stops[k][b.station(b.day+1)]-key(w,k))*sign_dir+7.47
	return clampf(inverse_lerp(origin_d,end,position_d),0,1)

func finish(w,b):
	var k=b.selected
	start_d=position_d
	arrival_d=(stops[k][b.station(b.day+1)]-key(w,k))*sign_dir+7.47
	duration=(arrival_d-start_d)/10.5

func move(w,b,t,departing):
	var f=clampf(t/duration,0,1)
	var blend=smoothstep(0,1,f)
	if departing:
		freight(f)
		# Não ocupar o bloco comum até a cauda do cargueiro liberar o desvio.
		var run=lerpf(start_d,-9.0,blend)
		var block=lerpf(start_d+40,-9.0,smoothstep(.32,1,f))
		place(w,b.selected,minf(run,block))
	else:
		place(w,b.selected,lerpf(start_d,arrival_d,blend+.46*f*(1-f)*(1-f)))
	return f

func distance_to_crossing(w,k):
	return (w.approach.crossings[k]-key(w,k))*sign_dir

func city_models(w):
	var Blocks=preload("res://game/blocks.gd")
	for city in range(4):
		var b=Blocks.new()
		shelter.add_child(b)
		var p=shelter.centers[city]
		b.global_position=p
		b.global_rotation.y=0
		match city:
			0:
				# Guirlandas de tecido e arco do mercado.
				for x in [-5,5]:
					b.box(x,2.4,-5.7,.54,4.8,.54,"98343a")
					for y in [1,4.3,4.8]:
						b.box(x,y,-5.7,.83,.21,.83,"e79b36")
				for j in range(27):
					var y=4.86-.85*sin(j*PI/26)
					b.box(-5+j*.385,y,-5.7,.414,.078,.16,"693528")
					b.box(-5+j*.385,y-.31,-5.7,.306,.56,.1,["b23a28","d59730","308282"][j%3])
					b.box(-5+j*.385,y-.57,-5.7,.16,.167,.097,"ffb345",2)
			1:
				# Farol no paredão do canal.
				for j in range(18):
					var radius=2.51-j*.073
					b.box(-8,j*.43,-12,radius,.438,radius,"f2cf9c" if j%6<3 else "c44235")
				b.box(-8,7.76,-12,2.4,.25,2.4,"263343")
				b.box(-8,8.58,-12,1.29,1.43,1.29,"ffcb78",2)
				for i in range(5):
					b.box(-8,9.33+i*.23,-12,2.4-i*.46,.25,2.4-i*.46,"983734")
				b.lamp(-8,8.59,-11,"ffb94f",2.63,7)
				for x in [-12,8]:
					for z in [-8,-5]:
						b.box(x,.18,z,4,.57,1.46,"422d32")
						b.box(x,.95,z,1.92,1.05,1.04,"c07940")
						b.box(x,1.12,z+.55,1.59,.38,.054,"feae4b",2)
			2:
				# Quadra de alvenaria e relógio de cobre.
				b.box(0,-.56,-9.7,27,1.2,10,"554540")
				for i in range(5):
					var x=(i-2)*5.33
					var h=[6,5,9,4,6][i]
					b.box(x,h*.5,-9.8,4.93,h,5.23,["5f3a2e","9e5841","784039"][i%3])
					for j in range(5):
						b.box(x,h+.2+j*.3,-9.8,5.36-j*.93,.321,5.86-j*.91,"29665f")
					for j in range(1,h,2):
						for dx in [-1.58,0,1.58]:
							b.box(x+dx,j+.14,-7.14,.87,1.24,.17,"48302a")
							b.box(x+dx,j+.14,-7.03,.63,1.01,.14,"ffc568" if (j+i+int(dx))%3 else "322e3b",2)
							b.box(x+dx,j+.14,-6.96,.073,1.04,.05,"583b2a")
				b.box(0,7.31,-6.85,3.36,3.4,.28,"271d27")
				b.box(0,7.31,-6.66,2.9,2.91,.19,"ffdb89",2)
				for j in range(12):
					b.box(1.19*cos(j*PI/6),7.31+1.19*sin(j*PI/6),-6.51,.137,.13,.15,"31192a")
				b.box(.46,7.31,-6.49,1.08,.14,.14,"31192a")
				b.box(0,7.66,-6.49,.14,.89,.14,"31192a")
			3:
				# Pavilhão de lanternas.
				for x in [-7,-5.6,5.6,7]:
					b.box(x,3.12,-5.78,.48,6.34,.51,"99232c")
					b.box(x,.58,-5.78,.83,.88,.81,"49414d")
				for j in range(9):
					b.box(0,6.13+j*.27,-5.86,16.21-j*.78,.295,3.29-j*.29,"cb8d47" if j==0 else "16434a")
				for x in range(-6,7,2):
					for j in range(5):
						var width=1.2-abs(j-2)*.19
						b.box(x,4.6+.24*j,-5.39,width,.241,width,"ff4b1b" if j%2==1 else "e0321d",2)
					b.box(x,4.25,-5.39,.197,.58,.18,"f5b332",2)
					b.box(x,5.968,-5.39,.111,.775,.11,"362328")
					if x%4:
						b.lamp(x,4.77,-5.13,"ff4825",1.42,4.1)
		b.finish()
