extends RefCounted
const Rail=preload("res://game/rail_style.gd")
const Station=preload("res://game/station_style.gd")
const PAPER=Color("e9d7ad")
const BLUE=Color("172e33")
const RUST=Color("933925")
const RULE=Color("998767")
const DIM=Color("516063")

var handset=preload("res://game/phone.gd").new()

func amount(value):
	return ("− $ " if value<0 else "+ $ " if value>0 else "$ ")+str(abs(value))

func points(v):
	return ("+" if v>0 else "−" if v<0 else "")+str(abs(v))+" pts"

func tone(u,v):
	return u.RED if v<0 else u.AQUA if v>0 else u.GRAY

func details(u,b):
	u.targets.clear()
	u.draw_rect(Rect2(0,0,1600,900),Color("061319cd"))
	u.box(365,69,870,768)
	u.txt(409,128,"Influência da cooperativa",33,u.BONE,u.title)
	u.txt(1000,129,"%d / 100"%b.reputation,28,u.AQUA)
	u.line(410,161,1180,161,Color("425255"),7)
	u.line(410,161,410+7.7*b.reputation,161,u.AQUA,7)
	u.txt(409,208,"Travessia segura   +5 pts      /      Cada morte   −14 pts",21,u.GOLD)
	u.paragraph(409,249,761,"Frear protege sua influência. O atraso reduz só o pagamento. Entre 0 e 100, a confiança dos passageiros afeta as próximas reservas. Os grupos ligados às vítimas demoram mais para voltar.",18)
	u.line(409,343,1188,343)
	u.txt(409,383,"HISTÓRICO    /    ÚLTIMAS CINCO PARADAS",17,u.GOLD)
	if b.history.is_empty():
		u.txt(409,433,"A primeira avaliação chega ao concluir o trecho.",20,u.GRAY)
	for i in range(mini(5,b.history.size())):
		var s=b.history[-1-i]
		var y=432+i*50
		u.txt(409,y,"Dia %d   •   %s"%[s.shift+1,s.destination],18)
		u.txt(678,y,"Parada segura" if s.stop else deaths(s.dead.size()) if s.dead.size() else "Sem vítimas",18,u.GRAY)
		u.txt(885,y,"%d → %d"%[s.before,s.after],18)
		u.txt(1049,y,points(s.after-s.before),19,tone(u,s.after-s.before))
	u.line(409,669,1188,669)
	u.txt(409,715,"Saldo do contrato   "+points(b.reputation-100),20,u.BONE)
	u.btn("influence",409,751,780,54,"I    Voltar",2,19,"back")

func deaths(n):
	return str(n)+(" morte" if n==1 else " mortes")

func timing(u,b,x,y,paid=false):
	var eta=b.arrival_time()
	var margin=b.DUE_TIMES[b.day]-eta
	var color=u.AQUA if margin>0 else u.GOLD if margin==0 else u.RED
	u.symbol("clock",x+16,y+32,32,color)
	u.txt(x+46,y+15,"CHEGADA",16,color)
	u.txt(x+46,y+56,b.formatted(eta),35,color)
	u.txt(x+182,y+15,"PRAZO",16,u.GRAY)
	u.txt(x+182,y+56,b.deadline(),31,u.BONE)
	u.line(x+302,y+4,x+302,y+59,Color("556467"))
	var label="%d min de folga"%margin if margin>0 else "%d min de atraso"%-margin if margin<0 else "No limite"
	u.txt(x+323,y+17,label,18,color)
	var loss=paid and not b.lost.is_empty()
	u.txt(x+323,y+52,"Multa   "+amount(b.trip_pay()) if loss else "Sem vítimas  $ %d"%b.safe_pay(),19,u.RED if loss else u.BONE)

func ride(u,b,g):
	var leaving=g.state=="depart"
	u.box(40,29,1420,110)
	u.txt(68,67,"02    /    TRECHO %d DE %d    •    PARTIDA %s"%[b.day+1,b.legs(),b.HOURS[b.day]],16,u.GOLD)
	Station.badge(u,b.station(b.day+1),85,101)
	u.txt(116,111,b.origin()+"   →   "+b.destination(),25,u.BONE,u.title)
	u.line(468,48,468,121)
	u.stages(661,154,559,b.destinations(),b.day)
	u.txt(500,67,"OBJETIVO    /    "+b.assignment().to_upper(),16,u.GOLD)
	u.txt(500,106,b.service(),20,u.BONE)
	u.line(922,48,922,121)
	timing(u,b,945,52,not leaving)
	u.box(40,746,1520,130)
	if leaving:
		u.lever.draw(u,Vector2(946,835))
	var zone=g.crew.shelter.SPANS[b.biome()][g.crew.segment]
	var passing=leaving and g.progress<.43
	var place=("Saída de "+b.origin() if g.progress<.19 else zone if g.progress<.73 else "Entrada de "+b.destination()) if leaving else "Chegando a "+b.destination()
	u.txt(71,797,place,25,u.BONE,u.title)
	var message="Falha de sinal   •   Trem segue direto pela via A" if b.failed else "Chave confirmada   •   "+b.lane(b.selected)
	if leaving and b.brigade().x>=0 and not b.failed:
		message="Brigada   •   "+brigade_notice(b)
	u.txt(71,840,message if leaving else b.landmark(b.day+1),18,u.RED if b.failed else u.GRAY)
	if passing:
		u.txt(71,868,"C%d    %s → %s"%[12+2*g.crew.segment,b.destination(),b.origin()],16,u.GRAY)
	if g.lens.size>90:
		for i in range(3-b.legs(),4):
			var p=g.world.screen(g.crew.shelter.centers[i])
			if Rect2(85,239,1420,482).has_point(p):
				u.marker(p.x,p.y-38,b.STOPS[i].to_upper(),i==b.station(b.day+1))
	u.btn("advance",1240,785,289,55,"Enter    Ir ao sinal" if leaving else "Enter    Chegar",0,18)
	u.line(46,746,46+1508*g.crew.trip_progress(g.world,b),746,u.GOLD,3)
	if not leaving:
		var change=b.influence_change(b.lost.size())
		u.line(673,771,673,853)
		u.txt(709,799,"Salário previsto    "+g.consequence.money(b.wage()+b.trip_pay()),21,tone(u,b.trip_pay()))
		u.txt(709,838,"Influência   "+points(change)+"     /     "+("Sem vítimas" if not b.lost else deaths(b.lost.size())),19,tone(u,change))

