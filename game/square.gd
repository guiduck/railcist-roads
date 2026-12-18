extends RefCounted
const Walker=preload("res://game/walker.gd")
const Blocks=preload("res://game/blocks.gd")
const CENTER=Vector3(-4.89,.044,-1.64)
const FAMILY=[
	["Bia Faria","gestante","Professora","Escolhe um nome com a irmã a cada volta.",7],
	["Caio Braga","pai","Padeiro","Passeia com Gil antes de abrir a padaria.",12],
	["Lara Sol","mãe","Fotógrafa","Leva Nina para ouvir os sinos da praça.",15],
	["Uma Reis","gestante","Arquiteta","Está no sétimo mês e adora caminhar depois do chá.",4],
	["André Luz","pai","Músico","Canta baixinho até Rui dormir.",9],
	["Elisa Melo","mãe","Maquinista","Na folga, dá uma volta com a pequena Lia.",18]
]
const CAUSES=[
	["Ato feminista","Salário igual para trabalho igual","Coletivo das trabalhadoras","SALÁRIO","IGUAL","9a3060"],
	["Ato por moradia","Aluguel justo e moradia digna","União de inquilinos","MORADIA","JÁ","b44220"],
	["Ato pelo rio","Água limpa para o bairro do cais","Guardiões do rio","ÁGUA","LIMPA","087478"],
	["Direitos dos animais","Pedem um abrigo municipal e o fim do abandono de animais","Rede Patas Livres","PROTEJA","OS PETS","9a4c22"],
	["Marcha vegana","Querem uma opção sem produtos animais no refeitório da estação","Cozinha vegana popular","PRATO","VEGANO","337236"],
	["Vigília cristã","Pedem a abertura das igrejas como abrigo nas noites de chuva","Comunidades cristãs","PÃO E","ABRIGO","554580"]
]
const MARCH=["Neide Cruz","Luís Vale","Ari Costa","Lina Dias","Maria Reis","Isabel Paes","Kim Alves"]
const GROUPS=[MARCH,
	["Ana Sá","Tomé Vaz","Laís Reis","Sílvia Meireles","Raquel Dias","Vera Luz","Danilo Paz"],
	["Rita Lara","Antônio Vale","Nair Cruz","Lúcia Campos","Eva Freire","Irene Barros","Joel Lopes"],
	["Isis Melo","Beto Alves","Maria Yu","Joana Prado","Celina Gomes","Aline Pereira","Rosa Paz"],
	["Luana Rosa","Zeca Sá","Vicente Li","Talita Nunes","Olívia Luz","Paula Gil","Celso Dias"],
	["Glória Silva","Elias Reis","Álvaro Lins","Noemi Cruz","Liz Maia","Lena Faria","Levi Prado"]]
const CALENDAR=[[0,-1,3],[-1,-1,-1],[4,-1,2],[5,-1,-1],[1,-1,-1]]
const NOTES=[
	["Trouxe os contracheques de março.","Ensaiou o refrão no caminho.","Imprimiu os folhetos na loja.","Fez a conta das horas extras.","Chegou direto do plantão.","Fechou a banca uma hora antes.","Anotou os relatos das trabalhadoras."],
	["Costura na sala da pensão.","O aluguel já consome metade do cachê.","Guarda recibos de três vizinhos.","Recebeu a carta de despejo ontem.","Divide um quarto com duas colegas.","Cuida do caixa da associação.","Desenhou a planta de uma moradia popular."],
	["Guarda uma foto do rio antes da fábrica.","Tocava na festa dos barqueiros.","Achou um mapa da nascente.","Recolheu amostras junto à ponte.","Atendeu pescadores com irritação na pele.","Perdeu a horta na última cheia.","Conta os peixes perto da estação."],
	["Costurou camas para os cães do cais.","Adotou um cão que dormia na plataforma.","Pendura fotos dos animais perdidos na vitrine.","Soldou grades para o novo canil.","Cuida de uma gata que perdeu uma pata.","Deixa água junto da barraca.","Organiza as visitas ao abrigo aos sábados."],
	["Escreveu a receita do ensopado de lentilhas.","Paga o almoço inteiro e só consegue comer o arroz.","Doou livros de receitas para a cantina.","Organizou uma degustação na fábrica.","Ajudou a montar o cardápio do plantão.","Trouxe legumes da feira para a cozinha.","Recolheu 82 assinaturas na escola."],
	["Fez cobertores com retalhos da paróquia.","Conduz o coral na vigília de hoje.","Anota os nomes de quem precisa de um quarto.","Consertou o portão do salão da igreja.","Vai cuidar do primeiro turno do abrigo.","Trouxe pães para as famílias do canal.","Dormiu nesse salão durante a enchente."]
]
var current_group=-1
func march_lane():
	return int(current_group in [1,4,5])

