extends Node3D
const Model=preload("res://game/cartography.gd")
const Plan=preload("res://game/rail_plan.gd")
var terrain
var previous=""
var selected=0
var plan
var drag=-1
var anchor=null
var brush=false
var last_x=0.0
var hover=""

func open(g,atlas):
	if terrain:
		terrain.hide()
		terrain.queue_free()
	terrain=Model.new()
	add_child(terrain)
	drag=-1
	hover=""
	if atlas:
		selected=min(g.book.region+int(g.book.complete),g.book.REGIONS.size()-1)
		terrain.globe(g.book)
	else:
		plan=g.design.rail_plan
		terrain.district(g.book,plan)
	g.lens.frame(Vector3(0,0,39),690)
	g.lens.turn=-.365
	g.lens.update(3,Vector3.ZERO)

func screen(u,p):
	return u.game.world.screen(Vector3(p.x,0,p.y))

func local_point(g,p):
	var v=g.lens.surface(p)
	return Vector2(v.x,v.z)

func hit_pin(p):
	for j in range(plan.first,3):
		for v in plan.knots[j]:
			if p.distance_to(v)<17:
				return v
	return null

func input(g,e):
	if e is InputEventMouseMotion:
		if drag<0:
			return false
		var p=local_point(g,e.position)
		if brush:
			var j=plan.segment(p.x)
			if plan.connected(j) and absf(p.x-last_x)>22 and absf(p.x-plan.clamp_point(p,j).x)<9:
				plan.put(p,j)
				last_x=p.x
		else:
			plan.knots[drag].erase(anchor)
			anchor=plan.clamp_point(p,drag)
			if anchor.distance_to(plan.village(drag))<17:
				anchor=plan.village(drag)
			plan.put(anchor,drag)
		plan.recalculate()
		return true
	if not e is InputEventMouseButton:
		return false
	if not e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT and drag>=0:
			drag=-1
			return true
		return false
	if e.position.y<124 or e.position.y>677:
		return false
	var p=local_point(g,e.position)
	var j=plan.segment(p.x)
	var pin=hit_pin(p)
	var hit=g.ui.at(e.position)
	if hit!="" and (pin==null or (hit.begins_with("village") and e.button_index==MOUSE_BUTTON_LEFT and p.y>plan.village(j).y+3)):
		return false
	if e.button_index==MOUSE_BUTTON_RIGHT:
		if pin!=null:
			plan.remember()
			plan.knots[j].erase(pin)
			plan.recalculate()
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT:
		return false
	if not plan.connected(j):
		g.warn("Escolha uma cidade para ligar este trecho.")
		return true
	if pin==null and absf(plan.clamp_point(p,j).x-p.x)>30:
		g.warn("Acesso da estação reservado ao desvio. Trace entre as cidades.")
		return true
	g.warning=0
	g.audio.key.play()
	plan.remember()
	drag=j
	anchor=pin
	brush=pin==null
	last_x=p.x
	if brush:
		plan.put(p,j)
		plan.recalculate()
	return true

func handle(g,id):
	if id=="atlas":
		previous=g.state
		g.change("atlas")
	elif id=="atlas_back":
		g.change(previous)
	elif id.begins_with("phase"):
		selected=int(id.right(1))
	elif id=="launch":
		if g.book.complete and selected==g.book.region+1:
			g.change("final")
			g.duty_input("transfer")
		elif not g.book.complete and selected==g.book.region:
			g.change(previous)
			if previous=="morning":
				g.duty_input("work")
	elif id=="undo":
		plan.undo()
	elif id=="signals":
		plan.remember()
		plan.signals=not plan.signals
		plan.recalculate()
	elif id in ["auto","economy","local","clear"]:
		plan.preset(id)
	elif id.begins_with("town"):
		var i=int(id[4])
		var choice=int(id[5])
		if plan.choices[i]!=choice:
			plan.remember()
			plan.choices[i]=choice
			plan.recalculate()
	elif id.begins_with("village"):
		var j=int(id.right(1))
		plan.remember()
		if plan.served[j]:
			plan.knots[j]=plan.knots[j].filter(func(p):return absf(p.x-plan.village(j).x)>38)
			if plan.spine(j).get_closest_point(Vector3(plan.village(j).x,0,plan.village(j).y)).distance_to(Vector3(plan.village(j).x,0,plan.village(j).y))<19:
				plan.put(plan.village(j)+Vector2.DOWN*(48 if plan.village(j).y<0 else -48),j)
		else:
			plan.put(plan.village(j),j)
		plan.recalculate()
	else:
		return false
	if g.state=="project":
		g.warning=0
		g.design.signals=plan.signals
		g.design.length=plan.length
	g.ui.targets.clear()
	return true

