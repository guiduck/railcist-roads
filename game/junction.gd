extends Node3D
const Blocks = preload("res://game/blocks.gd")
const Train = preload("res://game/train.gd")
const S := 45.0
const TILT := 0.55
const CENTER := Vector2(800,450)
const POINT := Vector2(736,548)
var cam := Camera3D.new()
var paths := []
var cars := []
var people := []
var posts := []
var lights := []
var lanes := []
var approach={}
var crank
func active_lanes():
	return approach.get("lanes",lanes)
func active_lights():
	return approach.get("lights",lights)
var switch_d := 0.0
var crossings := []
var rng := RandomNumberGenerator.new()
var layout_bend:=0
var superstructure:Node3D
var depot_d:=0.0
var origin_d:=22.0
var exit_dist=[]
var stops=[]
var valley:Curve3D
var trunk:Vector3
var depot_point:Vector3
var link:Vector3
var hub:Vector3
var end_point:=Vector3(109,0,-25)
var controls:Vector3
var lead := 0.0
var index := 0
var district
var moon := DirectionalLight3D.new()

func pool(host,at,width,depth,tint,wet=false):
	var decal=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(width,depth)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://game/pool.gdshader")
	mat.set_shader_parameter("tint",Color(tint))
	mat.set_shader_parameter("ripple",wet)
	plane.material=mat
	decal.mesh=plane
	host.add_child(decal)
	decal.position=at

func ground(p:Vector2) -> Vector3:
	return Vector3((p.x-800)/S,0,(p.y-450)/(S*TILT))

func screen(v):
	return cam.unproject_position(v)

func lot(at:=Vector3.ZERO,angle:=0.0):
	var b = Blocks.new()
	add_child(b)
	b.position = at
	b.rotation.y = angle
	return b

func _ready():
	rng.seed = 1701
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 20
	cam.position = Vector3(0,55,83.5165)
	add_child(cam)
	cam.look_at(Vector3.ZERO)
	cam.current = true
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a9b8e4")
	env.ambient_light_energy = 0.54
	cam.environment = env
	moon.light_color = Color("c9ddff")
	moon.light_energy = 1.02
	moon.rotation_degrees = Vector3(-53,148,0)
	moon.shadow_enabled=true
	moon.directional_shadow_max_distance=510.0
	moon.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	get_parent().add_child.call_deferred(moon)
	district=preload("res://game/district.gd").new()
	add_child(district)
	hub=ground(POINT)
	trunk=(hub-ground(Vector2(0,900))).normalized()
	depot_point=hub-trunk*62
	layout(0)
	for k in range(2):
		crossing(k)
	cabin()
	for i in range(3):
		var car = Train.new()
		add_child(car)
		car.build(i==0)
		pool(car,Vector3(0,.028,0),11,3.65,"000413f9")
		if i==0:
			pool(car,Vector3(5.1,.044,0),5.3,3.8,"ffae4cab",true)
		else:
			for j in range(5):
				pool(car,Vector3(-2.8+1.39*j,-.182,1.64),1.7,3.3,"ffa23697",true)
		cars.append(car)
	build_people(preload("res://game/ledger.gd").new())
	set_train(-7,0)

