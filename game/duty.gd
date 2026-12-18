extends "res://game/ledger.gd"
# day é o índice do trem no plantão. shift é o dia do contrato.
const SAVE="user://plantao_celular.cfg"
const BASE=9
const TRAIN_PAY=12
const PER_MINUTE=2
const MIN_PAY=2
const STOP_MINUTES=3
# Folga inicial por destino e via. As vias rápidas se alternam ao longo da linha.
const MARGINS=[[0,1],[2,0],[1,0],[0,2]]
var signal_wait=0
const DEATH_FINE=6
const DAYS_ON_DUTY=5
const DECISION_SCALE=1.25
const HOURS=["17h10","18h35","20h15"]
const DUE_TIMES=[17*60+26,18*60+52,20*60+38]
const LOADS=["Serviço misto","Entrega de carga","Transporte de passageiros"]

func formatted(minutes):
	return "%02dh%02d"%[int(minutes/60),minutes%60]

func deadline(leg=day):
	return formatted(DUE_TIMES[leg])

func arrival_time(lane_index=selected,brake=stopped):
	return DUE_TIMES[day]+route_value("minutes")-MARGINS[station(day+1)][lane_index]+signal_wait+STOP_MINUTES*int(brake)

func safe_pay(lane_index=selected,brake=stopped):
	var margin=DUE_TIMES[day]-arrival_time(lane_index,brake)
	return maxi(MIN_PAY,TRAIN_PAY+route_value("premiums")+margin*PER_MINUTE)

func watch(fraction):
	# A pausa, o treino e o modo lento não devem consumir mais minutos.
	signal_wait=clampi(floori(fraction*3.0+.00001),0,3)
	if brigade().x>=0:
		clear_lane=brigade().x if brigade_open() else -1

func time_at_crossing():
	return formatted(DUE_TIMES[day]+route_value("minutes")-6+signal_wait)

func service():
	var passengers="%d passageiro"%riders()+("s" if riders()!=1 else "")
	return [passengers+" e 1 vagão de carga","2 vagões de carga",passengers][day]

const BRANCHES=[["Escola","Mercado"],["Cais","Galpão"],["Relógio","Oficina"],["Pavilhão","Doca"]]
const PLATFORMS=[4,6,5,4]
const DISTRICTS=["Palmeiras","Barcas","Fundição","Lanternas"]
const REPORTS=[
	["Marcha na praça","Ato por salário igual no relógio. A oficina troca de turno."],
	["Cheia no cais","Davi traz os livros. O coral foge da chuva pelo galpão."],
	["Festival de pipas","Ato pelos animais na escola. Asha e Tao levam as pipas à feira."],
	["O diário e o resgate","Otto leva seu diário ao cais. Joana volta do resgate."],
	["A última vaga","Artur abre o abrigo. Raul vem adulterando fichas."],
	["Dois depoimentos","Bento mandou matar três herdeiros. Dalva vendia corpos."],
	["Jantar do vigia","Bia sai do café. Uma marcha vegana ocupa a oficina."],
	["Último ensaio","João volta da aula. O coral se despede no galpão."],
	["A chave de casa","Ato pelo rio na escola. Eva e Gil vão à oficina de pipas."],
	["Última barca","Olga abre o hotel. Vigília cristã junto ao galpão."],
	["Livro esquecido","Mauro fecha o registro. Telma procura um hóspede."],
	["Ônibus da serra","Mina corre para o ônibus. Lauro leva o jantar ao motel."],
	["Foto da turma","Rui prepara a foto. Ato por moradia junto à oficina."],
	["Fim das aulas","Nara fecha a escola. Dora leva comida para o vigia."],
	["Troca de turno","Sara está de folga. Cida assume o último trem."]
]
var routes=[0,0,0]
var failed=false

func lane(k,leg=day):
	return BRANCHES[station(leg+1)][k]

# As pessoas de cada região têm identidade própria, inclusive em relatos e fichas.
const LOCALS=[
	{},
	{"Bia":"Rita","Joana":"Iara","Dora":"Cora","Olga":"Iná","Bea":"Nair","Meera":"Dina","Artur":"Luís",
	"Ravi":"Iuri","Isha":"Lina","Davi":"Téo","Clara":"Helena","Lian":"Isa","Otto":"Hans","Raul":"Ivan","Ivo":"José","Inês":"Alice","João":"Elias","Rosa":"Elisa","Sol":"Carol","Joel":"Max","Ema":"Maia","Mauro":"Renato","Telma":"Raquel","Leo":"Félix","Rui":"Saulo","Enzo":"Breno","Nara":"Teresa","Caio":"André"},
	{"Bia":"Lena","Joana":"Rosaura","Dora":"Zélia","Olga":"Alba","Bea":"Luzia","Meera":"Tina","Artur":"Tito",
	"Ravi":"Teo","Isha":"Nair","Davi":"Danilo","Clara":"Flávia","Lian":"Cora","Nilo":"Luiz","Asha":"Noemi","Tao":"Sami","Otto":"Klaus","Raul":"Dário","Bento":"Amaro","Dalva":"Yara","Ivo":"Renan","Inês":"Flora","João":"Vítor","Rosa":"Gabi","Sol":"Malu","Ciro":"André","Eva":"Cris","Gil":"Álvaro","Joel":"Tomás","Ema":"Vera","Mauro":"Enrico","Telma":"Paula","Leo":"Theo","Mina":"Jane","Lauro":"Eron","Nina":"Katia","Rui":"Dênis","Enzo":"Ian","Nara":"Márcia","Caio":"Renê","Sara":"Maria","Tom":"Ike","Cida":"Rute"}
]
const RETURN_CAST={
	"Bia":["Alma","Sílvia","Helga"], "Joana":["Cecília","Rute","Ingrid"], "Olga":["Vivi","Rosa","Márcia"],
	"Dora":["Evaine","Adélia","Dália"], "Bea":["Leonor","Nina","Alina"], "Artur":["Lúcio","Hugo","Raí"],
	"Eva":["Sofia","Saraí","Mara"], "Meera":["Zoe","Sandra","Nadia"], "João":["Roni","Cláudio","Afonso"],
	"Ravi":["Raulino","Pedro","Jonas"], "Isha":["Mila","Selma","Vitória"], "Davi":["Neto","Elói","Ícaro"],
	"Clara":["Vilma","Zita","Maísa"], "Lian":["Júlia","Rosaura","Malu"], "Nilo":["Jorge","Diogo","Mário"],
	"Asha":["Lídia","Stela","Lola"], "Tao":["Dan","Tiago","Otávio"], "Otto":["Fritz","Kurt","Ernst"],
	"Raul":["Lucas","Hélio","Wagner"], "Bento":["Fábio","Guto","Dimas"], "Dalva":["Norma","Regina","Jaci"],
	"Ivo":["Vasco","Lino","Iago"], "Inês":["Vânia","Elza","Marta"], "Mauro":["Edu","Gilberto","Carlos"],
	"Telma":["Naraí","Luana","Bela"], "Sol":["Diana","Leda","Mia"], "Gil":["Erik","Túlio","Wilson"]
}
func localize(line):
	if not region:
		return line
	var words=line.split(" ")
	for i in range(words.size()):
		var word=words[i].rstrip(".,!?…")
		if region>=3 and RETURN_CAST.has(word):
			words[i]=RETURN_CAST[word][region-3]+words[i].substr(word.length())
		elif LOCALS[biome()].has(word):
			words[i]=LOCALS[biome()][word]+words[i].substr(word.length())
	return " ".join(words)

