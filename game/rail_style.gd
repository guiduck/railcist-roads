extends RefCounted

# Identidade da cooperativa. A mesma chapa vai na janela, no mapa e no plantão.
const Station=preload("res://game/station_style.gd")

static func crest(u,x,y,size):
	for side in [-1,1]:
		for j in range(3):
			var reach=(.94-j*.115)*size
			var a=Vector2(x+side*.29*size,y+(-.135+j*.114)*size)
			var b=Vector2(x+side*reach,a.y)
			var drop=Vector2(0,size*.065)
			u.draw_colored_polygon(PackedVector2Array([a,b,b+drop-Vector2(side*size*.064,0),a+drop]),u.GOLD)
	u.draw_texture_rect(u.ICON,Rect2(x-size*.5,y-size*.5,size,size),false)

static func brand(u,x,y,subtitle):
	crest(u,x+83,y,89)
	u.txt(x+185,y+1,"RAILCIST ROADS",41,u.BONE)
	u.txt(x+187,y+29,subtitle,16,u.GOLD)

const WIRE=[
	"Guerra no norte. Conselho requisita a linha do cais.",
	"Rádio do front confirma a queda da ponte velha.",
	"Escolas do distrito ensaiam a evacuação.",
	"Toque de recolher às 21h. Só passam trens de serviço.",
	"Trégua ao amanhecer. Famílias voltam para casa."
]

const REPORTS=[
	WIRE,
	["As forjas do vale retomam a produção.","Balsa parada. Abrigos abrem na fábrica.","Sirenes vão soar no ensaio das seis.","Carvão racionado. Apagão no cais.","A central autoriza a subida da serra."],
	["Neve fecha a estrada de Pinhal.","Escola vira abrigo para os viajantes.","Frio intenso. Café grátis nas estações.","Último ônibus parte antes do toque.","Trégua confirmada. Fim da mobilização."]
]

static func news(u,b):
	u.box(706,43,686,56,Color("171f24f7"),Color("b78b58"),4)
	u.draw_rect(Rect2(709,46,186,50),Color("7f2926"))
	var points=PackedVector2Array()
	for i in range(10):
		points.append(Vector2(735,71)+Vector2.UP.rotated(PI*i/5.0)*(16 if i%2==0 else 7))
	u.draw_colored_polygon(points,u.GOLD)
	u.txt(761,77,"RÁDIO OPERÁRIA",16,u.BONE)
	u.txt(908,77,REPORTS[b.biome()][b.shift] if b.region<3 else b.mail()[0]+"    •    "+b.zone()[0],17,u.BONE,u.normal)

static func timetable(u,b):
	var live=u.game.design.ready()
	var accent=u.AQUA if live else u.GOLD
	u.box(705,698,831,157,u.INK,accent)
	u.symbol("assume" if live else "work",741,728,23,accent)
	u.txt(765,735,"MAQUINISTA    /    T17" if live else "PROJETISTA    /    NOVA LINHA",17,accent)
	u.txt(1064,735,"Linha em serviço. Hoje você parte de "+b.origin()+"." if live else "Escolha quais cidades vão receber os trilhos.",18,u.BONE,u.normal)
	var gap=585.0/b.legs()
	for j in range(b.legs()):
		var x=817+j*gap
		for offset in [-3,3]:
			u.line(x,779+offset,x+gap,779+offset,u.COPPER,2)
		u.symbol("advance",x+gap*.5,779,15,u.GOLD)
	for j in range(b.legs()+1):
		var x=817+j*gap
		var i=b.station(j)
		Station.badge(u,i,x,779)
		var open_stop=not live and j>0 and j<b.legs()
		u.center(x,821,"A escolher" if open_stop else b.STOPS[i],19,u.GOLD if open_stop else u.BONE)
		u.center(x,843,"Saída "+b.HOURS[0] if j==0 else "Até "+b.deadline(j-1),16,u.GOLD if j==0 else u.AQUA)

static func dial(u,x,y,portion,tint,held):
	var p=Vector2(x,y)
	u.draw_circle(p,29,Color("041115"),true,-1,true)
	u.draw_arc(p,26,0,TAU,48,Color("395055"),4,true)
	u.draw_arc(p,26,-PI*.5,TAU*clampf(portion,0,1)-PI*.5,48,tint,4,true)
	u.symbol("pause" if held else "clock",x,y,23,tint)

