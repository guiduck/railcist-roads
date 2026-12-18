extends "res://game/promenade.gd"
const Town=preload("res://game/town_book.gd")
const District=preload("res://game/night_district.gd")
var hub=""
var stops=[]
var talking=false
var words=""
var letters=0.0
var crossing=false
var square
var last_place=""
var delay=0.0

func open_city(b):
	hub=b.destination(b.legs()-1)
	stops=[]
	for i in range(b.legs()+1):
		stops.append(b.STOPS[b.station(i)])
	load_city(hub)

func load_city(city):
	if is_instance_valid(district):
		district.hide()
		district.queue_free()
	town=Town.new()
	town.setup(city)
	district=District.new()
	add_child(district)
	district.build_town(town)
	away=city!=hub
	inside=-1
	streets=false
	talking=false
	listener=-1
	destination=-1
	arrival=-1
	path.clear()
	obstacles=[BLOCKS[1]] if away else GARDENS+BLOCKS

func avenue():
	var p=floor_point()
	if inside>=0:
		return town.places[inside][0]
	if p.y< -10:
		return town.row[1]
	if absf(p.x)>15:
		return town.theme[1 if p.x<0 else 2]
	return town.theme[0]

func travel(g,index):
	if index<0 or index>=stops.size():
		return
	var city=stops[index]
	if city!=town.city:
		load_city(city)
		change_locals()
		hero.position=Vector3(-5,.024,-13.4)
		square.hide()
		facing=PI
		delay=2.8
		last_place="Bonde noturno    •    "+city
		camera(g)
		g.lens.update(2,Vector3.ZERO)
	streets=false

func key_for(i):
	return town.city+"/"+str(i)

func enter(g,i):
	inside=i
	district.halls[i].reveal(true)
	var d=town.doors[i]
	obstacles=[Rect2(d.x+2.04,d.y-4.48,2.24,2.12)]
	crossing=true
	walk_to(d+Vector2(0,-2.01),-1)
	camera(g)

func leave(g):
	if inside<0:
		return
	talking=false
	crossing=true
	path=navigate(floor_point(),town.doors[inside]+Vector2(0,-.6))
	path.append(town.doors[inside]+Vector2(0,1.48))
	destination=16

func back_out(g):
	var k=inside
	district.halls[k].reveal(false)
	inside=-1
	hero.position=Vector3(town.doors[k].x,.024,town.doors[k].y+1.48)
	obstacles=[BLOCKS[1]] if away else GARDENS+BLOCKS
	crossing=false
	talking=false
	arrival=-1
	destination=-1
	path.clear()
	camera(g)

func talk_to(b,examining):
	var key=key_for(inside)
	var place=town.places[inside]
	var first=not b.album.has(key)
	if first:
		b.album[key]={"name":town.owners[inside],"place":place[0],"city":town.city,"kind":town.row[2][inside],"met":b.date()}
	var old=b.album[key]
	if old.has("date"):
		words=Town.REUNIONS[old.kind]
	elif examining or first:
		words=place[4]
	else:
		words="Olha quem voltou! "+town.row[4]
	talking=true
	letters=0

func make_gift(b):
	var key=key_for(inside)
	if not talking or not b.album.has(key) or b.album[key].has("date") or b.gift_today():
		return
	b.album[key].date=b.date()
	words="Pronto! Vou embrulhar bem pra não molhar na volta. Quando passar aqui outra vez, me conta o que acharam."
	letters=0

func tour_tick(g,dt):
	delay=maxf(0,delay-dt)
	letters+=dt*39
	district.animate(dt,g.market.clock)
	square.visible=not away and hero.position.z> -7.2
	if not walking() and crossing and arrival<0:
		crossing=false
	if arrival in [10,11,12]:
		var i=arrival-10
		arrival=-1
		enter(g,i)
	elif arrival in [14,15]:
		var examining=arrival==15
		arrival=-1
		facing=PI
		talk_to(g.book,examining)
	elif arrival==16:
		back_out(g)
	elif arrival==17:
		arrival=-1
		facing=0
	elif arrival==18:
		arrival=-1
		facing=PI

func tour_action(g,action):
	if action=="streets" and inside<0 and g.market.shop<0:
		streets=not streets
		return true
	if streets:
		if action.begins_with("tram"):
			travel(g,int(action.right(1)))
			return true
		if not action.begins_with("visit_hall") and action not in ["west","east","plaza","shops"]:
			return true
		streets=false
		if action=="shops":
			return true
	if g.market.shop>=0:
		return false
	if inside>=0:
		if crossing:
			return true
		if action=="gift":
			make_gift(g.book)
		elif action in ["talk","skip_line","shops","end_visit"] and talking:
			if action=="talk" and letters<words.length():
				letters=words.length()
			else:
				talking=false
		elif action in ["shops","leave_hall"]:
			leave(g)
		elif action in ["talk","host","inspect_item"] and not talking:
			var exhibit=action=="inspect_item"
			walk_to(town.doors[inside]+(Vector2(1.64,-3.36) if exhibit else Vector2(-.87,-4.54)),15 if exhibit else 14)
		return true
	if action.begins_with("visit_hall"):
		var i=int(action.right(1))
		listener=-1
		walk_to(town.doors[i]+Vector2(0,1.46),10+i)
		return true
	if action in ["west","east","plaza"]:
		listener=-1
		if away and action=="plaza":
			travel(g,stops.find(hub))
		if action=="plaza":
			walk_to(Vector2(0,4.2),17)
		else:
			walk_to(Vector2(-18.4 if action=="west" else 18.4,-17.58),18)
		return true
	if away and (action.begins_with("shop") and action!="shops" or action.begins_with("walk") or action=="head_home" or action=="go_room"):
		travel(g,stops.find(hub))
	return false