# Uma única malha ferroviária desde o pátio de Nara até Linhai.
func layout(bend,design=null,build=true):
	layout_bend=bend
	if superstructure:
		superstructure.queue_free()
	superstructure=Node3D.new()
	add_child(superstructure)
	paths.clear()
	crossings.clear()
	exit_dist.clear()
	stops.clear()
	var origin=hub-trunk*130 if not design else design.site(0,design.sites[0])
	end_point=Vector3(109,0,-25) if not design else design.site(1,design.sites[1])
	controls=hub-trunk*97+Vector3(-trunk.z,0,trunk.x)*(bend*1.45)
	stops=[origin,depot_point,hub,end_point]
	var common=Vector3(39,0,-43)
	for branch in range(2):
		var c=Curve3D.new()
		c.add_point(origin-trunk*22)
		c.add_point(origin,-trunk*6,trunk*4)
		c.add_point(hub-trunk*110,-trunk*4,trunk*1.8)
		if design:
			design.add_nodes(c,0)
		elif bend:
			c.add_point(controls,-trunk*3,trunk*3)
		c.add_point(depot_point-trunk*15,-trunk*1.8,trunk*5)
		c.add_point(depot_point,-trunk*5,trunk*6)
		c.add_point(depot_point+trunk*24,-trunk*6,trunk*1.8)
		if design:
			design.add_nodes(c,1)
		c.add_point(hub-trunk*19,-trunk*1.8,trunk*5)
		c.add_point(hub,-trunk*6,trunk*5)
		var crossing_index=c.point_count
		if branch==0:
			c.add_point(ground(Vector2(916,316)),Vector3(-.65,0,4),Vector3(.65,0,-4))
			c.add_point(Vector3(4,0,-29),Vector3(-1,0,9),Vector3(1,0,-15))
			c.add_point(Vector3(24,0,-46),Vector3(-9,0,-1),Vector3(6,0,.45))
		else:
			c.add_point(ground(Vector2(1178,414)),Vector3(-4,0,1.5),Vector3(4,0,-1.5))
			c.add_point(ground(Vector2(1354,215)),Vector3(-.64,0,3),Vector3(1.14,0,-6))
			c.add_point(Vector3(26,0,-27),Vector3(-10,0,5),Vector3(8,0,-4))
		c.add_point(common,Vector3(-5,0,-1.8),Vector3(1.75,0,.65))
		east(c,design)
		c.add_point(end_point+Vector3(18,0,0))
		paths.append(c)
		switch_d=c.get_closest_offset(hub)
		depot_d=c.get_closest_offset(depot_point)
		crossings.append(c.get_closest_offset(c.get_point_position(crossing_index)))
		exit_dist.append(c.get_closest_offset(end_point))
	valley=Curve3D.new()
	valley.add_point(depot_point-25*trunk)
	valley.add_point(depot_point,-trunk*7,trunk*9)
	valley.add_point(depot_point+trunk*24,-trunk*6,trunk*7)
	valley.add_point(Vector3(-22,0,-25),Vector3(-1,0,18),Vector3(2,0,-36))
	valley.add_point(Vector3(30,0,-72),Vector3(-18,0,-5),Vector3(27,0,7.5))
	valley.add_point(common,Vector3(-4,0,-1.5),Vector3(1.75,0,.65))
	east(valley,design)
	if build:
		track(paths[0],0,paths[0].get_baked_length(),superstructure,0)
		track(paths[1],switch_d,paths[1].get_closest_offset(common),superstructure,1)
	link=valley.get_point_position(2)

func east(c,design):
	if design:
		design.add_nodes(c,2)
	c.add_point(Vector3(87,0,-25),Vector3(-1.8,0,0),Vector3(5,0,0))
	c.add_point(end_point,Vector3(-5,0,0))
	if c!=valley:
		c.add_point(end_point+Vector3(18,0,0))

func track(c:Curve3D,first,until,owner_node,k):
	var b=Blocks.new()
	owner_node.add_child(b)
	var d:float=first
	var count := 0
	while d < until:
		var p := c.sample_baked(d)
		var dir := (c.sample_baked(d+.14)-p).normalized()
		var n := Vector3(-dir.z,0,dir.x)
		var a := -atan2(dir.z,dir.x)
		b.box(p.x,-.084,p.z,.389,.03,2.04,"282731",0,a)
		if p.distance_to(hub)>26 and p.distance_to(depot_point)>15:
			b.box(p.x,-.208,p.z,.452,.258,2.57,"433834",0,a)
			if count%10==0:
				b.box(p.x,-.944,p.z,.626,1.329,1.86,"605043",0,a)
				b.box(p.x,-.437,p.z,.819,.26,2.68,"8c6951",0,a)
		if count%2==0 and (k==0 or d>first+2):
			b.box(p.x,.012,p.z,.21,.10,2.29,["463333","503c34","51372f","342f2e"][rng.randi_range(0,3)],0,a)
		for s in [-1,1]:
			var edge = p+n*.69*s
			for i in range(3):
				var rock = p+n*rng.randf_range(.88,1.42)*s
				b.box(rock.x,.001,rock.z,.19,rng.randf_range(.026,.103),.17,["252731","424049","30303d","282529"][rng.randi_range(0,3)],0,a)
			b.box(edge.x,.098,edge.z,.387,.125,.109,"261d21",1,a)
			b.box(edge.x,.166,edge.z,.387,.036,.084,"c5bcbc",1,a)
			if count%2==0:
				b.box(edge.x,.088,edge.z,.13,.056,.27,"63544e",1,a)
		d+=.36
		count+=1
	b.finish()

