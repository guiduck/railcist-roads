extends "res://game/scenery.gd"
# Terrain, imported districts and services share metres, origin and camera.
const NORTH=Vector3(17,0,-119)
var design
var platforms=[]
var access
var hamlets=[]
var gates=[]
var network
var upland=Curve3D.new()
var services=[]
var tracks
var reserved={}
var buffer
var harbor=[]
var tree_positions=[]
var extra
var town_walks=[]
var world_time:=0.0
const CELL=2.24

func _ready():
	rng.seed=191311
	upland.add_point(Vector3(-123,0,79),Vector3.ZERO,Vector3(18,0,-15))
	upland.add_point(Vector3(-92,0,22),Vector3(-4,0,31),Vector3(4,0,-30))
	upland.add_point(Vector3(-59,0,-72),Vector3(-27,0,23),Vector3(21,0,-18))
	upland.add_point(NORTH,Vector3(-24,0,0),Vector3(27,0,0))
	upland.add_point(Vector3(110,0,-89),Vector3(-18,0,-26),Vector3(18,0,26))
	upland.add_point(Vector3(132,0,-32),Vector3(-6,0,-23))
	for c in network.paths+[network.valley,upland]:
		for i in range(0,int(c.get_baked_length()),2):
			var p=c.sample_baked(i)
			var cell=Vector2i(roundi(p.x/CELL),roundi(p.z/CELL))
			for ix in range(-2,3):
				for iz in range(-2,3):
					reserved[cell+Vector2i(ix,iz)]=1
	network.track(upland,0,upland.get_baked_length(),self,0)
	extra=Node3D.new()
	add_child(extra)
	network.track(network.valley,49,network.valley.get_closest_offset(Vector3(39,0,-43)),extra,1)
	for j in range(2):
		var consist=[]
		for i in range(3):
			var car=Train.new()
			add_child(car)
			car.build(i==0,false,18,["T12","T14"][j])
			consist.append(car)
		services.append(consist)
	villages()
	terrain()
	station(network.stops[0],.716,0)
	station(network.end_point,0,1)
	station(NORTH,0,2)
	coast()
	run(0)

func terrain():
	var n=FastNoiseLite.new()
	n.seed=762
	n.frequency=.027
	var peaks=[Vector3(-42,29,-27),Vector3(-66,18,-5),Vector3(10,22,-69),Vector3(63,31,-109),Vector3(-116,34,-32),Vector3(-98,20,-89),Vector3(72,19,-65),Vector3(133,14,-90),Vector3(-21,25,-138)]
	floor_tile(Vector3(0,-1.36,0),640,590,0,true)
	var land=lot()
	var forest=lot()
	for i in range(-88,89):
		for j in range(-85,75):
			var x=i*CELL
			var z=j*CELL
			var h=n.get_noise_2d(x,z)
			var g=n.get_noise_2d(x*3,z*3)
			var delta=absf(x-54+sin(z/24)*11+g*4)
			var river=delta<6.8 and z> -137
			var sea=z>55-.42*x+19*h+11*g or x< -160+22*h or x>156+22*h
			var wet=river or sea
			var clear=reserved.has(Vector2i(i,j)) or (design!=null and not design.locate(Vector3(x,0,z),3.6).is_empty())
			for village in hamlets:
				if village.distance_squared_to(Vector3(x,0,z))<196:
					clear=true
					break
			if wet:
				if clear:
					land.box(x,-.94,z,CELL,1.42,CELL,"453530")
				continue
			var height=0.0
			for p in peaks:
				var r=Vector2(x-p.x,z-p.z).length()
				height=maxf(height,p.y-.87*r+6*h+3*g)
			if absf(x)<36 and absf(z)<34 or clear:
				height=0
			var snow=z< -104+12*h or height>21
			height=snappedf(height,.77)
			var col=Color("90a5b1" if snow else "494957" if height>5 else "424625" if x<0 else "2b4e35")
			var level=height-.49
			land.box(x,level*.5-1.46,z,CELL+.005,level+2.92,CELL+.005,col*clampf(1+h*.5+g*.45,.52,1.26))
			if clear or (absf(x)<31 and absf(z)<33) or ((x+45)**2+(z-41)**2<1500) or (x< -61 and z>52) or (x>75 and z> -58) or (absf(x-17)<26 and z< -92):
				continue
			if rng.randf()<.105 and height<17:
				var s=rng.randf_range(2.1,5.7)
				forest.box(x,level+s*.27,z,.39,s*.54,.42,BROWN)
				for k in range(4):
					var w=s*(.61-k*.131)
					forest.box(x,level+s*(.31+k*.193),z,w,s*.24,w,pick(["193932","244432","354b2e","21483a"]),0,.21*k)
					if snow:
						forest.box(x,level+s*(.415+k*.193),z,w+.12,s*.069,w+.12,"b4c3d4",0,.21*k)
			elif rng.randf()<.11:
				forest.box(x,level+.21,z,.53,.54,.73,"485343" if not snow else "aebaca")
	land.finish()
	forest.finish()

