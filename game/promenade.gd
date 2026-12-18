extends Node3D
# Pontos em X/Z locais. A calçada termina na guia, antes dos trilhos.
const DESKS=[-3.74,3.74,-11.22,11.22]
const GARDENS=[Rect2(-2.06,5.14,4.12,4.12),Rect2(-10.16,5.93,3.12,3.14),Rect2(7.04,5.93,3.12,3.14)]
const BLOCKS=[
	Rect2(-15.65,-11.46,31.3,13.25), Rect2(-2.68,-19.08,5.36,5.51),
	Rect2(-26.97,-6.54,3.63,4.7),Rect2(23.34,-6.54,3.63,4.7),
	Rect2(-27.9,-8.18,1.9,14.2),Rect2(26,-8.18,1.9,14.2)
]
var obstacles=[]
var town
var district
var inside=-1
var away=false
var streets=false
const Person=preload("res://game/walker.gd")
const Pet=preload("res://game/pet.gd")
const LOCALS=[
	["feira","florista","cozinha","entrega","artista","turista","feira","musica"],
	["livros","estudante","artista","foto","marujo","feira","entrega","estudante"],
	["fabrica","musica","mecanica","ferrovia","punk","obra","fabrica","entrega"],
	["turista","livros","foto","ferrovia","cozinha","estudante","artista","turista"],
	["estudante","executivo","foto","livros","musica","entrega","estudante","artista"],
	["pesca","marujo","doca","entrega","pesca","marujo","turista","doca"]
]
const Blocks=preload("res://game/blocks.gd")
var hero
var path=PackedVector2Array()
var destination=-1
var stride_distance=0.0
var facing=PI
var neighbours=[]
var packages=[]
var arrival=-1
var clocks=[]
var listener=-1
var greeting=0.0
const CHAT=[
	"Você é do T17? Eu reconheço o apito de longe.",
	"Meu livro molhou. Agora tem uma onda em cada página.",
	"Se olhar na água, dá pra ver o letreiro de cabeça pra baixo.",
	"Zeca ficou na guarita. Aposto que ele esqueceu de jantar.",
	"A dona da cantina sabe o nome de todo mundo.",
	"Dia de chuva eu vendo mais guarda-chuva do que fruta.",
	"Quer um gole? Cuidado que o copo esquenta.",
	"O cão encosta o focinho na sua mão e abana o rabo.",
	"A gata se espreguiça e roça na barra da sua calça."
]

func build_walk(b):
	neighbours.clear()
	clocks.clear()
	packages.clear()
	stride_distance=0
	facing=PI
	hero=Person.new()
	add_child(hero)
	hero.build(0,0,false,"none",8,35,"","ferrovia")
	hero.position=Vector3(-3,.024,9.96)
	hero.start_angle=PI
	hero.rotation.y=PI
	for i in range(2):
		var bag=Blocks.new()
		hero.chest.add_child(bag)
		bag.position=Vector3(.41,.11,.11)
		bag.box(0,0,0,.34,.29,.33,"b44924" if not i else "f0ebd1")
		bag.box(0,.16,0,.36,.04,.35,"e7af53" if not i else "238470")
		bag.box(0,0,.17,.27,.034,.02,"f4e7cd" if not i else "278074")
		if i:
			bag.box(0,0,.17,.034,.19,.02,"278074")
		bag.finish()
		bag.hide()
		packages.append(bag)
	for i in range(23):
		var actor=local_actor(i)
		neighbours.append(actor)
		clocks.append(0.0)
	contact_shadow(hero)

func contact_shadow(actor):
	var shadow=Blocks.new()
	actor.add_child(shadow)
	shadow.box(0,-.01,0,.5,.012,.36,"202435")
	shadow.finish()

func local_actor(i):
	var actor:Variant=Pet.new() if i in [7,8] else Person.new()
	add_child(actor)
	if i in [7,8]:
		actor.build(i-7)
	else:
		var look=LOCALS[town.style][i%8]
		var item="umbrella" if i%5==0 else "books" if look in ["livros","estudante"] else "tea" if look=="cozinha" else "none"
		var variant=2+i+posmod(town.city.hash(),29)
		actor.build(i%3,i%3,false,item,variant,24+variant%8*6,"",look)
	contact_shadow(actor)
	return actor

