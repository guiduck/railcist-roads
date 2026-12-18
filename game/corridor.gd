extends "res://game/scenery.gd"
# Uma via entre cidades, com duas alças nas extremidades e plataformas comuns.
var centers=[]
var region_id=0
var charter
var growth=[0,0,0,0]
var towns=[]
var shops={}
var commuters={}
var changes
var sections=[]
const COLORS=["c74331","28717c","b98642","b8313a"]
const SPANS=[
	["Várzea das palmeiras","Viaduto do canal","Serra das lanternas"],
	["Pátio de carga","Ponte das forjas","Vale do minério"],
	["Passo do Alto","Garganta do rio","Bosque dos pinhais"]
]

func set_centers(d):
	charter=d.rail_plan
	if charter:
		centers=[]
		for i in range(4):
			var p=charter.center(i)
			centers.append(Vector3(p.x,0,p.y-900))
		return
	centers=[Vector3(-330+6.8*(d.sites[0]-1),0,-854),Vector3(-110,0,-894),Vector3(110,0,-946),Vector3(330+6.8*(d.sites[1]-1),0,-915)]
	if region_id:
		for j in range(4):
			centers[j].z=[[-935,-889,-854,-916],[-875,-951,-865,-938]][region_id-1][j]

func measure(d):
	set_centers(d)
	var length=0.0
	for j in range(3):
		var c=route(j,d,0)
		length+=c.get_closest_offset(centers[j+1])-c.get_closest_offset(centers[j])
	return ceili(length)

func build(w,d):
	changes=preload("res://game/neighborhood_changes.gd").new()
	add_child(changes)
	rng.seed=9148+region_id*397
	set_centers(d)
	floor_tile(Vector3(0,-1.54,-900),1800,1660,0,true)
	for j in range(3):
		var curves=[]
		for variant in range(3):
			var curve=route(j,d,variant)
			curves.append(curve)
			var first=centers[j]
			var last=centers[j+1]
			if variant==1:
				first+=Vector3.RIGHT*21
				last=centers[j]+Vector3.RIGHT*62
			elif variant==2:
				first=centers[j+1]-Vector3.RIGHT*62
				last-=Vector3.RIGHT*21
			else:
				if j==0:
					first-=Vector3.RIGHT*17
				if j==2:
					last+=Vector3.RIGHT*17
			w.track(curve,curve.get_closest_offset(first),curve.get_closest_offset(last),self,mini(variant,1))
		sections.append([])
		for side in range(2):
			var town=j+side
			var outward=1-side*2
			var p=centers[town]
			var key=p+Vector3.RIGHT*62*outward
			var branch={"owner":self,"paths":[curves[0],curves[side+1]],"crossings":[],"lanes":[],"lights":[],"keys_at":[],"stops":[],"focus":key+Vector3(-5*outward,0,2.4)}
			for k in range(2):
				var c=branch.paths[k]
				branch.keys_at.append(c.get_closest_offset(key))
				branch.crossings.append(c.get_closest_offset(p+offset(town,outward,k)))
				var stops=[0.0,0.0,0.0,0.0]
				for index in [j,j+1]:
					stops[index]=c.get_closest_offset(centers[index])
				branch.stops.append(stops)
				w.crossing(k,branch)
			branch.handle=w.switch_box(key+Vector3(2.3*outward,0,3.1),self)
			sections[j].append(branch)
			neighborhood(town,p+Vector3.RIGHT*48*outward,outward,d.signals)
		landscape(curves[0],j,d)
	for i in range(4):
		platform(i,centers[i])
	preload("res://game/outskirts.gd").new().build(self)

func offset(town,s,k):
	var x=[50,49,51,48][town] if k==0 else [48,51,48,50][town]
	return Vector3(s*x,0,[-2,-3,-1,-2][town] if k==0 else [7,6,8,7][town])