func crossing(k,local={}):
	var c:Curve3D = local.get("paths",paths)[k]
	var d = local.get("crossings",crossings)[k]
	var pos := c.sample_baked(d)
	var v := (c.sample_baked(d+.5)-pos).normalized()
	var b = lot(pos,-atan2(v.z,v.x))
	local.get("lanes",lanes).append(b)
	if local:
		b.reparent(local.owner)
	for i in range(17):
		var z = (i-8)*.45
		if abs(z)<1.1:
			b.box(0,.084,z,2.05,.115,.43,"403e41")
		b.box(0,.149 if abs(z)<1.1 else .032,z,1.88,.019,.218,"85827a")
	for n in [-1,1]:
		var x = 1.3*n
		var z = 2.8*n
		b.box(x,.41,z,.24,.82,.25,"333134",1)
		b.box(x,.62,z,.26,.23,.27,"efb434",1)
		for j in range(9):
			b.box(x-n*j*.329,.9,z,.33,.137,.12,"bc3926" if j%2==0 else "e5d8bf",1)
	b.finish()
	var pillar = lot(pos+Vector3(-2.3 if k==0 else 2.45,0,-1.38))
	pillar.box(0,.12,0,.56,.26,.52,"28292d")
	pillar.box(0,1.35,0,.14,2.7,.14,"252332",1)
	pillar.box(0,2.66,0,.45,1.1,.39,"141721")
	for i in range(3):
		pillar.box(0,2.34+.31*i,.2,.24,.23,.091,"521d1a")
		pillar.box(0,2.5+.31*i,.32,.39,.052,.36,"212128")
	pillar.finish()
	pool(pillar,Vector3(0,.006,.6),1.0,4.2,"ff461c99",true)
	if local:
		pillar.reparent(local.owner)
	else:
		posts.append(pillar)
	for i in range(2):
		var lens=lot(pillar.position+Vector3(0,2.96-.62*i,.28))
		lens.box(0,0,0,.21,.215,.08,"ff3929" if i==0 else "fff898",2)
		lens.lamp(0,0,.25,"ff3810" if i==0 else "ffcd58",2.7,2.4)
		lens.finish()
		local.get("lights",lights).append(lens)
		if local:
			lens.reparent(local.owner)
			lens.visible=i==0

