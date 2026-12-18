extends "res://game/night_tour.gd"
const Duty=preload("res://game/duty.gd")
const Walker=preload("res://game/walker.gd")
const Shopfront=preload("res://game/shopfront.gd")
const PLACES=["cantina","farmácia"]
# Plantão, trecho e índice da pessoa na passagem. A noite consulta o mesmo elenco.
const STAFF=[[2,0,0],[4,1,2],[1,0,1],[3,0,0],[4,0,1]]
var job=-1
var response=""
var reward=""
const HOSTS=["Zeca, o vigia","Dona Odete"]
var vendors=[]
var names=[]
var speeches=[]
var absent=[]
var visited=[]
var shop=-1
var page=0
var typed=0.0
var clock=0.0
var receipt=""
var asked=false

func story(b,id):
	var lines=[
		["Você é do T17? A Lia me contou que o apito comprido é seu.","Eu vendo sopa de milho ali na passagem. Separei a caneca grande. Ela gosta de segurar com as duas mãos.","Guardou a caneca grande da Lia."],
		["Pode deixar a marmita aqui. Eu encho de novo.","Toda noite atravesso a via pra levar uma pro vigia. Ele sempre devolve a lata com uma bala dentro.","Leva a marmita do vigia toda noite."],
		["A Ana ainda guarda aquela lanterna azul?","Na enchente foi assim que achei a casa da mãe dela. Três piscadas na janela, bem acima da água.","Encontrou a avó da Lia pela luz da janela."],
		["A porta já estava trancada. Vi sua luz lá da recepção.","Amanhã, se o trem atrasar, deixo a chave debaixo do livro. Na página do seu quarto.","Deixou a chave no livro da recepção."],
		["A Lia esqueceu um caderno na escola. Guardei pra ela.","Passou o recreio inteiro treinando a assinatura. Disse que quer assinar a sua próxima ordem de serviço.","Ensinou Lia a assinar o nome."]
	]
	if b.biome()==1:
		lines[0]=["Ah, é você que acorda o vale às cinco? Eu acordo às quatro.","Se ouvir duas batidas na lata do pão, é fornada nova. A Lia já responde lá da janela do hotel.","Bate duas vezes na lata quando o pão sai."]
		lines[2]=["Sabe o que as mães da fábrica fazem com as toucas do turno?","Costuram uma na outra e fazem uma manta. A da Lia está no pacote azul, pode pegar na saída.","Guardou uma manta azul para a Lia."]
	elif b.biome()==2:
		lines[0]=["O caldo de pinhão vai demorar só mais um minuto. Quer uma estrela?","São as senhas da fila. Recorto à mão. A Lia diz que falta só uma pra terminar o céu da janela.","Recorta estrelas de papel para a Lia."]
		lines[2]=["Trouxe o casaco da Lia? Ela esqueceu aqui no banco.","O motorista ia levar pra rodoviária. Reconheci o T17 bordado na gola e pedi pra deixar comigo.","Reconheceu o T17 no casaco da Lia."]
	var words=lines[id].duplicate()
	if b.contacts.has(names.back()):
		words=[
			["Já sei. Uma porção sem pimenta pra Lia.","Ela veio devolver a caneca. Trouxe uma flor dentro. Deixei na janela, do lado da linha."],
			["A marmita voltou vazia. Quer ver o que veio dentro?","Duas balas dessa vez. Uma é pra Lia."],
			["Como está a Lia? A Ana me contou da escola.","Se a luz cair de novo, a lanterna fica aqui debaixo do balcão."],
			["Conseguiu entrar ontem à noite?","Hoje vou deixar a luz da portaria acesa até ouvir o último apito."],
			["Ela já assinou algum recado seu?","Pedi uma cópia pra pôr na parede da sala."]
		][id].duplicate()+[words[2]]
	if id==0:
			var saved=b.shift>=2
			if saved:
				words[0]="Vi você na cabine. O barulho da cancela ficou na minha cabeça a tarde inteira." if b.shift==2 else "Já estava fechando. Deixei a panela tampada pro caso de você passar."
				words[1]="Quando cheguei em casa, fiquei ouvindo a água ferver. Acho que nunca tinha reparado nesse som." if b.shift==2 else "Senta um pouco. A gente pode esperar a chuva diminuir."
			elif b.biome():
				words[0]=["","Pão quentinho! Ouvi duas batidas lá do hotel.","Hoje a fila acabou cedo. Pode ficar com a última estrela."][b.biome()]
				words[1]=["","A Lia já aprendeu o sinal. Trouxe um pão menor, do tamanho da mão dela.","O pessoal da oficina recortou uma lua pra fazer companhia às estrelas da Lia."][b.biome()]
	if absent.back()!="":
		words[0]="Hoje estou cobrindo o turno. A gente acendeu uma vela por "+absent.back()+"."
	return words

