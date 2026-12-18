extends RefCounted

# Cada turno representa um serviço contratado. O trem volta no serviço de outra equipe.
const RESIDENTS = [
	["Meera Das",54,"Banca de chá","Trouxe duas xícaras. A irmã volta hoje.","Toda quinta, as duas avaliam o chá de zero a dez. Nenhuma jamais deu mais de sete. Hoje é quinta.", "Mulheres", "Hindu"],
	["Ravi Sen",28,"Entregador","A bicicleta ficou na oficina de Isha.","Ravi leva o almoço da irmã numa marmita de três andares. Depois volta à oficina para buscar a bicicleta.", "Homens","Sem religião"],
	["Isha Rao",36,"Mecânica","Volta à oficina com a chave de boca.","Ravi foi seu primeiro cliente. Ela ainda guarda o recibo daquela manhã, emoldurado ao lado do relógio.", "Mulheres","Cristã"],
	["Davi Luz",29,"Livreiro","Carrega livros para uma biblioteca comunitária.","Ele organiza a feira da associação satanista. No fundo da van estão as estantes que prometeu à irmã, Clara.", "Homens","Satanista"],
	["Clara Luz",34,"Regente do coral","O salão do coral alagou de novo.","O galpão emprestado tem uma acústica estranha. Davi prometeu trazer as estantes para abafar o eco.", "Mulheres","Cristã"],
	["Lian Yu",44,"Bibliotecária","O primeiro livro do acervo era da mãe.","Lian abriu a biblioteca aos domingos. Agora tem uma fila de leitores antes mesmo de acender as luzes.", "Mulheres","Sem religião"],
	["Nilo Roy",63,"Zelador","Fecha a escola e guarda as chaves.","As aulas acabaram há uma hora. Ele voltou para buscar as pipas secando atrás da janela.", "Homens","Cristão"],
	["Asha Pal",31,"Ilustradora","Algumas pipas trazem mapas do bairro.","Neste domingo, as crianças vão desenhar a própria rua. Asha separou um papel azul para desenhar a linha do trem.", "Mulheres","Hindu"],
	["Tao Lin",42,"Marceneiro","Guarda o bambu mais leve para as pipas.","Fez armações para o festival com as sobras da oficina. Hoje decidiu ficar para ver a primeira subir.", "Homens","Sem religião"]
]
# Histórias opcionais do arquivo municipal de 1997. Personagens fictícios.
const CASES=[
	["Otto Kern",76,"Ex-soldado","Seu diário registra uma denúncia feita aos nazistas.","Militou no partido nazista e combateu na Segunda Guerra. No diário, descreve como denunciou uma família escondida. Ainda chama a denúncia de dever.","Homens","Não declarada"],
	["Vera Dorn",57,"Diretora da fábrica","Mandou trancar as saídas do turno da noite.","Para impedir pausas, Vera mandou acorrentar as saídas. Dois operários morreram no incêndio. Ela pagou ao vigia para assumir a culpa.","Mulheres","Não declarada"],
	["Raul Vilar",49,"Locador","Recusa inquilinos negros.","Quando procurava casa, Raul ouvia que a vaga já tinha dono. Hoje, para manter o contrato com a imobiliária, ele dá a mesma desculpa a famílias negras. Uma funcionária guardou as fichas que ele mandou alterar.","Homens","Não declarada"],
	["Célia Vale",52,"Chefe da bilheteria","Cobra por assentos que já foram pagos.","Célia revende os lugares reservados para quem não sabe ler. Na plataforma, humilha quem apresenta dois bilhetes para a mesma poltrona.","Mulheres","Não declarada"],
	["Bento Leal",56,"Diretor da pedreira","Encomendou três mortes para herdar a pedreira.","Depois de cada enterro, Bento comprava uma coroa de lírios. Quando a última herdeira percebeu que ele já tinha encomendado a quarta, entregou ao juiz as cartas que ligavam Bento às mortes.","Homens","Não declarada"],
	["Dalva Neri",61,"Agente funerária","Vendeu corpos que as famílias confiaram a ela.","A cada família, Dalva entregava uma urna e um recibo de cremação. Um carregador reconheceu a aliança do próprio pai numa remessa clandestina e levou o livro de fretes à polícia.","Mulheres","Não declarada"]
]
var cases:=false
var seats:=1
# Minutos a partir das 18h. Um serviço em cada data.
const DUE=50
const REQUESTS=[31,40,22]
const FAITHS=["Hindu","Cristianismo","Sem religião","Satanista"]
var delay:=0
var reputation:=100
var distrust:={}
var booked:=-1
var last_change:=0
var affected:=[]
var reviews:=[]
var case_people=CASES.duplicate(true)
var case_gone=[]
var total_people:=0
var tickets_paid:=0
const FARE=46
const CAPACITY=18
const ITEMS=["tea","meal","tool","books","choir","book","keys","kite","bamboo"]
const EVENTS = ["Feira do cais","Coral e feira de livros","Festival de pipas"]
const DAYS = ["05","16","27"]
var cash := 10000
var fuel := 10
var day := 0
var network := 0
var walk := false
var bridge := false
var bend := 0
var route_extra:=0
var local_links:=0