func change_locals():
	for i in range(9,17):
		neighbours[i].hide()
		neighbours[i].queue_free()
		neighbours[i]=local_actor(i)

func neighbour_point(i):
	var spot=neighbours[i].position
	return Vector2(spot.x,spot.z)

func meet(i):
	listener=i
	greeting=0
	var spot=neighbour_point(i)
	var side=1 if spot.x<floor_point().x else -1
	walk_to(spot+Vector2(side*.97,.12),-1)

func passers(u):
	for i in range(neighbours.size()):
		var p=neighbour_point(i)
		if not neighbours[i].visible or absf(p.x)>25.1 or p.y< -23.6:
			continue
		var at=project(u,p)
		if not Rect2(14,212,1572,553).has_point(at):
			continue
		var area=Rect2(at.x-22,at.y-(35 if i in [7,8] else 67),44,41 if i in [7,8] else 73)
		if i==listener:
			continue
		u.targets.append([area,"meet"+str(i)])
		if area.has_point(u.mouse):
			u.draw_arc(at,18,0,TAU,32,u.AQUA,2,true)
			u.symbol("heart" if i in [7,8] else "person",at.x,area.position.y-16,20,u.AQUA)
	if listener>=0 and greeting>0:
		var at=project(u,neighbour_point(listener))
		var x=clampf(at.x-230,18,1122)
		var y=at.y-160 if at.y>425 else at.y+16
		u.box(x,y,460,74,u.INK,u.AQUA,6)
		u.paragraph(x+16,y+28,430,street_line(listener).left(int((5.3-greeting)*42)),18)

func street_line(i):
	if i<CHAT.size():
		return CHAT[i]
	var talk=[
		town.row[4],"O bonde da noite passa nas cidades da sua escala.",
		"Se encontrar "+town.owners[0]+", diga que eu mandei um abraço.",
		"Minha janela dá para "+town.row[1]+". Vejo a rua inteira acordar.",
		"Está procurando a estação? É só contornar o quarteirão.",
		"Conheci "+town.owners[1]+" antes da guerra. Ainda guardo as cartas.",
		"A luz da esquina ficou acesa pra quem sai tarde.",
		"Leve uma lembrança pra casa. As lojas ainda estão abertas."
	]
	return talk[(i-9)%talk.size()]

func traffic(dt,time,at_counter):
	for i in range(neighbours.size()):
		var a=neighbours[i]
		var speed=.72+.11*(i%5)
		var dir=1 if i%2==0 else -1
		if i!=listener:
			clocks[i]+=dt
		var dist=clocks[i]*speed
		var angle=dir*PI/2
		if i<9:
			a.position=Vector3(dir*(fposmod(6.9*i+dist+3.9,49.0)-24.5),.021,[3.6,10.7,4.65,10.13,3.1,4.4,11.0,4.62,10.1][i])
		elif i<17:
			a.position=Vector3(dir*(fposmod(i*7.57+dist,54.0)-27),.021,[-20.3,-12.55,-21.85,-11.97][i%4])
		else:
			var walk=fposmod(i*6.23+dist,48.0)
			a.position=Vector3(dir*(18.13+i%3*1.64),.021,7.4-absf(walk-24))
			angle=0 if walk<24 else PI
		a.visible=inside<0 and (not away or i in range(9,17)) and (not at_counter or absf(a.position.x-hero.position.x)>3 or a.position.z>5)
		if i==listener:
			var look=floor_point()-neighbour_point(i)
			angle=atan2(look.x,look.y)
			speed=0
		if i in [7,8]:
			a.animate(dt,speed,angle)
		else:
			a.start_angle=angle
			a.pose(dt,time,dist,angle,0)

func floor_point():
	return Vector2(hero.position.x,hero.position.z)

func clear_segment(a,b):
	for r in obstacles:
		var p=r.position
		var q=r.end
		var edges=[p,Vector2(p.x,q.y),q,Vector2(q.x,p.y)]
		for n in range(4):
			if Geometry2D.segment_intersects_segment(a,b,edges[n],edges[(n+1)%4])!=null:
				return false
	return true