func cabin():
	var b=lot(ground(Vector2(1092,237)),.31)
	pool(b,Vector3(0,-.04,0),6,5,"000314e8")
	pool(b,Vector3(0,-.03,1.6),4,4,"ffb34da6",true)
	b.box(0,.34,0,3.03,.67,2.67,"423530")
	b.box(0,1.23,0,2.84,1.25,2.46,"9e7651")
	b.box(0,2.21,0,2.78,1.12,2.38,"ffbb61",2)
	for j in range(8):
		b.box(0,.78+j*.113,1.245,2.86,.093,.05,["6a3f2e","7a4633","613a27"][j%3])
	for s in [-1,1]:
		b.box(1.386*s,1.13,1.281,.122,1.07,.13,"362632")
		b.box(1.385*s,1.2,-1.26,.13,1.13,.125,"362632")
		for j in range(7):
			b.box(-1.21+j*.398,.36,s*1.35,.35,.18,.15,"45414b")
	b.box(-.43,1.93,1.2,.37,.53,.1,"624032")
	b.box(-.41,2.22,1.215,.24,.26,.12,"875032")
	b.box(-.4,2.37,1.228,.3,.097,.135,"302426")
	b.box(-.06,1.83,1.219,.98,.12,.12,"322631")
	b.box(.21,1.97,1.237,.19,.23,.14,"ffe6a4",2)
	for i in range(4):
		b.box(.82,.16*i,1.94-.14*i,1.02,.17,.21,"5a4e45")
	for s in [-1,1]:
		for i in range(6):
			b.box(-1.41+i*.564,2.19,1.2*s,.07,1.22,.08,"402825")
			b.box(1.41*s,2.19,-1.2+i*.48,.07,1.22,.08,"402825")
		b.box(0,2.49,s*1.21,2.85,.054,.08,"562d23")
		b.box(s*1.42,2.49,0,.08,.054,2.43,"562d23")
		b.box(0,1.69,s*1.25,3,.13,.14,"643522")
	for i in range(6):
		b.box(0,2.8+i*.086,0,3.41-i*.37,.11,3.04-i*.36,"292a32" if i%2 else "41414a",1)
	for i in range(17):
		for j in range(6):
			if abs(i-8)*.2>1.64-j*.179:
				continue
			for s in [-1,1]:
				b.box(-1.6+i*.2,2.862+j*.086,s*(1.45-.18*j),.19,.043,.191,["485260","444d62","354761","393851"][(i+j)%4])
	for s in [-1,1]:
		for j in range(3):
			b.box(0,2.635+.056*j,1.276*s,2.99+.119*j,.058,.135+.14*j,["6b3321","d39852","40222b"][j])
	for j in range(4):
		b.box(-.855,.575+j*.21,1.468,.495-.084*j,.188,.16,"8b3629")
		b.box(-.855,.575+j*.21,1.569,.061,.057,.06,"ffd98a",2)
	b.box(.64,3.32,-.5,.38,.94,.37,"482c29")
	b.box(.64,3.8,-.5,.49,.12,.45,"352f2a")
	b.lamp(0,2,1.55,"ffb15f",2.8,4)
	b.finish()
	crank=switch_box(ground(Vector2(824,573)),self)
	for p in [Vector2(576,610),Vector2(1183,439),Vector2(918,315)]:
		var l=lot(ground(p))
		l.lamp(1,3.5,1,"ffb96c",2.25,5.8)

func switch_box(pos,owner_node):
	var base=Blocks.new()
	owner_node.add_child(base)
	base.position=pos
	for j in range(4):
		base.box(0,.06+j*.109,0,1.33-j*.14,.116,.77-j*.08,["38282a","63453a","ce8941","38333b"][j])
	for j in range(9):
		base.box((j-4)*.137,.281,.326,.13,.109,.052,"ffbb42" if j%2 else "312228")
	base.box(0,.516,0,.51,.38,.421,"403b45",1)
	base.box(0,.579,.226,.216,.204,.11,"edb865",1)
	base.lamp(0,1.59,.61,"ffad41",1.6,3.54)
	base.finish()
	var handle=Blocks.new()
	base.add_child(handle)
	handle.position.y=.56
	handle.box(0,.478,0,.134,1.04,.131,"db9d57",1)
	handle.box(0,.927,0,.181,.21,.18,"513530",1)
	for j in range(5):
		var width=.41-abs(j-2)*.065
		handle.box(0,1.01+j*.089,0,width,.092,width,"ea4522" if j<4 else "ffa856",2)
	handle.finish()
	return handle

func throw_lever(k,dt):
	var handle=approach.get("handle",crank)
	handle.rotation.z=move_toward(handle.rotation.z,.85 if k==0 else -.85,dt*9.6)

var time:=0.0
var reaction:=0.0
var fx
var hit:=false
var remains:=[]