func route(j,d,variant):
	var c=Curve3D.new()
	c.bake_interval=.09
	var a=centers[j]
	var b=centers[j+1]
	var x=Vector3.RIGHT
	c.add_point(a-x*18)
	c.add_point(a)
	c.add_point(a+x*21,-x*6,x*7)
	var start=offset(j,1,int(variant==1))
	c.add_point(a+Vector3(34,0,start.z),-x*5,x*5)
	c.add_point(a+start,-x*4,x*4)
	var end=offset(j+1,-1,int(variant==2))
	if charter:
		var line=charter.tracks[j] if j>=charter.first else charter.spine(j)
		for idx in range(line.point_count):
			var point=line.get_point_position(idx)+Vector3(0,0,-900)
			c.add_point(point,-x*5 if idx==0 else line.get_point_in(idx),x*5 if idx==line.point_count-1 else line.get_point_out(idx))
	else:
		c.add_point(a+x*62,-x*5,x*12)
		for pt in d.points[j]:
			var u=pt.x/d.span(j)
			var mid=(a+x*70).lerp(b-x*70,u)+Vector3(0,0,pt.y)
			c.add_point(mid,-x*4,x*4)
		c.add_point(b-x*62,-x*12,x*5)
	c.add_point(b+end,-x*4,x*4)
	c.add_point(b+Vector3(-34,0,end.z),-x*5,x*5)
	c.add_point(b-x*21,-x*7,x*6)
	c.add_point(b)
	c.add_point(b+x*18)
	return c

func canopy(b,i):
	for bay in range(4):
		var x=(bay-1.5)*6.35
		for side in [-1,1]:
			for n in range(5):
				var dx=side*(2.95-n*.22)
				b.box(x+dx,3.05+n*.15,-3.81,.29,.21,.22,"b08959",1)
		match i:
			0:
				for n in range(12):
					var u=x+(n-5.5)*.528
					var stripe="b7472d" if n%2 else "e5a342"
					for k in range(6):
						b.box(u,4.43-k*.123,-5.34+k*.67,.531,.16,.715,stripe)
					b.box(u,3.7,-1.66,.53,.32 if n%2 else .45,.13,stripe)
			1:
				for n in range(10):
					var width=6.44-n*.62
					b.box(x,3.79+.144*n,-3.63,width,.16,3.95,"245363" if n%2 else "2d6370")
					for d in [-1,1]:
						b.box(x+d*(width*.5-.16),3.87+.144*n,-1.61,.34,.18,.122,"e2bd85")
				b.box(x,4.17,-1.62,1.63,.43,.105,"1b2735")
				for n in range(5):
					b.box(x+(n-2)*.3,4.17,-1.53,.23,.26,.079,"ffb448",2)
			2:
				for n in range(18):
					var u=x+(n-8.5)*.353
					var y=4.36-.034*n
					b.box(u,y,-3.62,.36,.14,3.93,"466262" if n%3 else "28444d",1)
					b.box(u,y-.03,-1.61,.36,.24,.16,"af672f")
					b.box(u,3.67+(y-3.67)*.5,-1.79,.35,y-3.65,.08,"ffc067" if n%3 else "232536",2)
				b.box(x,3.68,-1.62,6.35,.13,.17,"303038")
			3:
				for k in range(8):
					b.box(x,3.79+k*.153,-3.63,6.39,.165,4.1-.48*k,"b88040" if k==0 else "20454b")
					for n in range(14):
						b.box(x+(n-6.5)*.45,3.87+k*.153,-1.66-k*.24,.095,.083,.26,"377075")
				for d in [-1,1]:
					b.box(x+d*2.3,3.29,-1.88,.42,.59,.39,"ff6723",2)
					b.box(x+d*2.3,2.94,-1.88,.07,.15,.07,"ffcb64",2)

# Estandarte do Conselho e corneta de aviso, junto às estações de socorro.
func civil_post(b,x,z,side):
	b.box(x,.35,z,.55,.7,.55,"54525a")
	b.box(x,2.89,z,.13,5.38,.13,"4d3832",1)
	b.box(x,5.63,z,.23,.26,.23,"efa753",1)
	b.box(x+side*.83,5.26,z,1.92,.09,.10,"e1a14d",1)
	var star=["000010000","000111000","111111111","011111110","001111100","001101100","010000010"]
	for j in range(9):
		var px=x+side*(.27+j*.169)
		var pz=z+.03*(j%3)
		var h=2.62-.082*absi(j-4)
		b.box(px,5.20-h*.5,pz,.172,h,.081,["852027","ae2e32","9e2428"][j%3])
		b.box(px,5.22-h,pz,.173,.093,.102,"e39b47")
		for row in range(star.size()):
			if star[row][j]=="1":
				b.box(px,4.86-row*.17,pz+.059,.17,.17,.04,"ffd477",2)
	for i in range(5):
		var size=.24+.052*i*i
		b.box(x-side*(.19+.13*i),4.68,z,.14,size,size,"47545b" if i<4 else "b39260",1)
	b.box(x-side*.79,4.68,z,.042,.91,.91,"1f2629")
	for row in range(3):
		for i in range(3-row):
			var px=x+side*(.72+row*.31+i*.67)
			b.box(px,.16+.274*row,z,.646,.288,.54,["84704a","9a855c","746443"][(row+i)%3],0,.052*(i-row))
			b.box(px,.19+.274*row,z+.274,.56,.052,.05,"604d37")

