extends SceneTree
const Ledger=preload("res://game/ledger.gd")
var checks=0
var errors=0
func verify(test,why):
	checks+=1
	if not test:
		push_error(why)
		errors+=1

func _initialize():
	for xy in [[0,42,20],[10,45,30],[20,46,40],[30,47,50],[40,48,60]]:
		var r=Ledger.new()
		verify(r.start(1,false,false),"obra inicial")
		verify(not r.leave(30,true),"via ausente")
		verify(r.leave(xy[0],false),"bomba")
		r.resolve(false)
		verify(r.fuel==xy[2] and r.eta==xy[1],"feira")
		var exposures={0:3,10:3,20:3,30:2,40:0}
		verify(r.lost==([0] if xy[0]<30 else []) and r.records.size()==exposures[xy[0]],"exposição")
	for qty in [20,30,40]:
		var r=Ledger.new()
		verify(r.start(2,false,false),"via dupla")
		var prev=r.cash
		verify(not r.leave(10,true) and r.cash==prev,"combustível insuficiente")
		verify(r.leave(qty,true),"contorno")
		r.resolve(false)
		verify(r.eta==51+int(qty/10.0) and r.fuel==qty-20,"litros e prazo")
		verify(r.records.is_empty() and r.paid==1328,"pagamento do vale")
	for shift in range(-7,7):
		for lane in [0,1]:
			var r=Ledger.new()
			r.bend=shift
			for j in range(3):
				r.day=j
				if r.blocked():
					r.clean(true)
				verify(r.start(1,false,true),"caixa reservado")
				verify(r.leave(0,false),"rota")
				r.selected=lane
				r.resolve(false)
				var empty=34+abs(shift)>=r.WINDOWS[j][lane].y
				verify(r.lost.is_empty()==(empty or (shift<=-4 and lane==0) or (shift>=4 and lane==1)),"desvio")
				verify(r.fuel==20-abs(shift),"litros")
			verify(r.cash+r.cleaning_paid==1760-133*abs(shift),"não repetir obra")
	var book=Ledger.new()
	verify(not book.start(2,true,true) and book.cash==10000,"sem caixa")
	verify(book.start(1,false,false) and book.leave(0,false),"início")
	book.avoid()
	book.resolve(false)
	verify(book.records.is_empty() and book.eta==48 and book.paid==1628,"esperar")
	book.day=1
	verify(book.start(1,true,false) and book.leave(0,false),"construir passarela")
	book.resolve(false)
	verify(book.records.is_empty() and book.paid==3256,"passarela")
	var dirt=Ledger.new()
	for j in range(2):
		dirt.day=j
		dirt.start(1,false,false)
		dirt.leave(0,false)
		dirt.resolve(false)
	verify(dirt.debris==[1,2] and dirt.blocked(),"acúmulo por passagem")
	dirt.next_month()
	verify(dirt.name_card(0)[0]!="Meera Das" and dirt.name_card(1)[0]=="Ravi Sen","sucessão de moradores")
	var balance=dirt.cash
	verify(not dirt.start(1,false,false) and dirt.cash==balance,"interdição entre meses")
	verify(dirt.clean_price()==390 and dirt.clean(true),"cobrança")
	verify(dirt.cash==balance-390 and not dirt.clean(true) and not dirt.blocked(),"liberação e cobrança única")
	dirt.debris=[2,2]
	dirt.cash=1200
	dirt.fuel=20
	dirt.clean(true)
	verify(dirt.cleaning_due==480 and dirt.cash==1200,"não bloquear contrato sem caixa")
	var live=Ledger.new()
	live.start(1,false,false)
	live.feed(.5)
	verify(live.fuel==80 and live.minute==10,"primeiro trecho")
	live.feed(1.0)
	live.leave(0,false)
	for tick in range(100):
		live.travel(tick*.005)
	verify(live.fuel==40,"consumo fracionado")
	for i in range(5):
		live.hold_minute()
	verify(live.shield(0) and not live.shield(1),"horários distintos")
	live.resolve(false)
	verify(live.lost.is_empty() and live.fuel==20 and live.paid==1628,"espera antes da travessia")
	var company=Ledger.new()
	company.seats=2
	verify(company.riders()==31 and company.freight(42)==0 and company.tickets()==1426,"passageiros")
	company.seats=0
	verify(company.riders()==0 and company.freight(42)==1600 and company.freight(51)==1000,"carga")
	company.seats=1
	company.start(1,false,false)
	company.leave(0,false)
	company.resolve(false)
	verify(company.riders()==18 and company.tickets_paid==828 and company.bills.back()[5]==1188,"bilhetes já vendidos")
	verify(company.reputation==86 and company.trust("Mulheres","Hindu")==50 and company.trust("Homens","Hindu")==68,"reação das comunidades")
	company.day=1
	company.plan_day()
	verify(company.riders()<18 and company.tickets()<828,"queda nas reservas")
	company.start(1,false,false)
	company.leave(0,false)
	verify(company.until_clear()==11,"tempo até o fim do evento")
	company.avoid()
	company.resolve(false)
	verify(company.lost.is_empty() and company.eta==53 and company.reputation==77,"espera e atraso na chegada")
	company.day=2
	company.plan_day()
	company.start(1,true,false)
	company.leave(0,false)
	company.resolve(false)
	verify(company.reputation==82 and company.distrust["Hindu"]==12,"recuperação")
	company.next_month()
	verify(company.reputation==82 and company.riders()<18,"reputação persistente")
	var late=Ledger.new()
	late.delay=3
	late.cases=true
	late.start(1,true,false)
	late.feed(1)
	verify(late.minute==23 and late.count_people()==2,"partida e arquivo")
	late.leave(0,false)
	late.resolve(false)
	verify(late.eta==45 and late.reputation==94 and late.total_people==2,"atraso na partida")
	for day in range(3):
		var archive=Ledger.new()
		archive.cases=true
		archive.day=day
		archive.start(1,false,false)
		archive.leave(0,false)
		archive.resolve(false)
		verify(archive.lost.size()==1 and archive.records.size()==2,"dois históricos em conflito")
	print("Verificações: ",checks," / falhas: ",errors)
	quit(errors)