func station(center,angle,number):
	var b=lot(center,angle)
	platforms.append(b)
	floor_tile(center-Vector3.UP*.062,52,40,angle)
	for side in [-1,1]:
		b.box(0,.224,3.6*side,40,.57,3.9,"50484b")
		for q in range(-24,25):
			b.box(q*.81,.516,3.6*side,.785,.016,3.75,"594f50" if q%2 else "534a4b")
			b.box(q*.81,.534,2.27*side,.59,.025,.067,"edd9ab")
		b.box(0,.532,1.84*side,40,.065,.22,"eeb755")
		for k in range(-9,10):
			b.box(k*2.12,1.98,4.66*side,.14,3,.16,"36282c")
			b.box(k*2.12,3.18,4.66*side,1.9,.15,1.22,"343643")
			b.box(k*2.12,3.06,4.23*side,.83,.093,.18,BULB,2)
	for x in [-12,0,12]:
		b.lamp(x,3.48,-2.56,"ffad47",1.7,7)
		lamps.append(center+Vector3(x,3.32,-2.75).rotated(Vector3.UP,angle))
	b.finish()
	b=lot(center,angle)
	for i in range(-3,4):
		var m=center+Vector3(i*5.82,0,-9).rotated(Vector3.UP,angle)
		house(m,angle,2 if i!=0 else 3)
		if number==0:
			palm(b,i*5.82,-5.96,1.15)
		if number==2:
			b.box(i*5.82,6.61 if i!=0 else 9.69,-9,5.66,.34,4.83,"b3ccd3")
		if i%2==0:
			kiosk(center+Vector3(i*5.82,0,8).rotated(Vector3.UP,angle),angle+PI,pick(["853027","28627c","955524"]))
	for i in range(-4,5):
		for j in [-17,15]:
			var w=rng.randf_range(.76,1.23)
			var h=rng.randi_range(3,5) if j>0 else rng.randi_range(5,13)
			var x=i*5.23
			b.box(x,h*.5,j,w*4,h,w*4,pick(["5c5655","7a665c","6a4041","4f6065"]))
			for k in range(1,h,2):
				for wx in [-1,0,1]:
					b.box(x+wx*w,k,j+w*2,.63,.83,.11,pick(["ffaa4a","ffcd71","9a4c28","182637"]),2)
			for q in range(4):
				b.box(x,h+q*.35,j,w*(4.56-.87*q),.36,w*(4.56-.87*q),"96aebc" if number==2 else "453744")
	b.finish()
	for side in [-1,1]:
		town_walks.append([center+Vector3(-17,.54,3.22*side).rotated(Vector3.UP,angle),center+Vector3(17,.54,3.22*side).rotated(Vector3.UP,angle)])

