extends Node3D
const Walker=preload("res://game/walker.gd")
const Pet=preload("res://game/pet.gd")
const Props=preload("res://game/props.gd")
const FIRST=["Ren","Mina","Kavi","Hana","Rosa","Jun","Nora","Tariq","Lia","Toni","Sam","Rani","Arun","Vera","Noor","Rui","Iris","Elisa","Zara","Mika","Ian","Tom","Maya"]
const FAMILY=["Das","Matos","Zhou","Mori","Nunes","Silva","Singh","Costa","Rao","Tan"]
const CIRCLES=["Feirantes","Coral cristão","Coletivo satanista","Clube de leitura","Oficina de pipas","Vizinhos do cais","Associação de artesãs","Feira de adoção","Músicos da estação","Cooperativa de entregas","Jardim comunitário","Rede de aposentados"]
const JOBS=["Feirante","Cantor do coral","Organização de eventos","Livreiro","Artesão","Professor","Costureira","Veterinária","Músico","Entregadora","Florista","Ferroviário aposentado"]
const THINGS=["bag","choir","none","book","kite","none","umbrella","none","none","meal","bouquet","none"]
const EVENTS=["Festival das barracas","Ensaio do coral","Biblioteca solidária","Troca de livros","Revoada de pipas","Festa da vizinhança","Mercado de tecidos","Encontro dos pets","Sarau na ferrovia","Café dos ciclistas","Feira de flores","Baile do cais"]
const PETS=["Tico","Amora","Carvão","Nuvem","Pingo","Lua","Dengo","Mel","Fubá","Jasmim","Caju","Pipa","Nina","Rosa","Café","Mimo","Luna","Bento","Chico","Naná","Pingo","Duna","Sol","Maçã"]
var residents=[]
var access_walkers=[]
var square=preload("res://game/square.gd").new()
var clock:=0.0
var active:=0
var crossing_count:=0
var events_seen={}
var seed_gen=RandomNumberGenerator.new()
var event_stands=[]
var rails
var cart_shift:=0.0
var carts=[]

func setup(junction,region,depot):
	rails=junction
	seed_gen.seed=762
	# Os percursos da feira usam as mesmas bases das faixas de pedestres.
	for k in range(2):
		var lane=junction.lanes[k]
		for j in range(16):
			var x=seed_gen.randf_range(-.8,.8)
			var w=seed_gen.randf_range(.28,2.25)
			var track=[]
			for p in [Vector3(x,0,-4.26-w),Vector3(x,0,-2.24),Vector3(x,0,2.24),Vector3(x,0,4.12+w)]:
				track.append(lane.to_global(p))
			if j%2:
				track.reverse()
			spawn(track,j>=12,true)
			var r=residents.back()
			r.lane=k
			r.slot=j
			r.waiting=false
	var town_idx=-10
	for team in [
		[Vector3(-11,0,2),Vector3(-8.9,0,-8)],
		[Vector3(-7,0,12),Vector3(11,0,7)],
		[Vector3(12.6,0,6.5),Vector3(15.1,0,-6.7)],
		[Vector3(-.7,0,-10),Vector3(-2,0,-19)],
		[Vector3(-16,0,7.25),Vector3(-7.6,0,-11.57)],
		[Vector3(-6,0,-11.71),Vector3(-1,0,-21)],
		[Vector3(14.68,0,-4.5),Vector3(14.4,0,6.3)],
		[Vector3(2,0,12.81),Vector3(17,0,12.38)],
		[depot.to_global(depot.pos(-13,-16)),depot.to_global(depot.pos(9,-16))]
	]+region.town_walks:
		town_idx+=1
		for j in range(10):
			var offset=(team[1]-team[0]).normalized().cross(Vector3.UP)*seed_gen.randf_range(-.74,.74)
			var path=[]
			for step in [0,.29,.65,1]:
				path.append(team[0].lerp(team[1],step)+offset)
			spawn(path,j==9 or (j==8 and residents.size()<72),false)
			if town_idx in [0,1,2] and j in [0,3,6]:
				var local=residents.back()
				local.village=town_idx
				local.home_path=path
				local.offset=(j-3)*.147
				access_walkers.append(local)
	for k in range(2):
		var booth=preload("res://game/blocks.gd").new()
		add_child(booth)
		booth.transform=junction.lanes[k].transform
		for z in [-2.3,2.3]:
			booth.box(1.12,1.5,z,.075,3,.076,"935538")
		for i in range(15):
			var a=i/14.0
			var h=2.96-.57*sin(a*PI)
			booth.box(1.12,h,lerpf(-2.3,2.3,a),.046,.064,.38,"402430")
			booth.box(1.12,h-.139,lerpf(-2.3,2.3,a),.151,.244,.16,["ffd479","fa532b","ff9531"][i%3],2)
		booth.finish()
		event_stands.append(booth)
		var cart=preload("res://game/blocks.gd").new()
		lane_cart(cart,k)

	square.setup(self)