func mileage():
	return abs(bend)+route_extra

func requests(service=day):
	return REQUESTS[service]+local_links*2

var via_valley := false
var eta := 42
var selected := 0
var wait_signal := false
var bills := []
var records := []
var lost := []
var paid := 0
var departure := 0
var gas_bill := 0
var note := ""
var month := 3
var debris := [0,0]
var cleaning_paid := 0
var cleaning_due := 0
var minute := 0.0
var section_spent := 0
var extra_wait := 0
var residents:=RESIDENTS.duplicate(true)
var absent:=[]
const WINDOWS = [
	[Vector2i(31,39),Vector2i(32,40)],
	[Vector2i(32,45),Vector2i(33,37)],
	[Vector2i(31,43),Vector2i(31,46)]
]

func occupied(lane:int,at_time:float):
	var window=WINDOWS[day][lane]
	return at_time>=window.x and at_time<window.y

func travel(fraction:float):
	# O gasto acumulado independe da frequência dos quadros.
	var spent=roundi(section()*clampf(fraction,0,1))
	fuel-=spent-section_spent
	section_spent=spent

func feed(fraction:float):
	minute=delay+20.0*fraction
	fuel=100-roundi(40*fraction)

func crossing_time():
	return eta-8

func hold_minute():
	if extra_wait<12:
		eta+=1
		minute+=1
		extra_wait+=1

func blocked():
	return debris[0]+debris[1]>=3

func clean_price():
	var n=debris[0]+debris[1]
	return (120+90*n) if n else 0

func clean(before_trip:bool):
	var total=clean_price()
	if total==0:
		return false
	# Só diferir a parte que comprometeria a próxima viagem já contratada.
	var reserve=0
	var trips=2-day+int(before_trip)
	if trips>0:
		reserve=(100-fuel)*4+80+(trips-1)*(400+4*mileage())
	var debit=mini(total,maxi(0,cash-reserve))
	cash-=debit
	cleaning_paid+=total
	cleaning_due+=total-debit
	debris=[0,0]
	return true

