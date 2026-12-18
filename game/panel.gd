extends Control

const Rail=preload("res://game/rail_style.gd")
const GOLD=Color("ffc467")
const BONE=Color("ffefd0")
const COPPER=Color("b78550")
const GRAY=Color("b2c2c0")
const DARK=Color("0a171c")
const RED=Color("ff8563")
const AQUA=Color("84dacf")
const SKY=Color("98cfff")
const LILAC=Color("cfb5ff")
const Icons=preload("res://game/hud_icons.gd")
const INK=Color("0b191df9")
const ICON=preload("res://assets/mark.svg")
var game
var lever=preload("res://game/lever.gd").new()
var duty_ui=preload("res://game/duty_ui.gd").new()
var b
var targets:=[]
var normal=SystemFont.new()
var bold=SystemFont.new()
var title=SystemFont.new()
const Props=preload("res://game/props.gd")
var mouse:=Vector2.ZERO
var fog=GradientTexture2D.new()
var halo=GradientTexture2D.new()
var styles={}
var timer:=0.0

func _ready():
	normal.font_names=PackedStringArray(["Segoe UI","Arial"])
	bold.font_names=PackedStringArray(["Bahnschrift","Arial"])
	bold.font_weight=640
	title.font_names=PackedStringArray(["Georgia","Cambria"])
	fog.gradient=Gradient.new()
	fog.gradient.colors=PackedColorArray([Color("020c16cd"),Color("020c1600")])
	fog.fill_to=Vector2(0,1)
	halo.gradient=Gradient.new()
	halo.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.29),Color(1,1,1,.045),Color.TRANSPARENT])
	halo.gradient.offsets=PackedFloat32Array([0,.23,.58,1])
	halo.fill=GradientTexture2D.FILL_RADIAL
	halo.fill_from=Vector2(.5,.5)
	halo.fill_to=Vector2(.5,1)
	halo.width=128
	halo.height=128

func at(p):
	for j in range(targets.size()-1,-1,-1):
		if targets[j][0].has_point(p):
			return targets[j][1]
	return ""

func money(n):
	return str(n) if n<1000 else "%d.%03d"%[int(n/1000.0),int(n)%1000]

func box(x,y,w,h,fill=INK,edge=COPPER,r=8):
	var key=[fill,edge,r]
	if not styles.has(key):
		var s=StyleBoxFlat.new()
		s.bg_color=fill
		s.border_color=edge
		s.set_border_width_all(1)
		s.set_corner_radius_all(r)
		s.shadow_color=Color(0,0,0,.4)
		s.shadow_size=5
		s.shadow_offset=Vector2(0,3)
		styles[key]=s
	draw_style_box(styles[key],Rect2(x,y,w,h))
	if fill==INK and edge==COPPER and w>=450 and h>=84:
		# Duas cantoneiras e rebites de latão nas chapas grandes.
		line(x+19,y+3,x+w-19,y+3,Color("705137"),1)
		for px in [x+11,x+w-11]:
			for py in [y+11,y+h-11]:
				draw_circle(Vector2(px,py),3,Color("583e2b"))
				draw_circle(Vector2(px,py-1),2,Color("efbd77"))

func txt(x,y,s,size=19,col=BONE,font= null,w=-1,align=0):
	draw_string(bold if font==null else font,Vector2(x,y),str(s),align,w,size,col)

func center(x,y,s,size=19,col=BONE,font=null):
	txt(x-350,y,s,size,col,font,700,HORIZONTAL_ALIGNMENT_CENTER)

func line(x,y,x1,y1,c=COPPER,width=1):
	draw_line(Vector2(x,y),Vector2(x1,y1),c,width,true)

func glow(p,r,c):
	draw_texture_rect(halo,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),false,c)

func symbol(key,x,y,size,color):
	Icons.paint(self,key,x,y,size,color)

func caption(id,x,y,w,h,s,sz,color,icon):
	if icon=="":
		icon={"actions":"advance","data":"compare","auto":"work","undo":"back","focus_region":"scale","edit":"work","feedback":"influence","directory":"person","focus_market":"center_view","manifest":"order","go":"assume","wait":"clock","leave":"pump","survey_next":"scale","settle":"order","stations":"assume","rail":"work","signals":"release","revise":"work","restart":"back"}.get(id,id)
	if s!="" and Icons.PATHS.has(icon):
		var length=bold.get_string_size(s,0,-1,sz).x
		var size=clampi(sz+2,17,24)
		if length+size+26<=w:
			var start=x+(w-length-size-10)*.5
			symbol(icon,start+size*.5,y+h*.5,size,color)
			txt(start+size+10,y+h*.5+sz*.34,s,sz,color)
			return
	txt(x,y+h*.5+sz*.34,s,sz,color,null,w,HORIZONTAL_ALIGNMENT_CENTER)

func btn(id,x,y,w,h,s,mode=0,sz=19,icon=""):
	var area=Rect2(x,y,w,h)
	var hot=area.has_point(mouse) and id!=""
	if id!="":
		targets.append([area,id])
	if hot and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		y+=2
		h-=2
	var auxiliary=id.begins_with("focus_") or id in ["order","scale","center_view","clean_view","pause","influence","phone","compare","mute","manager","revise","review","directory","skip","advance","manifest","edit"]
	if mode==0 and auxiliary:
		box(x,y,w,h,Color("19363c") if hot else Color("0c1e23ee"),AQUA if hot else Color("355057"),5)
		caption(id,x,y,w,h,s,sz,AQUA if hot else LILAC if id=="compare" else SKY if id=="advance" else GRAY,icon)
		return
	var fill=[Color("193339"),Color("453320"),Color("ffbe5a"),Color("0d1d22"),Color("562925"),Color("194844")][mode]
	var fg=[BONE,GOLD,DARK,Color("9bafb0"),RED,AQUA][mode]
	var stroke=[Color("617a77"),GOLD,Color("ffdf99"),Color("26383e"),Color("c86a50"),AQUA][mode]
	box(x,y,w,h,fill.lightened(.14) if hot else fill,GOLD if hot and mode!=4 else stroke,5)
	if mode==2:
		draw_rect(Rect2(x+2,y+3,w-4,h*.42),Color(1,.93,.73,.12))
		line(x+4,y+h-3,x+w-4,y+h-3,Color("ac7133"),3)
		line(x+4,y+2,x+w-4,y+2,Color("ffde94"),2)
	elif mode==1 or mode==5:
		line(x+6,y+5,x+6,y+h-5,fg,3)
	caption(id,x,y,w,h,s,sz,fg,icon)

func stages(x,y,width,steps,current):
	var space=width/steps.size()
	box(x,y,width,51,INK,Color("395055"),5)
	for i in range(steps.size()):
		var px=x+23+i*space
		var p=Vector2(px,y+26)
		var color=GOLD if current==i else AQUA if i<current else GRAY
		var end=px+space-19
		var label_end=px+27+bold.get_string_size(steps[i],0,-1,16).x
		if i<steps.size()-1 and label_end<end:
			line(label_end,p.y,end,p.y,AQUA if i<current else Color("486166"),2)
		draw_circle(p,12,color,i<=current,-1 if i<=current else 2,true)
		if i<current:
			symbol("check",px,p.y,16,DARK)
		else:
			center(px,y+31,str(i+1),15,DARK if i==current else GRAY)
		txt(px+20,y+32,steps[i],16,color)
		if current==i:
			draw_arc(p,16,0,TAU,32,GOLD,1.5,true)