func platform_details(b,i):
	var station=preload("res://game/station_style.gd")
	civil_post(b,-15.2,-3.16,-1)
	civil_post(b,15.2,-3.16,1)
	for side in [-1,1]:
		# Pares de flâmulas com o sinete local, visíveis dos dois sentidos.
		var x=9.46*side
		b.box(x,3.45,-1.84,1.38,.089,.19,"f4b963",1)
		b.box(x,2.76,-1.87,1.13,1.32,.091,station.ENAMEL[i])
		for j in range(9):
			for k in range(9):
				if station.SYMBOLS[i][j][k]=="1":
					b.box(x+(k-4)*.101,2.83+(4-j)*.101,-1.806,.103,.103,.04,"ffdd93",2)
			b.box(x+(j-4)*.123,2.073-abs(j-4)*.019,-1.874,.118,.145,.102,"dca853")
		# Bancos de ripas, luminárias de embarque e rodapés de ferro.
		for k in range(1 if side<0 else 0,3):
			var px=side*k*6
			for m in range(3):
				b.box(px,.86,-4.22+m*.215,2.85,.094,.185,"b86f39")
				b.box(px,1.01+m*.154,-4.31,2.85,.119,.078,"9e5433")
			for dx in [-1.24,1.24]:
				b.box(px+dx,1.10,-4.28,.063,.84,.086,"473442",1)
			if k:
				b.box(px,1.58,-4.2,.26,.89,.26,"394051",1)
				b.box(px,2.04,-4.2,.32,.12,.32,"cd9746",1)
				b.box(px,2.8,-3.93,.27,.41,.26,"ffc363",2)
				for h in [2.57,3.03]:
					b.box(px,h,-3.93,.41,.073,.39,"462e32",1)
		for n in range(15):
			b.box(side*(.42+.84*n),.329,2.18,.34,.036,.079,"e6be78")

func develop(book):
	for i in range(4):
		var level=mini(4,book.prosperity(towns[i]))
		for n in range(growth[i],level):
			var pos=centers[i]+Vector3(-12+8*n,0,-20)
			house(pos,0,2+n,.95,i)
		growth[i]=level

func platform(i,p):
	var shift=30 if i==0 else -30 if i==3 else 0
	var width=162-2*abs(shift)
	var pavement=floor_tile(p+Vector3.RIGHT*shift,width,49)
	pavement.set_shader_parameter("city_size",Vector2(width,49))
	var b=lot(p)
	for z in [-3.2,3.2]:
		for j in range(-17,18):
			b.box(j*.82,.13,z,.81,.36,3,"615048")
			b.box(j*.82,.32,z*.59,.75,.036,.11,"ffd87d")
	for x in [-12,-6,0,6,12]:
		b.box(x,1.94,-4.2,.15,3.8,.15,"55342b")
		b.box(x,3.63,-3.08,1.86,.091,.21,BULB,2)
		b.box(x,.59,-3.97,2.81,.51,.57,"865035")
		b.lamp(x,3.4,-3,BULB,1.67,5)
	canopy(b,i)
	platform_details(b,i)
	for x in [-24,-17,17,24]:
		house(p+Vector3(x,0,-9.6),0,rng.randi_range(2,4),1.0,i)
	for x in [-10,-4,4,10]:
		if i in [0,3]:
			kiosk(p+Vector3(x,0,-10),0,COLORS[i])
		if i==0:
			palm(b,x,-14,1.5)
	b.finish()
	var first=walkers.size()
	crowd(p+Vector3(-12,.32,-2.9),p+Vector3(12,.32,-2.9),10,i)
	commuters[i]=walkers.slice(first)