func next_month():
	month+=1
	day=0
	cash+=10000
	paid=0
	cleaning_paid=0
	cleaning_due=0
	records.clear()
	bills.clear()
	lost=[]
	# O próximo serviço do bairro troca de titular se o anterior morreu.
	for slot in absent:
		var new_name=["Mira","Arun","Lin","Tomás","Joana","Nina","José","Sara","Kai"][slot]
		var family=["Roy","Devi","Sen","Luz","Shah","Rao","Xu","Das","Liu"][month%9]
		residents[slot]=[new_name+" "+family,22+(month*5+slot)%40,"Equipe do cais",
			"É a primeira semana neste trecho.","Chegou de Vélia com uma mala e o endereço da pensão. Ainda confunde o apito da fábrica com o do último trem.",
			"Não informado","Não declarada"]
	absent.clear()
	for slot in case_gone:
		case_people[slot]=["Alex "+str(month)+"-"+str(slot),38,"Novo funcionário","Começa hoje um novo trabalho.","O primeiro trem trouxe a notícia da vaga. É a primeira vez que passa pelo bairro.","Não informado","Não declarada"]
	case_gone.clear()
	total_people=0
	tickets_paid=0
	plan_day()

func count_people():
	return 2 if cases else 3

func event_name():
	return ["O diário de guerra","Duas denúncias","As urnas e os lírios"][day] if cases else EVENTS[day]

func riders():
	return demand(seats) if booked<0 else booked

func community(card):
	var groups=[]
	if card[5]!="Não informado":
		groups.append(card[5])
	if card[6]!="Não declarada":
		groups.append("Cristianismo" if card[6] in ["Cristão","Cristã"] else card[6])
	return groups

func trust(gender,faith):
	return maxi(0,reputation-distrust.get(gender,0)-distrust.get(faith,0))

func demand(coaches,service=day):
	# A lista de reservas alterna os perfis, sem sorteios a cada quadro.
	var willingness=0
	for i in range(mini(coaches*CAPACITY,requests(service))):
		willingness+=trust(["Mulheres","Homens"][i%2],FAITHS[(int(i/2.0)+service)%4])
	return roundi(willingness*.01)

const LOSS_PER_DEATH=14
const SAFE_GAIN=5

func rate_service():
	var old=reputation
	var penalty=mini(15,delay*2)+mini(20,maxi(0,eta-DUE)*3)+lost.size()*LOSS_PER_DEATH
	affected.clear()
	if penalty==0:
		for group in distrust.keys():
			distrust[group]=maxi(0,distrust[group]-6)
			if not distrust[group]:
				distrust.erase(group)
	for i in lost:
		for group in community(name_card(i)):
			distrust[group]=mini(60,distrust.get(group,0)+18)
			if not affected.has(group):
				affected.append(group)
	reputation=clampi(old+(SAFE_GAIN if penalty==0 else -penalty),0,100)
	last_change=reputation-old
	var complaint=""
	if not lost.is_empty():
		var name=name_card(lost[0])[0].get_slice(" ",0)
		complaint="“Eu via "+name+" nessa passagem quase todo dia. Agora levo minha família de ônibus.”"
	elif riders()==0:
		complaint="Serviço exclusivo de carga. O contratante registrou a entrega "+("com atraso." if eta>DUE else "no prazo.")
	elif eta>DUE:
		complaint="“Chegamos às "+clock(eta)+". Perdi a última conexão em Linhai e tive de pagar um táxi.”"
	elif delay:
		complaint="“Comprei a passagem das 18h. Por que só saímos às "+clock(delay)+"?”"
	else:
		complaint="“Deu tempo de pegar a conexão em Linhai. Vou comprar a volta com vocês.”"
	reviews.push_front([month,DAYS[day],clock(delay),clock(eta),last_change,complaint])
	if reviews.size()>3:
		reviews.pop_back()

func plan_day():
	booked=-1
	delay=0
	minute=0
	eta=42+mileage()
	selected=day%2
	wait_signal=false
	via_valley=false

func until_clear():
	var finish=crossing_time()
	for lane in range(2):
		if not shield(lane):
			finish=maxi(finish,WINDOWS[day][lane].y)
	return finish-crossing_time()

func tickets():
	return riders()*FARE

func item(i):
	if cases:
		return ["diary","chain","none","tickets","bouquet","diary"][day*2+i] if name_card(i)[2]!="Novo funcionário" else "none"
	return ITEMS[day*3+i] if name_card(i)[2]!="Equipe do cais" else "bag"

