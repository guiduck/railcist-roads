extends Node3D
# Cada entrada do histórico ocupa um lote da cidade até o fim deste contrato.
# Chave do lote = cidade, lado de acesso, posição na fileira de lojas.
const Venue=preload("res://game/venue.gd")
const PLACES=[
	["CHÁ","A banca de Meera","Meera Das","Banca de chá",54,"Meera voltou a servir chá. A irmã deu nota sete de novo.","A irmã de Meera deixou as duas xícaras na banca e baixou a porta."],
	["LIVROS","A biblioteca do cais","Davi Luz","Livreiro",29,"Davi montou a biblioteca que prometeu a Clara. Os livros já estão na vitrine.","Clara fechou a biblioteca. A primeira prateleira ficou para os livros de Davi."],
	["PIPAS","A oficina de pipas","Asha Pal","Ilustradora",31,"Asha pendurou as pipas do festival na fachada. Cada desenho é um mapa de Nara.","Uma pipa azul marca a oficina de Asha. Ninguém recolheu as varetas."],
	["ABRIGO","O abrigo do canal","Joana Sá","Enfermeira",48,"Joana abriu o antigo depósito para as famílias que perderam a casa na enchente.","O abrigo suspendeu os atendimentos. Os colegas de Joana trouxeram flores."],
	["ALUGUEL","As chaves de Cedro","Raul Vilar","Locador",49,"A imobiliária abriu as portas.","A imobiliária fechou as portas."],
	["ARQUIVO","O arquivo da pedreira","Bento Leal","Diretor da pedreira",56,"O arquivo abriu para consulta.","O arquivo está fechado."],
	["CAFÉ","O café da pensão","Bia Sá","Garçonete",33,"Bia abriu uma janela para servir café ao pessoal que sai da fábrica.","A pensão fechou a janela do café. A caneca grande de Lia ficou no balcão de Bia."],
	["CORAL","O salão do coral","Rosa Li","Cantora",62,"Rosa conseguiu o galpão para o coral. O último ensaio virou um encontro semanal.","Os músicos suspenderam o ensaio. No lugar de Rosa ficou uma partitura."],
	["ATELIÊ","O desenho de Lia","Eva Lu","Monitora",28,"Eva abriu a oficina da escola. A pipa azul de Lia está pronta para voar.","A escola guardou a pipa de Lia. Os alunos deixaram flores para Eva."],
	["HOTEL","O hotel das barcas","Olga Sá","Recepcionista",45,"Olga voltou à recepção e reservou quartos para quem perdeu a última barca.","Os funcionários do hotel suspenderam as reservas em memória de Olga."],
	["FARMÁCIA","A farmácia da praça","Mauro Li","Vigia",62,"A farmácia abriu o balcão.","A farmácia ainda espera a entrega."],
	["COSTURA","A costura da serra","Mina Pal","Costureira",54,"Mina terminou os uniformes dos ferroviários. As peças secam na varanda.","A lavanderia fechou. As últimas peças de Mina ainda estão no varal."]]
# O mesmo resultado da rádio é aplicado à rua sem comparar frases traduzidas.
const INCIDENTS={
	4:[1,["rental","fraud","closed"],["O guarda deteve Raul. As famílias recuperaram as chaves e voltaram ao prédio.","Raul sumiu com as duas cauções. As famílias montaram uma barraca diante da imobiliária.","As famílias deixaram a fila. A imobiliária de Raul está lacrada."]],
	5:[0,["archive","burnt","closed"],["O guarda deteve Bento. O arquivo abriu os livros da pedreira para consulta.","Bento incendiou o arquivo depois da passagem do T17. Só restam as paredes e algumas pastas.","O vigia trancou o arquivo. Os documentos ficaram intactos."]],
	10:[0,["medicine","empty","waiting"],["O guarda recuperou a carga. A farmácia voltou a distribuir remédios.","Mauro desviou a entrega. A farmácia esgotou o estoque e fechou o balcão.","A carga ficou retida na doca. Os moradores ainda esperam na porta da farmácia."]]}
var stories=[]
var applied={}
var reading=-1

static func describe(s,city,book=null):
	var id=s.shift*3+s.service
	var place=PLACES[id]
	var gone=s.dead.has(book.localize(place[2]) if book else place[2])
	var status="closed" if gone else "open"
	var detail=place[6] if gone else place[5]
	if INCIDENTS.has(id) and s.get("radio","")!="":
		var incident=INCIDENTS[id]
		var result=2 if gone else 0 if s.guard==incident[0] else 1
		status=incident[1][result]
		detail=incident[2][result]
	var late=s.get("late",0)
	if s.dead.size():
		var names=", ".join(s.dead.slice(0,2))
		if s.dead.size()>2:
			names+=" e mais %d"%(s.dead.size()-2)
		detail+=" A vizinhança acendeu velas por "+names+"."
	elif late:
		detail+=(" Com %d min de atraso, ficaram malas para a próxima conexão." if s.service==2 else " O atraso de %d min deixou encomendas no passeio.")%late
	elif status in ["open","rental","medicine","archive"]:
		detail+=" O trem chegou a tempo e a rua ganhou bandeirolas."
	return {"id":id,"city":city,"destination":s.destination,"date":s.shift,"via":s.get("via",""),
		"title":place[1],"sign":place[0],"status":status,"detail":detail,"deaths":s.dead.size(),
		"late":late,"luggage":s.service==2,"role":place[3],"age":place[4],"variant":s.service*3+int(id in [2,3,7,8])+(12 if s.shift==1 else 0)}

func restore(book):
	reading=-1
	var street=get_parent()
	for s in book.history:
		if s.shift>=book.shift:
			continue
		var id=s.shift*3+s.service
		if applied.has(id) or id>=PLACES.size():
			continue
		var city=book.STOPS.find(s.destination)
		if city<0:
			continue
		# O T17 entra pelo outro lado na volta. As pontas só têm um acesso.
		var side=1 if city==0 else -1 if city==3 or s.shift%2==0 else 1
		var key=Vector3i(city,side,side if s.shift<2 else 0)
		var shop=street.shops[key]
		shop.hide()
		var story=describe(s,city,book)
		story.detail=book.localize(story.detail)
		story.title=book.localize(story.title)
		story.variant+=book.region*4
		var venue=Venue.new()
		add_child(venue)
		venue.position=shop.position
		venue.build(story)
		story.spot=venue.position+Vector3(0,0,.55)
		story.angle=-.17*side
		var color="ffa65f42" if venue.lit else "e8823020"
		venue.add_child(street.glow_plane(Vector3(0,.054,3.86),5.6,5.7,color,true))
		stories.push_front(story)
		applied[id]=venue
		# A última avaliação local afeta a fila de embarque, sem alterar as vendas.
		var queue=street.commuters[city]
		var waiting=clampi(roundi(queue.size()*s.after*.01),1,queue.size())
		for j in range(queue.size()):
			queue[j][0].visible=j<waiting

func latest(city):
	for i in range(stories.size()):
		if stories[i].city==city:
			return i
	return 0

func focus(g,i):
	reading=posmod(i,stories.size())
	g.ui.lever.cancel()
	g.ui.targets.clear()
	g.lens.frame(stories[reading].spot,9.6)
	g.lens.turn=stories[reading].angle

func animate(dt,clock):
	for venue in applied.values():
		venue.animate(dt,clock)