func preserve(reduced):
	if not hit or not is_instance_valid(fx):
		return
	# Terminar a trajetória fora de cena, depois congelar os lotes no mundo.
	for j in range(120):
		fx.update_fx(1.0/60)
	fx.visible=not reduced
	remains.append(fx)
	fx=null
	hit=false

func clear_remains():
	for item in remains:
		item.hide()
		item.queue_free()
	remains.clear()

func set_detail(reduced):
	for item in remains:
		item.visible=not reduced
	if is_instance_valid(fx):
		fx.visible=not reduced

func build_people(book):
	var day=book.day
	for p in people:
		p.queue_free()
	if is_instance_valid(fx):
		fx.queue_free()
	fx=preload("res://game/impact.gd").new()
	add_child(fx)
	fx.rng.seed=107+day*179+remains.size()*67
	hit=false
	reaction=0
	time=0
	people.clear()
	for i in range(book.count_people()):
		var actor=preload("res://game/walker.gd").new()
		add_child(actor)
		pool(actor,Vector3(0,.038,0),1.32,1.42,"050413d7")
		actor.build_resident(book,i)
		people.append(actor)

func impact(victims,direction=1,crowd=[]):
	hit=true
	fx.reserve(victims.size())
	for i in victims:
		var c:Curve3D=approach.get("paths",paths)[index]
		var d=approach.get("crossings",crossings)[index]
		var forward=(c.sample_baked(d+1)-c.sample_baked(d-1)).normalized()
		var extra=i>=people.size()
		var actor=crowd[i-people.size()].actor if extra else people[i]
		fx.scatter(actor,forward*direction,1.0 if i%2==0 else -1.0,extra)

func consist(book):
	for i in [1,2]:
		var car=Train.new()
		add_child(car)
		car.build(false,i>book.seats,clampi(book.riders()-(i-1)*18,0,18))
		pool(car,Vector3(0,.028,0),11,3.65,"000413f9")
		car.transform=cars[i].transform
		cars[i].queue_free()
		cars[i]=car

func set_train(distance:float,k:int):
	set_cars(paths[k],switch_d+distance,k)

func set_cars(c:Curve3D,dist,k,direction:int=1):
	lead=dist
	index=k
	for i in range(3):
		var d := lead-i*7.47*direction
		var p := c.sample_baked(d)
		var v := (c.sample_baked(d+2.3)-c.sample_baked(d-2.3))*direction
		cars[i].position = p+Vector3.UP*.171
		cars[i].rotation.y = -atan2(v.z,v.x)
	set_signals(k)

func set_signals(k):
	for i in range(4):
		active_lights()[i].visible = (i/2==k)==(i%2==1)

func place_people(dt:float,book,stage:String,stage_time:float):
	time+=dt
	reaction=move_toward(reaction,0.0,dt*1.55)
	for i in range(people.size()):
		if people[i].struck:
			continue
		var k = 0 if i==0 else 1
		var x = [0,-.53,.57][i] if people.size()==3 else 0
		var sign_z = -1 if k==0 else 1
		var z = -sign_z*2.25*(1.0-smoothstep(0.0,1.44,time+i*.18))
		if stage in ["map","post","travel","fuel","bypass"]:
			z=sign_z*3.87*sin(time*.53+i*.91)
		elif book.shield(i) or stage in ["arrival","result","end"]:
			z=sign_z*3.87
		elif stage=="cross" and k!=index:
			z=sign_z*3.87*smoothstep(.13+i*.042,1.85,stage_time)
		var actor=people[i]
		if actor.initialized:
			z=move_toward(actor.lateral,z,dt*2.56)
		actor.position=active_lanes()[k].to_global(Vector3(x,.16,z))
		var angle=active_lanes()[k].rotation.y+(PI if k==0 else 0)
		if actor.initialized and (z-actor.lateral)*sign_z<0:
			angle+=PI
		actor.pose(dt,time,z,angle,reaction)
