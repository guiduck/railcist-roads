extends Node3D
# Os encontros são sorteados uma vez por serviço. Consultar outra parada
# não consome o sorteio da chave nem altera os ocupantes do dilema.
const Pet=preload("res://game/pet.gd")
const Cow=preload("res://game/cow.gd")
const Walker=preload("res://game/walker.gd")
const Blocks=preload("res://game/blocks.gd")
const Market=preload("res://game/neighbors.gd")
const NAMES=["Banca de frutas","Mimosa","Pingo","Lua"]
const STORIES=["A feirante recolhe a banca ao ouvir a sirene.","A vaca do sítio vem buscar cascas de fruta.","O cão segue a feirante desde o mercado.","A gata volta à plataforma antes do trem."]
var actors=[]
var lanes=[]
var anchors=[]
var vendor
var stalls=[]
var events={}
var clock=0.0
var rng=RandomNumberGenerator.new()
var direction=1
var retreat=[]
var offsets=[]
var merchant=0

func setup(w):
	rng.randomize()
	var booth=Node3D.new()
	add_child(booth)
	for i in range(2):
		var cart=Blocks.new()
		booth.add_child(cart)
		Market.build_cart(cart,i)
		cart.scale*=1.16
		cart.position.y=-.105
		stalls.append(cart)
	vendor=Walker.new()
	booth.add_child(vendor)
	vendor.build(1,1,false,"none",7,49,"","feira")
	vendor.position=Vector3(1.45,0,.14)
	vendor.start_angle=-.76
	w.pool(booth,Vector3(0,.025,0),3.3,2.6,"080425c9")
	w.pool(booth,Vector3(0,.019,.47),3.9,4.2,"ff9e4140",true)
	actors.append(booth)
	for animal in [Cow.new(),Pet.new(),Pet.new()]:
		add_child(animal)
		if animal is Cow:
			animal.build()
			w.pool(animal,Vector3(0,.019,0),1.82,3.4,"100a18c4")
		else:
			animal.build(0 if actors.size()==2 else 3)
			animal.scale*=1.24
			w.pool(animal,Vector3(0,.023,0),.85,1.4,"100a18d1")
		actors.append(animal)

func visit(w,b):
	var id=b.shift*3+b.day
	if not events.has(id):
		events[id]=[id==0 or rng.randf()<.72,id==0 or rng.randf()<.48,id==0 or rng.randf()<.76,id==0 or rng.randf()<.64,rng.randf_range(0,TAU)]
		if not events[id][2] and not events[id][3]:
			events[id][rng.randi_range(2,3)]=true
	var event=events[id]
	clock=event[4]
	direction=b.direction()
	merchant=id%2
	stalls[0].visible=merchant==0
	stalls[1].visible=merchant==1
	vendor.position.x=-direction*1.44
	vendor.start_angle=direction*.91
	# A faixa externa fica reservada à banca. O gado sai para o
	# canteiro entre os dois ramais, longe da cancela e dos postes.
	lanes=[1,0,1,1]
	var path=w.approach
	anchors=[]
	retreat=[0.0,0.0,0.0,0.0]
	offsets=[0.0,0.0,0.0,0.0]
	for i in range(4):
		var k=lanes[i]
		var dist=path.crossings[k]+direction*[4.42,6.04,-3.78,-6.24][i]
		anchors.append(path.paths[k].sample_baked(dist))
		actors[i].visible=event[i]
		actors[i].rotation.y=0 if i==0 else -direction*1.31
	tick(0,"brief",b)

func tick(dt,state,b):
	clock+=dt
	for i in range(actors.size()):
		var node=actors[i]
		if not node.visible:
			continue
		var leave=state in ["switch","red","cross","arrival","ticket"] or b.shield(lanes[i])
		retreat[i]=move_toward(retreat[i],float(leave),dt*[.72,.69,1.25,1.17][i])
		var f=smoothstep(0,1,retreat[i])
		var phase=clock*[.4,.69,1.57,1.28][i]+i
		var drift=[0.0,.29,1.48,1.22][i]*sin(phase)
		var z=lerpf(drift,[3.47,3.83,3.18,3.02][i],f)
		var dx=[0.0,.32,.16,.23][i]*cos(phase)*(1-f)
		var speed=0.0 if dt==0 else absf(z-offsets[i])/dt
		offsets[i]=z
		node.position=anchors[i]+Vector3(dx,lerpf(.159,.05,smoothstep(1.26,2.43,absf(z))),z)
		if i==0:
			vendor.pose(dt,clock,z,0,0)
			vendor.arms[0 if direction<0 else 1].rotation.x=-1.1
		else:
			var angle=0.0 if leave else -direction*1.27+.22*sin(clock) if i==1 else atan2(.25*direction,cos(phase))
			node.animate(dt,minf(2.45,speed),angle)

func label(i):
	return "Banca de pães" if i==0 and merchant else NAMES[i]

func activity(i):
	if retreat[i]>.95:
		return "Fora da via. O caminho está livre aqui."
	return "A vaca da fazenda espera um pedaço de pão." if i==1 and merchant else STORIES[i]