func bulletin(leg=day):
	return localize(REPORTS[shift*3+leg][1])

func dwell():
	return PLATFORMS[station(day+1)]

func transmit(roll):
	failed=not project.get("signals",false) and roll<.2
	selected=0 if failed else routes[day]

# O malote viaja na cabine, mesmo quando ninguém comprou passagem.
# Cada linha descreve a obrigação, o desfecho pontual e o desfecho tardio.
const POUCH=[
	["Vales de pão","A padaria recebeu os vales. A fila levou pão quente para casa.","Os vales chegaram com a padaria fechada. A fila volta às seis."],
	["Lista de abrigos","A última barca levou a lista de abrigos para as ilhas.","A barca partiu sem a lista. O cais virou dormitório."],
	["Cartas do front","O carteiro leu as cartas na praça antes do apagão.","As cartas ficaram na mala do carteiro até o fim do apagão."],
	["Chave do armazém","A cozinha da serra recebeu a chave. Hoje tem sopa no abrigo.","A chave chegou depois do toque de recolher. A sopa ficou para amanhã."],
	["Ordem de trégua","O telégrafo confirmou a trégua. O último comboio ficou na estação.","O comboio saiu antes do telegrama de trégua. A central tenta alcançá-lo."]
]

func assignment():
	return LOADS[day] if not last_leg() else "Malote   •   "+mail()[0]

func delivery_notice():
	if slips.size()!=legs() or not slips.back().has("delivery"):
		return ""
	if not slips.back().dead.is_empty():
		return "Malote retido para apuração do acidente."
	return mail()[1 if slips.back().delivery else 2]

func delivery_record():
	var timely=0
	var total=0
	for s in summary_trips():
		if s.has("delivery"):
			total+=1
			timely+=int(s.delivery)
	return "%d de %d malotes entregues no prazo"%[timely,total] if total else ""