func open(g,returning):
	var b=g.book
	if not returning:
		for child in get_children():
			child.hide()
			child.queue_free()
		names=[]
		vendors=[]
		speeches=[]
		absent=[]
		visited=[false,false]
		var gone=b.dead(b.history)
		for k in range(2):
			var missing=""
			var staff=[0,1] if k==0 else [2,3,4]
			if k==1 and b.shift>=2:
				staff=[3,4,2] if b.shift==2 else [4,3,2]
			for id in staff:
				var profile=Duty.new()
				profile.set_region(b.region)
				profile.shift=STAFF[id][0]
				profile.day=STAFF[id][1]
				profile.prepare()
				var index=STAFF[id][2]
				var who=profile.name_card(index)[0]
				if who in gone:
					if missing=="":
						missing=who
					continue
				var actor=Walker.new()
				add_child(actor)
				actor.build_resident(profile,index)
				vendors.append(actor)
				names.append(who)
				absent.append(missing)
				speeches.append(story(b,id))
				break
			if vendors.size()==k:
				vendors.append(null)
				names.append("Plantão da cooperativa")
				absent.append(missing)
				speeches.append(["Uma vela acesa. O balcão está vazio.","A cooperativa deixou as encomendas separadas. O valor vai na conta do quarto.",""])
			else:
				vendors.back().position=Vector3(k*7.48-3.74,.025,-.23)
				vendors.back().start_angle=.14
		open_city(b)
		square=Shopfront.new()
		add_child(square)
		square.build(b.biome(),[absent[0]!="",absent[1]!=""],town.theme,town.style)
		for k in [2,3]:
			var host=Walker.new()
			add_child(host)
			host.build(k-2,1,false,"none",6 if k==2 else 9,50 if k==2 else 63,"","ferrovia" if k==2 else "feira")
			host.position=Vector3(DESKS[k],.025,-.23)
			host.start_angle=.14
			vendors.append(host)
		job=-1
		build_walk(b)
		clock=0
	select(g,-1)
	g.lens.update(2,Vector3.ZERO)

func select(g,k):
	streets=false
	shop=k
	listener=-1
	page=0
	typed=0
	receipt=""
	asked=false
	path.clear()
	destination=-1
	arrival=-1
	if k<0:
		camera(g)
	else:
		square.show()
		hero.position=Vector3(DESKS[k]-.76,.024,1.94)
		facing=PI-.29
		g.lens.plaza=false
		g.lens.frame(position+Vector3(DESKS[k]-.17,0,-2.86),7.25)
		g.lens.turn=[-.19,.19,-.1,.1][k]
		if k>=2:
			greet(g.book,k)

func tick(g,dt):
	if streets:
		return
	clock+=dt
	typed+=dt*39
	traffic(dt,clock,shop>=0)
	if shop<0:
		if not talking:
			march(dt)
		tour_tick(g,dt)
		if arrival==4:
			arrival=-1
			g.change("checkin")
			return
		if arrival>=0:
			select(g,arrival)
			g.ui.targets.clear()
		else:
			camera(g)
	hero.start_angle=facing
	hero.pose(dt,clock,stride_distance,facing,0)
	for actor in vendors:
		if actor:
			actor.visible=not away
			actor.pose(dt,clock,0,.14,0)

func available(b):
	return shop in [0,1] and vendors[shop]!=null and job<0 and b.can_help(names[shop],shop+1)

