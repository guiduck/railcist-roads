extends "res://tests/duty.gd"

func settle():
	for i in range(95):
		g._process(.08)
		if not g.market.walking() and i>=39:
			break

func tap(point):
	var ev=InputEventMouseButton.new()
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.position=point
	ev.pressed=true
	g._input(ev)
	ev.pressed=false
	g._input(ev)

func shift_end(b):
	b.slips=[]
	for i in range(b.legs()):
		b.slips.append({"dead":[],"pay":0,"late":0,"margin":0,"destination":b.destination(i),"service":i,"shift":b.shift,"arrived":"17h10","after":90,"delivery":true})
	b.day=b.legs()-1

func run():
	await process_frame
	var b=g.book
	var m=g.market
	b.wallet=-35
	shift_end(b)
	g.change("street")
	settle()
	await shot("praca")
	assert(m.shop<0)
	var dest=Vector2(4.8,4.9)
	if DisplayServer.get_name()=="headless":
		m.walk_to(dest,-1)
	else:
		tap(m.project(g.ui,dest))
	assert(m.path.size()>1)
	for i in range(12):
		g._process(.07)
	await shot("passeio")
	for i in range(50):
		g._process(.07)
		for r in m.GARDENS:
			assert(not r.has_point(m.floor_point()))
	assert(m.floor_point().distance_to(dest)<.05)
	await shot("praca_leste")
	var passer=-1
	for i in [7,8,1,3,6]:
		if absf(m.neighbour_point(i).x)<10:
			passer=i
			break
	assert(passer>=0)
	click("meet"+str(passer))
	settle()
	assert(m.listener==passer and m.greeting>0)
	await shot("praca_encontro")
	click("walk0")
	assert(m.walking() and m.shop<0)
	settle()
	assert(m.shop==0)
	key(KEY_S)
	g.act("take1")
	assert(not b.expenses[1])
	await shot("favor_bia")
	click("errand")
	assert(m.job==0 and m.shop<0 and b.price(1)==12)
	settle()
	await shot("marmita")
	click("walk2")
	settle()
	assert(m.shop==2 and b.price(1)==0 and b.wallet==-35)
	if m.typed<m.response.length():
		key(KEY_SPACE)
	await shot("favor_vigia")
	click("return_shop")
	assert(m.shop<0 and m.walking())
	await shot("vale_jantar")
	settle()
	await shot("vale_bia")
	click("take1")
	assert(b.expenses[1] and b.total_cost()==0)
	g.act("take1")
	assert(not b.expenses[1] and b.favor_from(1)=="Bia Sá")
	g.act("take1")
	g.act("shops")
	g.act("head_home")
	settle()
	assert(g.state=="checkin" or g.state=="night")
	g.act("settle")
	await shot("conta_bia")
	g.act("bill1")
	assert(g.state=="street" and m.shop==0)
	g.act("go_room")
	g.act("settle")
	g.act("sleep")
	assert(b.wallet==-35 and b.nights[0][1] and not b.favor_from(1))
	b.wallet=22
	shift_end(b)
	g.change("street")
	g.act("shop1")
	key(KEY_S)
	key(KEY_F)
	assert(m.job==1)
	key(KEY_4)
	settle()
	assert(m.shop==3 and b.contacts[m.names[1]].voucher==2)
	await shot("favor_portaria")
	b.sleep_home()
	var file="user://test_praca_%d.cfg"%OS.get_process_id()
	assert(b.save_at_home(file)==OK)
	var home=Duty.new()
	assert(home.resume_home(file))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	home.illness=[1,1]
	assert(home.price(2)==5 and home.price(3)==11)
	shift_end(home)
	assert(home.toggle(2))
	home.sleep_home()
	assert(home.wallet==17 and not home.favor_from(2) and home.illness[0]==0)
	var sample=Duty.new()
	sample.wallet=8
	sample.contacts={"Bia Sá":{"place":"cantina"}}
	assert(sample.earn_favor("Bia Sá",1))
	assert(sample.price(1)==8 and sample.toggle(1) and sample.total_cost()==8)
	shift_end(sample)
	sample.sleep_home()
	assert(sample.wallet==0 and not sample.can_help("Bia Sá",1) and sample.price(1)==13)
	print("OK: praça, caminho, entregas, vale, cortesia, sacola, remédio, uso único e salvamento.")
	quit()