func heading(name,desc):
	box(26,24,344,77)
	draw_texture_rect(ICON,Rect2(38,35,55,55),false)
	txt(108,57,name,26,BONE)
	txt(109,83,desc,16,GOLD)
	box(1091,24,351,61)
	txt(1111,61,"COOPERATIVA" if game.working else "DIA  "+b.DAYS[b.day]+"  /  30",18,GRAY)
	line(1252,39,1252,70)
	txt(1274,62,"$  "+money(b.cash),24,GOLD)
	btn("mute",1452,24,59,61,"",0)
	var col=GRAY if game.mute else GOLD
	for i in range(5):
		var h=[5,11,7,15,6][i]
		line(1469+i*6,54-h,1469+i*6,54+h,col,3)
	if game.mute:
		line(1466,70,1497,39,RED,3)
	btn("pause",1521,24,55,61,"",0)
	for i in [1543,1554]:
		line(i,44,i,65,BONE,5)

func marker(x,y,s,bright=false):
	var w=bold.get_string_size(s,0,-1,21).x+42
	line(x,y+31,x,y+53,Color("261711"),5)
	line(x,y+31,x,y+53,GOLD,2)
	box(x-w/2,y-6,w,39,INK,GOLD if bright else COPPER,4)
	center(x,y+21,s,21,GOLD if bright else BONE)
	for i in [-1,1]:
		draw_circle(Vector2(x+i*(w/2-9),y+14),2,COPPER)

func track(c:Curve3D,first,last):
	if absf(last-first)<.5:
		return
	var pts=PackedVector2Array()
	var count=ceili(absf(last-first))
	for i in range(count+1):
		pts.push_back(game.world.screen(c.sample_baked(lerpf(first,last,float(i)/count))+Vector3.UP*.23))
	draw_polyline(pts,Color("17161d9c"),5,true)
	draw_polyline(pts,Color("ffcb71e0"),2.5,true)

func selector(p):
	if not lever.available(game):
		return
	box(p.x-276,p.y-90,552,127)
	lever.draw(self,p)

func map_scene():
	var w=game.world
	if game.lens.size>67:
		var k=b.selected
		match game.state:
			"map","travel":
				track(w.paths[k],w.origin_d if game.state=="map" else w.lead,w.depot_d)
			"approach":
				track(w.paths[k],w.lead,w.switch_d)
			"arrival":
				track(w.paths[k],w.lead,w.exit_dist[k])
			"bypass":
				track(w.valley,w.lead,w.valley.get_baked_length()-18)
		for k2 in range(3):
			var pos=w.screen(game.region.hamlets[k2])
			if pos.y<673 and pos.y>166:
				btn("focus_v"+str(k2),pos.x-49,pos.y-16,98,32,game.design.TOWNS[k2]+"  ›",0,16)
		for m in [[w.stops[0],"NARA","nara"],[w.stops[1],"POSTO 17","station"],[w.hub,"DESVIO 17","market"],[w.end_point,"LINHAI","linhai"],[game.region.NORTH,"VÉLIA","north"]]:
			var p=w.screen(m[0])
			if p.x<46 or p.x>1550 or p.y<115 or p.y>748:
				continue
			marker(p.x,p.y-62,m[1],m[2]==("station" if game.state in ["map","travel"] else "market" if game.state=="approach" else "linhai"))
			targets.append([Rect2(p.x-76,p.y-75,152,60),"focus_"+m[2]])

	if game.state=="map":
		heading("RAILCIST ROADS","MÊS %02d    /    VIAGEM  %02d DE 03"%[b.month,b.day+1])
		targets.append([Rect2(1091,96,485,73),"feedback"])
		box(1091,96,485,73,INK,GOLD if at(mouse)=="feedback" else COPPER)
		txt(1110,125,"Reputação  %d / 100     ·     %d reservas perdidas    ›"%[b.reputation,mini(b.seats*b.CAPACITY,b.requests())-b.riders()],18,AQUA if b.reputation>=85 else RED)
		txt(1110,151,"Partida  "+b.clock(b.delay)+"  /  18:00      ·      Chegada até 18:50",17,GRAY)
		if b.clean_price():
			btn("review",26,114,344,53,("Interditado" if b.blocked() else "Desvio 17")+"   ·   Limpeza $ %d"%b.clean_price(),1)
		map_bar()
		selector(Vector2(1285,650))
	else:
		var service={"travel":"Posto 17   /   Abastecimento","approach":"Desvio 17   /   "+["Feira","Canal"][b.selected],"arrival":"Linhai   /   Desembarque","bypass":"Linhai   /   Via do vale"}
		box(46,744,922,127)
		txt(74,783,service[game.state],22,BONE,title)
		txt(74,819,"Linhai até 18:50    •    Previsão "+b.clock(b.eta),18,GOLD if b.eta<=50 else RED)
		txt(74,850,"%d passageiros    /    %d vagões de carga"%[b.riders(),2-b.seats],17,GRAY)
		txt(535,794,b.clock(b.minute)+"    /    %d L"%b.fuel,22,AQUA)
		btn("skip",741,779,198,58,"Avançar  ›")
		selector(Vector2(1285,834))

func reputation():
	draw_rect(Rect2(0,0,1600,900),Color("020b14aa"))
	targets.clear()
	box(394,55,812,790)
	txt(442,120,"Vozes da linha",39,BONE,title)
	txt(898,116,"REPUTAÇÃO    %d / 100"%b.reputation,20,GOLD)
	var full=mini(b.seats*b.CAPACITY,b.requests())
	txt(442,167,"Hoje   ·   %d de %d reservas     /     $ %d em passagens perdidas"%[b.riders(),full,(full-b.riders())*b.FARE],21,AQUA)
	paragraph(442,204,709,"Atrasos e mortes afastam clientes. Quem compartilha o gênero ou a religião de uma vítima perde mais confiança. Viagens pontuais e seguras reconquistam o público.",17)
	line(442,257,1155,257)
	txt(442,292,"CONFIANÇA EM %",16,GOLD)
	for i in range(4):
		center(687+i*134,292,b.FAITHS[i],16,GRAY)
	for i in range(2):
		var group=["Mulheres","Homens"][i]
		txt(442,333+i*36,group,19)
		for j in range(4):
			var trust=b.trust(group,b.FAITHS[j])
			center(687+j*134,333+i*36,str(trust),20,RED if trust<b.reputation else AQUA)
	line(442,395,1155,395)
	txt(442,429,"ÚLTIMAS VIAGENS    /    NARA  18:00     →     LINHAI  18:50",17,GOLD)
	if b.reviews.is_empty():
		txt(442,497,"Os primeiros relatos chegam após a viagem inaugural.",19,GRAY,normal)
	for i in range(b.reviews.size()):
		var r=b.reviews[i]
		var y=470+i*96
		txt(442,y,"Dia %s do mês %02d      %s   →   %s"%[r[1],r[0],r[2],r[3]],18)
		txt(988,y,"Reputação  %+d"%r[4],18,RED if r[4]<0 else AQUA)
		paragraph(442,y+27,700,r[5],17)
	btn("feedback",442,759,714,54,"Voltar ao mapa",2,20)