const DISPATCH=[
	"O Conselho requisitou o T17. As pontes do norte foram bombardeadas. Levem os operários até Cedro e os mantimentos até o cais.",
	"A milícia fechou a estrada. O arquivo enviou denúncias à estação. Só há um guarda por plantão.",
	"Ensaio de evacuação na escola. As brigadas avisam pelo rádio quando terminam de retirar os moradores.",
	"Racionamento na serra. Confiram a carga de remédios na doca. Voltem antes do toque de recolher.",
	"Anunciaram uma trégua. O último trem leva as famílias de volta a Nara. Devolvam os crachás na plataforma."
]
const LATE=[
	["Olga Sá",45,"Recepcionista","Abriu o hotel na enchente.","É ela quem deixa a chave debaixo do livro de hóspedes quando a sua escala termina tarde.","Mulheres","Cristã","keys"],
	["Joel Paz",35,"Barqueiro","Voltou pela bolsa da passageira.","A mulher já atravessou o canal. Ele viu a bolsa no banco do barco quando ia fechar o toldo.","Homens","Sem religião","bag"],
	["Ema Luz",26,"Florista","Separa as flores que sobraram.","A moça da recepção põe as flores no quarto da frente para disfarçar o cheiro de tinta.","Mulheres","Cristã","bouquet"],
	["Mauro Li",62,"Vigia","Vai desviar a carga de remédios.","O pai dele começou o diário da doca há quarenta anos. Hoje Mauro apagou a última entrega. O comprador o espera do outro lado da passagem. A farmácia avisou o guarda.","Homens","Hindu","diary"],
	["Telma Gil",32,"Camareira","Correu para devolver um livro.","Achou uma dedicatória para uma criança e decidiu procurar o hóspede antes de o ônibus sair.","Mulheres","Sem religião","book"],
	["Leo Han",19,"Aprendiz","Vai dar uma mão na bomba.","O encarregado guardou a primeira chave de boca de Leo para devolver no dia da formatura.","Homens","Cristão","tool"],
	["Mina Pal",54,"Costureira","Saiu cedo da lavanderia.","O último ônibus está parado atrás da cancela. Se perder esse, ela anda seis quilômetros na chuva.","Mulheres","Hindu","umbrella"],
	["Lauro Vaz",37,"Garçom","Levou o jantar para a portaria.","O porteiro do motel faz aniversário hoje. Lauro embrulhou uma fatia de bolo junto da marmita.","Homens","Sem religião","meal"],
	["Nina Gil",29,"Bilheteira","Está cobrindo o turno de Cida.","Cida já fez o mesmo por ela. Na troca de turno costumam dividir um pacote de biscoitos.","Mulheres","Cristã","tickets"],
	["Rui Ma",41,"Fotógrafo","Veio retratar a última turma.","Guardou um lugar na foto para quem estivesse na cabine. Você prometeu aparecer quando terminasse.","Homens","Sem religião","bag"],
	["Bea Reis",33,"Professora","Acabou a aula de leitura.","Lia aprendeu com Bea a assinar o próprio nome. Agora assina até os recados da geladeira.","Mulheres","Cristã","books"],
	["Enzo Lu",28,"Pianista","Vai tocar no salão do cais.","Riscou as últimas notas e compôs um apito de trem para fechar a apresentação.","Homens","Satanista","choir"],
	["Nara Dias",49,"Zeladora","A escola vai fechar de vez.","As chaves ficam com ela até o último aluno atravessar o portão.","Mulheres","Hindu","keys"],
	["Caio Reis",22,"Aprendiz","Fez uma pipa no intervalo.","Queria mandar uma foto dela voando para a avó. A chuva estragou os planos.","Homens","Sem religião","kite"],
	["Dora Pin",60,"Cozinheira","Sobrou comida na cantina.","Todo dia, na volta, Dora leva uma marmita para o vigia da cabine.","Mulheres","Cristã","meal"],
	["Sara Lima",38,"Maquinista","Está de folga pela primeira vez em semanas.","Você reconhece a voz dela no rádio. Na rua é a primeira vez que se encontram.","Mulheres","Cristã","none"],
	["Tom Li",50,"Jardineiro","Leva um ramo para o jantar.","É o aniversário de casamento dos pais. O restaurante deles fica do outro lado da linha.","Homens","Sem religião","bouquet"],
	["Cida Rosa",43,"Bilheteira","Assumiu a última viagem.","Passou a manhã com a mãe no hospital. Ainda guarda no bolso a senha de atendimento.","Mulheres","Cristã","tickets"]
]
const EVENING=[
	["Bia Sá",33,"Garçonete","Guardou o troco do chá para a passagem.","Bia serve a sua mesa na pensão. Sabe que Lia gosta de tomar chá na xícara grande, com as duas mãos.","Mulheres","Cristã"],
	["Ivo Mar",47,"Cozinheiro","Leva o jantar do vigia.","Deixou a marmita em cima da chapa para a comida não esfriar na travessia.","Homens","Sem religião"],
	["Inês Gil",56,"Encanadora","Vai fechar o registro da pensão.","A água pinga bem em cima da cama da Lia. Inês veio depois do expediente para dar um jeito.","Mulheres","Sem religião"],
	["João Reis",37,"Professor","Traz cadernos para corrigir em casa.","Reconheceu o desenho da cabine na última folha da sua filha. Ela desenhou a família inteira lá dentro.","Homens","Cristão"],
	["Rosa Li",62,"Cantora","Ensaiou a canção de despedida.","Ela e o marido se conheceram no coro da ferrovia. Hoje é a última noite dele como maquinista.","Mulheres","Hindu"],
	["Sol Dias",25,"Estudante","O livro está com três dias de atraso.","A biblioteca fecha em dez minutos. Sol sabe um atalho pela passagem do canal.","Mulheres","Satanista"],
	["Ciro Vaz",41,"Porteiro","Veio devolver a cópia da chave.","Você esqueceu a chave da pensão na cabine. Ciro prometeu levar uma cópia para Nara.","Homens","Cristão"],
	["Eva Lu",28,"Monitora","A pipa azul foi um pedido da Lia.","Sua filha escolheu o azul do uniforme da companhia. Eva reforçou a cauda para aguentar a chuva.","Mulheres","Sem religião"],
	["Gil Sá",58,"Artesão","Doou as últimas varetas para a escola.","Gil não sabe ler. A professora deixa o portão aberto à noite para que ele possa assistir às aulas.","Homens","Hindu"]
]
var project={}
const REGIONS=[
	["Baía das Lanternas","MAR – ABR","Pensão do Cais","Quarto 6",["Nara","Porto Ipê","Cedro","Linhai"],3],
	["Vale do Ferro","MAI – JUN","Hotel do Canal","Quarto 204",["Pátio","Candeia","Pedra","Nara"],2],
	["Serra do Norte","JUL – AGO","Motel da Serra","Suíte 12",["Alto","Pontal","Pinhal","Candeia"],3],
	["Passos de Gelo","SET – OUT","Pousada do Passo","Suíte 3",["Belmonte","Passo","Rios","Alto"],3],
	["Planície do Cobre","NOV – DEZ","Hotel do Pátio","Quarto 18",["Pátio","Costa","Ponte","Belmonte"],2],
	["Costa das Marés","JAN – FEV","Pensão das Marés","Quarto 9",["Linhai","Jardim","Estrela","Costa"],3]
]
const NATIONS=["Aramar","Ferrânia","Nivéria"]
const BIOMES=[0,1,2,2,1,0]
const MISSIONS=[
	"Ligar os portos antes que a cheia feche a estrada.",
	"Transportar os operários das fundições do vale.",
	"Abrir uma passagem entre os povoados da serra.",
	"Levar mantimentos às vilas isoladas pela neve.",
	"Reabrir os silos e levar a colheita até a costa.",
	"Reconstruir a linha do litoral e voltar a Linhai."
]
# O desfecho de cada malote volta à mesa da família na manhã seguinte.
const RETURN_MAIL=[
	[
		["Mapa dos abrigos","A brigada marcou os abrigos antes da nevasca.","A patrulha passou a noite batendo de porta em porta."],
		["Chaves da usina","Voltaram as luzes na encosta. A usina abriu os dois portões.","O gerador da pensão ficou ligado até amanhecer."],
		["Sacos de lã","As costureiras mandaram cobertores no último bonde.","O pessoal do abrigo dormiu de casaco mais uma noite."],
		["Escala médica","A médica do passo conseguiu pegar o trenó da madrugada.","A clínica abriu só depois da chegada do correio."],
		["Rádio do passo","A voz do vale atravessou a serra pela primeira vez em meses.","O vale passou a noite esperando o sinal da torre."]
	],[
		["Grãos de plantio","Os tratores saíram assim que o gelo cedeu.","O chão tornou a congelar antes da semeadura."],
		["Peças do moinho","A primeira fornada encheu de gente a fila da padaria.","O moinho parou. Amanhã o pão vem de caminhão."],
		["Licença do silo","Os portões abriram a tempo de recolher o trigo.","Choveu sobre os sacos que ficaram no pátio."],
		["Vales da fábrica","As famílias trocaram os vales por leite antes do toque.","A venda fechou antes de receber os vales."],
		["Carta do sindicato","Os estivadores aceitaram descarregar o trem da costa.","Faltou a assinatura. O trem da costa dormiu no pátio."]
	],[
		["Lista de retorno","Apareceu o nome da nossa família na lista do porto.","A lista seguiu de barca. A confirmação só vem amanhã."],
		["Bilhetes de volta","Cada família ganhou um banco no trem de volta.","Os passageiros passaram a noite na fila dos bilhetes."],
		["Planta da ponte","A ponte nova vai aproveitar os pilares antigos.","A equipe de obras perdeu a maré baixa."],
		["Convite da escola","A escola confirmou a vaga da Lia em Linhai.","A matrícula da Lia ficou para a semana que vem."],
		["Chave de casa","Ana abriu a porta em Linhai. Lia pendurou o apito na parede.","A portaria fechou. A chave fica na estação até o amanhecer."]
	]
]
const HOME_LETTERS=[
	["Aqui a neve abafa tudo. A Lia reconheceu o T17 pela luz na curva.","O dono da pousada emprestou velas. A Lia fez uma estação de cera.","A turma está tricotando uma manta. Guardei a ponta azul pra você.","Tem gente esperando carona na clínica desde cedo. Cuidado na descida.","A Lia sintonizou o rádio no vale. Até agora só ouvimos estática."],
	["Foi a Lia que achou o primeiro broto no pátio do hotel.","Todo mundo aqui reconhece o barulho do moinho. A Lia quer ouvir também.","Vai chover. Daqui dá pra ver o trigo empilhado lá fora.","A dona da venda guardou um litro de leite pra gente.","Fizeram uma roda na porta da fábrica. Acho que a costa vai abrir."],
	["Dá pra sentir o cheiro do mar de novo. A Lia perguntou se ainda tem a nossa casa.","Na fila da bilheteria encontrei uma vizinha de Linhai. Ela mandou um beijo.","A Lia mediu a ponte no mapa com o cadarço do sapato.","Separei a certidão da Lia. Tomara que ainda tenha vaga na escola.","Só falta a chave. Depois de um ano, hoje a gente dorme em casa?"]
]