static func shortcuts(u,rows,y):
	for i in range(rows.size()):
		var x=459+(i%2)*358
		var py=y+floori(i/2.0)*43
		u.box(x,py,91,32,Color("20373c"),Color("527379"),4)
		u.center(x+45,py+22,rows[i][0],16,u.SKY)
		u.txt(x+106,py+22,rows[i][1],17,u.BONE,u.normal)

static func pause_menu(u,g):
	u.box(414,67,772,766)
	brand(u,541,139,"T17   /   PAUSA   •   "+("PLANTÃO %02d DE 05"%(g.book.shift+1) if g.working else "GESTÃO LIVRE"))
	u.line(457,207,1143,207)
	u.txt(459,242,"ATALHOS",17,u.GOLD)
	var rows=[["A  /  D","Escolher via"],["Espaço","Frear no último sinal" if g.working else "Buzina"],["G","Chamar guarda"],["F","Seguir ou centralizar"]]
	if g.state=="atlas":
		rows=[["←  →","Selecionar fase"],["Enter","Abrir fase ativa"],["Esc","Voltar"],["M","Som"]]
	elif g.state=="project":
		rows=[["1  2  3","Traçados iniciais"],["Z","Desfazer"],["Arrastar","Desenhar trilhos"],["Direito","Apagar ponto"]]
	elif g.design.editing:
		rows=[["1  2  3","Ferramentas"],["Z","Desfazer"],["Roda","Zoom"],["Direito","Girar a câmera"]]
	elif g.working and g.state=="street":
		rows=[["Clique","Andar ou conversar"],["1   2","Cantina ou farmácia"],["Tab","Mapa das ruas e bonde"],["F","Aceitar um favor"],["S","Pular conversa"],["Enter","Avançar ou ir ao quarto"]]
	elif g.working and g.state=="brief":
		rows=[["A  /  D","Escolher via"],["1  2  3" if g.book.legs()==3 else "1  2","Inspecionar destino"],["Tab","Mapa ou rua"],["O","Ordem de serviço"]]
	elif g.working and g.state in ["morning","night","final","ticket"]:
		rows=[["I","Influência"],["C","Celular"] if g.book.messages else ["Enter","Projetar ferrovia" if not g.design.ready() else "Abrir mapa"],["M","Som"],["Esc","Voltar ao jogo"]]
	elif not g.working:
		rows[2]=["Tab","Mapa ou bairro"]
	if rows[3][0]=="Esc":
		rows.append_array([["F11","Tela cheia"],["Mouse","Selecionar"]])
	elif g.state in ["brief","inspect","switch","map","depart"]:
		rows.append_array([["F11","Tela cheia"],["Roda","Zoom"]])
	else:
		rows.append_array([["F11","Tela cheia"],["Esc","Voltar ao jogo"]])
	shortcuts(u,rows,258)
	u.line(457,398,1143,398)
	u.txt(459,436,"PREFERÊNCIAS",17,u.GOLD)
	u.btn("slow",459,454,333,49,"Tempo de decisão   "+(("2×" if g.slow else "1×") if g.working else ("8 s" if g.slow else "4 s")),5 if g.slow else 0,18,"clock")
	u.btn("effects",805,454,338,49,"Impacto   "+("Reduzido" if g.reduced else "Completo"),5 if g.reduced else 0,18)
	u.btn("shake",459,514,333,49,"Tremor   "+("Ligado" if g.consequence.shake else "Desligado"),5 if g.consequence.shake else 0,18)
	u.btn("mute",805,514,338,49,"Som   "+("Desligado" if g.mute else "Ligado"),0 if g.mute else 5,18)
	if g.working:
		u.btn("training",459,574,333,48,"Treinamento   "+("Ligado" if g.training else "Desligado"),5 if g.training else 0,18,"order")
	else:
		u.btn("reset",459,574,333,48,"Reiniciar mês",0,18)
	u.btn("music",805,574,338,48,"Música   "+("Ligada" if g.music else "Desligada"),5 if g.music else 0,18)
	u.center(800,664,"O contrato salva ao dormir. Sair descarta o plantão em curso." if g.working else "A gestão livre dura até você sair deste modo.",17,u.GRAY,u.normal)
	u.line(457,690,1143,690)
	u.btn("pause",459,723,314,64,"Continuar    Esc",2,21,"advance")
	u.btn("manager" if g.working else "contract",789,723,206,64,"Gestão livre" if g.working else "Abrir contrato",0,18)
	u.btn("exit",1010,723,133,64,"Sair",0,18)