func booking():
	draw_rect(Rect2(0,0,1600,900),Color("020b14aa"))
	targets.clear()
	box(405,42,790,816)
	txt(453,153,"Manifesto do T17",37,BONE,title)
	txt(453,196,"NARA    →    LINHAI       /       DUAS VAGAS PARA VAGÕES",17,GOLD)
	line(453,218,1148,218)
	for i in range(3):
		btn("seats"+str(i),452+i*235,247,220,55,["2 de carga","Misto","2 de passageiros"][i],1 if i==b.seats else 0,18)
	txt(453,349,"%d passageiros   ×   $ %d"%[b.riders(),b.FARE],22)
	txt(975,349,"$ "+money(b.tickets()),23,AQUA)
	txt(453,389,"%d %s de carga   ×   $ %d"%[2-b.seats,"vagão" if b.seats==1 else "vagões",800 if b.preview(0,false)<=b.DUE else 500],22)
	txt(975,389,"$ "+money(b.freight(b.preview(0,false))),23,AQUA)
	txt(453,426,"18 lugares por carro   ·   Reservas %d de %d   ·   Reputação %d/100"%[b.demand(2),mini(36,b.requests()),b.reputation],18,GRAY,normal)
	txt(453,459,"Após 18h50, cada frete cai para $ 500. As passagens mantêm o preço.",17,GRAY,normal)
	line(453,483,1148,483)
	txt(453,522,"ENCONTROS NO DESVIO",16,GOLD)
	btn("civil",452,544,338,53,"Histórias do bairro",1 if not b.cases else 0)
	btn("cases",806,544,338,53,"Arquivo de 1997   ·   1 × 1",1 if b.cases else 0)
	txt(453,638,b.event_name()+"    /    "+("Duas biografias difíceis" if b.cases else "Três moradores"),19)
	txt(453,676,"Lucro operacional previsto na via da feira     $ %d"%b.profit(b.preview(0,false),(100-b.fuel)*4,false),19,AQUA)
	txt(453,735,"Partida prevista 18:00     /     Chegada até 18:50",18,GRAY)
	btn("earlier" if b.delay>0 else "",898,701,50,45,"−")
	center(1019,733,b.clock(b.delay),21,RED if b.delay else AQUA)
	btn("later" if b.delay<12 else "",1095,701,50,45,"+")
	txt(453,772,"Atrasos e mortes reduzem as reservas. Viagens pontuais e seguras recuperam a confiança.",16,GRAY,normal)
	btn("manifest",452,788,692,52,"Confirmar composição",2,21)

func neighbors():
	if game.lens.size>46 or game.state in ["end","result","cleanup","holding","switch","cross","fuel"]:
		return
	var best=1e8
	var found=-1
	var radius=clampf(475/game.lens.size,12,51)
	for i in range(game.neighborhood.residents.size()):
		var person=game.neighborhood.residents[i]
		var p=game.world.screen(person.node.position+Vector3.UP*(.32 if person.pet else .94))
		var dist=p.distance_to(mouse)
		if person.get("special",false):
			if person.node.stroller:
				dist=minf(dist,game.world.screen(person.node.to_global(Vector3(0,.75,1.05))).distance_to(mouse))
			elif person.get("sign"):
				dist=minf(dist,game.world.screen(person.sign.to_global(Vector3(0,1.44,0))).distance_to(mouse))
		if dist<radius and dist<best:
			found=i
			best=dist
	if found>=0:
		var bio=game.neighborhood.story(found)
		targets.append([Rect2(mouse-Vector2.ONE*radius,Vector2.ONE*radius*2),"neighbor"+str(found)])
		var x=clampf(mouse.x+28,16,1250)
		var y=clampf(mouse.y-132,115,536)
		box(x,y,317,115)
		txt(x+18,y+34,bio[0],22,GOLD)
		txt(x+18,y+65,bio[2],17,GRAY)
		txt(x+18,y+95,bio[4],17,BONE)

func nav():
	var step=0 if game.state=="map" else 1 if game.state in ["travel","post","fuel"] else 3 if game.state in ["arrival","bypass"] else 2
	stages(471,76,614,["Partida","Posto 17","Desvio","Linhai"],step)
	for i in range(4):
		btn("focus_"+["region","train","station","market"][i],471+156*i,25,146,43,["Mapa","Seguir T17","Posto","Bairro"][i],1 if (i==0 and game.lens.size>155) or (i==1 and game.lens.tracking) else 0,17)
	if game.state=="map":
		btn("focus_families",26,181,105,43,"Passeio",0,17)
		btn("focus_cafe",139,181,64,43,"Chá",0,17)
		btn("focus_rally",211,181,159,43,game.neighborhood.square.cause[0],0,17)
	if game.lens.size<60 and game.lens.current.length()<23 and game.state not in ["switch","inspect","holding","cross"]:
		box(1150,180,426,46)
		center(1363,211,game.neighborhood.EVENTS[game.neighborhood.active]+("    ·    H   Ocultar painel" if game.state=="map" else "    ·    %d travessias"%game.neighborhood.crossing_count),17,GOLD)