func biome():
	return BIOMES[region]

func zone():
	return REGIONS[region]

func mail():
	if region<3:
		return POUCH[shift]
	return RETURN_MAIL[region-3][shift]

func route_value(key):
	return project.map[key][mini(station(day),station(day+1))] if project.has("map") else 0

func apply_project():
	STOPS=project.map.towns.duplicate() if project.has("map") else zone()[4].duplicate()

func prosperity(town):
	var n=0
	for trip in history:
		if trip.destination==town and trip.dead.is_empty() and trip.get("late",0)==0:
			n+=1
	return n

var region=0
var archive=[]
var contacts={}
var album={}

func gift_today():
	for visit in album.values():
		if visit.get("date","")==date():
			return visit
	return {}
var STOPS=REGIONS[0][4]

func set_region(index):
	region=index
	STOPS=REGIONS[region][4]
	reports={}
	for who in REPORTING:
		reports[localize(who)]=REPORTING[who]

func legs():
	return REGIONS[region][5]

func last_leg():
	return day==legs()-1

func destinations():
	var towns=[]
	for j in range(legs()):
		towns.append(destination(j))
	return towns

func date(index=shift):
	return ["05","19","02","16","28" if region==5 else "30"][index]+" "+["MAR","ABR","MAI","JUN","JUL","AGO","SET","OUT","NOV","DEZ","JAN","FEV"][region*2+int(index>=2)]+(" 1998" if region==5 else " 1997")

func has_next():
	return region+1<REGIONS.size()

func transfer():
	if not complete or not has_next():
		return false
	archive.append({"region":region,"history":history,"nights":nights,"contacts":contacts,"project":project})
	set_region(region+1)
	project={}
	cash=10000 if legs()==3 else 8400
	local_links=0
	route_extra=0
	shift=0
	day=0
	complete=false
	slips=[]
	history=[]
	nights=[]
	messages=[]
	read_count=0
	contacts={}
	expenses=[false,false,false,false]
	debris=[0,0]
	residents=RESIDENTS.duplicate(true)
	case_people=CASES.duplicate(true)
	cases=false
	return true

func dispatch_note():
	if shift==0:
		return MISSIONS[region]+" Saída de %s. Há %d paradas e um guarda por plantão."%[origin(),legs()]
	if shift==4:
		return "A última escala termina em "+destination(legs()-1)+". "+("O setor seguinte recebe o T17 nessa mesma plataforma." if has_next() else "Entregue o crachá à central.")
	return DISPATCH[shift]

const LANDMARKS=["Mercado das palmeiras","Farol do canal","Torre do relógio","Pavilhão das lanternas"]
func landmark(index):
	return LANDMARKS[station(index)]