func neighborhood(i,p,s,signals):
	var b=lot(p)
	for j in range(-3,4):
		if i in [2,3] and j*s>=2:
			continue
		house(p+Vector3(6.1*j,0,-15.2),0,rng.randi_range(1,3),.93,i)
	for t in [-1,0,1]:
		var shop=preload("res://game/arcade.gd").new() if i==3 else preload("res://game/high_street.gd").new()
		add_child(shop)
		shops[Vector3i(i,s,t)]=shop
		shop.position=p+Vector3(t*5.84,0,-10.91+abs(t)*.31)
		if i==3:
			shop.build(i,t+6+i*11,3 if t==0 else 1 if t<0 else 2)
		else:
			shop.build(i,t,s)
		shop.add_child(glow_plane(Vector3(0,.054,4.6),4.64,6.87,"ffae416e",true))
	for j in [-2,2]:
		if i==0 or i==3:
			kiosk(p+Vector3(j*5,0,-10),0,COLORS[i] if j%2 else "dc8c32")
		if i==0:
			palm(b,j*6.8,12,1.22)
		elif i==1:
			for h in range(3):
				b.box(j*5,h*.94+.46,-10,3.89,.901,1.68,["a4472d","247078","9f743b"][h])
				for r in range(12):
					b.box(j*5+r*.31-1.69,h*.94+.46,-9.14,.086,.84,.08,"483947")
		elif i==2:
			pine(b,j*6,-10,1.25)
			for r in range(5):
				for h in range(5-r):
					b.box(j*6+2.45+r*.18+h*.38,.21+r*.35,-9.6,.37,.35,2.9,"a76a3a")
					b.box(j*6+2.45+r*.18+h*.38,.21+r*.35,-8.14,.26,.26,.04,"edba78")
	for row in range(6):
		for n in range(75):
			var x=(n-37)*.48+.24*(row%2)
			b.box(x,.027,-7.48+row*.328,.469,.071,.322,pick(["3e3e49","363b46","45414b","3b424e"]))
	for j in range(-35,36):
		var x=j*.51
		b.box(x,.076,-5.56,.492,.174,.212,"80756c" if j%3 else "524854")
		if j%7==0 and abs(j)>5:
			b.box(x,.27,-5.09,.946,.57,.55,"713a29")
			for t in range(7):
				b.box(x+.123*(t-3),.57+t%2*.13,-5.09,.17,.23,.28,"40703c")
				b.box(x+.123*(t-3),.72+t%2*.13,-5.09,.11,.096,.117,"e15b32" if t%2 else "ffaa34")
	for x in [-16,-8.81,8.81,16]:
		b.box(x,3.44,-6,.16,6.88,.19,BROWN)
		b.box(x,4.5,-5.6,.18,.16,1.17,BLACK)
		b.box(x,4.31,-5.09,.47,.28,.54,BULB,2)
		b.lamp(x,4.03,-5,BULB,2.1,7)
		lamps.append(p+Vector3(x,4.3,-5))
	for j in range(41):
		var x=j*.8-16
		var h=6.85-.55*absf(sin(j*PI/10))
		b.box(x,h,-6,.829,.061,.055,BLACK)
		if i==3 and j%4==1:
			b.box(x,h-.51,-6,.68,.92,.63,"ff491b",2)
			b.box(x,h-1,-6,.28,.113,.32,BULB,2)
	civil_post(b,13.33*s,-5.92,s)
	if signals:
		for x in [10,12]:
			b.box(s*x,.62,-4.85,1.14,1.23,.86,"395052")
			b.box(s*x,1.26,-4.85,1.23,.11,.92,"aa652f")
			b.box(s*x,.94,-4.4,.62,.113,.075,"4dffc5",2)
			for h in range(4):
				b.box(s*x,.35+h*.092,-4.396,.83,.04,.062,"172326")
			for r in [-1,1]:
				b.box(s*x+r*.489,.65,-4.396,.057,1.11,.06,"825535")
	if i==1:
		floor_tile(p+Vector3(0,.012,14),43,5.9,0,true)
		for side in [-1,1]:
			for j in range(44):
				b.box(j-21.5,.049,14+side*3.14,.987,.32,.53,"514944" if j%3 else "685a4e")
				if j%4==0:
					b.box(j-21.5,.32,14+side*3.14,.22,.54,.23,BLACK)
					b.box(j-21.5,.61,14+side*3.14,.36,.08,.32,"b08457")
			for j in range(14):
				b.box(21.54*side,.063,11.18+j*.43,.57,.37,.416,"675140")
		for j in range(32):
			b.box(j*.44-20,.12,18.57,.421,.4,2.39,"734934" if j%4 else "935d38")
		for j in range(11):
			for k in range(1+j%3):
				b.box(j*.85-19.12,k*.61+.57,18.5,.79,.59,1.01,["a86336","773f23","804629"][k])
				b.box(j*.85-19.12,k*.61+.55,19.01,.056,.56,.04,"382528")
		for x in [-10,4]:
			for side in [-1,1]:
				b.box(x,.54,14+side*.86,5.92,.17,.12,"cb8249")
				b.box(x+side*2.37,1.08,14,.12,1.63,.14,BROWN)
				b.box(x+side*2.37,1.96,14,.19,.21,.21,BULB,2)
				b.box(x+side*2.78,.37,14,.72,.45,1.32,"79362e")
			b.box(x,1.62,14,2.82,.17,1.63,"183137")
			b.box(x+.67,1.92,14,.32,.52,.35,BLACK)
			for n in range(5):
				b.box(x-1.23+n*.59,1.16,14.761,.07,.58,.08,BLACK)
		for x in range(-20,21,3):
			b.box(x,.43,11,.21,.95,.22,BROWN)
			b.box(x,.9,11,3,.11,.15,"966950")
		for x in [-10,4]:
			b.box(x,.18,14,6,.57,1.66,"6b3830")
			b.box(x,.91,14,2.51,1.21,1.34,"24747b")
			b.box(x,1.13,14.71,1.96,.42,.05,BULB,2)
	b.finish()
	crowd(p+Vector3(-14,.03,-7),p+Vector3(14,.03,-7),10,i)
	crowd(p+Vector3(-11,.03,2.46),p+Vector3(10,.03,2.46),6,i)