func lane_cart(cart,k):
	rails.lanes[k].add_child(cart)
	carts.append(cart)
	build_cart(cart,k)

static func build_cart(cart,k):
	cart.box(0,.69,0,1.68,.52,.86,"784330")
	cart.box(0,.96,0,1.82,.112,1,"ae7246")
	for s in [-1,1]:
		cart.box(.76*s,1.58,0,.055,1.45,.064,"7b4027")
		for side in [-1,1]:
			cart.box(.59*s,.27,.41*side,.36,.334,.112,"231b23")
			cart.box(.59*s,.27,.47*side,.16,.167,.034,"f7b14a")
	for i in range(9):
		var color="ffdeb0" if i%2 else ("bd3925" if k==0 else "125e66")
		cart.box((i-4)*.22,2.27,0,.221,.13,1.24,color)
		cart.box((i-4)*.22,2.15,.56,.221,.19,.119,color)
		for j in range(3):
			cart.box((i-4)*.17,1.1,.24*(j-1),.155,.17,.187,["ed9922","c63225","a1b946"][i%3] if k==0 else ["edd8ae","ad7040","e79d5f"][j])
	cart.box(0,2.07,0,.66,.057,.155,"ffc972",2)
	cart.lamp(0,1.87,.126,"ffaa41",1.66,2.43)
	cart.finish()

func spawn(path,animal,can_cross):
	var i=residents.size()
	var circle=(i*7+i/11)%CIRCLES.size()
	var obj:Variant=Pet.new() if animal else Walker.new()
	add_child(obj)
	var label=FIRST[i%FIRST.size()]+" "+FAMILY[i/FIRST.size()]
	var carry=THINGS[circle] if i%4 else "none"
	if animal:
		obj.build(i)
		label=PETS[i%PETS.size()]
		circle=7
	else:
		obj.build(i%3,(i/3)%3,false,carry,i+1)
		obj.scale*=seed_gen.randf_range(.83,1.02)
	var stop=i%4
	obj.position=path[stop]
	var info={"node":obj,"name":label,"circle":circle,"pet":animal,"road":can_cross,"carry":carry,
		"route":path,"stop":stop,"dir":1 if stop<2 else -1,"distance":0.0,"dwell":seed_gen.randf_range(0,1.8),
		"speed":seed_gen.randf_range(1.04,1.88)*(1.45 if animal else 1),"visits":0,"task":"Saindo de casa","angle":0.0}
	residents.append(info)

func story(i):
	var r=residents[i]
	if r.has("special"):
		return square.story(r)
	var role=JOBS[r.circle]
	if r.pet:
		role="Gato" if r.node.is_cat else "Cachorro"
	var inventory="Passeio pelo bairro" if r.pet else Props.TITLES[r.carry]
	return [r.name,role,CIRCLES[r.circle],inventory,r.task,EVENTS[r.circle]]

func connect_villages(d,built):
	for r in access_walkers:
		var k=r.village
		var road=r.home_path
		if built and d.projected.has(k):
			var p=d.projected[k][0]
			var along=d.projected[k][1]
			var side=Vector3(-along.z,0,along.x)
			p+=along*r.offset
			var start=get_parent().region.hamlets[k]+along*r.offset
			road=[start,p+side*3.93,p-side*3.66,p-side*4.09]
		r.uses_gate=road!=r.home_path
		r.stop=0
		r.route=road
		r.node.position=road[0]
		r.dwell=1.7+3.4*r.offset
		r.dir=1

var assigned=[]
func release_crossers():
	for r in assigned:
		r.node.position=r.previous
		r.assigned=false
	assigned.clear()

func reset_crossers(names):
	release_crossers()
	for r in residents:
		r.assigned=false
		r.node.visible=not names.has(r.name)
	assigned.clear()