func tour_map(u,b):
	u.draw_rect(Rect2(0,0,1600,900),Color("031018aa"))
	u.box(140,132,1320,636,u.INK,u.COPPER,10)
	u.txt(186,189,town.city+"   /   "+town.row[1],29,u.BONE,u.title)
	u.btn("streets",1190,157,222,47,"Fechar    Tab",0,18,"back")
	u.txt(187,232,"BONDE NOTURNO    •    PARADAS DA LINHA    /    GRATUITO",16,u.AQUA)
	var w=1230.0/stops.size()
	for i in range(stops.size()):
		u.btn("tram"+str(i),186+w*i,250,w-10,53,stops[i]+("   •   Quarto" if stops[i]==hub else ""),1 if stops[i]==town.city else 0,19,"assume")
	for s in [-1,1]:
		var x=800+420*s
		u.line(x,426,x,571,Color("55706e"),8)
		u.btn("west" if s<0 else "east",x-159,491,318,49,town.theme[1 if s<0 else 2],0,17,"advance")
	u.line(380,426,1220,426,Color("55706e"),8)
	u.line(380,571,1220,571,Color("55706e"),8)
	for i in range(3):
		var x=380+i*420
		var known=b.album.has(key_for(i))
		u.btn("visit_hall"+str(i),x-192,346,384,63,town.places[i][0],5 if known else 1,21,"check" if known else "dispatch")
		u.line(x,409,x,436,u.GOLD,3)
		u.center(x,461,town.owners[i] if known else "Conhecer morador",17,u.AQUA if known else u.GRAY)
	u.btn("plaza",605,543,390,58,"Voltar a "+hub if away else town.theme[0],2,19,"back")
	u.line(187,638,1413,638,Color("43565b"))
	var gift=b.gift_today()
	u.txt(190,682,("1 lugar conhecido    •    " if b.album.size()==1 else "%d lugares conhecidos    •    "%b.album.size())+("Lembrança de "+gift.city+"    /    "+Town.PLACES[gift.kind][3] if gift else "Escolha uma lembrança para Lia nesta noite."),20,u.BONE)
	u.txt(190,725,"Escolha um lugar para caminhar até lá. O bonde conecta as cidades do plantão.",18,u.GRAY)

func hall_ui(u,b):
	var place=town.places[inside]
	var owner=town.owners[inside]
	if not talking:
		if not crossing:
			var p=project(u,town.doors[inside]+Vector2(-.4,-6.92),2.24)
			u.btn("host",p.x-105,p.y-33,210,41,owner,1,19,"person")
			u.targets.append([Rect2(p.x-45,p.y+7,90,140),"host"])
			var q=project(u,town.doors[inside]+Vector2(3.16,-3.38),1.4)
			u.btn("inspect_item",q.x-126,q.y+35,252,46,"Examinar",0,18,"center_view")
			u.targets.append([Rect2(q.x-76,q.y-94,152,130),"inspect_item"])
		u.box(180,782,1240,89)
		u.txt(212,836,"Ande pela loja ou clique em "+owner+" para conversar.",20,u.BONE)
		u.btn("leave_hall",1095,799,292,56,"Sair da loja    Esc",1,18,"back")
		return
	u.box(125,609,1350,254,u.INK,u.COPPER)
	u.txt(165,662,owner+"    /    "+place[0],29,u.BONE,u.title)
	u.paragraph(166,704,918,words.left(int(letters)),21)
	var gift=b.gift_today()
	if b.album[key_for(inside)].has("date"):
		u.txt(166,819,"Para Lia    •    "+place[3]+"    /    "+b.album[key_for(inside)].date,19,u.AQUA)
	elif gift:
		u.txt(166,819,"Hoje você já escolheu "+Town.PLACES[gift.kind][3]+".",18,u.AQUA)
	elif letters>=words.length():
		u.btn("gift",165,777,477,58,place[2],5,19,"heart")
		u.txt(671,813,"Uma lembrança por noite",16,u.GRAY)
	u.btn("talk",1112,767,320,64,"Mostrar fala    ↵" if letters<words.length() else "Voltar à loja    ↵",2,18,"back")

func street_signs(u,b):
	for i in range(3):
		var p=project(u,town.doors[i],2.78)
		if p.x<53 or p.x>1547 or p.y< -120 or p.y>600 or hero.position.z> -7:
			continue
		var x=clampf(p.x,142,1458)
		var y=clampf(p.y,60,540)
		u.targets.append([Rect2(p.x-233,p.y-103,466,230).intersection(Rect2(0,122,1600,557)),"visit_hall"+str(i)])
		u.btn("visit_hall"+str(i),x-125,y+81,250,49,town.places[i][0],5 if b.album.has(key_for(i)) else 1,18,"dispatch")
	if hero.position.z> -9 and not away:
		u.btn("west",30,462,224,46,"‹   "+town.theme[1],0,16)
		u.btn("east",1346,462,224,46,town.theme[2]+"   ›",0,16)
	else:
		u.btn("plaza",665,698,270,48,"Voltar a "+hub if away else "Praça da estação",0,17,"back")
	if delay>0:
		u.box(533,131,534,48,u.INK,u.AQUA)
		u.center(800,163,last_place,18,u.AQUA)