func pine(b,x,z,scale_factor):
	b.box(x,1,z,.37,2,.37,BROWN)
	for j in range(7):
		var w=(3.7-j*.45)*scale_factor
		b.box(x,(1.7+j*.69)*scale_factor,z,w,.72*scale_factor,w,["163838","215246","2e584a"][j%3])
		if j>=5:
			b.box(x,(2.09+j*.69)*scale_factor,z,w,.11,w,"acc2c2")

# O relevo acompanha também a lateral das curvas muito fechadas.
func clearance_grid(c,start,end):
	var grid={}
	for m in range(floori(start),ceili(end)+1,3):
		var q=c.sample_baked(m)
		var at=Vector2i(roundi(q.x/6),roundi(q.z/6))
		for dx in range(-4,5):
			for dz in range(-4,5):
				var tile=at+Vector2i(dx,dz)
				var dist=Vector2(q.x,q.z).distance_to(Vector2(tile)*6)
				if dist<grid.get(tile,32):
					grid[tile]=dist
	return grid

func hamlet(p,small):
	var b=lot(Vector3(p.x,0,p.y-900))
	var tiles=["a23f2d","444657","315567"]
	for a in range(-2,3):
		for n in range(-2,3):
			if abs(a)+abs(n)>(2 if small else 3):
				continue
			var x=5.1*a
			var z=5.4*n
			var h=rng.randi_range(3,7) if small else rng.randi_range(5,11)
			b.box(x,-.5,z,5.2,1.1,5.5,"443c34")
			b.box(x,h*.5,z,4,h,4,["935435","985441","547078"][region_id])
			for y in range(1,h,2):
				b.box(x,y,z+2,2.9,.72,.2,BULB,2)
			for t in range(4):
				b.box(x,h+t*.55,z,4.6-t*.85,.62,4.6-t*.85,tiles[region_id])
	b.finish()