func coast():
	for curve in [upland]:
		var b=lot()
		for d in range(0,int(curve.get_baked_length()),7):
			var p=curve.sample_baked(d)
			if p.distance_to(network.hub)<25 or p.distance_to(network.depot_point)<23:
				continue
			var dir=curve.sample_baked(d+1)-p
			var n=Vector3(-dir.z,0,dir.x).normalized()
			for s in [-1,1]:
				var edge=p+s*n*1.79
				b.box(edge.x,-.29,edge.z,.37,2.5,.38,"4a3c35")
				b.box(edge.x,1.02,edge.z,.22,.24,.22,BULB,2)
				if s==1:
					lamps.append(edge+Vector3.UP)
		b.finish()
	for j in range(16):
		var ship=lot(Vector3(rng.randf_range(-94,118),-1.19,rng.randf_range(104,142)),rng.randf_range(-.6,.8))
		ship.box(0,.3,0,7,.9,2.3,"8d3929")
		ship.box(0,1.19,0,3.8,1.11,2.12,"a98762")
		ship.box(0,1.42,0,3.5,.53,2.15,BULB,2)
		ship.box(0,2.3,0,.16,4.9,.17,BROWN)
		ship.finish()
		harbor.append(ship)

func villages():
	for k in range(3):
		var mid=design.world_point(k,design.span(k)*.5+(10 if k==2 else 0),design.zones[k][2]+10.5)
		hamlets.append(mid)
		var angle=-atan2(design.axis(k).z,design.axis(k).x)
		var b=lot(mid,angle)
		b.box(0,-.89,0,21,1.72,12,"453735")
		for s in [-1,1]:
			for i in range(22):
				var x=i*.97-10.19
				b.box(x,-.33,6.07*s,.934,.46,.347,"735248" if i%2 else "654535")
				b.box(x,.012,6.05*s,.891,.103,.41,"997858")
				if i%3==0:
					b.box(x,-.46,6.15*s,.235,2.06,.243,"58332c")
					b.box(x,.578,6.15*s,.238,.088,.237,"eeb053")
			for j in range(6):
				b.box(10.52*s,-.49,-5.06+j*2,.421,1.84,.446,"624531")
				b.box(10.52*s,.452,-5.06+j*2,.32,.126,.36,"ad8f63")
		# Uma torre com relógio marca o acesso principal de cada vila.
		for side in [-1,1]:
			b.box(side*1.52,2.15,-4.49,.28,4.3,.28,"4c3834")
			for h in [.38,2.32,3.5]:
				b.box(side*1.52,h,-4.49,.38,.119,.39,"cea66b")
		b.box(0,3.48,-4.49,3.5,.273,.427,"553330")
		b.box(0,4.1,-4.49,1.45,1.46,1.26,"733d28")
		for s in [-1,1]:
			b.box(0,4.08,-4.49+s*.655,1.08,1.08,.055,"ffdc8c",2)
			b.box(0,4.245,-4.49+s*.696,.07,.417,.059,BLACK)
			b.box(.16,4.08,-4.49+s*.696,.346,.079,.059,BLACK)
		for j in range(8):
			b.box(0,4.83+j*.132,-4.49,2-j*.231,.147,1.86-.215*j,["206365","70353a","3e4c65"][k])
		b.box(0,6.16,-4.49,.091,.98,.092,"9b6231")
		b.box(.437,6.41,-4.49,.791,.377,.078,["db9631","d24d2c","47a57d"][k])
		b.box(0,-.072,0,21.2,.131,12.2,"5b5b5c")
		for s in [-1,1]:
			for house_id in range(5):
				var u=(house_id-2)*4.09
				if house_id==2:
					continue
				var tint=["9e4531","226359","384671"][(house_id+k)%3]
				var h=(2.13+.84*((k+house_id)%3)) if s<0 else 1.97+.17*(house_id%2)
				var z=s*3.29
				b.box(u,h*.5,z,3.54,h,3.44,"af8662" if house_id%2 else "996449")
				for row in range(6):
					b.box(u,h+.18*row,z,3.98-.23*row,.213,3.86-.525*row,Color(tint).lightened(.043*(row%3)))
				b.box(u+1.15,h+.42,z-.68,.446,1.45,.486,"46393b")
				for w in [-1,1]:
					for side in [-1,1]:
						b.box(u+w*.975,1.39,z+side*1.738,.72,.86,.072,"52322a")
						for col in [-1,1]:
							b.box(u+w*.975+col*.163,1.4,z+side*1.798,.273,.677,.072,BULB,2)
				for j in range(8):
					b.box(u+1.61-j*.46,h+.067,z,.066,.113,3.92,"5e413b")
				for side in [-1,1]:
					b.box(u+side*1.663,h*.5,z-s*1.732,.102,h,.116,"654437")
					for j in range(4):
						b.box(u+side*.977,1.874-.048*j,z-s*(1.795+.098*j),.962,.071,.152,tint)
					b.box(u+side*.98,.885,z-s*1.883,.947,.154,.298,"8f4828")
					for j in range(6):
						b.box(u+side*.98+.139*(j-2.5),1.053,z-s*1.916,.148,.214,.161,"46623d")
						b.box(u+side*.98+.139*(j-2.5),1.174,z-s*1.916,.079,.08,.077,["dd5225","ffb246","b8aead"][k])
				for q in [-1,1]:
					b.box(u+q*1.716,h*.5,z,.117,h,3.522,"75543b")
					for f in range(4):
						b.box(u+q*1.789,1.33,z-.9+f*.62,.063,.89,.444,"ffb453",2)
						b.box(u+q*1.846,1.72,z-.9+f*.62,.148,.105,.521,tint)
					b.box(u+q*1.774,.765,z,.14,.11,3.484,"4c3331")
					for l in range(3):
						b.box(u+q*1.74,.11+l*.125,z,.233,.119,3.557,"6e584d" if l%2 else "564446")
					b.box(u+q*1.618,h*.5,z+s*1.717,.14,h,.126,"6f462a")
					b.box(u+q*.907,.898,z+s*1.869,1.07,.116,.33,"544339")
				for q in [-1,1]:
					for f in range(5):
						b.box(u+.98*q,h*.17+1.286+f*.063,z+s*(2.177-f*.1),1.12,.074,.138,["225254","39474c","6c4632"][k])
				b.box(u,.8,z-s*1.75,.7,1.6,.112,BROWN)
				b.box(u,1.77,z-s*1.96,1.31,.14,.59,tint)
			b.box(s*1.48,1.36,-2,.155,2.72,.15,BLACK)
			b.box(s*1.48,2.76,-2,.371,.433,.387,GLOW,2)
			b.lamp(s*3.17,2.55,.151,"ffa35b",2.55,5.38)
			b.lamp(s*7.73,2.34,-.266,"ffbb64",1.88,5.14)
		for j in range(19):
			b.box(-9+j,.025,0,.53,.044,.103,"ebd6b4")
			for s in [-1,1]:
				b.box(-9+j,.05,1.18*s,.963,.075,.211,"7d7976")
		for j in range(14):
			for s in [-1,1]:
				var x=(j-6.5)*1.18
				var y=2.96+.33*cos(x*.8)
				b.box(x,y,1.08*s,1.19,.029,.034,"473130")
				b.box(x,y-.197,1.08*s,.191,.262,.187,["ff7439","ffae44","f84b26"][j%3],2)
				b.box(x,y-.061,1.08*s,.146,.07,.133,"382429")
		b.finish()
		town_walks.append([b.to_global(Vector3(-9,.02,.4)),b.to_global(Vector3(9,.02,.4))])