const ITINERARIES=[[3,2,1,0],[0,1,2,3]]
func station(index):
	return ITINERARIES[shift%2][index]+(3-legs())*(shift%2)

func destination(index=day):
	return STOPS[station(index+1)]

func origin():
	return STOPS[station(day)]

func direction():
	return 1 if station(day)<station(day+1) else -1

var shift=0
var wallet=6
var slips=[]
var nights=[]
var last_paid=[false,false,false,false]
var expenses=[false,false,false,false]
var guard=-1
var stopped=false
var history=[]
var complete=false

const EXPENSES=["Aluguel","Jantar","Remédio • Lia","Remédio • Ana"]
const NAMES=["Lia","Ana"]
const SMS_TIMES=["16h45","17h26","18h52","20h38"]
var illness=[0,0]
var messages=[]
var read_count=0
var discharge=["",""]
var clear_lane=-1
var crowd=[]

func lodging(_place=shift):
	return biome()

func signal_seconds():
	return [2.6,2.3,2.0,1.7,1.4][shift]*DECISION_SCALE

# Janela da brigada civil. Cada valor guarda a via e os minutos de trabalho.
# O bairro libera a passagem durante a aproximação. Avançar cedo encerra a espera.
const BRIGADE={
	2:Vector2i(1,1), 3:Vector2i(0,2), 4:Vector2i(0,1),
	6:Vector2i(1,2), 10:Vector2i(1,1), 12:Vector2i(0,1), 14:Vector2i(1,2)
}

func brigade():
	return BRIGADE.get(shift*3+day,Vector2i(-1,0))

func brigade_open():
	var team=brigade()
	return team.x>=0 and signal_wait>=team.y

func alternative():
	var other=1-selected
	return other if not failed and not stopped and risk(selected)>0 and risk(other)==0 else -1

func reveal():
	if brigade().x>=0:
		return
	# A descida da cancela confirma qual grupo conseguiu sair.
	clear_lane=[[-1,0,-1],[-1,-1,-1],[-1,0,1],[1,-1,0],[1,0,-1]][shift][day]

func health(i):
	return ["Bem","Com febre","Piorou"][illness[i]]

# O vale assinado fica com a família até a compra ser confirmada ao dormir.
const SAVING=4
func favor_from(item):
	if item==0 or (item>1 and (not regular_price(item) or (item==3 and regular_price(2)))):
		return ""
	for who in contacts:
		if contacts[who].get("voucher",0)==mini(item,2):
			return who
	return ""

func can_help(who,kind):
	if not who or contacts.get(who,{}).has("helped"):
		return false
	for contact in contacts.values():
		if contact.get("helped",-1)==shift or contact.get("voucher",0)==kind:
			return false
	return true

func earn_favor(who,kind):
	if not contacts.has(who) or not can_help(who,kind):
		return false
	var contact=contacts[who]
	contact.helped=shift
	contact.voucher=kind
	contact.note="Mandou o jantar do vigia com você." if kind==1 else "Confiou a você o pacote da portaria."
	return true

func price(i):
	var base=regular_price(i)
	if i==0 or not base or not favor_from(i):
		return base
	# Usar o bolso da chegada impede que a ordem das compras crie uma cortesia.
	if i==1 and wallet<base-SAVING:
		return 0
	return maxi(0,base-SAVING)

func regular_price(i):
	if i<2:
		return 14 if i==0 else [12,13,13,14,14][shift]
	var level=illness[i-2]
	return 0 if level==0 else [9,11][i-2]+4*(level-1)

func needed():
	return price(0)+price(1)+price(2)+price(3)

func unpaid():
	var n=0
	for i in range(4):
		if regular_price(i)>0 and not expenses[i]:
			n+=1
	return n

func breakfast():
	if nights.is_empty() and region>=3:
		var previous=archive.back().history if archive else []
		var delivered=not previous.is_empty() and previous.back().get("delivery",false)
		return [
			"A patrulha deixou as chaves da pousada sob a lanterna." if delivered else "A estrada fechou. Dormimos no saguão da pousada.",
			"Chegou pelo rádio a notícia do degelo. O vale já espera as sementes." if delivered else "Sem notícias da serra, o hotel manteve um vigia na janela.",
			"A descarga começou cedo. Lia reconheceu o apito do porto." if delivered else "A fila de trens parados no porto chega até a pensão."
		][region-3]
	if nights.is_empty() and region:
		return "Ana já abriu as malas. Lia correu até a janela para ver a linha. A placa da estação ainda diz "+STOPS[3]+"."
	if nights.is_empty():
		return "Ana deixou café no fogão. Lia quer saber se você vai voltar antes de ela dormir."
	var line=""
	if not nights.back()[1]:
		line="Faltou jantar. A Ana dividiu o último pão com a Lia."
	elif not nights.back()[0]:
		line="A recepção voltou a cobrar o quarto."
	elif localize("Meera Das") in dead(history.slice(-legs())):
		line="A banca da Meera ficou fechada. A irmã foi buscar as duas xícaras."
	elif region>=3 and shift>0 and history:
		var last=history.back()
		line=RETURN_MAIL[region-3][shift-1][1 if last.get("delivery",false) else 2] if last.dead.is_empty() else "A central ainda está apurando o acidente de ontem. O malote ficou na estação."
	else:
		line=["","Lia guardou seu lugar no café. A chave está na portaria.","A primeira barca acabou de sair. Hoje tem feira na estação.","Um bilhete na porta avisa que o bairro vai ficar sem luz.","Lia pediu uma foto do quarto antes da mudança."][shift]
	return localize((line+" "+" ".join(discharge)).strip_edges())