func freight(arrival):
	return (2-seats)*(800 if arrival<=DUE else 500)

func profit(arrival,fuel_paid,vale):
	return tickets()+freight(arrival)-fuel_paid-80-(40 if vale else 0)

func name_card(i:int):
	return case_people[day*2+i] if cases else residents[day*3+i]

func cost(plan,passage):
	return (plan-network)*3000 + (2000 if passage and not walk else 0) + (abs(bend)*125 if network==0 else 0)

func section():
	return 80 if via_valley else 40+mileage()

func shield(i):
	return protected() or (bend<=-4 and i==0) or (bend>=4 and i>0) or not occupied(0 if i==0 else 1,crossing_time())

func start(plan,passage,repair,branch=day%2):
	if blocked():
		return false
	var bill = cost(plan,passage)+(4000 if repair and not bridge else 0)
	var petrol = (100-fuel)*4
	# Sempre preservar uma viagem pelo mercado em cada data restante.
	if plan<network or cash-bill < petrol+80+(2-day)*(400+4*mileage()):
		return false
	departure=cash
	network=plan
	walk=passage
	bridge=repair
	gas_bill=petrol
	cash-=bill+petrol+80
	fuel=60
	booked=demand(seats)
	minute=delay
	extra_wait=0
	section_spent=0
	selected=branch
	eta=42+delay+mileage()
	wait_signal=false
	lost=[]
	via_valley=false
	return true

func duration(litres:int):
	return (2 + ceili(litres/10.0)) if litres>0 else 0

func preview(litres:int,valley:bool):
	return 42+delay+duration(litres)+(7 if valley else mileage())

func enough(litres:int,valley:bool):
	if litres<0 or litres+fuel>100 or (valley and network<2):
		return false
	var remaining=fuel+litres-(80 if valley else 40+mileage())
	var reserve = ((100-remaining)*4+80+(1-day)*(400+4*mileage())) if day<2 else 0
	return remaining>=0 and cash>=litres*4+(40 if valley else 0)+reserve

func leave(litres:int,valley:bool):
	if not enough(litres,valley):
		return false
	cash-=litres*4+(40 if valley else 0)
	gas_bill+=litres*4
	fuel+=litres
	via_valley=valley
	eta=preview(litres,valley)
	return true

func avoid():
	var duration_left=until_clear()
	extra_wait+=duration_left
	eta+=duration_left
	minute=crossing_time()
	wait_signal=true

func protected():
	return walk or wait_signal or via_valley

func resolve(timeout:bool,instant=true):
	lost=[]
	total_people+=count_people()
	for i in range(count_people()):
		if not shield(i):
			if (i==0)==(selected==0):
				lost.append(i)
				if cases:
					case_gone.append(day*2+i)
				else:
					absent.append(day*3+i)
			records.append([name_card(i),lost.has(i)])
	if via_valley:
		note="O trem seguiu pelo vale. A feira continuou aberta."
	elif wait_signal:
		note="O sinal ficou fechado até a passagem esvaziar."
	elif walk:
		note="A passarela manteve os dois caminhos livres."
	elif shield(0) and shield(1):
		note="As duas passagens estavam livres quando o T17 chegou."
	else:
		note=("A chave manteve a rota" if timeout else "Você escolheu a via") + (" da feira." if selected==0 else " do canal.")
		if lost.is_empty():
			note+=" A travessia estava livre."
	debris[selected]+=lost.size()
	if instant:
		settle()

func settle():
	rate_service()
	travel(1.0)
	minute=eta
	paid+=freight(eta)+tickets()
	tickets_paid+=tickets()
	bills.append([departure-cash,gas_bill,eta,lost.duplicate(),note,profit(eta,gas_bill,via_valley),via_valley,tickets(),freight(eta),riders()])

func clock(minutes):
	return "%02d:%02d" % [18+int(minutes/60.0),int(minutes)%60]