func blueprint():
	var d=game.design
	var w=game.world
	var open=d.ready()
	var drawing=open and d.tool!="stations"
	var line_color=AQUA if open else Color("d0c4ab90")
	for k in range(3):
		var pos=w.screen(game.region.hamlets[k])
		if drawing:
			var outline=PackedVector2Array()
			for corner in [[0,-1],[1,-1],[1,1],[0,1]]:
				outline.append(w.screen(d.world_point(k,corner[0]*d.span(k),corner[1]*d.zones[k][2])))
			draw_colored_polygon(outline,Color("37edb442"))
			outline.append(outline[0])
			draw_polyline(outline,Color("88ebc8ce"),2,true)
			for pt in d.points[k]:
				var handle=w.screen(d.world_point(k,pt.x,pt.y))
				draw_circle(handle,11,DARK)
				draw_arc(handle,9,0,TAU,36,GOLD,3,true)
		if pos.y<672 and pos.y>160 and pos.x>40 and pos.x<1540:
			box(pos.x-48,pos.y-15,96,30,INK,COPPER,5)
			center(pos.x,pos.y+6,d.TOWNS[k],16,AQUA if d.gates.has(k) else BONE)
		if d.projected.has(k):
			var q=w.screen(d.projected[k][0])
			draw_line(q,pos+(q-pos).normalized()*19,GOLD,3,true)
			
	var c=w.paths[0]
	var path=PackedVector2Array()
	for i in range(int(w.origin_d),int(w.exit_dist[0])+1,2):
		path.append(w.screen(c.sample_baked(i)+Vector3.UP*.22))
	if open:
		draw_polyline(path,Color("081620b9"),8,true)
		draw_polyline(path,line_color,3.2,true)
		for k in d.projected:
			var g=w.screen(d.projected[k][0])
			draw_circle(g,12,DARK)
			center(g.x,g.y+7,"+",22,GOLD)
	else:
		for i in range(1,path.size(),2):
			draw_line(path[i-1],path[i],line_color,3,true)
	for stop in [[w.depot_point,"PORTO IPÊ" if game.working else "POSTO 17"],[w.hub,"CEDRO" if game.working else "FEIRA"]]:
		var p=w.screen(stop[0])
		draw_circle(p,7,GOLD)
		if game.lens.size>68:
			marker(p.x,p.y-56,stop[1])
	for k in range(2):
		var label=["NARA","LINHAI"][k]
		var mid=w.screen(d.site(k,1))
		if not drawing:
			box(mid.x-111,mid.y-90,222,43,INK,AQUA if d.sites[k]>=0 else GOLD,6)
			center(mid.x,mid.y-62,label+("   ✓" if d.sites[k]>=0 else "   ·   $ 600"),20,BONE)
			for i in range(3):
				var base=w.screen(d.site(k,i))
				var p=mid+(base-mid)*maxf(1.0,53.0/maxf(1,mid.distance_to(base)))
				if i!=1:
					draw_line(base,p,GOLD,2,true)
				var active=d.sites[k]==i
				var bounds=Rect2(p-Vector2(21,21),Vector2(42,42))
				targets.append([bounds,"site"+str(k)+str(i)])
				var hot=bounds.has_point(mouse)
				if active or hot:
					glow(p,42,GOLD)
				draw_circle(p,19,GOLD if active or hot else DARK)
				draw_arc(p,19,0,TAU,44,GOLD,2,true)
				center(p.x,p.y+7,["A","B","C"][i],20,DARK if active or hot else BONE)
		else:
			var p=w.screen(d.site(k,d.sites[k]))
			draw_circle(p,9,GOLD)
			marker(p.x,p.y-61,label,true)
	if drawing and mouse.y>156 and mouse.y<678:
		var pick=d.locate(game.lens.surface(mouse),1.5)
		if pick:
			var k=pick[0]
			var dest=d.world_point(k,pick[1],pick[2])
			if d.tool=="rail":
				var prev=d.zones[k][0]
				var next=d.zones[k][1]
				for pt in d.points[k]:
					if absf(pt.x-pick[1])<6.5:
						continue
					if pt.x<pick[1]:
						prev=d.world_point(k,pt.x,pt.y)
					else:
						next=d.world_point(k,pt.x,pt.y)
						break
				draw_line(w.screen(prev),w.screen(dest),GOLD,2.6,true)
				draw_line(w.screen(dest),w.screen(next),GOLD,2.6,true)
			else:
				dest=d.snap(w,k,pick[1])[0]
				draw_line(w.screen(dest),w.screen(game.region.hamlets[k]),GOLD,2.7,true)
			draw_circle(w.screen(dest),7,GOLD)
	heading("RAILCIST ROADS","OBRAS DA COOPERATIVA" if game.working else "PROJETO DA PRIMEIRA LINHA")
	box(392,23,680,78)
	center(732,53,(b.origin()+"   →   "+"   →   ".join(b.destinations())) if game.working else "Nara    →    Posto 17    →    Feira    →    Linhai",22,BONE,title)
	center(732,80,("Terrenos A, B ou C    /    "+str(2-d.sites.count(-1))+" de 2 estações") if not open else "Traçado pronto    •    Curvas e acessos opcionais" if d.can_buy(b) else "Saldo insuficiente para concluir a obra",17,AQUA if open and d.can_buy(b) else GOLD if not open else RED)
	btn("focus_region",1442,106,134,39,"Ver rede",0,16)
	var tip={"rail":"Cada curva altera a distância, o custo de obra e o consumo de gasolina.","crossing":"Cada passagem dá acesso à vila e acrescenta dois interessados por viagem.","auto":"Substitui o projeto pela linha direta com os terrenos B. Você ainda pode editar.","clear":"Apaga o projeto atual. Desfazer restaura a última versão.","stations":"A, B e C mudam o ponto de parada e a distância percorrida.","buy":"Pague a obra agora. Antes da primeira partida ainda é possível editar a linha.","undo":"Desfaz a última alteração sem gastar dinheiro."}
	if game.working:
		btn("signals",25,107,293,54,("✓ Sinalização" if d.signals else "+ Sinalização")+"   $ 3.200",1 if d.signals else 0,18)
		box(25,167,293,41)
		center(172,194,"Chaves protegidas" if d.signals else "20% de falha por trecho",16,AQUA if d.signals else RED)
		tip.signals="Sem sinalização, uma falha desvia o trem para A. A compra protege todas as chaves."
		tip.buy="A cooperativa paga as obras. Seu salário e as contas da sua família ficam separados."
		tip.rail="Cada curva altera a distância que você vai percorrer no T17."
	stages(386,112,830,["Estações","Construção","Mapa" if game.working else "Despacho"],0 if not open else 1)
	if not open and d.sites.count(-1)==1:
		var missing=0 if d.sites[0]<0 else 1
		var p=w.screen(d.site(missing,1))
		draw_arc(p,81,0,TAU,64,GOLD,2,true)
	targets.append([Rect2(16,689,1568,199),"panel"])
	box(22,692,1556,190)
	txt(47,727,"01    /    PROJETO DA LINHA",16,GOLD)
	txt(647,727,"AÇÕES   /   EDITAR PROJETO",16,AQUA)
	txt(997,727,"INFORMAÇÕES",16,GRAY)
	line(625,715,625,858)
	line(973,715,973,858)
	for i in range(3):
		var kind=["stations","rail","crossing"][i]
		var unlocked=i==0 or open
		var x=46+189*i
		btn(kind if unlocked else "",x,744,177,54,["1   Estações","2   Trilhos","3   Passagens"][i],1 if d.tool==kind else 0 if unlocked else 3,19)
		center(x+89,823,["$ 600 por terreno","$ 6 por metro","$ 350 por vila"][i],16,GRAY)
		center(x+89,850,["%d de 2"%(2-d.sites.count(-1)),"%d m"%d.length if open else "Após as estações","%d de 3"%d.gates.size()][i],18,AQUA)
	btn("undo" if d.history else "",647,744,150,49,"Desfazer",0 if d.history else 3,18)
	btn("clear",807,744,145,49,"Limpar",0,18)
	btn("auto",647,805,305,49,"Sugerir linha completa",5 if not open else 0,18)
	var cost=d.total_cost()
	var balance=b.cash+d.paid-cost
	txt(997,763,"Obras    $ "+money(cost),20)
	txt(997,799,"Saldo    $ "+money(balance),20,AQUA if balance>=0 else RED)
	txt(997,839,("Extensão    %d m"%d.length if game.working else "Via da feira   ·   %d L"%(80+d.extra)) if open else "Selecione as estações",17,GRAY)
	var allowed=d.can_buy(b)
	btn("buy" if allowed else "",1266,744,284,64,("Construir e ver mapa  →" if game.working else "Construir linha   →") if allowed else "Falta orçamento" if open else "Escolha 2 estações",2 if allowed else 3,21)
	center(1408,838,("Verba da cooperativa" if game.working else "Reserva para operar   $ %d"%(1240+8*d.extra)) if open else "A compra só ocorre aqui",16,GRAY)
	var hint=at(mouse)
	if hint in tip:
		box(312,628,976,49)
		txt(312,660,tip[hint],18,BONE,null,976,HORIZONTAL_ALIGNMENT_CENTER)