func greet(b,k):
	reward=""
	if job!=k-2:
		response="Ouvi o apito do T17. Se for passar na cantina, pergunta se a minha marmita já saiu?" if k==2 else "Deixei a luz da escada acesa pra vocês. Hoje estou esperando um pacote da farmácia."
		if not vendors[k-2] or not b.can_help(names[k-2],k-1):
			response="A chuva abafou o apito. Hoje avisei o pessoal da passagem com a lanterna." if k==2 else "A Lia me pediu duas folhas de papel. Está desenhando cada cidade onde vocês já moraram."
		return
	var who=names[job]
	if b.earn_favor(who,job+1):
		if job==0:
			response="Ainda tá quente! "+who.get_slice(" ",0)+" deixou um bilhete pra você debaixo da tampa."
			reward="O jantar de hoje é por conta da casa." if not b.price(1) else "Vale de $ 4 para o próximo jantar."
		else:
			response="São as encomendas de quem não consegue descer a escada. Você me poupou uma viagem na chuva."
			reward="Vale de $ 4 para o próximo remédio da família."
		reward+="    •    "+who
	packages[job].hide()
	job=-1

func remember(b,heard):
	if not vendors[shop]:
		return
	var who=names[shop]
	var prev=b.contacts.get(who,{})
	var note=speeches[shop][2] if heard else "Atendeu você na "+PLACES[shop]+"."
	if asked:
		note="Prometeu mostrar a passagem mais segura à Lia."
	prev.place=PLACES[shop]
	if not prev.has("helped") and (asked or not prev.get("heard",false)):
		prev.note=note
	prev.heard=heard or asked or prev.get("heard",false)
	b.contacts[who]=prev

func handle(g,action):
	var b=g.book
	if tour_action(g,action):
		return
	if action.begins_with("meet") and shop<0:
		meet(int(action.right(1)))
	elif action=="return_shop" and shop>=2:
		var counter=shop-2
		select(g,-1)
		walk_desk(counter)
	elif action=="head_home" and shop<0:
		walk_desk(3)
		if job!=1:
			destination=4
	elif action.begins_with("walk") and shop<0:
		walk_desk(int(action.right(1)))
	elif action=="errand" and available(b) and visited[shop]:
		remember(b,false)
		job=shop
		packages[job].show()
		select(g,-1)
	elif action=="go_room":
		g.change("checkin")
	elif action in ["shop0","shop1","shops"]:
		select(g,["shop0","shop1"].find(action))
	elif shop>=2:
		if action=="talk" and typed<response.length():
			typed=response.length()
		elif action in ["talk","skip_line"]:
			select(g,-1)
	elif shop>=0:
		if not visited[shop]:
			if action=="skip_line":
				visited[shop]=true
			elif action=="ask" and page==1 and not asked and vendors[shop]:
				asked=true
				speeches[shop][1]="A Lia quer vir sozinha? Eu mostro a passarela pra ela. Pela linha é mais perto, mas a gente nunca ouve o segundo trem."
				typed=0
				remember(b,true)
			elif action=="talk":
				if typed<speeches[shop][page].length():
					typed=speeches[shop][page].length()
				elif page==0:
					page=1
					typed=0
				else:
					remember(b,true)
					visited[shop]=true
		elif action in ["take1","take2","take3"]:
			var i=int(action.right(1))
			if int(i>1)!=shop or not b.regular_price(i):
				return
			if b.toggle(i):
				receipt=b.EXPENSES[i]+(" na sacola" if b.expenses[i] else " devolvido")
				if b.expenses[i]:
					remember(b,false)
			else:
				receipt="Faltam $ %d para levar esse item."%(b.price(i)-b.wallet+b.total_cost())