func bind_crossers(book):
	release_crossers()
	if book.cases:
		return
	# Os convidados entram a pé pela calçada da cidade de destino.
	for i in range(residents.size()):
		var r=residents[i]
		if r.pet or not r.node.visible:
			continue
		var lane=0
		var slot=0
		var target=Vector3.ZERO
		if r.has("special"):
			if r.family:
				if r.node.stroller or book.day!=1:
					continue
				lane=1
				target=Vector3(-1.24 if r.slot==0 else 1.24,.16,0)
			else:
				if square.scheduled(book)<0:
					continue
				lane=square.march_lane()
				slot=r.slot
				var x=[-3.55,-2.7,-1.85,1.55,2.41,3.27,4.13][slot]
				target=Vector3(x,.16,.81 if slot%2 else -.81)
		elif r.road and book.day==2 and square.scheduled(book)<0:
			lane=r.lane
			var p=rails.lanes[lane].to_local(r.node.position)
			if absf(p.z)>1.37 or r.waiting:
				continue
			var n=0
			for m in book.crowd:
				n+=int(m.lane==lane)
			target=Vector3((1 if n%2==0 else -1)*(1.73+.75*floori(n/2.0)),.16,.15)
		else:
			continue
		var bio=story(i)
		var row=[r.name,30 if r.get("family",false) else 36,bio[1],bio[3],bio[2],"Não informado","Não declarada"]
		if r.get("sign",null) or (r.has("special") and not r.family):
			row[4]=bio[6]
			if square.current_group==5:
				row[6]="Cristã" if r.slot in [0,3,4,5] else "Cristão"
		if r.get("family",false):
			row[5]="Mulheres"
		r.previous=r.node.position
		r.node.position=rails.active_lanes()[lane].to_global(Vector3(target.x,.16,-3.9 if target.z<0 else 3.9))
		r.assigned=true
		assigned.append(r)
		book.crowd.append({"id":residents.find(r),"actor":r.node,"sign":r.get("sign",null),"lane":lane,"target":target,"card":row,"inside":false,"locked":false,"walk":0.0,"group":bio[3] if r.get("family",false) else bio[2]})

func walk_crossers(dt,stage,book):
	if stage not in ["inspect","holding","switch","cross","arrival"] or assigned.is_empty():
		return
	for m in book.crowd:
		var actor=m.actor
		if not actor.visible:
			continue
		var lane=rails.active_lanes()[m.lane]
		var spot=m.target
		var clear=book.shield(m.lane) or (stage in ["cross","arrival"] and not m.locked)
		if clear:
			spot.z=3.79 if spot.z>=0 else -3.79
		var goal=lane.to_global(spot)
		var step=actor.position.distance_to(goal)
		var dir=goal-actor.position
		actor.position=actor.position.move_toward(goal,dt*(4.4 if clear else 3.65))
		m.walk+=step-actor.position.distance_to(goal)
		if stage in ["inspect","switch","holding"]:
			var here=lane.to_local(actor.position)
			m.inside=absf(here.z)<=1.42 and absf(here.x)<7
		actor.pose(dt,clock+m.walk,m.walk,atan2(dir.x,dir.z),rails.reaction)
		if actor.family=="" and m.group==square.cause[2]:
			actor.arms[1].rotation.x=-.54
			actor.rotation.y=0.0
			if is_instance_valid(m.sign):
				m.sign.global_rotation=Vector3(.06,.06*sin(clock),.033*sin(clock*2))