func tools(u,g):
	var actions=["pause"]
	if g.state in ["brief","inspect","morning","night","ticket","final"]:
		if not g.book.messages.is_empty() and g.state!="ticket":
			actions.push_front("phone")
		if g.state=="brief":
			actions.push_front("order")
			actions.push_front("center_view" if g.lens.goal>70 else "scale")
		if g.state!="ticket":
			actions.push_front("influence")
	var tips={"pause":"Esc    Pausa e atalhos","phone":"C    Celular","influence":"I    Influência   %d / 100"%g.book.reputation,"order":"O    Ordem de serviço","scale":"Tab    Mapa da linha","center_view":"Tab    Voltar à rua"}
	var left=1570-50*actions.size()
	u.box(left,26,50*actions.size(),48,u.INK,Color("39535d"),8)
	var hover=""
	for i in range(actions.size()):
		var id=actions[i]
		var x=left+i*50
		var area=Rect2(x,26,50,48)
		var hot=area.has_point(u.mouse)
		u.targets.append([area,id])
		if hot:
			u.box(x+3,29,44,42,Color("224254"),u.SKY,5)
			hover=tips[id]
		var tint=u.LILAC if id=="influence" else u.SKY if id in ["scale","center_view","order"] else u.BONE
		u.symbol(id,x+25,50,21,u.GOLD if hot else tint)
		if id=="phone" and g.book.messages.size()>g.book.read_count:
			u.draw_circle(Vector2(x+36,38),5,u.GOLD)
	if hover:
		u.box(1300,83,270,41,u.INK,u.SKY,5)
		u.center(1435,110,hover,17,u.SKY)

func draw(u):
	var g=u.game
	if g.state=="brief" and g.crew.shelter.changes.reading>=0:
		visit(u,g.crew.shelter.changes)
		return
	var b=g.book
	match g.state:
		"street":
			g.market.paint_ui(u,b)
			return
		"morning": morning(u,b)
		"checkin":
			arrival(u,b,g)
			return
		"brief":
			brief(u,u.b)
			u.b=b
		"night","final": home(u,b,g.state=="final")
		"ticket": ticket(u,b)
		"depart","arrival": ride(u,b,g)
		_: cabin(u,b,g)
	tools(u,g)
	guide(u,g)
	if g.order_open:
		order(u,b)
	if g.phone:
		handset.draw(u)
	if g.influence:
		details(u,b)
	u.b=g.active_book()

func arrival(u,b,g):
	u.draw_rect(Rect2(0,0,1600,57),Color("050b10"))
	u.draw_rect(Rect2(0,735,1600,165),Color("050b10"))
	u.txt(80,36,b.REGIONS[b.region][0].to_upper()+"     /     FIM DO PLANTÃO    •    "+b.date(),16,u.GRAY)
	u.txt(1433,36,"22h15",19,u.GOLD)
	u.txt(82,792,b.REGIONS[b.region][2]+"    /    "+b.REGIONS[b.region][3],32,u.BONE,u.title)
	var details=["A chave estava no vaso. Da cozinha vem o barulho do rádio.","A última barca passa sob a janela. A recepção já apagou as luzes.","A estrada fechou com a chuva. O letreiro pisca por trás da cortina."]
	u.txt(83,839,details[b.biome()],19,u.GRAY,u.normal)
	u.btn("settle",1232,773,283,63,"Ver as contas    ↵",2,19)
	u.line(80,878,80+1440*clampf(g.t/4.2,0,1),878,u.GOLD,2)
	if g.t<.44:
		u.draw_rect(Rect2(0,0,1600,900),Color(0,0,0,1-smoothstep(0,.44,g.t)))

func daily_summary(u,b,final):
	var slips=b.summary_trips() if final else b.slips
	var ontime=0
	var safe=0
	var timed=0
	var total=0
	for s in slips:
		safe+=int(s.dead.is_empty())
		total+=s.pay
		if s.has("late"):
			timed+=1
			ontime+=int(s.late==0)
	var entire=final and not b.has_next()
	var shifts=b.DAYS_ON_DUTY*(1+b.archive.size() if entire else 1)
	total+=b.BASE*(shifts if final else 1)
	u.box(920,106,614,157)
	u.txt(953,148,"CONTRATO CONCLUÍDO    /    %d PLANTÕES"%shifts if entire else "REGIÃO CONCLUÍDA    /    "+b.REGIONS[b.region][0].to_upper() if final else "03    /    FIM DO TURNO     •     %d DESTINOS"%b.legs(),17,u.GOLD)
	u.line(951,166,1501,166)
	for j in range(3):
		var x=953+j*185
		u.txt(x,199,["NO PRAZO","SEM MORTES","SALÁRIO"][j],16,u.GRAY)
		u.txt(x,236,["%d / %d"%[ontime,timed] if timed else "—","%d / %d"%[safe,slips.size()],amount(total)][j],23,u.RED if (j==1 and safe<slips.size()) or (j==2 and total<0) else u.AQUA)