func map_bar():
	var works=b.cost(game.plan,game.passage)+(4000 if game.repair and not b.bridge else 0)
	var petrol=(100-b.fuel)*4+80
	var page=game.tab
	targets.append([Rect2(20,702,1560,178),"panel"])
	box(22,704,1556,176)
	for i in range(3):
		var id=["actions","shop","data"][i]
		btn(id,42,717+i*51,198,44,["Ações","Compras","Informações"][i],1 if page==id else 0,18)
	line(259,720,259,862)
	if page=="actions":
		txt(285,743,"OBJETIVO    /    LINHAI ATÉ 18:50",17,GOLD)
		txt(285,781,b.event_name(),25,BONE,title)
		txt(285,815,"Nara  "+b.clock(b.delay)+"    →    Posto 17    →    Linhai",18)
		txt(285,845,"%d a bordo    ·    %d %s de carga"%[b.riders(),2-b.seats,"vagão" if b.seats==1 else "vagões"],17,GRAY)
		btn("manifest",610,729,293,53,"Vagões e histórias",0,19)
		if b.month==3 and b.bills.is_empty():
			btn("edit",610,795,293,53,"Editar linha",0,19)
		else:
			btn("focus_market",610,795,293,53,"Inspecionar bairro",0,19)
		txt(935,748,"CUSTO DO DESPACHO",16,GOLD)
		txt(935,787,"$ "+money(works+petrol),27)
		txt(935,815,"Obras $%d  ·  Partida $%d"%[works,petrol],17,GRAY)
		txt(935,846,"Lucro previsto   $ %d"%b.profit(b.preview(0,false),(100-b.fuel)*4,false),18,AQUA)
		btn("go",1263,746,287,66,"Limpar trecho   →" if b.blocked() else "Despachar T17   →",2,22)
		center(1407,843,"Próxima parada   ·   Posto 17",16,GRAY)
	elif page=="shop":
		txt(285,739,"OBRAS OPCIONAIS     /     COBRANÇA NO DESPACHO",17,GOLD)
		for i in range(3):
			var x=285+i*331
			var built=[b.network==2,b.walk,b.bridge][i]
			var selected=[game.plan==2,game.passage,game.repair][i]
			var id=["direct" if selected else "both","walk","bridge"][i]
			var name=["Vale","Passarela","Ponte de Vélia"][i]
			var suffix="   ✓" if built else "   $ "+["3.000","2.000","4.000"][i]
			btn("" if built else id,x,757,307,54,("✓  " if selected and not built else "")+name+suffix,1 if selected else 0,19)
			txt(x,844,["Contorna a feira. Requer 120 L.","Protege as duas travessias.","Reabre Vélia no balanço mensal."][i],16,GRAY,normal)
		txt(1290,746,"Obras    $ "+money(works),20,GOLD)
		txt(1290,784,"Saldo após sair   $ %d"%(b.cash-works-petrol),16,BONE)
		btn("actions",1290,804,256,48,"Voltar às ações   →",0,17)
	else:
		txt(285,741,"RECEITA DA VIAGEM",17,GOLD)
		txt(285,780,"Passagens   $ %d    ·    Frete   $ %d"%[b.tickets(),b.freight(b.preview(0,false))],20)
		txt(285,815,"Gasolina   $ %d    ·    Operação   $ 80"%(petrol-80),18,GRAY)
		txt(285,846,"Lucro operacional   $ %d"%b.profit(b.preview(0,false),petrol-80,false),18,AQUA)
		txt(716,741,"LINHA CONSTRUÍDA",17,GOLD)
		txt(716,780,"%d m   ·   %d passagens locais"%[game.design.length,b.local_links],19)
		txt(716,815,"Obras iniciais   $ "+money(game.design.paid),18,GRAY)
		txt(716,846,"Chegada direta   "+b.clock(b.preview(0,false)),18,AQUA)
		btn("directory",1094,728,454,56,"Habitantes   ·   %d fichas"%game.neighborhood.residents.size(),0,20)
		btn("feedback",1094,796,454,56,"Reputação e relatos dos passageiros",0,18)

func directory():
	draw_rect(Rect2(0,0,1600,900),Color("030e16b5"))
	targets.clear()
	box(360,66,880,766)
	txt(409,132,"Habitantes da linha",36,BONE,title)
	var n=game.neighborhood
	box(408,145,783,40,Color("142931"),AQUA)
	txt(421,172,game.search+"|" if game.search else "Digite para buscar por nome, profissão, grupo ou endereço",17,GRAY,normal)
	txt(1040,172,"%d resultados"%game.matches.size(),16,AQUA)
	for j in range(8):
		var rank=game.page*8+j
		if rank>=game.matches.size():
			break
		var idx=game.matches[rank]
		var d=n.story(idx)
		var y=198+65*j
		var area=Rect2(408,y,783,56)
		targets.append([area,"neighbor"+str(idx)])
		box(408,y,783,56,Color("25424b") if area.has_point(mouse) else Color("13262c"),Color("344348"))
		txt(428,y+35,d[0],19,BONE)
		txt(663,y+35,d[1],17,AQUA)
		txt(912,y+35,d[2],16,GRAY)
		txt(1163,y+36,"›",22,GOLD)
	var last=int((game.matches.size()-1)/8.0)
	if game.matches.is_empty():
		center(800,400,"Nenhum resultado. Apague parte da busca com Backspace.",19,GRAY)
	btn("prev_page" if game.page>0 else "",408,745,151,52,"Anterior",0 if game.page>0 else 3)
	center(644,778,"%d / %d"%[game.page+1,last+1],18)
	btn("next_page" if game.page<last else "",729,745,161,52,"Próxima",0 if game.page<last else 3)
	btn("directory",918,745,273,52,"Fechar",2)