func construction(built):
	for k in range(2):
		platforms[k].visible=design.sites[k]>=0
		platforms[k].position=design.site(k,design.sites[k])
	for car in network.cars:
		car.visible=built
	if access:
		access.queue_free()
	gates.clear()
	access=Node3D.new()
	add_child(access)
	for k in design.projected:
		var p=design.projected[k][0]
		var v=design.projected[k][1]
		var b=Blocks.new()
		access.add_child(b)
		b.position=p
		b.rotation.y=-atan2(v.z,v.x)
		var road=b.to_local(hamlets[k])
		var approach=Vector3(0,0,4)
		var dir=road-approach
		var center=approach.lerp(road,.5)
		b.box(center.x,-.14,center.z,dir.length()+.24,.294,2.48,"59565a",0,-atan2(dir.z,dir.x))
		for j in range(1,int(dir.length()),2):
			var m=approach+dir.normalized()*j
			b.box(m.x,.026,m.z,.933,.024,.081,"e1c783",0,-atan2(dir.z,dir.x))
			if j%6==1:
				b.box(m.x,-.827,m.z,.566,1.492,1.955,"655045",0,-atan2(dir.z,dir.x))
		b.box(0,-.273,0,2.44,.746,8.28,"675350")
		b.box(0,-.36,-5.2,4.25,.806,2.48,"5c5351")
		for row in range(6):
			for col in range(9):
				b.box(-1.84+.46*col,.057,-6.18+row*.381,.452,.053,.37,"79736a" if (row+col)%3 else "6d645a")
		for s in [-1,1]:
			b.box(1.53*s,1.15,-5.86,.114,2.34,.125,"493433")
			b.box(1.53*s,2.17,-5.86,.29,.226,.345,"d09d4f")
			b.box(.97*s,.285,-5.635,.097,.56,.445,"312329")
			b.box(1.77*s,.38,-4.55,.466,.537,.49,"9f5433")
			for j in range(8):
				b.box(1.77*s+.17*cos(j),.742+.07*sin(j),-4.55+.16*sin(j),.182,.334,.17,"3b764b")
				b.box(1.77*s+.17*cos(j),.919+.07*sin(j),-4.55+.16*sin(j),.111,.102,.097,"fd9b41")
		for j in range(4):
			b.box(0,.524,-5.793+.123*j,2.66,.08,.114,"b96732")
			b.box(0,.671+j*.118,-5.856,2.66,.096,.065,"a75d37")
		for row in range(5):
			b.box(0,2.36+.092*row,-5.89,3.87-.117*row,.114,1.67-.236*row,"275961" if row%2 else "3f7981")
		b.box(0,2.269,-5.39,1.43,.068,.213,"ffdd89",2)
		b.lamp(0,1.87,-5.29,"ffb650",2.23,4.31)
		for sign_z in [-1,1]:
			for j in range(6):
				b.box(0,-.67,sign_z*(1.47+.449*j),2.415,.622,.421,"59483c")
		b.box(center.x,-.46,center.z,dir.length(),.493,2.38,"524949",0,-atan2(dir.z,dir.x))
		for j in range(-9,10):
			b.box(0,.16,j*.432,2.06,.04,.23,"ab9d88")
		for s in [-1,1]:
			b.box(1.41*s,.91,2.31*s,.144,1.82,.141,"362a34")
			b.box(1.41*s,1.57,2.31*s,.205,.375,.205,"ff672a",2)
			var arm=Blocks.new()
			b.add_child(arm)
			arm.position=Vector3(1.41*s,.97,2.31*s)
			for j in range(9):
				arm.box(-s*(j+.5)*.273,0,0,.272,.102,.12,"f5e8c8" if j%2 else "df4321")
			arm.finish()
			gates.append([arm,s,p])
		b.finish()

func run(dt):
	for gate in gates:
		var shut=false
		for car in network.cars:
			if car.visible and car.position.distance_to(gate[2])<13:
				shut=true
		gate[0].rotation.z=move_toward(gate[0].rotation.z,0.0 if shut else -1.35*gate[1],dt*3.1)
	world_time+=dt
	for j in range(2):
		var span=upland.get_baked_length()-45
		var phase=fposmod(world_time*6.1+span*(.18+j*.47),span*2)
		var d=22+span-absf(span-phase)
		for i in range(3):
			var car=services[j][i]
			var offset=d-i*7.48
			car.position=upland.sample_baked(offset)+Vector3.UP*.17
			var v=upland.sample_baked(offset+2)-upland.sample_baked(offset-2)
			car.rotation.y=-atan2(v.z,v.x)
	for i in range(harbor.size()):
		harbor[i].position.y=-1.19+.09*sin(world_time*1.71+i)
		harbor[i].rotation.z=.032*sin(world_time*1.42+i)