func landscape(c,j,d):
	var mid=(centers[j]+centers[j+1])*.5
	var b=lot(mid)
	var start=c.get_closest_offset(centers[j]+Vector3.RIGHT*62)
	var end=c.get_closest_offset(centers[j+1]-Vector3.RIGHT*62)
	var noise=FastNoiseLite.new()
	noise.seed=331+92*region_id
	noise.frequency=.028
	var grid=clearance_grid(c,start,end) if charter else {}
	var terrain=charter.terrain_noise() if charter else null
	var hill=charter.ridge(j) if charter else Vector2.ZERO
	var lots=[]
	if charter and j>=charter.first:
		if not charter.served[j]:
			lots.append(charter.village(j))
			hamlet(lots.back(),true)
		for i in [j,j+1]:
			if i<=charter.first or i==3:
				continue
			for option in range(3):
				if option!=charter.choices[i]:
					lots.append(charter.center(i,option))
					if i==j:
						hamlet(lots.back(),false)
	for world_x in range(int(centers[j].x)-((105 if charter else 76) if j==0 else 0),int(centers[j+1].x)+((105 if charter else 80) if j==2 else 0),6 if charter else 4):
		var x=world_x-mid.x
		var lo_x=start
		var hi_x=end
		for n in range(13):
			var probe=(lo_x+hi_x)/2
			if c.sample_baked(probe).x<mid.x+x:
				lo_x=probe
			else:
				hi_x=probe
		var distance=lo_x
		var z0=c.sample_baked(distance).z-mid.z
		var edge=minf(absf(world_x-centers[j].x),absf(world_x-centers[j+1].x))
		var rural=smoothstep(60,97,edge)
		# A mesma grade em todo o eixo Z evita fendas nas curvas.
		var cell=6 if charter else 4
		for wz in range(-1248 if charter else -1060,-551 if charter else -739,cell):
			var z=wz-mid.z
			var dz=absf(z-z0)
			if charter:
				dz=minf(dz,grid.get(Vector2i(roundi(world_x/6.0),roundi(wz/6.0)),dz))
			elif edge>60 and dz>4 and dz<32:
				var pos=Vector3(world_x,0,wz)
				dz=minf(dz,pos.distance_to(c.get_closest_point(pos)))
			var n=noise.get_noise_2d(world_x,wz)
			var coast=87+27*n+14*sin(world_x*.073)
			var map_z=wz+900
			if charter:
				if not charter.on_land(world_x,map_z,terrain.get_noise_2d(world_x,map_z)):
					continue
			elif dz>coast or abs(world_x)>maxf(centers[3].x+32,centers[3].x+66+n*29-dz*.39):
				continue
			elif j==1 and abs(x+sin(z*.09)*5)<15:
				continue
			elif j==0 and dz>44-20*rural and absf(sin(wz*.128+.86*n))<.28:
				continue
			var mountain=smoothstep(65,169,world_x+n*24.0)
			if charter:
				mountain=1.0-smoothstep(35,76,Vector2(world_x,map_z).distance_to(hill)+8*n)
			if region_id==2:
				mountain=maxf(mountain,.71)
			var h=lerpf(maxf(.18,n*5.7),clampf((dz-10)*.16,0,11),mountain)
			var grade=smoothstep(30-20*rural,57-28*rural,dz)
			var y=snappedf(h*(.88+.48*n)*grade,.38)-.18
			if dz<11:
				y=-.12
			elif not charter and dz>coast-6:
				y=-.86
			var settled=false
			for point in lots:
				if point.distance_squared_to(Vector2(world_x,map_z))<324:
					settled=true
					y=-.12
					break
			var snow=mountain*smoothstep(2.7,7.0,y+n*2)
			var color=Color(pick(["263d38","263937","223431","334335"])).lerp(Color(pick(["51616a","5e6c75","7b898b"])),snow)
			if region_id==1:
				color=color.lerp(Color("793e2a"),clampf(.54+n*.33,0,.89))
			elif region_id==2:
				color=color.lerp(Color("829fac"),clampf(.25+.5*snow+.18*n,.14,.85))
			b.box(x,(y-2)/2,z,cell+.07,2+y,cell+.06,color)
			if settled:
				continue
			if dz>14-8*rural and dz<40:
				meadow(b,x,z,y,color,j,dz,rural)
			if j==1 and (absf(world_x-charter.river(map_z))<17 if charter else absf(x+sin(z*.09)*5)<20.5):
				bank(b,x,z,y)
			if dz>31-18*rural and rng.randf()<(.11 if charter and dz>40 else .20):
				if j==0 and dz<28 and not region_id:
					palm(b,x,z,.91)
				else:
					var scale_factor=rng.randf_range(.59,1.06)
					b.box(x,y+1.1,z,.33,2.2,.36,BROWN)
					for layer in range(5):
						var w=(3.84-.61*layer)*scale_factor
						b.box(x,y+1.7+layer*.78*scale_factor,z,w,1.07*scale_factor,w,["143634","21423f","2c5146"][layer%3])
						if layer>=3 and (snow>.34 or region_id==2):
							b.box(x,y+1.7+(layer*.78+.56)*scale_factor,z,w,.14,w,"a8bfc1")
	var samples=maxi(190,ceili((end-start)/.76))
	for r in range(samples):
		var t=float(r)/samples
		var dist=lerpf(start,end,t)
		var point=c.sample_baked(dist)-mid
		var dir=(c.sample_baked(dist+.1)-mid-point).normalized()
		var side=dir.cross(Vector3.UP)
		if j==1 and (absf(point.x+mid.x-charter.river(point.z+mid.z+900))<18 if charter else absf(point.x)<21):
			var yaw=-atan2(dir.z,dir.x)
			b.box(point.x,-.37,point.z,.84,.51,4.6,"483531",1,yaw)
			for sign_z in [-1,1]:
				var edge=point+side*sign_z*2.17
				for h in [.15,.88]:
					b.box(edge.x,h,edge.z,.87,.08,.088,"b65b34",1,yaw)
				if r%3==0:
					b.box(edge.x,.44,edge.z,.11,.99,.11,"dc873c",1,yaw)
			continue
		for sign_z in [-1,1]:
			var q=point+side*sign_z*rng.randf_range(2.55,6.84)
			var tint=pick(["415a43","264235","46654a","324835"])
			if r<7 or r>samples-7:
				continue
			if region_id==1:
				tint=pick(["8c5439","684437","63442a"])
			if (j==2 or region_id==2) and r%17==0 and r>38 and r<samples-38 and rng.randf()<.51:
				pine(b,q.x,q.z,rng.randf_range(.35,.59) if sign_z==1 else rng.randf_range(.61,.94))
			else:
				for h in range(3):
					b.box(q.x,-.19+h*.14,q.z,1.25-h*.32,.19,.92-h*.22,tint)
					if j==0:
						b.box(q.x+.29,.31,q.z,.055,.82,.055,"b3a159")
	for n in range(1,12):
		var p=c.sample_baked(lerpf(start,end,n/12.0))-mid
		var v=c.sample_baked(lerpf(start,end,n/12.0)+.17)-mid-p
		var a=-atan2(v.z,v.x)
		if j==1:
			for s in [-1,1]:
				var q=p+v.normalized().cross(Vector3.UP)*s*2.27
				b.box(q.x,.48,q.z,.21,1.65,.21,"973427")
				b.box(q.x,1.4,q.z,.25,.21,.21,"ffac43",2)
		if n%3==0:
			var q=p-v.normalized().cross(Vector3.UP)*(2.04 if j==1 and absf(p.x)<22 else 4.0)
			b.box(q.x,2.32,q.z,.22,4.65,.19,BROWN,0,a)
			b.box(q.x,4.41,q.z,.64,.43,.51,BULB,2)
			b.lamp(q.x,4,q.z,BULB,1.82,6)
	if charter and charter.served[j]:
		var target=charter.village(j)
		var d0=c.get_closest_offset(Vector3(target.x,0,target.y-900))
		var at=c.sample_baked(d0)
		var forward=c.sample_baked(d0+.2)-at
		var stop=lot(at,-atan2(forward.z,forward.x))
		stop.box(0,-.36,-5.6,18,1.1,8.0,"4f4140")
		stop.box(0,.24,-2.25,17,.06,.19,"ffdb91")
		preload("res://game/station_style.gd").board(stop,1,0,-3.05,charter.VILLAGES[charter.chapter][j])
		for dx in [-6,6]:
			stop.box(dx,1.6,-5,4.6,3.1,4.2,"875038")
			stop.box(dx,2,-2.88,3.6,1.24,.14,"ffb864",2)
			for step in range(5):
				stop.box(dx,3.2+.28*step,-5,5.3-step*.89,.3,5.1-step*.84,"225561")
		stop.lamp(0,3,-3,"ffbe74",2.6,7)
		stop.finish()
	if d.gates.has(j):
		var target=lerpf(centers[j].x+70,centers[j+1].x-70,d.gates[j]/d.span(j))
		var lo=start
		var hi=end
		for n in range(16):
			var m=(lo+hi)/2
			if c.sample_baked(m).x<target:
				lo=m
			else:
				hi=m
		var p=c.sample_baked(lo)
		var v=c.sample_baked(lo+.1)-p
		var gate=lot(p,-atan2(v.z,v.x))
		gate.box(0,-.1,0,7,.19,13,"413d3b")
		if j==1 and absf(p.x)<24:
			for side in [-1,1]:
				for post in [-3,0,3]:
					gate.box(post,-.87,side*5.94,.59,2.44,.64,"4e342a")
					gate.box(post,.39,side*5.94,.67,.15,.69,"b48b61")
					gate.box(post,.55,side*5.94,.18,.21,.16,BULB,2)
				for step in range(14):
					gate.box(0,.006,side*(2.48+step*.294),7.02,.07,.273,"805439" if step%3 else "674335")
				for post in [-3.32,3.32]:
					gate.box(post,.47,side*4.36,.1,.093,4.0,"d89252")
					for step in range(8):
						gate.box(post,.16,side*(2.57+step*.48),.093,.68,.08,BLACK)
				gate.box(0,.56,side*6.33,7.04,.14,.16,"af784a")
				gate.box(0,-.34,side*6.29,7.04,.58,.35,"674630")
				gate.box(0,-.84,side*6.31,6.94,.39,.2,"43302a")
		for r in range(-10,11):
			gate.box(0,.185,r*.47,2,.03,.23,"cdc6a2")
		for s in [-1,1]:
			gate.box(s,.71,s*3,.16,1.44,.16,"df8534")
			gate.box(s,1.52,s*3,.24,.24,.24,BULB,2)
		gate.finish()
	b.finish()