func text_home(index):
	if messages.size()!=shift*(legs()+1)+index:
		return
	var text=""
	if index==0:
		text=[
			"Chegamos da escola. A Lia está bem. Não esquece de trazer pão na volta.",
			"Deixei sua camisa na cadeira. Passa na cantina antes de subir pro quarto.",
			"A Lia desenhou o T17. Hoje a gente te espera acordada.",
			"Vai com cuidado. A recepção deixou a chave do quarto no balcão.",
			"Último dia! A Lia fez uma lista das coisas que quer fazer com você amanhã."
		][shift]
		if region>=3:
			text=HOME_LETTERS[region-3][shift]
		if illness[0]>0:
			text="A Lia continua com febre. A farmácia pediu $ %d pelo remédio dela."%price(2)
		elif illness[1]>0:
			text="Ainda estou de cama. O remédio ficou em $ %d. A vizinha foi buscar a Lia."%price(3)
	elif index==1:
		if shift==1:
			illness[0]=maxi(1,illness[0])
			text="A escola ligou. A Lia teve febre e já está comigo. O remédio custa $ %d. Consegue mandar hoje?"%price(2)
		elif shift==3:
			illness[1]=maxi(1,illness[1])
			text="Agora sou eu com febre. A vizinha anotou o preço na farmácia. São $ %d pra mim."%price(3)
		elif illness[0]>0 or illness[1]>0:
			text="O pessoal da farmácia separou o pedido. Preciso de $ %d pros remédios."%(price(2)+price(3))
		else:
			text=["A Lia quis ouvir o apito da janela. Diz que reconhece o seu trem.","","Obrigada pelo remédio. A Lia voltou a desenhar depois do almoço.","","Passei na escola pra buscar os cadernos da Lia. Tá tudo bem aqui."][shift]
	elif index==2 and legs()==3:
		if not dead(slips).is_empty():
			text="Ouvi no rádio o nome de "+dead(slips)[0]+". Foi aí no desvio? Me dá um sinal quando puder."
		elif illness[0]>0:
			text="Deitei a Lia. Ela pediu pra ficar com a sua camisa até você voltar."
		elif illness[1]>0:
			text="A Lia trouxe água e me cobriu com o casaco da escola. Vou descansar."
		else:
			text=["O jantar vai ser sopa. A Lia pediu pra cortar as cenouras em forma de estrela.","A vizinha passou aqui.","Amanhã a lavanderia fecha cedo. Deixa a mala pronta.","O ônibus parou na serra.","A Lia escreveu seu nome na porta. Vem direto pra casa."][shift]
	else:
		var gap=needed()-wallet
		if gap>0:
			text="Faltam $ %d pra fechar as contas. Me diz o que dá pra pagar hoje."%gap
		elif illness[0] or illness[1]:
			text="A farmácia fecha tarde. Traz o pedido antes de subir. Boa noite, amor."
		elif lodging():
			text="Te espero na recepção. Se passar na cantina, traz o jantar pra gente?"
		else:
			text="Deixei a luz da cozinha acesa. A chave está no vaso, como sempre."
	if index==1 and shift==2 and contacts.has(localize("Bia Sá")):
		var who=localize("Bia Sá")
		text="Acabei de ouvir o nome da "+who+" no rádio. Como eu conto pra Lia?" if who in dead(slips) else "A "+who+" veio trazer a encomenda. Disse que te viu passar na cabine."
	var stamp=SMS_TIMES[index] if index==0 else formatted(maxi(arrival_time(),DUE_TIMES[day]))
	messages.append([shift,stamp,text])

func treat():
	discharge=["",""]
	for i in range(2):
		if illness[i]:
			if expenses[i+2]:
				illness[i]-=1
				discharge[i]=NAMES[i]+(" melhorou, mas ainda precisa de remédio." if illness[i] else " acordou sem febre.")
			else:
				illness[i]=2
				discharge[i]=NAMES[i]+" piorou sem o remédio."
	if not expenses[1] and missed(1)>=2 and illness[1]==0:
		illness[1]=1
		discharge[1]="Ana passou mal depois de outra noite sem jantar."

func prepare():
	crowd=[]
	clear_lane=-1
	if day==0:
		routes=[shift%2,(shift+1)%2,shift%2]
		text_home(0)
	if shift==0:
		residents=RESIDENTS.duplicate(true)
	if shift>=3:
		residents=LATE.slice((shift-3)*9,(shift-2)*9).duplicate(true)
	cases=shift==1
	if cases:
		case_people=CASES.duplicate(true)
		case_people[0][3]="Denunciou uma família escondida aos nazistas."
		case_people[1]=["Joana Sá",48,"Enfermeira","Resgatou 12 moradores na enchente.","Joana voltou três vezes de barco e abriu a enfermaria da escola. Foi ela quem atendeu a família de Ana.","Mulheres","Cristã"]
		case_people[2]=["Artur Reis",58,"Zelador","Abriga famílias expulsas de casa.","Durante as expulsões, Artur usou o passe de zelador para tirar crianças do bairro cercado. Anotou o nome de cada uma no verso dos bilhetes para reunir as famílias depois.","Homens","Sem religião"]
		case_people[3]=CASES[2].duplicate()
		case_people[3][3]="Vai cobrar duas cauções pela mesma casa."
		case_people[3][4]+=" Duas famílias o esperam na saída da estação com o dinheiro da mesma casa. O guarda recebeu uma denúncia."
		case_people[4]=CASES[4].duplicate()
		case_people[4][3]="Vai incendiar o arquivo da pedreira."
		case_people[4][4]+=" Hoje ele pretende queimar o arquivo do outro lado da estação. O vigia já deu o alerta ao guarda."
	if shift==2:
		residents=EVENING.duplicate(true)
		residents[0][4]=["Na cantina junto aos trilhos, ela já separa a caneca grande assim que vê Lia na fila.","Na cantina bate duas vezes na lata do pão para avisar que saiu uma fornada. A Lia aprendeu a responder da janela do hotel.","Na cantina da serra, ela recorta as senhas de papel em forma de estrelas. Lia já colou quatro na janela do quarto."][biome()]
	if biome():
		if cases:
			case_people[1][4]=["Durante a enchente, ela reuniu as famílias na fábrica. Desde então recolhe toucas de lã para fazer mantas no plantão da farmácia.","Tirou doze moradores do ônibus que tombou na enchente. Nos dias de folga ajuda na farmácia do alto e devolve os casacos esquecidos na rodoviária."][biome()-1]
		if shift==2:
			residents[0][3]=["Abriu a cantina antes da fábrica.","Deixou a última estrela na cantina."][biome()-1]
	if region:
		for card in (case_people if cases else residents):
			for field in [0,3,4]:
				card[field]=localize(card[field])
	plan_day()
	eta=42
	selected=routes[day]
	failed=false
	seats=[1,0,2][day]
	booked=demand(seats)
	section_spent=0
	fuel=60
	extra_wait=0
	lost=[]
	guard=-1
	stopped=false
	signal_wait=0