func resident():
	var i=game.citizen
	var n=game.neighborhood
	var info=n.story(i)
	var d=game.profiles.describe(n,i)
	box(401,102,798,696)
	txt(450,155,info[2].to_upper(),17,GOLD)
	txt(450,217,info[0],38,BONE,title)
	txt(450,254,"%d %s   ·   %s   ·   %s"%[d[0],"ano" if d[0]==1 else "anos",info[1],info[3]],19,AQUA)
	txt(450,292,d[1],18,GRAY)
	line(450,317,1148,317)
	txt(450,355,"HISTÓRIA",16,GOLD)
	paragraph(450,388,681,d[2]+" "+d[3],20)
	txt(450,486,d[4],18,GRAY,normal)
	line(450,518,1148,518)
	txt(450,562,"AGORA",16,GOLD)
	txt(450,596,"Na passagem de "+b.destination() if game.working else info[4],20)
	txt(450,644,"Evento   ·   "+info[5],18,AQUA)
	if not n.residents[i].has("special"):
		txt(450,675,"Percorreu %d m    ·    %d visitas a eventos"%[int(n.residents[i].distance),n.residents[i].visits],17,GRAY)
	btn("locate",450,710,337,56,"Localizar no mapa",0)
	btn("close",803,710,345,56,"Voltar à lista" if game.directory else "Voltar à rua",2)

	var tips={
		"actions":"Configure passageiros e carga, confira a hora e despache o trem.",
		"shop":"Escolha as obras. O valor sai do caixa quando o T17 partir.",
		"data":"Veja as contas, os moradores e as avaliações dos passageiros.",
		"manifest":"Ajuste a partida, os tipos de vagão e as histórias da travessia.",
		"edit":"Mude os terrenos, o percurso e as passagens. Só a diferença será cobrada ou devolvida.",
		"go":"O T17 sai de Nara, enche o tanque e segue para o Posto 17.",
		"directory":"Busque por nome, profissão ou grupo e localize o morador na rua.",
		"feedback":"Veja como os atrasos e acidentes afetam as próximas reservas."}
	var hint=at(mouse)
	if hint in tips:
		box(300,640,1000,46)
		txt(300,670,tips[hint],18,BONE,null,1000,HORIZONTAL_ALIGNMENT_CENTER)

func station():
	heading("POSTO 17","NARA    /    MARGEM DO CANAL")
	var pouring=game.state=="fuel"
	if not pouring:
		btn("view",36,810,199,51,"Alternar     Tab",0)
	var lt=game.litres
	var valley=game.valley
	var p=clampf(game.t/(1.0+lt*.05),0,1) if pouring else 1.0
	var end=60+lt-(80 if valley else 40+b.mileage())
	var eta=b.preview(lt,valley)
	box(36,158,430,635)
	txt(61,198,"ABASTECIMENTO    /    T17",17,GOLD)
	txt(61,241,"Linhai até 18:50",28,BONE,title)
	symbol("pump",73,275,21,AQUA)
	txt(94,282,"Tanque",19,GRAY)
	txt(282,283,"%d / 100 L"%(60+roundi(lt*p)),24,GOLD)
	for i in range(20):
		var pct=(60+lt*p)/5
		draw_rect(Rect2(62+19*i,300,15,23),Color("485354") if i>=pct else (GOLD if i>=12 else AQUA))
	txt(61,363,"TRAJETO",16,GOLD)
	btn("market",61,377,180,47,"Feira   ·   %d L"%(40+b.mileage()),0 if valley else 1)
	btn("valley",253,377,188,47,"Vale   ·   80 L" if b.network>1 else "Vale fechado",1 if valley else (3 if b.network<2 else 0))
	txt(61,463,"$ 4 por litro"+("   +   Tarifa de $ 40" if valley else ""),18,GRAY,normal)
	btn("less" if lt>0 else "",61,481,44,48,"−",0 if lt>0 else 3,26)
	center(146,513,"+ %d L"%lt,20)
	btn("more" if lt<40 else "",187,481,44,48,"+",0 if lt<40 else 3,25)
	btn("minimum",239,481,95,48,"Mínimo",0,17)
	btn("full",342,481,99,48,"Completar",0,16)
	line(61,551,441,551)
	txt(61,584,"Parada de %d min"%b.duration(lt),19)
	txt(326,584,"$ "+str(lt*4+(40 if valley else 0)),21,GOLD)
	txt(61,617,"Chegada  "+b.clock(eta),19,RED if eta>50 else AQUA)
	txt(270,617,("Sobram %d L"%end if end>=0 else "Faltam %d L"%(-end)),19,RED if end<10 else AQUA)
	txt(61,654,"Lucro previsto  $ %d    /    Prazo 18:50"%b.profit(eta,b.gas_bill+(0 if pouring else lt*4),valley),18,GRAY)
	if pouring:
		targets.clear()
		center(251,728,"Abastecendo…",24,GOLD,title)
		line(64,755,64+371*p,755,AQUA,5)
	else:
		var allowed=b.enough(lt,valley)
		var label="Abastecer e seguir   →" if lt else "Seguir viagem   →"
		if not allowed:
			label="Faltam %d L para partir"%(-end) if end<0 else "Saldo insuficiente"
		btn("leave" if allowed else "",61,692,380,67,label,2 if allowed else 3,21)