func morning(u,b):
	var zone=b.REGIONS[b.region]
	var remaining=b.needed()-b.wallet
	u.box(54,45,596,810)
	Rail.brand(u,90,116,"COOPERATIVA   /   MAQUINISTA 041")
	u.line(91,178,612,178)
	u.symbol("clock",101,210,19,u.GOLD)
	u.txt(119,216,"06h40    •    "+b.date(),17,u.GOLD)
	u.txt(449,216,"DIA %02d   /   05"%(b.shift+1),17,u.GOLD,null,160,HORIZONTAL_ALIGNMENT_RIGHT)
	u.txt(91,261,b.REGIONS[b.region][2],34,u.BONE,u.title)
	u.txt(91,291,zone[3]+"    /    "+zone[0],18,u.AQUA)
	u.paragraph(91,327,517,b.breakfast(),18)
	u.line(91,417,611,417,Color("42565a"))
	u.txt(91,453,"FAMÍLIA",16,u.GOLD)
	u.txt(243,453,"Hoje à noite    /    "+"Cantina e farmácia",16,u.GRAY,null,367,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(2):
		var x=91+265*i
		var tint=u.RED if b.illness[i] else u.AQUA
		u.symbol("med" if b.illness[i] else "heart",x+11,481,20,tint)
		u.txt(x+32,488,b.NAMES[i],20,u.BONE)
		u.txt(x+85,488,b.health(i)+("   $ %d"%b.price(i+2) if b.illness[i] else ""),17,tint)
	u.box(90,511,521,84,Color("122a30"),Color("42616a"),4)
	for i in range(3):
		var x=110+i*169
		if i:
			u.line(x-17,526,x-17,580,Color("435859"))
		u.txt(x,542,["NO BOLSO","CONTAS","FALTAM" if remaining>0 else "SOBRA"][i],15,u.GRAY)
		u.txt(x,576,u.game.consequence.money([b.wallet,b.needed(),absi(remaining)][i]),25,u.BONE if i<2 else u.RED if remaining>0 else u.AQUA)
	u.stages(90,615,521,["Preparação","Viagem","Acerto"],0)
	u.btn("training",90,683,521,46,"Treinamento da central    "+("Ligado" if u.game.training else "Desligado"),5 if u.game.training else 0,17,"order")
	u.btn("work",90,749,307,66,"Assumir o T17    ↵" if u.game.design.ready() else "Projetar ferrovia    ↵",2,21)
	if u.game.design.ready():
		u.btn("revise",411,749,200,66,"Editar linha",0,18,"work")
	else:
		u.btn("manager",411,749,200,66,"Gestão livre",0,18)
	Rail.news(u,b)
	Rail.timetable(u,b)
	u.btn("atlas",705,604,831,78,"Mapa mundial     •     "+b.NATIONS[b.biome()]+"     /     Fase %02d de 06"%(b.region+1),1,21,"scale")

func paper(u,x,y,w,h):
	u.box(x+7,y+7,w,h,Color("856344"),Color("352318"),2)
	u.box(x,y,w,h,PAPER,Color("ffeac6"),2)
	for j in range(1,18):
		u.line(x+12,y+j*h/18,x+w-12,y+j*h/18,Color("8563440c"))
	for j in range(9):
		u.draw_circle(Vector2(x+13,y+26+j*(h-52)/8),3.7,Color("604935"))
	u.line(x+26,y+10,x+26,y+h-10,Color("aa594a77"))

func overview(u,b,g):
	var w=g.world
	var k=b.selected
	var stops=w.approach.stops[k]
	u.track(w.approach.paths[k],stops[b.station(b.day)],stops[b.station(b.day+1)])
	for i in range(b.legs()+1):
		var p=w.screen(g.crew.shelter.centers[b.station(i)])
		if not Rect2(85,150,1430,563).has_point(p):
			continue
		var label=b.STOPS[b.station(i)].to_upper()
		if i>g.book.day:
			label=str(i)+"    "+label
			var width=u.bold.get_string_size(label,0,-1,21).x+42
			u.targets.append([Rect2(p.x-width*.5,p.y-62,width,41),"city_"+str(i-1)])
		u.marker(p.x,p.y-56,label,i==b.day+1)
		if i==g.book.day:
			u.box(p.x-43,p.y+5,86,32)
			u.center(p.x,p.y+27,"T17",17,u.AQUA)

func crossings(u,b,g):
	var life=g.crew.life
	for i in range(life.actors.size()):
		var obj=life.actors[i]
		if obj.visible:
			var h=[2.8,1.9,.86,.74][i]
			var p=g.world.screen(obj.global_position+Vector3.UP*h*.5)
			var size=Vector2([3.72,2.47,1.22,1.05][i],h+.55)*900/g.lens.size
			u.targets.append([Rect2(p-size*.5,size),"street"+str(i)])
	for member in b.crowd:
		var p=g.world.screen(member.actor.position)
		u.targets.append([Rect2(p.x-16,p.y-68,32,71),"neighbor"+str(member.id)])
	u.junction()

func visit(u,changes):
	var story=changes.stories[changes.reading]
	Station.badge(u,story.city,68,66)
	u.box(103,40,458,51)
	u.txt(124,73,story.destination.to_upper()+"    /    "+story.via+"    •    "+u.game.book.date(story.date),18,u.GOLD)
	u.btn("pause",1514,34,54,50,"",0,18,"pause")
	u.box(116,700,1368,166)
	u.txt(149,747,story.title,29,u.BONE,u.title)
	u.paragraph(150,787,855,story.detail,20)
	u.line(1034,722,1034,843)
	u.btn("previous_visit",1070,720,70,47,"←",0,22)
	u.center(1260,751,"LOCAL   %d / %d"%[changes.reading+1,changes.stories.size()],16,u.AQUA)
	u.btn("next_visit",1380,720,70,47,"→",0,22)
	u.btn("return_view",1070,787,380,56,"F    Voltar ao desvio",2,19,"back")

func changes_on_map(u,b,g):
	var changes=g.crew.shelter.changes
	if changes.stories.is_empty():
		return
	var idx=changes.latest(b.station(b.day+1))
	var story=changes.stories[idx]
	var text="O que mudou    ›"
	u.btn("revisit",700,29,276,53,text,0,17,"order")
	if u.at(u.mouse)=="revisit":
		u.box(700,91,356,48)
		u.txt(719,122,story.title,19,u.GOLD)
	if g.lens.size>=55:
		return
	for j in range(changes.stories.size()):
		var point=changes.stories[j].spot
		var p=g.world.screen(point+Vector3(0,2.22,2.1))
		if Rect2(0,94,1600,610).has_point(p):
			var size=Vector2(4.6,2.86)*900/g.lens.size
			u.targets.append([Rect2(p-size*.5,size),"visit_"+str(j)])

func brigade_notice(b):
	var team=b.brigade()
	var name=["A","D"][team.x]+"  "+b.lane(team.x)
	if b.shield(team.x):
		return name+" livre"
	return name+" libera em %d min"%(team.y-b.signal_wait)

func brief(u,b):
	var g=u.game
	var current=b==g.book
	var far=g.lens.size>=55
	changes_on_map(u,b,g)
	if far:
		overview(u,b,g)
	else:
		crossings(u,b,g)
	Station.stops(u,b)
	if b.brigade().x>=0:
		u.box(30,659,560,53,u.INK,Color("c98c59"),4)
		u.symbol("guard",58,685,22,u.GOLD)
		u.txt(80,692,"BRIGADA",16,u.GOLD)
		u.txt(177,692,brigade_notice(b)+" de espera no sinal",17,u.BONE)
	for i in range(b.count_people()):
		var who=b.name_card(i)[0]
		if b.contacts.has(who):
			u.box(606,659,716,53,u.INK,Color("a87951"),4)
			u.symbol("heart",636,685,19,u.GOLD)
			u.txt(661,692,who+"    /    "+b.contacts[who].note,18,u.BONE)
			break
	u.targets.append([Rect2(30,731,1540,145),"panel"])
	u.box(30,731,1540,145)
	u.txt(55,762,("PARTIDA" if current else "PRÉVIA")+"   "+b.HOURS[b.day]+"    /    "+b.assignment().to_upper(),15 if b.last_leg() else 16,u.GOLD if current else u.AQUA)
	u.txt(55,801,b.destination()+" até "+b.deadline(),27,u.BONE,u.title)
	u.paragraph(55,830,392,b.bulletin(),17)
	u.line(466,752,466,855)
	u.lever.draw(u,Vector2(749,830))
	u.line(1033,752,1033,855)
	u.txt(1056,771,"Chega "+b.formatted(b.arrival_time()),22,u.GOLD)
	u.symbol("clock",1066,799,18,u.SKY)
	u.txt(1084,806,"Sem vítimas  $ %d"%b.safe_pay(),17,u.AQUA)
	var secured=g.book.project.get("signals",false)
	u.symbol("guard" if secured else "warning",1066,837,17,u.AQUA if secured else u.RED)
	u.txt(1084,843,"Sinal protegido" if secured else "20% de falha → A",16,u.AQUA if secured else u.RED)
	var waiting=current and g.dwell_left>0
	var next=("Partir para " if current else "Voltar a ")+g.book.destination()+"   ↵"
	u.btn("" if waiting else "assume",1242,761,303,60,"Parada   %.1f s"%g.dwell_left if waiting else next,3 if waiting else 2 if current else 0,19,"clock" if waiting else "assume" if current else "back")
	u.center(1394,851,"T17 em "+g.book.origin() if current else "Via marcada   •   T17 parado",16,u.GRAY if current else u.AQUA)
	hover_cards(u,b,g)

func order(u,b):
	u.targets.clear()
	u.draw_rect(Rect2(0,0,1600,900),Color("03131996"))
	u.targets.append([Rect2(626,0,974,900),"order"])
	var x=98
	paper(u,50,47,576,801)
	u.draw_rect(Rect2(78,68,526,82),BLUE)
	u.draw_texture_rect(u.ICON,Rect2(90,77,64,64),false)
	u.txt(170,108,"Railcist Roads",32,u.BONE,u.title)
	u.txt(171,133,"DEFESA CIVIL    /    SETOR 17",15,u.GOLD)
	u.txt(x,192,"ORDEM DE SERVIÇO    •    0%d / 05"%(b.shift+1),17,RUST)
	u.txt(458,192,b.date(),17,DIM)
	u.txt(x,246,"Conselho Ferroviário",38,BLUE,u.title)
	u.txt(x,280,"T17   •   Malote das "+b.HOURS[b.legs()-1]+"    /    "+b.mail()[0],18,BLUE)
	u.line(x,300,581,300,RULE,2)
	var row=""
	var y=336
	for word in b.dispatch_note().split(" "):
		if u.normal.get_string_size(row+word,0,-1,20).x>488:
			u.txt(x,y,row,20,BLUE,u.normal)
			row=""
			y+=28
		row+=word+" "
	u.txt(x,y,row,20,BLUE,u.normal)
	u.line(x,420,581,420,RULE)
	u.txt(x,456,"Diária  $ 9    •    No horário e sem vítimas  $ 12",20,BLUE)
	u.txt(x,489,"Morte   − $ 6 por vítima e perde o valor do trem",18,RUST)
	u.txt(x,522,"± $ 2 por minuto   •   Freio +3 min   •   1 guarda por dia",18,BLUE)
	u.box(88,548,505,150,BLUE,BLUE,3)
	u.txt(108,581,"SMS   •   ANA      /      "+b.messages.back()[1],16,u.AQUA)
	u.paragraph(108,613,461,b.messages.back()[2],18)
	u.txt(x,735,"No bolso   $ %d      /      Contas previstas   $ %d"%[b.wallet,b.needed()],19,BLUE)
	u.btn("order",91,761,300 if b.day==0 else 500,60,"Voltar ao mapa    ↵",2,20,"back")
	if b.day==0:
		u.btn("revise",404,761,187,60,"Editar ferrovia",0,17)

func cabin(u,b,g):
	var choosing=g.state in ["inspect","switch"]
	var read=g.state=="inspect"
	if read:
		crossings(u,b,g)
	elif choosing or g.state=="cross":
		u.junction()
	u.box(30,25,888,89)
	Station.badge(u,b.station(b.day+1),64,69)
	u.txt(96,60,b.destination()+"   •   "+b.lane(b.selected),20)
	u.txt(96,91,b.event_name(),19,u.GRAY,u.title)
	u.line(364,38,364,100)
	timing(u,b,388,38,g.state=="cross")
	if read:
		var fraction=clampf(g.t/g.watch_limit(),0,1)
		for j in range(3):
			var x=391+169*j
			u.line(x,107,x+161,107,Color("395258"),4)
			u.line(x,107,x+161*(1-clampf(fraction*3-j,0,1)),107,u.GOLD,4)
	if not choosing:
		if g.consequence.kind in ["fine","brake"]:
			return
		u.box(460,766,680,86)
		u.center(800,819,"Sinal fechado    /    Aguardando a saída dos moradores" if g.state=="red" else b.destination()+"   /   "+b.lane(b.selected)+"    •    Chave travada",22,u.GOLD)
		return
	var seconds=maxf(0,g.watch_limit()-g.t) if read else g.time_left
	var total=g.watch_limit() if read else g.last_signal()
	var danger=b.risk(b.selected)
	var alert=u.RED if danger else u.AQUA
	u.box(160,685,1280,192)
	var held=g.training_hold()
	var dial_color=u.GOLD if read else alert
	u.txt(188,722,"TREINAMENTO" if held else "APROXIMAÇÃO" if read else "ÚLTIMO SINAL",16,dial_color)
	Rail.dial(u,216,762,seconds/total,dial_color,held)
	u.txt(259,774,"Pausa" if held else "%.1f s"%seconds,31,dial_color)
	u.lever.draw(u)
	var reporting=b.reports.has(b.name_card(b.selected)[0])
	var ready=read and b.has_guard() and (danger>0 or reporting)
	u.line(188,813,1410,813,Color("475357"))
	if read:
		if ready:
			u.btn("guard",927,709,224,55,"G   Chamar guarda",5,18)
		else:
			if b.guard>=0:
				u.symbol("guard",962,736,24,u.AQUA)
				u.txt(987,743,"Via protegida",18,u.AQUA)
			else:
				u.center(1039,743,"Guarda disponível" if b.has_guard() else "Guarda em serviço",18,u.GRAY)
		u.center(1039,795,("Verifica a denúncia" if b.guard==-1 and b.reports.has(b.name_card(b.selected)[0]) else "Libera a via ativa") if ready else b.lane(b.guard) if b.guard>=0 else "Via já livre" if b.has_guard() else "Volta amanhã",16,u.GRAY)
		u.btn("release",1164,709,247,55,"Enter   Último sinal",4 if danger else 2,17)
		u.center(1287,795,"Avançar sem esperar",16,u.GRAY)
		u.txt(188,851,"Falha de sinal    /    Via A" if b.failed else b.service(),18,u.RED if b.failed else u.BONE)
		u.symbol("clock",634,844,19,u.GOLD)
		u.txt(655,851,"Espera   +%d min"%b.signal_wait,17,u.GOLD)
		var team=b.brigade()
		if team.x>=0 and not (b.failed and team.x==1):
			u.txt(927,851,"Brigada   •   "+brigade_notice(b),18,u.AQUA if b.shield(team.x) else u.GOLD)
		else:
			u.txt(927,851,"Espaço freia no último sinal" if danger else "Passagem liberada",18,u.GRAY if danger else u.AQUA)
	else:
		if danger:
			u.btn("halt",966,709,412,55,"Espaço    Frear agora",4,21)
			u.center(1172,795,"Salva todos   •   "+b.formatted(b.arrival_time(b.selected,true))+"   •   "+amount(b.safe_pay(b.selected,true)),17,u.AQUA)
			u.line(188,689,188+1220*seconds/total,689,u.RED,5)
		else:
			u.symbol("check",1000,748,31,u.AQUA)
			u.txt(1031,757,"Via livre",26,u.AQUA)
		var tip="Passagem liberada" if not danger else "Falha na chave    /    Via A" if b.failed else b.lane(b.selected)+"    /    Travessia ocupada"
		var other=b.alternative()
		if other>=0:
			tip=["A","D"][other]+"   "+b.lane(other)+" livre    •    "+b.formatted(b.arrival_time(other))+"    "+amount(b.safe_pay(other))
		u.txt(188,850,tip,21,u.AQUA if other>=0 else alert)
		u.txt(765,850,"Se seguir   •   "+deaths(danger)+"    "+amount(-danger*b.DEATH_FINE)+"   /   "+points(b.influence_change(danger)) if danger else ("Parada segura    " if b.stopped else "Passagem segura    ")+amount(b.safe_pay()),20,alert)
	if read or (b.cases and not b.stopped):
		if b.cases:
			for k in range(2):
				var x=168+641*k
				var card=b.name_card(k)
				var active=k==b.selected
				var hot=read and Rect2(x,560,622,109).has_point(u.mouse)
				u.box(x,560,622,109,Color("142d35") if hot else u.INK,u.GOLD if active else u.SKY if hot else Color("466268"))
				if active:
					u.line(x+5,573,x+5,656,u.GOLD,4)
				u.txt(x+23,595,(["A    ","D    "][k]+b.lane(k).to_upper())+"     /     "+card[0].to_upper(),17,u.GOLD if active else u.GRAY)
				if read:
					u.symbol("order",x+590,589,19,u.SKY)
				u.paragraph(x+23,628,576,card[3]+" "+("Há mais gente na via." if b.risk(k)>1 else ""),17)
				if read:
					u.targets.append([Rect2(x,560,622,109),"person"+str(k)])
		elif b.crowd.size():
			var groups=[]
			for m in b.crowd:
				if m.inside and not b.shield(m.lane) and not groups.has(m.group):
					groups.append(m.group)
			if not groups.is_empty():
				u.box(342,615,916,50)
				u.center(800,647,"Na passagem    •    "+"    /    ".join(groups.slice(0,2)),17,u.GOLD)
	if read:
		hover_cards(u,b,g)

func hover_cards(u,b,g):
	var action=u.at(u.mouse)
	if action.begins_with("visit_"):
		var story=g.crew.shelter.changes.stories[int(action.trim_prefix("visit_"))]
		var x=1159 if u.mouse.x<800 else 42
		u.box(x,310,389,105)
		u.txt(x+20,350,story.title,22,u.GOLD)
		u.txt(x+20,388,"Ver o que mudou    ›",18,u.AQUA)
	if action.begins_with("street"):
		var life=g.crew.life
		var i=int(action.right(1))
		var x=1159 if u.mouse.x<800 else 42
		u.box(x,310,389,162)
		u.txt(x+20,349,life.label(i)+"    /    "+b.lane(life.lanes[i]),20,u.GOLD)
		u.paragraph(x+20,385,343,life.activity(i),17)
		u.txt(x+20,451,"Clique para aproximar    •    F para voltar",16,u.AQUA)
	if action.begins_with("neighbor"):
		var row=g.neighborhood.story(int(action.trim_prefix("neighbor")))
		u.box(42,310,382,160)
		u.txt(63,351,row[0],24,u.GOLD)
		u.txt(63,386,row[1]+"   /   "+row[3],17)
		u.txt(63,436,"Clique para ler a história e pausar",16,u.AQUA)
	if action.begins_with("person"):
		var bio=b.name_card(int(action.right(1)))
		u.box(42,310,382,205)
		u.txt(63,351,bio[0]+"   /   "+str(bio[1]),24,u.GOLD)
		u.txt(63,382,bio[2],18)
		u.paragraph(63,421,336,bio[3],18)
		u.txt(63,490,"Clique para ler  ›",16,u.GOLD)

func booking_result(s):
	if not s.has_next:
		return "Último serviço concluído"
	var unit="passageiro" if s.forecast_after==1 else "passageiros"
	if s.forecast_before==s.forecast_after:
		return "%d %s  •  sem mudança"%[s.forecast_after,unit] if s.forecast_after else "Nenhuma reserva prevista"
	return "%d → %d %s"%[s.forecast_before,s.forecast_after,unit]

func ticket(u,b):
	var s=b.slips.back()
	var city=b.station(b.day+1)
	var died=not s.dead.is_empty()
	var ink=RUST if died else Color("135d53")
	var delta=s.after-s.before
	var effect=u.game.consequence
	var time=u.game.t
	# Uma via impressa para o trecho encerrado e um canhoto para o próximo.
	u.draw_texture_rect(u.fog,Rect2(0,259,1600,641),false)
	u.box(134,303,1332,553,Color("0b1d22"),u.COPPER,7)
	paper(u,134,303,819,550)
	u.draw_rect(Rect2(179,327,743,50),BLUE)
	Station.badge(u,city,208,352)
	u.txt(245,359,"T17    /    COMPROVANTE DE VIAGEM     •     "+b.date(),17,u.BONE)
	u.txt(776,359,"TRECHO  %d / %d"%[b.day+1,b.legs()],17,u.GOLD)
	u.txt(179,431,"Chegada a "+s.destination,39,BLUE,u.title)
	u.txt(180,468,b.origin()+"   "+b.HOURS[b.day]+"     →     "+s.arrived+"     •     Via "+s.via,20,DIM)
	var stamp=RUST if died or s.late else Color("27615b")
	var scale=1.0+.16*(1.0-smoothstep(.05,.33,time))
	u.draw_set_transform(Vector2(808,431),-.054,Vector2.ONE*scale)
	u.draw_rect(Rect2(-103,-36,206,72),stamp,false,3)
	u.draw_rect(Rect2(-98,-31,196,62),stamp,false,1)
	u.center(0,-2,"OCORRÊNCIA" if died else "ATRASO  %d MIN"%s.late if s.late else "%d MIN ANTES"%s.margin if s.margin else "NO PRAZO",20,stamp)
	u.center(0,20,"Limite   "+b.deadline(),16,stamp)
	u.draw_set_transform(Vector2.ZERO)
	u.line(179,492,921,492,RULE,2)
	u.symbol("warning" if died else "guard",199,531,30,ink)
	u.txt(232,540,deaths(s.dead.size())+" na travessia" if died else "Freada de emergência" if s.stop else "Travessia segura",28,ink,u.title)
	if s.failed:
		u.txt(664,538,"Falha de sinal   •   Via A",19,RUST)
	var reason=""
	if died:
		reason=", ".join(s.dead.slice(0,2))+(" e mais %d"%(s.dead.size()-2) if s.dead.size()>2 else "")
		reason+="   •   Sem pagamento pelo trecho."
	else:
		reason="Freio +3 min." if s.stop else "Via liberada pelo guarda." if s.guard==s.lane else "Brigada liberou a via." if s.get("brigade",false) else "Passagem livre."
		if s.get("wait_minutes",0)>0:
			reason+=" Espera +%d min."%s.wait_minutes
		reason+="   "+("Bônus de $ %d por antecipação."%(s.pay-b.TRAIN_PAY-s.get("premium",0)) if s.margin>0 else "Desconto de $ %d pelo atraso."%(b.TRAIN_PAY+s.get("premium",0)-s.pay) if s.late else "Pagamento integral no horário.")
	u.txt(180,568 if s.radio else 577,reason,19,BLUE,u.normal)
	if s.radio:
		u.txt(180,598,"RÁDIO   •   "+s.radio,18,RUST)
	u.line(179,611,921,611,RULE)
	u.line(551,623,551,741,RULE)
	u.txt(180,642,"MULTA   •   $ %d POR VÍTIMA"%b.DEATH_FINE if died else "BASE $ %d   •   ROTA +$ %d"%[b.TRAIN_PAY,s.get("premium",0)],17,DIM)
	u.txt(180,690,amount(s.pay),35,ink)
	u.txt(180,726,"Salário    "+effect.money(b.wage()-s.pay)+"  →  "+effect.money(b.wage()),20,BLUE)
	u.txt(584,642,"INFLUÊNCIA   •   %d / 100"%s.after,17,DIM)
	u.txt(584,690,points(delta) if delta else "Sem mudança",31,ink if delta else BLUE)
	u.txt(584,726,"%d → %d pontos"%[s.before,s.after] if delta else "Já estava em zero" if died else "Já estava no máximo",19,BLUE)
	u.line(179,756,921,756,RULE)
	u.txt(180,793,"RESERVAS   •   "+s.forecast_time.to_upper() if s.has_next else "FIM DO CONTRATO",16,DIM)
	u.txt(180,823,booking_result(s),21,BLUE)
	u.btn("influence",671,777,250,51,"I    Ver histórico",0,18)
	continuation(u,b,time)

func continuation(u,b,time):
	var last=b.last_leg()
	var remain=maxf(0,b.dwell()-time)
	u.txt(993,354,"FIM DO PLANTÃO" if last else "PRÓXIMA PARADA",17,u.GOLD)
	for j in range(b.legs()):
		u.line(1334+31*j,347,1358+31*j,347,u.AQUA if j<=b.day else Color("40555b"),5)
	if last:
		var s=b.slips.back()
		u.symbol("dispatch",1011,395,30,u.AQUA)
		u.txt(1047,406,b.REGIONS[b.region][2],29,u.BONE,u.title)
		u.txt(993,450,"Salário do dia    "+u.game.consequence.money(b.wage()),22,tone(u,b.wage()))
		u.txt(993,486,b.mail()[0]+"   •   "+("Entregue" if s.delivery else "Retido" if s.dead else "Em atraso"),18,u.AQUA if s.delivery else u.RED)
	else:
		var leg=b.day+1
		Station.badge(u,b.station(leg+1),1012,395)
		u.txt(1047,406,b.destination(leg),31,u.BONE,u.title)
		u.txt(993,450,"Saída "+b.HOURS[leg]+"     →     Até "+b.deadline(leg),21,u.AQUA)
		u.txt(993,486,("Malote   •   "+b.mail()[0] if leg==b.legs()-1 else b.LOADS[leg])+"   •   Via "+b.lane(b.routes[leg],leg),17,u.GRAY)
	u.line(993,511,1431,511,Color("43565b"))
	var sms=b.messages.back()
	u.txt(993,546,"ANA    •    "+sms[1],16,u.AQUA)
	u.btn("phone",1272,523,159,37,"C    Celular",0,16)
	u.paragraph(993,588,438,sms[2],18)
	u.line(993,659,1431,659,Color("43565b"))
	var c=u.game.choices
	var vals=c.others if c.others else c.local
	if vals:
		var n=vals[c.TOTAL]
		if n==1 and not c.others:
			u.txt(993,710,"Primeira escolha neste PC",17,u.GRAY)
		else:
			u.txt(993,690,("Comunidade" if c.others else "Neste PC")+"   •   %d "%n+("viagem" if n==1 else "viagens"),16,u.GRAY)
			u.txt(993,723,"A  %.0f%%     D  %.0f%%"%[100.0*vals[c.A]/n,100.0*vals[c.D]/n],19,u.LILAC)
		u.btn("compare",1222,679,209,51,"Ver escolhas" if n==1 and not c.others else "Comparar escolhas",0,17)
	if not last:
		u.btn("survey_next",993,766,438,62,"Ver "+b.destination(b.day+1)+" no mapa    ↵",2,20)
	elif remain>0:
		u.btn("",993,766,438,62,"Parada obrigatória   %.1f s"%remain,3,19)
		u.line(993,829,993+438*time/b.dwell(),829,u.GOLD,3)
	else:
		u.btn("dispatch",993,766,438,62,"Passar nas lojas    ↵",2,19)

func home(u,b,final):
	daily_summary(u,b,final)
	u.box(54,53,596,794)
	u.txt(91,101,b.REGIONS[b.region][2].to_upper()+"    /    "+b.REGIONS[b.region][3].to_upper()+"    •    22h15",17,u.GOLD)
	u.txt(91,154,("Fim da estadia" if b.has_next() else "Fim do contrato") if final else "Acerto da noite   /   %d"%[b.shift+1],34,u.BONE,u.title)
	u.line(91,178,610,178)
	if final:
		u.game.dossier.preview(u,b)
		var journeys=b.summary_trips()
		var names=b.dead(journeys)
		u.txt(91,219,"%d trechos    /    %d %s    /    Saldo   %s"%[journeys.size(),names.size(),"morte" if names.size()==1 else "mortes",u.game.consequence.money(b.wallet)],22,u.RED if names else u.AQUA)
		u.paragraph(91,264,512,b.ending(),20)
		u.line(91,367,610,367)
		u.txt(91,404,"FAMÍLIA   /   "+("Lia   "+b.health(0)+"      •      Ana   "+b.health(1)).to_upper(),17,u.GOLD)
		u.txt(91,449,"Noites sem aluguel   %d     /     Sem jantar   %d"%[b.missed(0),b.missed(1)],19)
		u.txt(91,493,"Sem remédio    •    Lia  %d     /     Ana  %d"%[b.missed(2),b.missed(3)],19)
		u.txt(91,533,b.delivery_record(),19,u.AQUA)
		u.txt(91,572,"NOMES NO REGISTRO DE ÓBITOS",16,u.GOLD)
		u.paragraph(91,603,510,"Nenhum." if names.is_empty() else "   •   ".join(names.slice(0,18))+(" e mais %d."%(names.size()-18) if names.size()>18 else ""),16)
		Rail.brand(u,859,772,"T17   /   "+("TRANSFERÊNCIA EM "+b.destination(b.legs()-1).to_upper() if b.has_next() else "FEVEREIRO DE 1998   •   FIM"))
		u.btn("atlas" if b.has_next() else "restart",91,749,281,62,"Mapa mundial    ↵" if b.has_next() else "Novo contrato",2,19)
		u.btn("manager",385,749,226,62,"Gestão livre")
		return
	u.txt(91,218,"Salário    "+amount(b.wage()),22,u.AQUA if b.wage()>=0 else u.RED)
	u.symbol("wallet",385,210,21,u.GOLD)
	u.txt(409,218,"Saldo    "+u.game.consequence.money(b.wallet),21,u.BONE if b.wallet>=0 else u.RED)
	u.txt(91,255,"Diária fixa",17,u.GRAY)
	u.txt(514,255,amount(b.BASE),17,u.GRAY)
	for i in range(b.legs()):
		var s=b.slips[i]
		var y=284+29*i
		u.txt(91,y,s.get("arrived",b.HOURS[i])+"    "+s.destination,17,u.GRAY)
		var status="Atraso de %d min"%s.late if s.get("late",0)>0 else "%d min antes"%s.margin if s.get("margin",0)>0 else "No prazo"
		u.txt(282,y,deaths(s.dead.size()) if s.dead else status,17,u.RED if s.dead or s.get("late",0)>0 else u.AQUA)
		u.txt(514,y,amount(s.pay),18,u.RED if s.dead.size() else u.BONE)
	u.line(91,362,610,362)
	u.txt(91,395,"CONTAS DA FAMÍLIA",17,u.GOLD)
	u.txt(338,395,"$ %d de $ %d marcados"%[b.total_cost(),b.needed()],17,u.AQUA if not b.unpaid() else u.GRAY,null,272,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(4):
		var y=413+i*64
		var on=b.expenses[i]
		var due=b.price(i)
		var giver=b.favor_from(i)
		var label=b.EXPENSES[i]+("    $ %d"%due if due else "    grátis" if giver else "")
		var affordable=b.can_choose(i)
		u.btn("bill"+str(i) if b.regular_price(i) else "",91,y,238,52,label,5 if on else 0 if affordable else 3,18,"check" if on else ["dispatch","meal","med","med"][i])
		var desc=["Quarto garantido","Mesa servida","Lia vai tomar o remédio","Ana vai tomar o remédio"][i] if on else ["Aluguel em aberto","Família sem jantar","",""][i]
		if i>1:
			if not due:
				desc=b.NAMES[i-2]+" está bem"
			elif not on:
				desc=b.health(i-2)+"   •   sem remédio"
		if giver:
			u.txt(350,y+19,desc,16,u.AQUA if on else u.RED,u.normal)
			u.txt(350,y+41,("Cortesia de " if not due else "−$ %d de "%b.SAVING)+giver,16,u.GOLD)
		else:
			u.txt(350,y+32,desc,17,u.AQUA if on or not due else u.RED,u.normal)
	u.line(91,676,610,676)
	var net=b.wallet-b.total_cost()
	u.txt(91,716,("Sobra   $ %d"%net) if net>=0 else "Dívida   $ %d"%(-net),23,u.GOLD)
	u.btn("shops",376,690,234,43,"Voltar às lojas",0,17,"back")
	var count=b.unpaid()
	u.btn("sleep",91,749,520,62,"Dormir e salvar" if not count else "Dormir com 1 conta em aberto" if count==1 else "Dormir com %d contas em aberto"%count,2,20)
	u.box(704,716,832,151)
	var msg=b.localize(b.conversation())
	u.paragraph(729,753,787,msg,18)
	u.line(729,793,1507,793,Color("405255"))
	var names=b.dead(b.slips)
	u.txt(729,827,"RÁDIO NARA",16,u.GOLD)
	u.paragraph(859,827,647,b.delivery_notice() if names.is_empty() else "Mortes de hoje    •    "+", ".join(names.slice(0,4))+(" e mais %d."%(names.size()-4) if names.size()>4 else "."),17)

# A central acompanha as ações reais do primeiro plantão. A moldura usa o
# próprio alvo de clique para continuar alinhada quando o HUD muda.
func guide(u,g):
	var b=g.book
	if g.phone or g.influence or g.order_open or g.paused or g.details>=0 or g.citizen>=0:
		return
	if not g.training:
		return
	var step=0
	var title=""
	var msg=""
	var focus=""
	var x=30
	var y=97
	match g.state:
		"brief":
			if g.lens.size<55 and g.crew.sign_dir<0:
				x=1164
				y=140
			if g.survey!=b:
				title="Prévia   •   "+g.survey.destination()
				msg="A via escolhida fica marcada. Volte a "+b.destination()+" para partir."
				focus="assume"
			elif g.lens.size>=55:
				title="Mapa da linha"
				msg="O trecho em ouro é o selecionado. Abra uma cidade para ver a travessia."
				focus="city_"+str(b.day)
			elif b.day>0:
				title="Próxima parada   •   "+b.destination()
				msg="O guarda já foi usado. Na sirene, confira se a via liberou. Se houver gente, freie com Espaço." if not b.has_guard() else "Você ainda pode chamar o guarda na aproximação. A ocupação pode mudar na sirene."
				if b.brigade().x>=0:
					msg="Na aproximação, aguarde a brigada. Enter encerra a espera. Se a via continuar ocupada, freie no último sinal."
			elif not g.read_profile and not g.set_route:
				step=2
				title="Conhecer a travessia"
				msg="O T17 está parado. Clique no nome de um morador para conhecer sua história."
				focus="person0"
			elif not g.set_route:
				step=3
				title="Escolher a via"
				msg="Compare os horários sob A e D. Gire a manivela ou aperte a tecla da via desejada."
				focus="crank"
			else:
				step=4
				title="Via "+b.lane(b.selected)+" marcada"
				msg="Confira a hora de chegada. Parta quando quiser. Ainda dá para mudar a via na viagem."
				focus="assume"
		"depart":
			if b.day!=0:
				return
			y=159
			step=5
			title="A caminho do sinal"
			msg="O trem segue pela via A. A chave falhou, mas o guarda e o freio funcionam." if b.failed else "Cada minuto de folga vale $ 2. No sinal, cada faixa que se apaga soma 1 min à viagem."
			focus="advance"
		"inspect","switch","red":
			x=1164 if g.crew.sign_dir<0 else 38
			y=124
			if g.state=="red":
				title="Freio acionado"
				msg="A via está esvaziando. Frear soma 3 minutos. Este trecho rende $ %d."%b.safe_pay()
			elif g.state=="switch":
				var other=b.alternative()
				if other>=0:
					title=b.lane(other)+" livre   •   "+["A","D"][other]
					msg="Mude de via para chegar às "+b.formatted(b.arrival_time(other))+". Frear também salva todos e soma 3 min."
					focus=["left","right"][other]
				elif b.risk(b.selected):
					title="Último sinal   •   Via ocupada"
					msg="Freie agora com Espaço para evitar o atropelamento."
					focus="halt"
				else:
					title="Passagem liberada"
					msg="Mantenha esta via até a chave travar."
			elif b.brigade().x>=0 and not b.failed:
				title=brigade_notice(b)
				msg="Selecione a via livre e avance com Enter." if b.shield(b.brigade().x) else "Espere o sino antes de apertar Enter. Cada faixa no relógio vale um minuto."
			elif g.training_hold():
				step=6
				title="Sinal em espera"
				msg="Chame o guarda com G para liberar a via. Só há um por dia. Sem ele, freie com Espaço no último sinal."
				focus="guard"
			elif b.day==0 and b.guard>=0:
				title="Guarda na via "+b.lane(b.guard)
				msg="Mantenha a via livre até o trem passar. Nas próximas paradas, o tempo corre sozinho." if not b.risk(b.selected) else "O guarda só liberou a via "+b.lane(b.guard)+". Volte a ela para evitar o atropelamento."
				focus="release" if not b.risk(b.selected) else ["left","right"][b.guard]
			else:
				return
		"night":
			x=920
			y=288
			step=7
			title="Fechar o dia"
			if b.unpaid():
				msg="Marque as contas que puder pagar. Confira a sobra antes de dormir."
				for i in range(4):
					if not b.expenses[i] and b.can_choose(i):
						focus="bill"+str(i)
						break
				if not b.expenses[1] and not b.price(1):
					msg="O jantar é cortesia. Volte à cantina e coloque a refeição na sacola antes de dormir."
					focus="bill1"
				elif not focus:
					msg="O saldo não cobre mais despesas. Reveja as escolhas ou durma com as contas em aberto."
					focus="sleep"
			else:
				msg="Contas cobertas. Durma para salvar o contrato e começar o próximo turno."
				focus="sleep"
		_:
			return
	if focus:
		for i in range(u.targets.size()-1,-1,-1):
			var target=u.targets[i]
			if target[1]==focus:
				var rect=target[0].grow(5)
				if rect.position.y>80 or g.state=="brief" and focus.begins_with("city"):
					u.draw_rect(rect,u.AQUA,false,2,true)
				break
	u.targets.append([Rect2(x,y,402,139),"panel"])
	u.box(x,y,402,139,Color("0b1d22f6"),Color("598a84"),6)
	u.txt(x+19,y+29,"CENTRAL    /    TREINAMENTO",14,u.AQUA)
	if step>0:
		title="%02d   •   "%step+title
		for i in range(7):
			u.line(x+219+i*11,y+24,x+227+i*11,y+24,u.AQUA if i<step else Color("40555b"),4)
	u.btn("training",x+311,y+8,80,29,"Pular",0,15)
	u.txt(x+19,y+59,title,20,u.GOLD)
	u.paragraph(x+19,y+84,367,msg,17)