func atlas_ui(u,b):
	var launch=b.region+int(b.complete)
	u.box(32,25,560,88)
	u.txt(60,60,"COOPERATIVA    /    MAR 1997   —   FEV 1998",16,u.GOLD)
	u.txt(60,95,"Mapa de transferências",29,u.BONE,u.title)
	u.btn("atlas_back",1294,31,210,53,"Voltar    Esc",0,18,"back")
	u.btn("pause",1514,31,53,53,"Ⅱ")
	for i in range(3):
		var p=screen(u,Vector2((i-1)*400,22))
		u.box(p.x-105,p.y-18,210,37,Color("09181fdc"),Color("776246"),4)
		u.center(p.x,p.y+7,b.NATIONS[i].to_upper(),19,u.GOLD)
	for i in range(b.REGIONS.size()):
		var p=screen(u,Model.ATLAS[i])
		var done=i<launch
		var col=u.GOLD if i==launch else u.AQUA if done else u.GRAY
		var hot=u.mouse.distance_to(p)<69
		if i==selected or hot:
			u.draw_arc(p,66+sin(u.timer*3)*2,0,TAU,60,col,3,true)
		u.targets.append([Rect2(p.x-78,p.y-72,156,130),"phase"+str(i)])
		var y=p.y+53
		u.btn("phase"+str(i),p.x-148,y,296,48,"%02d    "%(i+1)+b.REGIONS[i][0],1 if i==selected else 5 if done else 0,18,"check" if done else "dispatch" if i==launch else "")
		if i==launch:
			var tag=p+Vector2(0,-105) if i<3 else p+Vector2(-140,-34)
			u.box(tag.x-79,tag.y,158,32,u.DARK,u.GOLD,4)
			u.center(tag.x,tag.y+22,"PRÓXIMA" if b.complete else "EM SERVIÇO",16,u.GOLD)
	var zone=b.REGIONS[selected]
	u.box(34,705,1532,164)
	u.txt(64,743,"FASE %02d   /   %s    •    %s"%[selected+1,b.NATIONS[b.BIOMES[selected]].to_upper(),zone[1]],16,u.GOLD)
	u.txt(64,791,zone[0],31,u.BONE,u.title)
	var project=b.archive[selected].get("project",{}) if selected<b.archive.size() else b.project if selected==b.region else {}
	var path=zone[4][3]+"   →   "+zone[4][3-zone[5]]+"     •     %d paradas"%zone[5]
	if project.has("map"):
		var towns=project.map.towns.slice(3-zone[5])
		towns.reverse()
		path=" → ".join(towns)
	u.txt(64,834,path,17,u.AQUA,null,405)
	u.line(481,733,481,843)
	u.paragraph(516,757,565,b.MISSIONS[selected],21)
	var note=zone[2]+"   •   5 plantões"
	if selected>launch:
		note="Libera após a fase %02d    •    %d plantões"%[selected,b.DAYS_ON_DUTY]
	elif selected<launch:
		var trips=b.archive[selected].history if selected<b.archive.size() else b.history
		note="Concluída   •   %d trechos   /   %d mortes"%[trips.size(),b.dead(trips).size()]
	u.txt(516,830,note,18,u.GRAY)
	if selected==launch:
		u.btn("launch",1120,747,415,80,"Aceitar transferência    ↵" if b.complete else "Abrir linha    ↵",2,21,"assume")
	else:
		u.btn("phase"+str(launch) if launch<b.REGIONS.size() else "atlas_back",1120,752,415,68,"Ver fase %02d"%(launch+1) if launch<b.REGIONS.size() else "Voltar ao balanço",1,19,"scale")