func junction():
	var w=game.world
	var look=game.state in ["brief","inspect"]
	var countdown=game.state=="switch"
	var safe=b.shield(0) and b.shield(1)
	var head=w.cars[0].to_global(Vector3(3.2,2.4,0))
	glow(w.screen(head),48,Color("ffae3cbc"))
	glow(w.screen(head),15,Color("fff7c6"))
	for k in range(2):
		var lens=w.active_lights()[k*2+int(k==b.selected)]
		glow(w.screen(lens.position),29,Color("ffc261a1") if k==b.selected else Color("ff3116b2"))

	if not look and not countdown and game.state!="holding":
		return
	if not game.working:
		heading("DESVIO  17","T17    /    DESTINO   LINHAI")
	var selected=b.selected
	var c=w.approach.paths[selected] if game.working else w.paths[selected]
	var start=game.crew.key(w,selected) if game.working else w.switch_d
	var end=w.approach.crossings[selected] if game.working else w.crossings[selected]
	track(c,start,end)
	var handle=w.approach.get("handle",w.crank)
	var knob=w.screen(handle.to_global(Vector3(0,1.2,0)))
	if not lever.locked(game) and game.lens.size<48:
		targets.append([Rect2(knob-Vector2(26,25),Vector2(52,63)),"right" if b.selected==0 else "left"])
	if game.lens.size<55:
		for k in range(2):
			var path=w.approach.paths[k] if game.working else w.paths[k]
			var key=game.crew.key(w,k) if game.working else w.switch_d
			var crossing=w.approach.crossings[k] if game.working else w.crossings[k]
			var pos=w.screen(path.sample_baked(lerpf(key,crossing,.65))+Vector3.UP*.26)
			var active=k==selected
			var rect=Rect2(pos-Vector2(22,22),Vector2(44,44))
			if not lever.locked(game):
				targets.append([rect,["left","right"][k]])
			if active:
				draw_arc(pos,21,0,TAU,36,GOLD,2,true)
			draw_circle(pos,18,DARK,true,-1,true)
			draw_circle(pos,16,GOLD if active else INK,true,-1,true)
			draw_circle(pos,16,GOLD if active or rect.has_point(mouse) else GRAY,false,1.5,true)
			center(pos.x,pos.y+6,["A","D"][k],18,DARK if active else BONE)
	for i in range(w.people.size()):
		var person=w.people[i]
		var p=w.screen(person.position+Vector3.UP*2.05)
		if game.state=="brief" and not Rect2(0,60,1600,716).has_point(p):
			continue
		if look:
			targets.append([Rect2(p.x-34,p.y-20,68,125),"person"+str(i)])
		var label=b.name_card(i)[0].split(" ")[0]
		var x=p.x+[-12,-39,37][i]
		var y=maxf(119,p.y-65)
		if i==0 and game.working:
			x=p.x+157*game.crew.sign_dir
			y=clampf(p.y-66,133,530)
		elif i==0 and game.neighborhood.square.gathering>.3:
			y=minf(606,p.y+106)
			x=p.x+74
		elif game.working and game.neighborhood.square.scheduled(b)>=0 and game.neighborhood.square.march_lane()==1:
			x=p.x+(-109 if i==1 else 137)
			y=clampf(p.y-88,133,530)
		line(x,y if y>p.y else y+28,p.x,p.y+67 if y>p.y else p.y,GOLD)
		box(x-51,y-4,102,32,INK,COPPER)
		var familiar=game.working and b.contacts.has(b.name_card(i)[0])
		if familiar:
			symbol("heart",x-39,y+12,15,GOLD)
		center(x+7*int(familiar),y+18,label,17,GOLD if familiar else AQUA if b.shield(i) else BONE)
		if look:
			targets.append([Rect2(x-51,y-4,102,32),"person"+str(i)])
	if game.working:
		return
	box(120,667,1360,203)
	lever.draw(self)
	line(377,687,377,849)
	line(933,687,933,849)
	center(655,840,"LINHAI     /     "+["FEIRA","CANAL"][selected],17,GOLD)
	txt(148,708,"T17    /    "+b.clock(b.minute),18,GOLD)
	txt(148,753,"Prazo   18:50",22,BONE)
	txt(148,791,"Previsto   "+b.clock(b.eta),19,RED if b.eta>b.DUE else AQUA)
	txt(148,834,"%d L"%b.fuel,19,GOLD)
	if game.state=="holding":
		center(1198,764,"Trem parado",24,GOLD)
		center(1198,808,"Liberação em %d min"%game.wait_left,19,GRAY)
	elif look:
		box(26,115,344,45)
		var action_name=game.neighborhood.square.cause[0]
		txt(42,144,action_name+("   ·   encerrado" if b.shield(0) else "   ·   até "+b.clock(b.WINDOWS[b.day][0].y)),18,GOLD)
		txt(962,708,b.event_name(),23,GOLD,title)
		txt(962,744,"Via livre" if b.shield(selected) else "Travessia ocupada",18,AQUA if b.shield(selected) else RED)
		if not safe:
			var later=b.eta+b.until_clear()
			btn("minute" if b.extra_wait<12 else "",962,761,139,53,"+ 1 min",0 if b.extra_wait<12 else 3,17)
			btn("wait",1111,761,156,53,"Esperar %d min"%b.until_clear(),2 if not b.shield(selected) else 0,17)
			txt(962,844,"Se esperar    "+b.clock(later)+"    /    $ %d"%b.profit(later,b.gas_bill,false),16,RED if later>b.DUE else AQUA)
		btn("release",1278,761,176,53,"Liberar trem  →",2 if b.shield(selected) else 4,18)
		center(1366,844,("8 s" if game.slow else "4 s")+" para ajustar",16,GRAY)
		var a=at(mouse)
		if a.begins_with("person"):
			var bio=b.name_card(int(a.right(1)))
			box(42,327,377,190)
			txt(63,368,bio[0]+"   /   "+str(bio[1]),24,GOLD)
			txt(63,398,bio[2],18)
			paragraph(63,436,334,bio[3],18)
			txt(63,496,"Clique para ler  ›",16,GOLD)
	else:
		txt(963,710,"ÚLTIMO SINAL    /    "+["FEIRA","CANAL"][selected],17,GOLD)
		Rail.dial(self,991,762,game.time_left/game.last_signal(),AQUA if b.shield(selected) else RED,false)
		txt(1034,773,"%.1f s"%game.time_left,27,BONE if b.shield(selected) else RED)
		txt(1142,769,"Via livre" if b.shield(selected) else "Via ocupada",21,AQUA if b.shield(selected) else RED)
		txt(963,809,"Linhai   /   "+b.clock(b.eta),18,GRAY)
		line(963,837,963+470*game.time_left/(8 if game.slow else 4),837,GOLD,3)

func paragraph(x,y,w,s,sz):
	var row=""
	for word in s.split(" "):
		if normal.get_string_size(row+word,0,-1,sz).x>w:
			txt(x,y,row,sz,BONE,normal)
			row=""
			y+=sz+7
		row+=word+" "
	txt(x,y,row,sz,BONE,normal)

func modal():
	draw_rect(Rect2(0,0,1600,900),Color("020c15ae"))
	targets.clear()
	if game.citizen>=0:
		resident()
		return
	if game.details>=0:
		var i=game.details
		var bio=b.name_card(i)
		var lane=0 if i==0 else 1
		box(424,115,752,670)
		txt(472,174,"MORADORES    /    "+b.event_name().to_upper(),17,GOLD)
		txt(472,233,bio[0],39,BONE,title)
		txt(472,275,"%d anos   ·   %s   ·   %s"%[bio[1],bio[2],bio[6]],20,AQUA)
		txt(472,316,"Na rua   ·   "+Props.TITLES[b.item(i)],18,GOLD)
		line(472,346,1125,346)
		paragraph(472,390,651,bio[3]+" "+bio[4],21)
		if game.working and b.contacts.has(bio[0]):
			var memory=b.contacts[bio[0]]
			txt(472,516,memory.place.to_upper()+"    •    "+memory.note,17,GOLD)
		line(472,548,1125,548)
		txt(472,590,"TRAVESSIA    /    "+(b.lane(lane).to_upper() if game.working else ["FEIRA","CANAL"][lane]),17,GOLD)
		txt(472,631,"Em segurança" if b.shield(i) else ("Sobre os trilhos" if game.working else "Sobre os trilhos até "+b.clock(b.WINDOWS[b.day][lane].y)),23,AQUA if b.shield(i) else RED)
		txt(472,665,"T17 na passagem às "+(b.time_at_crossing() if game.working else b.clock(b.minute))+"    ·    Relógio pausado durante a leitura",17,GRAY)
		btn("close",472,692,653,55,"Voltar ao desvio",2)
	else:
		Rail.pause_menu(self,game)

func cleanup():
	heading("DESVIO 17","MANUTENÇÃO   /   NARA")
	var n=b.debris[0]+b.debris[1]
	box(252,705,1096,163)
	txt(282,749,"Desvio interditado" if b.blocked() else "Limpeza do desvio" if n else "Vias limpas",26,GOLD,title)
	txt(282,792,"Vítimas acumuladas     /     Feira  %d     ·     Canal  %d"%b.debris,19)
	txt(282,833,"$ 120 de mobilização + $ 90 por vítima" if n else "Trecho liberado para a próxima viagem.",18,GRAY,normal)
	if n:
		btn("clean",835,756,277,62,"Limpar   ·   $ %d"%b.clean_price(),2,21)
	btn("back",1125,756,194,62,"Voltar",0 if n else 2)
	if game.reduced and n:
		box(506,147,588,52)
		center(800,181,"Vestígios ocultos no modo de impacto reduzido.",18)