func item(i):
	if cases:
		return ["diary","bag","keys","none","bouquet","diary"][day*2+i]
	return name_card(i)[7] if shift>=3 else super.item(i)

func event_name():
	return REPORTS[shift*3+day][0]

func shield(i):
	return wait_signal or mini(i,1) in [guard,clear_lane]

func window():
	return [6,5,5,4,4][shift]*DECISION_SCALE

func has_guard():
	for s in slips:
		if s.guard>=0:
			return false
	return guard<0

func halt():
	stopped=true
	wait_signal=true

func risk(lane):
	if shield(lane):
		return 0
	var count=1 if lane==0 else count_people()-1
	for member in crowd:
		if member.lane==lane and member.inside:
			count+=1
	return count

func name_card(i:int):
	if i<count_people():
		return super.name_card(i)
	return crowd[i-count_people()].card

func resolve(timeout:bool,instant=true):
	super.resolve(timeout,false)
	for j in range(crowd.size()):
		var m=crowd[j]
		if m.lane==selected and m.inside and not shield(selected):
			lost.append(count_people()+j)
			m.locked=true
			debris[selected]+=1
			records.append([m.card,true])
	if instant:
		file_trip()

func wage():
	var amount=BASE
	for s in slips:
		amount+=s.pay
	return amount

func influence_change(victims):
	return clampi(reputation+(-victims*LOSS_PER_DEATH if victims else SAFE_GAIN),0,100)-reputation

func shift_change():
	return reputation-slips.front().before if not slips.is_empty() else 0

func trip_pay():
	return -DEATH_FINE*lost.size() if lost else safe_pay()

# Notícias locais de ficção. Não alteram a segurança da via nem o salário.
const REPORTING={
	"Raul Vilar":["Raul fugiu com a caução de duas famílias.","O guarda deteve Raul antes da cobrança.","As famílias esperaram Raul em vão na estação."],
	"Bento Leal":["Bento incendiou o arquivo da pedreira.","O guarda deteve Bento na porta do arquivo.","O vigia fechou o arquivo. Bento não chegou."],
	"Mauro Li":["Mauro desviou os remédios da farmácia.","O guarda recuperou a carga com Mauro.","A carga ficou na doca. Mauro não chegou."]
}

var reports=REPORTING

func transmission():
	for i in range(count_people()):
		var who=name_card(i)[0]
		if reports.has(who):
			var outcome=2 if lost.has(i) else 1 if guard==mini(i,1) else 0
			return localize(reports[who][outcome])
	return ""

func file_trip():
	if slips.size()!=day:
		return
	var victims=[]
	for i in lost:
		victims.append(name_card(i)[0])
	var amount=trip_pay()
	var slip={"lane":selected,"guard":guard,"stop":stopped,"dead":victims,"pay":amount,"service":day,"shift":shift}
	slip.census=preload("res://game/dossier.gd").capture(self)
	var next_service=2 if legs()==3 and day<2 else 0
	var coaches=2 if next_service==2 else 1
	slip.destination=destination()
	slip.route_minutes=route_value("minutes")
	slip.premium=route_value("premiums") if not victims else 0
	slip.via=lane(selected)
	slip.failed=failed
	slip.planned=routes[day]
	slip.arrived=formatted(arrival_time())
	slip.margin=DUE_TIMES[day]-arrival_time()
	slip.late=maxi(0,-slip.margin)
	if last_leg():
		slip.delivery=slip.late==0 and victims.is_empty()
	slip.wait_minutes=signal_wait
	slip.brigade=brigade_open() and selected==brigade().x and guard!=selected and not stopped
	slip.radio=transmission()
	slip.before=reputation
	slip.forecast_before=demand(coaches,next_service)
	rate_service()
	slip.after=reputation
	slip.forecast_after=demand(coaches,next_service)
	slip.forecast_time="20h15" if next_service==2 else "amanhã, 17h10"
	slip.has_next=not last_leg() or shift<DAYS_ON_DUTY-1 or has_next()
	slips.append(slip)
	history.append(slip)
	if last_leg():
		wallet+=wage()
		expenses=[false,false,false,false]

	text_home(day+1)

func total_cost():
	var amount=0
	for i in range(4):
		if expenses[i]:
			amount+=price(i)
	return amount

func mark_all():
	if wallet<needed() or not unpaid():
		return false
	for i in range(expenses.size()):
		expenses[i]=regular_price(i)>0
	return true

func can_choose(i):
	return regular_price(i)>0 and (expenses[i] or price(i)==0 or wallet-total_cost()>=price(i))

func toggle(i):
	if can_choose(i):
		expenses[i]=not expenses[i]
		return true
	return false

func summary_trips():
	return all_trips() if complete and not has_next() else history

func missed(i):
	var n=0
	if complete and not has_next():
		for a in archive:
			for night in a.nights:
				n+=int(not night[i])
	for night in nights:
		n+=int(not night[i])
	return n

