extends SceneTree
# Comparação determinística de contas e horários com sinalização comprada.
# Não estima habilidade humana. Todas as rotinas evitam vítimas.
const Duty=preload("res://game/duty.gd")

func simulate(policy):
	var b=Duty.new()
	b.project={"signals":true}
	var earnings=[]
	var brakes=0
	var punctual=0
	var bills=0
	var unpaid=0
	var delivered=0
	for shift in range(5):
		for day in range(3):
			b.day=day
			b.prepare()
			b.transmit(.0)
			var team=b.brigade()
			if day==0 and policy!="só freio":
				b.guard=b.selected
			if policy=="ler a linha":
				b.selected=0 if b.safe_pay(0)>b.safe_pay(1) else 1
				if day==0:
					b.guard=b.selected
				elif team.x>=0:
					b.selected=team.x
					b.watch(team.y/3.0)
			elif policy=="deixar correr":
				b.watch(1.0)
			b.reveal()
			if policy=="ler a linha" and b.alternative()>=0:
				b.selected=b.alternative()
			if b.risk(b.selected):
				b.halt()
				brakes+=1
			b.resolve(false,false)
			assert(b.lost.is_empty())
			b.file_trip()
			punctual+=int(b.slips.back().late==0)
		assert(b.delivery_notice()!="")
		delivered+=int(b.slips.back().delivery)
		earnings.append(b.wage())
		for bill in [0,1,2,3]:
			b.toggle(bill)
		bills+=b.total_cost()
		unpaid+=b.unpaid()
		b.sleep_home()
	assert(b.complete and b.history.size()==15)
	print(policy,"  salários ",earnings,"  prazo ",punctual,"  freadas ",brakes,"  despesas ",bills,"  pendências ",unpaid,"  saldo ",b.wallet,"  influência ",b.reputation,"  malotes ",delivered)
	return b.wallet

func _initialize():
	var scores=[]
	for policy in ["só freio","guarda e freio","deixar correr","ler a linha"]:
		scores.append(simulate(policy))
	assert(scores.back()>scores[1])
	quit()