func track(u,j):
	var c=plan.tracks[j]
	var pts=PackedVector2Array([screen(u,plan.center(j))])
	var n=ceili(c.get_baked_length()/5.0)
	for i in range(n+1):
		var p=c.sample_baked(c.get_baked_length()*i/n)
		pts.append(screen(u,Vector2(p.x,p.z)))
	pts.append(screen(u,plan.center(j+1)))
	u.draw_polyline(pts,Color("09151de8"),13,true)
	for i in range(2,pts.size()-1,2):
		var perp=(pts[i]-pts[i-1]).normalized().orthogonal()*7
		u.draw_line(pts[i]+perp,pts[i]-perp,Color("b57a41"),3,true)
	u.draw_polyline(pts,u.GOLD,6,true)
	u.draw_polyline(pts,Color("663b26"),2,true)
	for v in plan.knots[j]:
		var p=screen(u,v)
		u.draw_circle(p,10,u.DARK)
		u.draw_circle(p,8,u.BONE if u.mouse.distance_to(p)<17 else u.GOLD)
		u.draw_circle(p,4,u.DARK)

func badge(u,p,id,label,on,col,tip,width):
	var rect=Rect2(p.x-width*.5,p.y-18,width,36)
	var hot=rect.has_point(u.mouse) or u.mouse.distance_to(p+Vector2.UP*40)<36
	if id:
		u.targets.append([Rect2(rect.position-Vector2(0,51),rect.size+Vector2(0,51)),id])
		if hot:
			hover=tip
	u.box(rect.position.x,p.y-18,width,36,Color("49331c") if on else u.INK,u.BONE if hot else col,6)
	u.center(p.x,p.y+6,label,17,col if not hot else u.BONE)