func report():
	draw_rect(Rect2(0,0,1600,900),Color("020b14ad"))
	box(423,110,754,680)
	var end=game.state=="end"
	txt(469,173,"A GAZETA DO CAIS     /     "+("FIM DO MÊS" if end else "CHEGADA   •   %d DE 3"%(b.day+1)),20,GOLD)
	line(469,199,1128,199)
	if not end:
		game.choices.summary(self,38,110)
		txt(469,263,["Chegada sem vítimas","Uma vida perdida","Duas vidas perdidas"][b.lost.size()],35,BONE,title)
		paragraph(469,309,640,b.note,20)
		for i in range(b.count_people()):
			var col=RED if b.lost.has(i) else AQUA
			txt(469,389+i*43,b.name_card(i)[0],23)
			txt(907,389+i*43,"Morreu" if b.lost.has(i) else "Em segurança",20,col)
		line(469,490,1127,490)
		txt(469,522,"Nara  "+b.clock(b.delay)+"  /  18:00      ·      Linhai  "+b.clock(b.eta)+"  /  18:50",20,GOLD)
		txt(469,552,"Frete  $ %d     ·     %d passagens  $ %d     ·     Gasolina e taxas  $ %d"%[b.freight(b.eta),b.riders(),b.tickets(),b.gas_bill+80+(40 if b.via_valley else 0)],18,GRAY)
		txt(469,584,"Lucro operacional  $ %d"%b.bills.back()[5],21,AQUA)
		txt(830,584,"Reputação  %d/100  (%+d)"%[b.reputation,b.last_change],19,RED if b.last_change<0 else AQUA)
		var reason="Viagem pontual e segura" if b.last_change>=0 else "Atraso na partida ou chegada"
		if b.affected:
			reason="Queda extra de confiança nos grupos   /   "+", ".join(b.affected)
		elif b.lost:
			reason="A cidade lamenta as mortes"
		txt(469,613,reason,17,GRAY,normal)
		if b.clean_price():
			txt(469,655,"Via interditada" if b.blocked() else "Vestígios no Desvio 17",18,RED if b.blocked() else GRAY)
			btn("review",782,624,345,48,"Ver trecho   ·   Limpeza $ %d"%b.clean_price(),1)
		else:
			txt(469,655,"Pagamento dos fretes e das passagens no fim do mês.",18,BONE,normal)
		btn("next",469,685,658,60,"Fechar o mês   →" if b.day==2 else "Próxima viagem   →",2,22)
	else:
		var dead=0
		var groups={}
		for r in b.records:
			dead+=int(r[1])
			for group in [r[0][5],{"Cristã":"Cristianismo","Cristão":"Cristianismo"}.get(r[0][6],r[0][6])]:
				if not groups.has(group):
					groups[group]=[0,0]
				groups[group][int(r[1])]+=1
		txt(469,256,"A linha que mudou o cais" if dead else "Um mês sem despedidas",34,BONE,title)
		txt(469,304,"$ %s em caixa    ·    $ %d em receitas    ·    Ponte %s"%[money(b.cash),b.paid,"reaberta" if b.bridge else "fechada"],18,GOLD)
		txt(469,349,"Protegidos   %d      /      Salvos   %d      /      Mortes   %d"%[b.total_people-b.records.size(),b.records.size()-dead,dead],20)
		txt(469,399,"PESSOAS EXPOSTAS",16,GRAY)
		txt(912,399,"SALVOS      MORTES",16,GRAY)
		var j=0
		for group in groups:
			txt(469,429+j*24,group,18)
			txt(944,429+j*24,groups[group][0],19,AQUA)
			txt(1068,429+j*24,groups[group][1],19,RED)
			j+=1
		if not j:
			paragraph(469,465,590,"Ninguém chegou à bifurcação em perigo. A cidade acordou com o barulho das rotinas de sempre.",22)
		txt(469,637,"Passagens   $ %d    ·    Frete   $ %d    ·    Reputação   %d / 100"%[b.tickets_paid,b.paid-b.tickets_paid,b.reputation],18,AQUA)
		txt(469,664,"Limpeza   $ %d     ·     Pendências na via   %d"%( [b.cleaning_paid,b.debris[0]+b.debris[1]] ),18,GOLD)
		btn("reset",469,695,280,57,"Nova campanha",0,19)
		btn("continue",766,695,361,57,"Próximo mês   →",2,21)

func _draw():
	if not game:
		return
	b=game.active_book()
	timer=game.elapsed
	mouse=get_local_mouse_position()
	targets.clear()
	draw_texture_rect(fog,Rect2(0,0,1600,166),false)
	for scene in ([] if game.desk.visible else [game.crew.shelter] if game.lens.touring else [game.region,game.depot,game.world.district]):
		for l in scene.lamps:
			var p=game.world.screen(l)
			if Rect2(-80,-80,1760,1060).has_point(p):
				glow(p,clampf(1260/game.lens.size,12,84),Color(1,.62,.14,.49+.036*sin(timer*7)))
	if game.lens.size<60 and not game.room.visible and not (game.market.visible and game.market.inside>=0):
		for i in range(460):
			var p=Vector2(fposmod(i*213.57-timer*32,1600),fposmod(i*i*.77+timer*(570+i%7*45),930)-30)
			draw_line(p,p+Vector2(-.64,8+i%12),Color(.74,.87,1,.17),1)
	if game.working:
		if game.handoff.active:
			game.handoff.draw(self)
			mouse_default_cursor_shape=CURSOR_ARROW
			return
		if game.state=="brief" and game.hide_ui and not (game.paused or game.phone or game.influence or game.order_open or game.details>=0 or game.citizen>=0):
			mouse_default_cursor_shape=CURSOR_ARROW
			return
		if game.state=="project":
			game.desk.editor(self,b)
		elif game.state=="atlas":
			game.desk.atlas_ui(self,b)
		else:
			duty_ui.draw(self)
		game.consequence.draw(self)
		if game.choices.opened:
			game.choices.draw(self)
		if game.warning>0:
			box(470,24,660,50)
			center(800,56,game.message,18,GOLD)
		if game.paused or game.details>=0 or game.citizen>=0:
			modal()
		if game.dossier.opened:
			game.dossier.draw(self)
		mouse_default_cursor_shape=CURSOR_POINTING_HAND if at(mouse) not in ["","panel"] else CURSOR_ARROW
		return
	if game.hide_ui:
		mouse_default_cursor_shape=CURSOR_ARROW
		return
	if not game.design.editing or game.design.tool=="stations" and game.lens.size<46:
		neighbors()
	if game.design.editing:
		blueprint()
	elif game.state=="map" or game.state in game.SECTIONS:
		map_scene()
	elif game.state in ["post","fuel"]:
		station()
		selector(Vector2(1285,834))
	elif game.state in ["inspect","holding","switch","cross"]:
		junction()
	elif game.state in ["result","end"]:
		report()
	elif game.state=="cleanup":
		cleanup()
	if not game.design.editing and game.state not in ["result","end","cleanup"]:
		nav()
	game.consequence.draw(self)
	if game.warning>0:
		box(398,117,676,54)
		center(736,152,game.message,18,GOLD)
	if game.choices.opened:
		game.choices.draw(self)
	elif game.directory and game.citizen<0:
		directory()
	elif game.feedback:
		reputation()
	elif game.manifest:
		booking()
	elif game.paused or game.details>=0 or game.citizen>=0:
		modal()
	mouse_default_cursor_shape=CURSOR_POINTING_HAND if at(mouse) not in ["","panel"] else CURSOR_ARROW