func scheduled(book):
	return CALENDAR[book.shift][book.day] if book.has_method("dwell") else book.day

const JOBS=["Costureira","Músico","Livreiro","Metalúrgica","Enfermeira","Feirante","Estudante"]
const GLYPHS={
	" ":[0,0,0,0,0],"T":[7,2,2,2,2],"N":[5,7,7,7,5],"V":[5,5,5,5,2],
	"E":[7,4,6,4,7],"B":[6,5,6,5,6],
	"A":[2,5,7,5,5],"D":[6,5,5,5,6],"G":[7,4,5,5,7],"I":[7,2,2,2,7],
	"J":[7,1,1,5,2],"L":[4,4,4,4,7],"M":[5,7,7,5,5],"O":[7,5,5,5,7],
	"P":[6,5,6,4,4],"R":[6,5,6,5,5],"S":[7,4,7,1,7],"U":[5,5,5,5,7]
}
var families=[]
var march=[]
var phase:=0.0
var day:=-1
var gathering:=0.0
var step_back:=0.0
var cause=[]
var axis=[]
var length:=0.0

func setup(host):
	# Distâncias de arco para manter as rodas sincronizadas com a curva.
	var loop=Curve3D.new()
	for i in range(97):
		var a=TAU*i/96.0
		loop.add_point(CENTER+Vector3(3.66*cos(a),0,1.93*sin(a)))
	length=loop.get_baked_length()
	for j in range(384):
		axis.append(loop.sample_baked(length*j/384.0))
	for j in range(FAMILY.size()):
		var f=FAMILY[j]
		var body=Walker.new()
		host.add_child(body)
		body.build(0,0,false,"none",f[4],30,f[1])
		body.scale=Vector3.ONE*(1.035 if f[1]=="pai" else .987)
		var r={"node":body,"name":f[0],"pet":false,"special":true,"slot":j,"family":true}
		families.append(r)
		host.residents.append(r)
		host.rails.pool(body,Vector3(0,.006,.5 if body.stroller else 0),1.16,2.3 if body.stroller else 1.1,"050312d2")
	for j in range(MARCH.size()):
		var body=Walker.new()
		host.add_child(body)
		body.build(1,1,false,"none",17+j,36,"",body.Clothes.JOBS.get(JOBS[j],""))
		body.start_angle=(j%3-1)*.114
		body.position=Vector3(-1.29-.83*(6-j),.038,-5.03-.26*(j%2))
		var r={"node":body,"name":MARCH[j],"pet":false,"special":true,"slot":j,"family":false,"distance":0.0,"sign":null}
		march.append(r)
		host.residents.append(r)
		host.rails.pool(body,Vector3(0,.009,0),1.19,1.2,"080317e6")
	tick(0,"map",host.get_parent().book)

func point(d):
	var q=fposmod(d/length,1)*axis.size()
	var i=floori(q)%axis.size()
	return axis[i].lerp(axis[(i+1)%axis.size()],q-i)

func story(r):
	if r.family:
		var f=FAMILY[r.slot]
		var expecting=f[1]=="gestante"
		return [f[0],f[2],"Passeio na praça","Gestante" if expecting else ("Pai" if f[1]=="pai" else "Mãe")+" com carrinho de bebê","Caminhando pela praça" if expecting else "Passeando com o bebê","Feira de flores",f[3]]
	return [r.name,JOBS[r.slot],cause[2],"Cartaz" if r.sign else "Participante",cause[0] if gathering>.7 else "Caminhando com o grupo",cause[0],NOTES[current_group][r.slot]+" "+cause[1]+"."]

func lettering(board,word,y):
	var pitch=minf(.068,1.46/(word.length()*4-1))
	for i in range(word.length()):
		var letter=word[i]
		var glyph=GLYPHS[letter.replace("Á","A").replace("Ã","A")]
		for row in range(5):
			for col in range(3):
				if glyph[row] & (4>>col):
					var x=(i*4+col-2*word.length()+1)*pitch
					board.box(x,y+(.5-row)*.056,.044,pitch*.94,.054,.018,"fff1c6",2)
		if letter in ["Á","Ã"]:
			board.box((i*4+2-2*word.length()+1)*pitch,y+.094,.045,.076,.04,.019,"fff1c6",2)