func editor(u,b):
	hover=""
	var budget=b.cash+u.game.design.paid
	var pending=plan.choices.count(-1)
	var valid=not pending and plan.cost<=budget
	var next=-1
	var origin=b.station(0)
	for step in range(1,b.legs()):
		var i=b.station(step)
		if plan.choices[i]<0:
			next=i
			break
		origin=i
	u.box(26,24,470,87)
	u.txt(52,57,"ENGENHARIA    /    %s    •    %02d DE 06"%[b.NATIONS[b.biome()].to_upper(),b.region+1],16,u.GOLD)
	u.txt(52,92,"Escolha a próxima cidade" if pending else "Traçar ferrovia",29,u.BONE,u.title)
	u.btn("atlas",512,26,210,52,"Mapa mundial",0,17,"scale")
	u.btn("undo" if plan.history else "",735,26,176,52,"Desfazer   Z",0 if plan.history else 3,17,"back")
	u.btn("signals",925,26,304,52,"Sinais   •   $ 3.200   "+("Sim" if plan.signals else "Não"),5 if plan.signals else 0,17,"release")
	u.box(1243,24,254,86)
	u.txt(1263,57,"VERBA DA LINHA",15,u.GRAY)
	u.txt(1263,91,"$ "+u.money(budget),25,u.BONE)
	u.btn("pause",1511,27,60,54,"Ⅱ")
	for j in range(plan.first,3):
		if plan.connected(j):
			track(u,j)
		elif j==mini(origin,next):
			for opt in range(3):
				var a=screen(u,plan.center(origin))
				var dest=screen(u,plan.center(next,opt))
				u.draw_dashed_line(a,dest,Color("112324"),6,11,true)
				u.draw_dashed_line(a,dest,u.GOLD,3,11,true)
		var p=screen(u,plan.ridge(j))
		var w=110 if plan.cuts[j] else 70
		u.box(p.x-w*.5,p.y-67,w,26,Color("09181fe3"),Color("475964"),4)
		u.center(p.x,p.y-49,"Corte $ 420" if plan.cuts[j] else "Serra",15,u.RED if plan.cuts[j] else u.BONE)
		var v=screen(u,plan.village(j))
		badge(u,v+Vector2(0,30),"village"+str(j) if plan.connected(j) else "",plan.VILLAGES[plan.chapter][j]+"  +$4",plan.served[j],u.GOLD if plan.served[j] else u.AQUA,"Vila  •  $ 180 pela ligação. +$ 4 por passagem segura neste trecho.",146)
	for i in range(plan.first,4):
		var fixed=i==plan.first or i==3
		for k in ([1] if fixed else [0,1,2]):
			var point=plan.center(i,k)
			var p=screen(u,point)
			var active=plan.choices[i]==k
			var level=b.prosperity(plan.city(i,k))
			if i==next:
				u.draw_circle(p,18+sin(u.timer*3)*3,u.GOLD,false,3,true)
			if active:
				u.draw_circle(p,13,u.DARK)
				u.draw_circle(p,10,u.GOLD)
				u.draw_circle(p,5,u.DARK)
			var desc=["Expresso  •  Obra +$ 340. Serviço seguro +$ 5.","Estação central  •  Tarifa comum.","Linha rural  •  Obra −$ 200. Serviço seguro +$ 3."][k]
			var label=plan.city(i,k)+["  +$5","","  +$3"][k]
			badge(u,p+Vector2(0,32),"town%d%d"%[i,k] if not fixed else "",label,active,u.GOLD if active or i==next else u.BONE,desc+"   •   "+str(level)+" entregas no prazo",174)
			if fixed:
				u.box(p.x-69,p.y-94,138,30,u.INK,u.COPPER,4)
				u.center(p.x,p.y-73,"SAÍDA" if i==b.station(0) else "DESTINO",16,u.GOLD)
	var hint="Escolha as cidades e desenhe entre elas. Arraste os pontos ou apague com o botão direito."
	if pending:
		hint="Partindo de %s, escolha uma das cidades em dourado ou use um traçado inicial."%plan.city(origin)
	if drag>=0:
		hint="Solte para concluir o traçado. Z desfaz o último gesto."
	elif hover:
		hint=hover
	elif not valid and not pending:
		hint="Faltam $ "+u.money(plan.cost-budget)+". Encurte o traçado ou contorne as serras."
	elif not pending and u.mouse.y>134 and u.mouse.y<650:
		var a=local_point(u.game,u.mouse)
		var j=plan.segment(a.x)
		if absf(plan.clamp_point(a,j).x-a.x)<14:
			u.draw_circle(u.mouse,9,u.BONE,false,2,true)
	u.box(235,663,1130,41,u.INK,Color("475964"),5)
	u.txt(250,690,hint,17,u.AQUA if hover else u.BONE,null,1100,HORIZONTAL_ALIGNMENT_CENTER)
	u.box(26,716,1548,159)
	u.txt(52,750,"TRAÇADO INICIAL",15,u.GRAY)
	for i in range(3):
		u.btn(["auto","economy","local"][i],51+i*142,770,133,62,["Direto","Contorno","Vilas"][i],0,17)
	u.line(483,738,483,854)
	u.txt(509,750,"TRECHO     /     TEMPO EXTRA     /     ADICIONAL SEM VÍTIMAS",15,u.GOLD)
	for i in range(b.legs()):
		var j=mini(b.station(i),b.station(i+1))
		var y=782+i*30
		u.txt(509,y,plan.city(b.station(i))+" → "+plan.city(b.station(i+1)),17,u.BONE)
		if not plan.connected(j):
			u.txt(749,y,"Escolha a estação",16,u.GRAY)
			continue
		u.txt(749,y,"+%d min"%plan.minutes[j],17,u.RED if plan.minutes[j] else u.GRAY)
		u.txt(851,y,"+$ %d"%plan.premiums[j],17,u.AQUA if plan.premiums[j] else u.GRAY)
	u.line(955,738,955,854)
	u.txt(983,750,"%d m    •    %d cortes"%[plan.length,plan.cuts.count(true)],16,u.GRAY)
	u.txt(983,792,"$ "+u.money(plan.cost),26,u.BONE if plan.cost<=budget else u.RED)
	u.txt(983,832,("Sobra  $ " if plan.cost<=budget else "Faltam  $ ")+u.money(absi(budget-plan.cost)),18,u.AQUA if plan.cost<=budget else u.RED)
	u.btn("buy" if valid else "",1201,748,343,68,"Construir linha    ↵" if valid else "Faltam 2 cidades" if pending==2 else "Falta 1 cidade" if pending else "Acima da verba",2 if valid else 3,20,"work")
	u.center(1373,848,"Sinal protegido" if plan.signals else "Sem sinais   •   20% de falha",16,u.AQUA if plan.signals else u.RED)