func navigate(a,target):
	var dest=target.clamp(Vector2(-25.38,-23.65),Vector2(25.38,-11.58 if away else 11.11))
	if inside>=0:
		var door=town.doors[inside]
		dest=target.clamp(door+Vector2(-3.91,-4.61),door+Vector2(3.91,-.36))
	for r in obstacles:
		if r.grow(.01).has_point(dest):
			var bounds=r.grow(.08)
			var edges=[Vector2(bounds.position.x,dest.y),Vector2(bounds.end.x,dest.y),Vector2(dest.x,bounds.position.y),Vector2(dest.x,bounds.end.y)]
			var closest=edges[0]
			for edge in edges:
				if edge.distance_to(dest)<closest.distance_to(dest):
					closest=edge
			dest=closest
	if clear_segment(a,dest):
		return PackedVector2Array([dest])
	var graph=AStar2D.new()
	var points=[a,dest]
	for r in obstacles:
		var p=r.grow(.1).position
		var q=r.grow(.1).end
		points.append_array([p,Vector2(q.x,p.y),q,Vector2(p.x,q.y)])
	for i in range(points.size()):
		graph.add_point(i,points[i])
		for j in range(i):
			if clear_segment(points[i],points[j]):
				graph.connect_points(i,j)
	return graph.get_point_path(0,1).slice(1)

func walking():
	return not path.is_empty()

func walk_here(g,pixel):
	if streets or pixel.y<124 or pixel.y>790:
		return
	var hit=to_local(g.lens.surface(pixel))
	listener=-1
	walk_to(Vector2(hit.x,hit.z),-1)

func walk_to(point,where):
	path=navigate(floor_point(),point)
	destination=where

func walk_desk(k):
	listener=-1
	walk_to(Vector2(DESKS[k]-.76,1.94),k)

func march(dt):
	var budget=dt*(3.6 if inside>=0 else 6.35 if destination>=0 and (absf(hero.position.x)>13 or hero.position.z<1.8) else 4.3)
	var p=floor_point()
	while walking() and budget>0:
		var next=p.move_toward(path[0],budget)
		var step=next-p
		if step.length()>.0001:
			facing=atan2(step.x,step.y)
		stride_distance+=step.length()
		budget-=step.length()
		p=next
		if not p.is_equal_approx(path[0]):
			break
		path.remove_at(0)
	hero.position=Vector3(p.x,.024,p.y)
	if not walking() and listener>=0:
		var toward=neighbour_point(listener)-p
		facing=atan2(toward.x,toward.y)
		greeting=5.3 if greeting==0 else maxf(0,greeting-dt)
		if not greeting:
			listener=-1
	hero.start_angle=facing
	if not walking() and destination>=0:
		arrival=destination
		destination=-1

func camera(g):
	g.lens.plaza=true
	if inside>=0:
		var door=town.doors[inside]
		g.lens.frame(position+Vector3(door.x,0,door.y-5.7),9.65)
		return
	var p=floor_point()
	var x=lerpf(p.x*.29,p.x,maxf(smoothstep(5,16,absf(p.x)),1-smoothstep(-10,1,p.y)))
	var lead=lerpf(3.2,6.3,1.0-smoothstep(-17,-10,p.y))
	var z=lerpf(maxf(p.y-lead,-23.6),3.92,smoothstep(-6,2,p.y))
	g.lens.frame(position+Vector3(clampf(x,-22.6,22.6),0,z),18.7)

func project(u,p,y=0.0):
	return u.game.world.screen(to_global(Vector3(p.x,y,p.y)))

func guidance(u):
	var p=floor_point()
	var foot=project(u,p)
	u.draw_colored_polygon(PackedVector2Array([foot+Vector2(-9,-100),foot+Vector2(9,-100),foot+Vector2(0,-90)]),u.GOLD)
	for goal in path:
		var count=ceili(p.distance_to(goal)/.53)
		for i in range(1,count):
			var dot=project(u,p.lerp(goal,float(i)/count))
			if dot.y>130 and dot.y<780:
				u.draw_circle(dot,2.5,Color("e9c480bc"))
		p=goal
	if walking():
		var at=project(u,p)
		u.draw_arc(at,12+2*sin(u.timer*7),0,TAU,28,u.GOLD,2.2,true)
		u.draw_circle(at,4,u.GOLD)