func meadow(b,x,z,y,color,zone,dz,rural):
	var busy=dz>28-19*rural
	var count=6 if busy else 2
	for i in range(count):
		var px=x+rng.randf_range(-1.71,1.71)
		var pz=z+rng.randf_range(-1.71,1.71)
		var w=rng.randf_range(.41,1.16)
		var tint=color.lightened(.046) if i%3 else color.darkened(.18)
		b.box(px,y+.012,pz,w,.04,w*.74,tint)
		if not busy:
			continue
		if zone==2 and i%4==0:
			for step in range(3):
				b.box(px+.11*step,y+.105+.155*step,pz,w*(1-.28*step),.19,w*(.84-.23*step),["3b4041","434744","54554f"][step])
		elif i%3==0:
			for step in range(4):
				b.box(px+rng.randf_range(-.44,.44),y+.13,pz+rng.randf_range(-.31,.31),.26,rng.randf_range(.21,.62),.27,pick(["334933","576034","28483a","425c3e"]))
	if zone==0 and busy and dz>10 and rng.randf()<.48:
		for n in range(3):
			b.box(x,y+.09,z+n*.64-1.4,3.9,.19,.43,"495337")
			for step in range(9):
				b.box(x-1.68+step*.42,y+.25,z+n*.64-1.4,.22,.41,.24,pick(["738345","ac9041","6e7236"]))

func bank(b,x,z,y):
	var side=-signf(x)
	for i in range(9):
		var w=rng.randf_range(.4,1.49)
		var px=x+side*rng.randf_range(1.59,2.77)
		var pz=z+rng.randf_range(-1.95,1.95)
		b.box(px,y-.65,pz,w,1.36,w*.92,pick(["38393c","434442","525043","453c39"]))
		if i%3==0:
			for n in range(5):
				b.box(px+(n-2)*.13,y+.16,pz,.075,rng.randf_range(.36,1.09),.077,"706234" if n%2 else "465039")