func placard(j):
	var board=Blocks.new()
	board.box(0,.681,-.06,.056,1.612,.068,"c6894b")
	board.box(0,1.447,0,1.633,.94,.066,cause[5])
	for s in [-1,1]:
		board.box(0,1.45+.439*s,.04,1.592,.023,.018,"ffc779")
		board.box(.79*s,1.45,.04,.019,.88,.018,"ffc779")
	if j==3:
		lettering(board,cause[3],1.711)
		lettering(board,cause[4],1.337)
	else:
		var symbol=[
			["0011100","0100010","0100010","0100010","0011100","0001000","0111110","0001000","0001000"],
			["0001000","0011100","0111110","1100011","1000001","1011101","1010101","1010101","1111111"],
			["0001000","0001000","0011100","0011100","0111110","1111111","1101111","0111110","0011100"],
			["0000000","0010100","1010101","1000001","0001000","0011100","0111110","0110110","0000000"],
			["0000011","0001111","0011111","0111011","0110110","0101110","0011100","0100000","1000000"],
			["0001000","0001000","0001000","1111111","0001000","0001000","0001000","0001000","0001000"]
		][current_group]
		for row in range(symbol.size()):
			for col in range(7):
				if symbol[row][col]=="1":
					board.box((col-3)*.081,1.46+(4-row)*.081,.048,.082,.082,.016,"fff3bf",2)
		for s in [-1,1]:
			for d in [-1,1]:
				board.box(s*.503,1.45+.082*d,.048,.231,.079,.022,"ffd980",2)
	return board

func set_day(next,group=-1,dead=[]):
	day=next
	current_group=next if group<0 else group
	cause=CAUSES[current_group]
	for r in march:
		var j=r.slot
		if r.name!=GROUPS[current_group][j]:
			var body=Walker.new()
			var host=r.node.get_parent()
			host.add_child(body)
			body.build(1,1,false,"none",17+j+current_group*7,36,"",body.Clothes.JOBS.get(JOBS[j],""))
			body.position=r.node.position
			body.start_angle=(j%3-1)*.114
			host.rails.pool(body,Vector3(0,.009,0),1.19,1.2,"080317e6")
			r.node.hide()
			r.node.queue_free()
			r.node=body
		r.name=GROUPS[current_group][j]
		r.node.visible=not dead.has(r.name)
		if is_instance_valid(r.sign):
			r.sign.hide()
			r.sign.queue_free()
		if j%3==0:
			r.sign=placard(j)
			r.node.arms[1].add_child(r.sign)
			r.sign.position=Vector3(0,-.34,.215)
			r.sign.finish()

func tick(dt,stage,book):
	var group=scheduled(book)
	if day!=book.day or (group>=0 and group!=current_group):
		set_day(book.day,group,book.dead(book.history) if book.has_method("dwell") else [])
	phase+=dt*1.01
	for r in families:
		if r.get("assigned",false) or not r.node.visible:
			continue
		var dist=phase+length*r.slot/families.size()
		var body=r.node
		var dir=point(dist+1.22)-point(dist) if body.stroller else point(dist+.22)-point(dist-.22)
		body.position=point(dist)
		body.pose(dt,phase+r.slot,dist,atan2(dir.x,dir.z),0)
	# O ato se dispersa ao fim da janela da feira ou ao aviso de partida.
	step_back=move_toward(step_back,1.0 if stage in ["approach","inspect","holding","switch","cross"] else 0.0,dt*.69)
	var clear=stage in ["switch","cross","arrival","result","end","cleanup"] or book.minute>=book.WINDOWS[day][0].y or (stage in ["inspect","holding","approach"] and book.shield(0))
	gathering=move_toward(gathering,0.0 if clear else 1.0,dt*(.417 if clear else .24))
	for r in march:
		if r.get("assigned",false) or not r.node.visible:
			continue
		var body=r.node
		var j=r.slot
		var offset=j-3
		var side=Vector3(-1.29-.83*(6-j),.038,-5.03-.26*(j%2))
		var stop=Vector3(2.29+offset*.856,.165 if j>=3 and j<=5 else .036,-4.53-.62*(j%2)-1.86*smoothstep(0,1,step_back))
		var target=side.lerp(stop,smoothstep(0,1,gathering))
		var step=body.position.distance_to(target)
		r.distance+=step
		body.position=target
		body.pose(dt,phase+j,r.distance,PI if step_back>0 and step_back<1 and not clear else (-1.45 if clear else 1.45),0)
		if r.sign:
			body.arms[1].rotation.x=-.57-.116*sin(phase*3+j)
			r.sign.global_rotation=Vector3(.065,.07*sin(phase+j),.046*sin(phase*2+j))
		elif gathering>.95:
			body.arms[0].rotation.x=-1.9+.38*sin(phase*3.5+j)