func tick(dt,stage,book,cam):
	clock+=dt
	square.tick(dt,stage,book)
	walk_crossers(dt,stage,book)
	active=(book.day*4+int(clock/16))%EVENTS.size()
	var clear=stage in ["approach","inspect","holding","switch","cross","arrival"] or (stage=="depart" and (book.cases or book.day!=2))
	# Convidados comuns esperam atrás das cancelas. Os três moradores do dilema têm horários próprios.
	events_seen[active]=true
	cart_shift=move_toward(cart_shift,1.0 if clear else 0.0,dt*.47)
	for k in range(2):
		event_stands[k].visible=cart_shift<.28
		var side=-1 if k==0 else 1
		var p=smoothstep(0,1,cart_shift)
		carts[k].position=Vector3(2.43+.61*p,.166-.13*p,side*(.16+5.9*p))
		carts[k].rotation.y=PI*.5
	for r in residents:
		if r.has("special") or r.get("assigned",false) or not r.node.visible:
			continue
		var actor=r.node
		var path=r.route
		var on_rail=r.road and r.stop+r.dir in [1,2] and r.stop in [1,2]
		var at_village=r.get("uses_gate",false)
		var waiting=false
		if at_village and r.stop in [1,2] and r.stop+r.dir in [1,2]:
			var middle=path[1].lerp(path[2],.5)
			for car in rails.cars:
				if stage in ["travel","approach","arrival","bypass","depart"] and car.position.distance_to(middle)<26:
					waiting=true
			if waiting and actor.position.distance_to(path[r.stop])>.26:
				waiting=false
		var gathering=(r.circle==active or (r.pet and active%3==1)) and r.road and not clear
		var before=actor.position
		before.y=path[0].y
		if waiting:
			r.task="Aguardando a cancela"
		elif r.road and clear:
			# Cada pedestre espera na própria calçada, sem atravessar o trem para chegar à fila.
			if not r.waiting:
				r.waiting=true
				r.stop=1 if before.distance_to(path[1])<before.distance_to(path[2]) else 2
				r.dir=1 if r.stop==1 else -1
				var lane=rails.lanes[r.lane]
				var sign_z=signf(lane.to_local(path[r.stop]).z)
				var side=Vector3(-.7,0,0) if r.lane==0 else Vector3(1,0,0)
				side.x+=((r.slot%4)-1.5)*.83
				side.z=sign_z*(3.65+int(r.slot/4)*.87)
				if r.lane==1 and sign_z<0:
					r.queue=Vector3(8.46+(r.slot%4)*.71,0,-6.2-int(r.slot/4)*.81)
				else:
					r.queue=lane.to_global(side)
				if r.lane==0 and sign_z>0:
					side.x-=.46
					side.z-=.66
					r.queue=lane.to_global(side)
			var direction=r.queue-before
			if direction.length()>.06:
				r.angle=atan2(direction.x,direction.z)
			actor.position=before.move_toward(r.queue,dt*2.7)
			r.task="Esperando o trem passar"
		elif r.road and r.waiting:
			actor.position=before.move_toward(path[r.stop],dt*r.speed)
			if actor.position.distance_to(path[r.stop])<.01:
				r.waiting=false
				r.dwell=0
			else:
				r.angle=atan2(path[r.stop].x-before.x,path[r.stop].z-before.z)
		elif r.dwell>0:
			r.dwell-=dt
		else:
			var dest=path[r.stop+r.dir]
			var dir=dest-before
			var h=3.22 if at_village and r.stop+r.dir in [1,2] and r.stop in [1,2] and stage in ["travel","approach","arrival","bypass"] else r.speed
			actor.position=before.move_toward(dest,h*dt)
			r.angle=atan2(dir.x,dir.z)
			if dir.length()<h*dt+.001:
				r.stop+=r.dir
				if r.stop in [0,3]:
					r.dir*=-1
					r.dwell=1.1+fmod(r.speed*6,3)
					r.task=("Em casa" if r.stop==0 else ("Brincando no cais" if r.pet else "No trabalho"))
				else:
					r.dwell=0
					if on_rail or (at_village and r.stop-r.dir in [1,2]):
						crossing_count+=1
					if gathering:
						r.dwell=2.7
						r.visits+=1
						r.task=EVENTS[active]
			else:
				r.task="Atravessando a linha" if on_rail or (at_village and r.stop in [1,2] and r.stop+r.dir in [1,2]) else ("A caminho do evento" if gathering else "Voltando para casa" if r.dir<0 else "Passeando" if r.pet else "A caminho do trabalho")
		var distance=Vector2(actor.position.x-before.x,actor.position.z-before.z).length()
		r.distance+=distance
		if r.road or at_village:
			var side=path[1].lerp(path[2],.5)
			var h=.166 if actor.position.distance_to(side)<1.36 else .045
			actor.position.y=h
		var screen=cam.unproject_position(actor.position)
		if screen.x < -90 or screen.x>1690 or screen.y< -50 or screen.y>1030:
			continue
		if r.pet:
			actor.animate(dt,distance/maxf(dt,.0001),r.angle)
		else:
			actor.pose(dt,clock+r.speed,r.distance,r.angle,0)