func paint_ui(u,b):
	var cash=b.wallet-b.total_cost()
	var zone=b.REGIONS[b.region]
	u.box(42,32,565,86)
	u.txt(68,65,"21h10    /    "+town.city.to_upper()+"     •     "+b.date(),16,u.GOLD)
	u.txt(68,98,avenue() if shop<0 else "A caminho do quarto",27,u.BONE,u.title)
	u.box(1028,32,445,86)
	u.symbol("wallet",1061,62,22,u.GOLD)
	u.txt(1084,69,"Disponível   $ %d"%cash if cash>=0 else "Dívida   $ %d"%(-cash),21,u.RED if cash<0 else u.BONE)
	u.txt(1051,99,"Sacola   $ %d     /     Quarto   $ %d"%[b.total_cost()-int(b.expenses[0])*b.price(0),b.price(0)],17,u.GRAY)
	u.btn("pause",1488,32,65,56,"")
	u.symbol("pause",1520,60,21,u.BONE)
	if shop<0:
		if inside>=0:
			hall_ui(u,b)
			return
		u.btn("streets",644,43,312,60,"Ruas e bonde    Tab",1,18,"scale")
		if streets:
			tour_map(u,b)
			return
		for k in ([] if away or hero.position.z<1.5 else [2,0,1,3]):
			var p=project(u,Vector2(DESKS[k],.5),1.5)
			if p.x<38 or p.x>1562:
				continue
			var hot=job>=0 and k==job+2
			var caption=["Cantina","Farmácia","Guarita","Portaria"][k]
			var icon=["meal","med","guard","sleep"][k]
			if k<2:
				var total=b.price(1) if not k else b.price(2)+b.price(3)
				var done=b.expenses[1] if not k else total>0 and (b.expenses[2] or not b.price(2)) and (b.expenses[3] or not b.price(3))
				if done:
					icon="check"
				elif total:
					caption+="   $ %d"%total
				elif k==0:
					caption+="   grátis"
			if hot:
				caption="Entregar aqui"
			u.targets.append([Rect2(p.x-161,p.y-162,322,235).intersection(Rect2(0,122,1600,653)),"walk"+str(k)])
			var x=clampf(p.x,139,1461)
			var y=clampf(p.y-98,125,245)
			u.btn("walk"+str(k),x-124,y,248,47,caption,2 if hot else 5 if icon=="check" else 1 if destination==k else 0,18,icon)
		guidance(u)
		passers(u)
		street_signs(u,b)
		u.box(91,786,1418,89)
		var needs=[]
		for i in range(1,4):
			if b.regular_price(i)>0 and not b.expenses[i]:
				needs.append(b.EXPENSES[i])
		var note="   /   ".join(needs) if needs else "Tudo na sacola"
		u.txt(119,819,"LISTA DA ANA    •    "+note if job<0 else "FAVOR PARA "+names[job].to_upper(),16,u.GOLD)
		var tip="Clique para andar. Explore as ruas laterais ou abra o mapa."
		if walking() and destination>=10:
			tip="Indo até "+town.places[destination-10][0]+"…" if destination<13 else "Voltando à praça…" if destination==17 else "A caminho de "+town.row[1]+"…"
		elif job>=0:
			tip=["Leve a marmita para Zeca, na guarita à esquerda.","Leve o pacote para Dona Odete, na portaria à direita."][job]
		elif listener>=0:
			tip="Clique na calçada para seguir o passeio."
		elif walking():
			tip="Indo até "+["a cantina","a farmácia","a guarita","a portaria","o quarto"][destination]+"…" if destination>=0 else "Clique em outro ponto para mudar o caminho."
		else:
			for who in b.contacts:
				var kind=b.contacts[who].get("voucher",0)
				if kind:
					tip=who+"   •   "+("Jantar por conta da casa" if kind==1 and not b.price(1) else "Vale de $ 4 para "+("o jantar" if kind==1 else "o remédio"))
					break
		u.txt(119,853,tip,20,u.BONE)
		u.btn("head_home",1120,804,358,55,"Ir para o quarto    ↵",0 if job>=0 else 2,20,"back")
		return
	u.box(131,620,1338,241,u.INK,Color("ac8256"),8)
	if shop>=2:
		u.txt(168,670,HOSTS[shop-2],32,u.BONE,u.title)
		u.txt(169,704,("GUARITA" if shop==2 else "PORTARIA")+"    /    "+zone[0].to_upper(),16,u.GOLD)
		u.paragraph(169,749,931,response.left(int(typed)),22)
		if reward:
			u.symbol("heart",182,816,22,u.AQUA)
			u.txt(209,822,reward,19,u.AQUA)
		if reward and (shop==2 or b.illness.max()>0):
			u.btn("return_shop",1130,686,303,58,"Ir à cantina" if shop==2 else "Ir à farmácia",5,18,"meal" if shop==2 else "med")
		elif shop==3:
			u.btn("go_room",1130,686,303,58,"Subir para o quarto",0,18,"sleep")
		u.btn("shops",1130,773,303,58,"Voltar à praça",2,19,"back")
		return
	u.txt(168,670,names[shop],32,u.BONE,u.title)
	u.txt(169,704,PLACES[shop].to_upper()+"    /    "+zone[0].to_upper(),16,u.GOLD)
	if not visited[shop]:
		u.btn("shops",1224,644,209,51,"Esc    Rua",0,18,"back")
		var sentence=speeches[shop][page]
		u.targets.append([Rect2(148,711,997,126),"talk"])
		# Quebrar a fala inteira primeiro mantém a posição de cada palavra durante a digitação.
		var row=""
		var offset=0
		var y=745
		for word in sentence.split(" "):
			if u.normal.get_string_size(row+word,0,-1,22).x>933:
				u.txt(169,y,row.left(maxi(0,int(typed)-offset)),22,u.BONE,u.normal)
				y+=29
				offset+=row.length()
				row=""
			row+=word+" "
		u.txt(169,y,row.left(maxi(0,int(typed)-offset)),22,u.BONE,u.normal)
		if page==1 and typed>=sentence.length() and not asked and vendors[shop] and not b.contacts.has(names[shop]):
			u.btn("ask",168,790,529,47,"“Por onde a Lia pode passar em segurança?”",1,17)
		u.btn("talk",1159,714,274,58,"Mostrar fala    ↵" if typed<sentence.length() else "Continuar    ↵" if not page else "Ver balcão    ↵",2,19)
		u.btn("skip_line",1159,784,274,48,"S    Pular conversa",0,17)
	else:
		var item=1 if not shop else 2 if b.regular_price(2) else 3
		var giver=b.favor_from(item)
		if giver:
			var deal="Jantar por conta da casa" if not b.price(item) else "$ %d   →   $ %d"%[b.regular_price(item),b.price(item)]
			u.symbol("heart",930,665,21,u.AQUA)
			u.txt(955,672,giver+"    •    "+deal,18,u.AQUA)
		elif available(b):
			u.btn("errand",923,642,509,50,"F    Levar marmita ao vigia" if not shop else "F    Levar pacote à portaria",5,18,"heart")
			var offer="Vale de $ 4 para "+("o jantar" if not shop else "o próximo remédio")
			if not shop and b.wallet<b.regular_price(1)-b.SAVING:
				offer="Hoje o jantar fica por minha conta."
			u.txt(939,716,offer,16,u.AQUA)
		var line="A família está bem. Nenhum remédio na lista." if shop and not b.price(2)+b.price(3) else "Os pedidos entram na conta do quarto."
		if available(b):
			line="Pode levar a marmita do Zeca? Ele não pode sair da guarita." if not shop else "A Odete está sozinha na portaria. Leva esse pacote pra ela?"
		elif giver:
			line="O Zeca sempre devolve a lata com uma bala. Vou guardar pra Lia." if not shop else "O vale já entrou na conta. Manda um abraço pra Ana."
		elif job==shop:
			line="O Zeca está na guarita, à esquerda da cantina." if not shop else "A Odete espera o pacote na portaria, depois da farmácia."
		elif vendors[shop] and b.contacts.get(names[shop],{}).has("used"):
			line="O Zeca ainda pergunta quando você vai passar por lá." if not shop else "A Odete me contou que conseguiu entregar tudo naquela noite."
		u.txt(169,750,receipt if receipt else line,20,u.AQUA if not receipt.begins_with("Faltam") else u.RED)
		var x=168
		for i in ([1] if shop==0 else [2,3]):
			if b.regular_price(i)>0:
				var label=["","Jantar", "Remédio da Lia","Remédio da Ana"][i]
				u.btn("take"+str(i),x,774,365,58,("Devolver   " if b.expenses[i] else "Levar   ")+label+("   $ %d"%b.price(i) if b.price(i) else "   grátis"),5 if b.expenses[i] else 1,18,"check" if b.expenses[i] else "meal" if i==1 else "med")
				x+=381
		u.btn("shops",1090,774,343,58,"Voltar à rua",2,20,"back")