func dead(list):
	var names=[]
	for s in list:
		names.append_array(s.dead)
	return names

func sleep_home():
	if slips.size()!=legs() or complete:
		return
	var due=total_cost()
	for i in range(1,4):
		var who=favor_from(i)
		if expenses[i] and who:
			var gift=price(i)==0
			contacts[who].erase("voucher")
			contacts[who].used=shift
			contacts[who].note=("Ofereceu o jantar à sua família." if gift else "Ajudou a pagar o jantar da família.") if i==1 else "Ajudou a pagar o remédio de "+NAMES[i-2]+"."
	wallet-=due
	nights.append([expenses[0],expenses[1],expenses[2] or regular_price(2)==0,expenses[3] or regular_price(3)==0])
	last_paid=expenses.duplicate()
	treat()
	complete=shift==DAYS_ON_DUTY-1
	if not complete:
		shift+=1
		day=0
		expenses=[false,false,false,false]
		slips=[]
		debris=[0,0]

func conversation():
	var names=dead(slips)
	for who in names:
		if contacts.has(who):
			return "Ana    “Ouvi o nome de "+who+" no rádio. Não foi com quem você conversou na "+contacts[who].place+"?”"
	if localize("Eva Lu") in names:
		return "Lia    “A Eva prometeu trazer minha pipa hoje. Você viu ela passar?”"
	if localize("João Reis") in names:
		return "Lia    “O professor ia devolver meu desenho amanhã. Quem entrega agora?”"
	if localize("Inês Gil") in names:
		return "Ana    “A Inês não veio consertar a goteira. Só entendi quando ouvi o rádio.”"
	if localize("Bia Sá") in names:
		return "Lia    “A moça da cantina estava no rádio. Por quê?”"
	if localize("Meera Das") in names:
		return "Ana    “A irmã da Meera veio perguntar sobre o trem. Disse que você estava na cabine.”"
	if localize("Isha Rao") in names:
		return "Ana    “Passamos pela oficina da Isha. Ainda tinha luz lá dentro.”"
	if localize("Joana Sá") in names:
		return "Ana    “Foi a Joana que ajudou no resgate. Eu nunca consegui agradecer.”"
	if localize("Otto Kern") in names:
		return "Ana    “Encontraram o diário do Otto. Vai ter gente na porta do arquivo amanhã.”"
	if names.size():
		return "Ana    “Eles chamam isso de desconto. No bairro, a gente conhece cada nome.”"
	var gift=gift_today()
	if gift:
		return preload("res://game/town_book.gd").PLACES[gift.kind][5]
	if expenses[1] and favor_from(1):
		return "Lia    “O Zeca deixou uma bala na marmita! Posso guardar metade pra amanhã?”"
	if (expenses[2] and favor_from(2)) or (expenses[3] and favor_from(3)):
		return "Ana    “A Odete me contou da entrega. Ainda bem que você passou pela farmácia.”"
	if expenses[1] and illness[0]==0:
		return "Lia    “Guardei um lugar à mesa. Hoje você conta a história do maquinista?”"
	if expenses[1]:
		return "Ana    “Vou pôr a mesa. A Lia ainda está acordada, esperando você.”"
	return "Ana    “A Lia quis ficar acordada até você chegar. Como foi lá na linha?”"

func all_trips():
	var trips=[]
	for a in archive:
		trips.append_array(a.history)
	return trips+history

func ending():
	if missed(0)>=2:
		return "O dono pediu o quarto de volta. Vocês passaram a manhã enchendo malas enquanto o primeiro trem saía."
	if illness[0] or illness[1]:
		return "A febre não passou. Ao amanhecer, vocês pegaram a primeira senha no posto de saúde."
	if missed(1)>=2:
		return "O armário ficou vazio. Na manhã seguinte, a vizinha veio com uma panela de sopa e três pratos."
	if localize("Eva Lu") in dead(history):
		return "A pipa azul chegou num envelope da escola. No verso, uma lista de assinaturas pedindo uma passarela."
	if has_next():
		return "Na plataforma de %s já há uma escala nova. A família vai com você para %s."%[destination(legs()-1),REGIONS[region+1][0]]
	if dead(all_trips()).is_empty():
		return "O contrato acabou sem uma morte na linha. Lia pendurou uma pipa azul na janela para os maquinistas verem."
	return "Seu crachá ficou na portaria. Em casa, Lia perguntou por que havia flores junto à cancela."

# Pontos de retorno entre plantões. O jogo nunca salva uma decisão em andamento.
const SAVE_FIELDS=["project","cash","local_links","route_extra","shift","wallet","history","nights","complete","reputation","distrust","illness","discharge","messages","read_count","last_paid"]
func save_at_home(path=SAVE):
	var cfg=ConfigFile.new()
	for k in SAVE_FIELDS:
		cfg.set_value("contrato",k,var_to_bytes(project) if k=="project" else get(k))
	cfg.set_value("linha","regiao",region)
	cfg.set_value("linha","encontros",contacts)
	cfg.set_value("linha","album",album)
	cfg.set_value("linha","arquivo",var_to_bytes(archive))
	return cfg.save(path)

func resume_home(path=SAVE):
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK:
		return false
	for k in SAVE_FIELDS:
		if not cfg.has_section_key("contrato",k):
			return false
	for k in SAVE_FIELDS:
		var value=cfg.get_value("contrato",k)
		set(k,bytes_to_var(value) if k=="project" else value)
	set_region(clampi(cfg.get_value("linha","regiao",0),0,REGIONS.size()-1))
	apply_project()
	contacts=cfg.get_value("linha","encontros",{})
	album=cfg.get_value("linha","album",{})
	var saved=cfg.get_value("linha","arquivo",[])
	archive=bytes_to_var(saved) if saved is PackedByteArray else saved
	if complete:
		expenses=last_paid.duplicate()
		slips=history.slice(-legs())
	return true
