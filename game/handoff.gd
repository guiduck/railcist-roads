extends RefCounted
# A ação já foi confirmada. Só a apresentação ocupa tempo, sem avançar o plantão.
const DISPATCH=[
	"A chuva levou a ponte velha. Os bairros que entrarem na sua planta voltam a receber o trem.",
	"A sirene das forjas marca a troca de turno. Os operários do vale dependem desta linha.",
	"A neve fechou a estrada da serra. Hoje a escola espera o primeiro trem de mantimentos.",
	"A central pediu um corredor pelo gelo. Um minuto a mais na subida pode custar o malote.",
	"O pátio voltou a fundir cobre. As vilas disputam uma parada com os cargueiros da fábrica.",
	"A maré já cobriu a estrada. Esta é a última linha antes da nossa volta a Linhai."
]
var enabled=false
var active=false
var elapsed=0.0
var duration=0.0
var old_frame
var planning=false
var heading=""
var location=""
var line=""
var detail=""

func begin(g,previous,next):
	finish()
	if not enabled or not g.working:
		return
	planning=next=="project" and previous in ["morning","brief"]
	if not planning and not (next=="brief" and previous in ["morning","project"]):
		return
	var b=g.book
	var built=previous=="project"
	var revision=not b.project.is_empty()
	active=true
	elapsed=0.0
	duration=3.9 if planning or built else 2.35
	location=b.REGIONS[b.region][0].to_upper()+"     /     "+b.date()+"     •     "+("07h15" if planning else b.HOURS[0])
	if planning:
		heading="Revisão do traçado" if revision else "A mesa de projetos"
		line="O T17 ainda está na plataforma. A equipe aguarda sua nova planta antes de abrir a linha." if revision else DISPATCH[b.region]
		detail="Verba da cooperativa    $ "+g.ui.money(b.cash+g.design.paid)+"      /      "+b.origin()+"   →   "+b.destination(b.legs()-1)
	else:
		heading="Linha entregue à operação" if built else "De volta à cabine"
		line="A equipe assentou os trilhos. Agora é você quem leva o T17 pelo caminho que desenhou." if built else "O T17 sai de "+b.origin()+". A linha é a mesma, mas o movimento na passagem mudou."
		var first=b.destination(0)
		var signal_status="Sinais instalados" if g.design.signals else "Sinais básicos"
		var length=("%d m    •    "%b.project.map.length) if b.project.has("map") else ""
		detail=length+signal_status+"      /      Primeira parada    "+first+" até "+b.deadline(0)
	if DisplayServer.get_name()!="headless":
		var frame=g.get_viewport().get_texture().get_image()
		if frame and not frame.is_empty():
			old_frame=ImageTexture.create_from_image(frame)

func finish():
	active=false
	old_frame=null

func tick(dt):
	elapsed+=minf(dt,.1)
	if elapsed>.64:
		old_frame=null
	if elapsed>=duration:
		finish()

func draw(u):
	u.targets.clear()
	var full=Rect2(0,0,1600,900)
	var fade=smoothstep(0,.63,elapsed)
	var out=smoothstep(duration-.48,duration,elapsed)
	if old_frame:
		u.draw_texture_rect(old_frame,full,false,Color(1,1,1,1-fade))
	u.draw_rect(full,Color(.012,.044,.06,(1-out)*(.81-.47*smoothstep(.55,1.63,elapsed))*smoothstep(0,.35,elapsed)))
	var a=smoothstep(.19,.61,elapsed)*(1-out)
	if a<=0:
		return
	var y=598+24*(1-a)
	var tint=u.GOLD if planning else u.AQUA
	if planning:
		var desk=u.game.desk
		var b=u.game.book
		for j in [0,b.legs()]:
			var stop=b.station(j)
			var center=desk.screen(u,desk.plan.center(stop))
			var amount=smoothstep(.32 if j==0 else .92,.86 if j==0 else 1.46,elapsed)*(1-out)
			var ink=Color(tint,amount)
			u.draw_arc(center,18+13*(1-amount),0,TAU,32,ink,3,true)
			u.draw_circle(center,6,ink)
			u.line(center.x,center.y-19,center.x,center.y-62,ink,2)
			u.draw_rect(Rect2(center.x-106,center.y-116,212,55),Color(u.INK,.95*amount))
			u.center(center.x,center.y-81,("De " if j==0 else "Até ")+b.STOPS[stop],19,ink)
	u.draw_rect(Rect2(0,y,1600,320),Color(.023,.071,.084,.97*a))
	u.draw_rect(Rect2(0,0,1600,67*a),Color(.023,.071,.084,a))
	u.line(0,y,1600,y,Color(tint,.26*a),3)
	u.line(0,y,1600*elapsed/duration,y,Color(tint,a),3)
	u.txt(64,44,location,19,Color(u.BONE,a))
	u.txt(1265,44,"Enter   /   Continuar",17,Color(u.GRAY,a),null,264,HORIZONTAL_ALIGNMENT_RIGHT)
	u.symbol("work" if planning else "assume",134,y+129,88,Color(tint,a))
	u.line(221,y+43,221,y+241,Color(tint,.53*a),2)
	u.txt(268,y+59,"ENGENHARIA DE VIA     /     COOPERADO 041" if planning else "SERVIÇO DE LINHA     /     MAQUINISTA 041",18,Color(tint,a))
	u.txt(266,y+121,heading,47,Color(u.BONE,a),u.title)
	u.txt(268,y+175,line,22,Color(u.BONE,a),u.normal)
	u.txt(268,y+230,detail,21,Color(tint,a))
