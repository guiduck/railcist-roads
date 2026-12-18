extends SceneTree
var g
const Duty=preload("res://game/duty.gd")

func _initialize():
	g=load("res://game/main.tscn").instantiate()
	root.add_child.call_deferred(g)
	run.call_deferred()

func shot(n):
	if DisplayServer.get_name()=="headless":
		return
	for i in range(20):
		g.lens.update(.1,g.world.cars[0].position)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path=ProjectSettings.globalize_path("res://build/"+n+".png")
	var result=root.get_texture().get_image().save_png(path)
	assert(result==OK,"Falha na captura "+n)
	print(n)

func click(action):
	if DisplayServer.get_name()=="headless":
		g.act(action)
		return
	for i in range(g.ui.targets.size()-1,-1,-1):
		var target=g.ui.targets[i]
		if target[1]!=action:
			continue
		var e=InputEventMouseButton.new()
		e.position=target[0].get_center()
		assert(g.ui.at(e.position)==action,"Alvo coberto: "+action)
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		g._input(e)
		e.pressed=false
		g._input(e)
		return
	assert(false,"Controle ausente: "+action)

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)

func porto_receipt(b):
	# Mesmo T17 na plataforma, com um contrato isolado no piso de influência.
	var example=Duty.new()
	example.shift=3
	example.messages=b.messages.slice(0,12)
	example.reputation=0
	example.illness[1]=2
	example.prepare()
	example.selected=0
	example.routes[0]=0
	example.resolve(false)
	var slip=example.slips.back()
	assert(slip.dead==["Olga Sá"] and example.wage()==3 and slip.before==0 and slip.after==0)
	assert(g.ui.duty_ui.booking_result(slip)=="Nenhuma reserva prevista")
	g.book=example
	g.ui.queue_redraw()
	await shot("recibo_porto")
	g.book=b
	g.ui.queue_redraw()

func check_brigades():
	var count=0
	for shift in range(5):
		for day in range(3):
			var b=Duty.new()
			b.shift=shift
			b.day=day
			b.prepare()
			var team=b.brigade()
			if team.x<0:
				continue
			count+=1
			b.watch((team.y-.1)/3.0)
			b.reveal()
			assert(b.risk(team.x)>0)
			b.watch(team.y/3.0)
			b.selected=1-team.x
			assert(b.risk(team.x)==0 and b.alternative()==team.x)
			b.failed=true
			assert(b.alternative()==-1)
			b.failed=false
			b.selected=team.x
			b.reveal()
			b.resolve(false,false)
			assert(b.lost.is_empty() and b.guard==-1 and b.has_guard())
			b.prepare()
			assert(not b.brigade_open() and b.risk(team.x)>0)
	assert(count==7)
	print("OK: sete janelas de brigada, trava da chave e guarda preservado.")

func check_timing():
	var family=Duty.new()
	assert(not family.mark_all() and family.total_cost()==0)
	family.illness=[1,0]
	family.wallet=family.needed()
	var funds=family.wallet
	assert(family.toggle(1) and family.mark_all())
	assert(family.wallet==funds and family.total_cost()==funds)
	assert(family.expenses==[true,true,true,false] and family.unpaid()==0)
	assert(not family.mark_all() and family.toggle(2) and family.unpaid()==1)
	for n in range(5):
		var timing=Duty.new()
		timing.shift=n
		assert(is_equal_approx(timing.window(),[7.5,6.25,6.25,5.0,5.0][n]))
		assert(is_equal_approx(timing.signal_seconds(),[3.25,2.875,2.5,2.125,1.75][n]))
	for shift in range(2):
		for day in range(3):
			var d=Duty.new()
			d.shift=shift
			d.day=day
			d.prepare()
			assert(d.safe_pay(0)!=d.safe_pay(1))
			for k in range(2):
				d.selected=k
				var slack=d.MARGINS[d.station(day+1)][k]
				for minute in range(4):
					d.watch(float(minute)/3)
					assert(d.signal_wait==minute and d.arrival_time()==d.DUE_TIMES[day]+minute-slack)
					assert(d.safe_pay()==12+2*(slack-minute))
					assert(d.safe_pay(k,true)==maxi(2,12+2*(slack-minute-3)))
					d.lost=[0]
					assert(d.trip_pay()==-6)
					d.lost=[]
			d.prepare()
			assert(d.signal_wait==0)
	for entry in [[1,1,1],[1,2,0],[3,1,0]]:
		for outcome in range(3):
			var case_run=Duty.new()
			case_run.shift=entry[0]
			case_run.day=entry[1]
			case_run.prepare()
			case_run.selected=entry[2]
			var subject=case_run.name_card(case_run.selected)[0]
			if outcome==0:
				case_run.halt()
			elif outcome==1:
				case_run.guard=case_run.selected
			case_run.resolve(false,false)
			assert(case_run.transmission()==case_run.REPORTING[subject][outcome])
			assert((case_run.trip_pay()<0)==(outcome==2))
	print("OK: prazo por via, espera, freada, multas e nove desfechos do rádio.")

func check_visits(b):
	var area=g.crew.shelter
	var changes=area.changes
	assert(changes.stories.size()==b.shift*3)
	changes.restore(b)
	assert(changes.applied.size()==b.shift*3 and changes.get_child_count()==b.shift*3)
	if not b.shift:
		return
	var routes=b.routes.duplicate()
	var saved=b.history.duplicate(true)
	var pos=g.world.cars[0].position
	var hidden=0
	for shop in area.shops.values():
		hidden+=int(not shop.visible)
	assert(hidden==b.shift*3)
	assert(changes.applied[0].flame!=null and changes.applied[0].people.is_empty())
	if b.shift>=2:
		assert(changes.stories.filter(func(s):return s.id==5)[0].status=="burnt")
		assert(changes.applied[4].lit)
	await shot("volta"+str(b.shift))
	click("revisit")
	assert(changes.reading>=0)
	for i in range(3):
		var story=changes.stories[changes.reading]
		assert(story.date==b.shift-1)
		await shot("bairro_dia_"+str(story.id))
		if i!=2:
			if changes.reading==2:
				key(KEY_LEFT)
				key(KEY_LEFT)
			else:
				click("next_visit")
	key(KEY_F)
	assert(g.state=="brief" and changes.reading==-1 and g.lens.goal==25)
	assert(routes==b.routes and saved==b.history and pos==g.world.cars[0].position)
	if b.shift==1:
		key(KEY_2)
		await shot("volta_cedro")
		var idx=changes.latest(2)
		click("visit_"+str(idx))
		assert(changes.reading==idx)
		await shot("homenagem")
		click("return_view")
		key(KEY_1)
		assert(g.survey==b)

func alternate_streets():
	var b=Duty.new()
	b.project=g.book.project
	for n in range(4):
		for j in range(3):
			b.day=j
			b.prepare()
			b.selected=0
			if (n==1 and j==2) or (n==3 and j==1) or (n==0 and j==0):
				b.guard=0
			else:
				b.halt()
			b.resolve(false)
		b.sleep_home()
	g.book=b
	g.restore_project()
	g.report_for_work()
	var changes=g.crew.shelter.changes
	assert(changes.stories.size()==12)
	assert(changes.applied[0].lit and changes.applied[0].steam.size()==6)
	assert(not changes.applied[4].lit and changes.applied[5].lit and changes.applied[10].lit)
	for id in [0,4,5,10]:
		var idx=changes.stories.find_custom(func(story):return story.id==id)
		assert(idx>=0)
		changes.focus(g,idx)
		g._process(.1)
		await shot("alternativa_"+str(id))
	key(KEY_ESCAPE)
	assert(changes.reading==-1 and g.state=="brief")
	print("OK: 12 locais, caminhos alternativos, retorno após salvamento e ajuste dos dois cronômetros.")

func check_preferences():
	var path="user://prefs_test_%d.cfg"%OS.get_process_id()
	assert(not g.persistent)
	g.save_preferences(path)
	assert(not FileAccess.file_exists(path))
	g.persistent=true
	g.consequence.shake=false
	g.reduced=true
	g.slow=true
	g.mute=true
	g.music=false
	g.save_preferences(path)
	g.consequence.shake=true
	g.reduced=false
	g.slow=false
	g.mute=false
	g.music=true
	g.load_preferences(path)
	assert(not g.consequence.shake and g.reduced and g.slow and g.mute)
	assert(AudioServer.is_bus_mute(0) and not g.music)
	assert(g.audio.cobre.stream.get_length()==48 and g.audio.ferro.stream.get_length()==48)
	assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(path))==OK)
	g.persistent=false
	for action in ["mute","slow","effects","shake","music"]:
		g.act(action)
	assert(g.consequence.shake and not g.slow and not g.mute and not g.reduced)
	print("OK: tempo, som, impacto e tremor restaurados em arquivo isolado.")

func run():
	check_timing()
	check_brigades()
	await process_frame
	assert(not g.persistent)
	assert(g.state=="morning")
	check_preferences()
	await shot("wake")
	var b=g.book
	var cards=[]
	var groups=[]
	for shift in range(5):
		assert(g.room==g.rooms[b.lodging(maxi(0,shift-1))])
		if shift==2:
			assert(b.illness[0]==2 and b.price(2)==13)
			await shot("sunrise")
		if shift==4:
			await shot("road")
		key(KEY_ENTER)
		if shift==0:
			assert(g.state=="project")
			await shot("works")
			var d=g.design
			g.act("economy")
			assert(d.rail_plan.knots[0].size()==1)
			var quote=d.total_cost()
			g.act("signals")
			assert(d.signals and d.total_cost()==quote+d.SIGNAL_COST)
			g.act("undo")
			assert(not d.signals and d.total_cost()==quote)
			g.act("signals")
			g.act("buy")
			assert(g.book.project.map.knots[0].size()==1 and g.book.cash==10000-quote-d.SIGNAL_COST and g.book.wallet==6)
			assert(d.length>650 and g.crew.shelter.sections.size()==3)
		assert(g.state=="brief" and b.messages.size()==shift*4+1)
		var origin=g.world.cars[0].position
		var saved=b.cash
		var focus=g.crew.focus
		await check_visits(b)
		if shift==0:
			assert(g.consequence.kind=="expense" and g.consequence.after==b.cash)
			g._process(.05)
			assert(g.world.cam.h_offset!=0.0)
			key(KEY_ESCAPE)
			g._process(.1)
			assert(g.world.cam.h_offset==0 and g.world.cam.v_offset==0)
			await shot("motion_settings")
			click("shake")
			key(KEY_ESCAPE)
			g._process(.05)
			assert(not g.consequence.shake and g.world.cam.h_offset==0 and g.world.cam.v_offset==0)
			key(KEY_ESCAPE)
			g.act("shake")
			key(KEY_ESCAPE)
			assert(g.consequence.shake)
			for step in range(105):
				g._process(.1)
			for actor in g.crew.life.actors:
				assert(actor.visible)
			assert(g.crew.life.offsets[0]==0.0 and abs(g.crew.life.offsets[1])<.35)
			await shot("order")
			click("street1")
			assert(g.lens.goal==12)
			await shot("cow")
			key(KEY_F)
			await shot("market_track")
			click("person0")
			assert(g.details==0 and g.read_profile)
			key(KEY_ESCAPE)
			await shot("lesson")
			click("right")
			assert(g.set_route and b.selected==1)
			await shot("chosen")
			key(KEY_H)
			assert(g.hide_ui)
			key(KEY_ESCAPE)
			assert(not g.hide_ui)
			key(KEY_TAB)
			assert(g.lens.goal==g.lens.overview_span())
			await shot("route_network")
			click("city_1")
			assert(g.survey.day==1)
			key(KEY_F)
			assert(g.lens.goal==25)
			g.act("order")
			assert(g.order_open)
			await shot("route_sheet")
			key(KEY_ENTER)
			assert(not g.order_open and g.state=="brief")
		for j in range(3):
			key(KEY_1+j)
			assert(g.survey.day==j and (g.crew.focus==focus)==(j==0))
			key(KEY_D if j==1 or (shift==3 and j==2) else KEY_A)
			assert(g.survey.selected==b.routes[j])
			if (shift==0 or shift==1 and j==2) and DisplayServer.get_name()!="headless":
				var city_id=g.survey.station(j+1)
				var plaza=g.crew.shelter.centers[city_id]+Vector3(-48*g.crew.sign_dir,0,0)
				key(KEY_H)
				g.lens.frame(plaza+Vector3(0,0,-6.1),19.5)
				g.lens.turn=.22
				await shot("bairro"+str(city_id))
				key(KEY_ESCAPE)
				key(KEY_F)
			if shift==0 and j==2:
				for step in range(25):
					g._process(.1)
				await shot("next_city")
				g.act("person1")
				assert(g.details==1)
				await shot("preview_person")
				key(KEY_ESCAPE)
				key(KEY_C)
				assert(g.phone)
				await shot("preview_sms")
				key(KEY_C)
		assert(g.state=="brief" and b.day==0 and b.cash==saved and b.messages.size()==shift*4+1)
		assert(g.world.cars[0].position==origin)
		key(KEY_ENTER)
		assert(g.survey==b and g.crew.focus==focus and g.state=="brief")
		var last=[]
		var reached=[]
		key(KEY_ENTER)
		for trip in range(3):
			assert(g.state=="depart")
			if shift==0 and trip==0:
				await shot("leg")
			assert(not b.failed and b.selected==b.routes[trip])
			var planned=b.selected
			key(KEY_D if planned==0 else KEY_A)
			assert(b.selected!=planned)
			key(KEY_A if planned==0 else KEY_D)
			assert(b.selected==planned)
			g.warning=0
			if last:
				for j in range(3):
					assert(last[j].distance_to(g.world.cars[j].position)<.15,"%s -> %s"%[last[j],g.world.cars[j].position])
			assert(not reached.has(g.crew.focus))
			reached.append(g.crew.focus)
			for f in range(200):
				g._process(.1)
				if g.state=="inspect":
					break
				for car in g.crew.opposing:
					for wagon in g.world.cars:
						assert(car.position.distance_to(wagon.position)>3.4)
				if shift==0 and f==28:
					await shot("passing"+str(trip))
				if shift==0 and f==43:
					await shot("outskirts"+str(trip))
				if shift==0 and f==59:
					await shot("land"+str(trip))
					if trip==1:
						g.lens.reset()
						await shot("corridor")
						key(KEY_F)
			assert(g.state=="inspect" and b.day==trip and b.shift==shift)
			for i in range(b.count_people()):
				var name=b.name_card(i)[0]
				assert(not cards.has(name))
				cards.append(name)
			for i in range(30):
				g._process(.1)
			var square=g.neighborhood.square
			if square.scheduled(b)>=0:
				assert(b.crowd.size()==7)
				assert(not groups.has(square.current_group))
				groups.append(square.current_group)
				for m in b.crowd:
					assert(m.actor.visible and m.group==square.cause[2] and m.inside and m.lane==square.march_lane())
				if square.current_group>=3:
					await shot("rally"+str(square.current_group))
			if shift==1 and trip==1:
				g.act("person1")
				await shot("raul")
				key(KEY_ESCAPE)
			if shift==1 and trip==0:
				assert(b.crowd.is_empty() and b.risk(0)==1 and b.risk(1)==1)
				await shot("contrast")
			if shift==0 and trip==1:
				for j in range(25):
					g._process(.1)
				assert(b.risk(1)>=4)
				assert(b.signal_wait==2)
				var before_slow=b.arrival_time()
				var before_limit=g.watch_limit()
				var before_signal=g.last_signal()
				g.act("pause")
				g.act("slow")
				g.act("pause")
				g._process(.01)
				assert(before_slow==b.arrival_time())
				assert(g.watch_limit()==2*before_limit and g.last_signal()==2*before_signal)
				g.act("pause")
				g.act("slow")
				g.act("pause")
				await shot("walkers")
			if shift==0 and trip==0:
				await shot("cab")
				g.act("neighbor"+str(b.crowd.back().id))
				assert(g.citizen>=0)
				await shot("member")
				key(KEY_ESCAPE)
				g.act("person0")
				var t=g.t
				g._process(.1)
				assert(g.t==t and g.details==0)
				await shot("dossier")
				key(KEY_ESCAPE)
				key(KEY_C)
				key(KEY_SPACE)
				g._process(.1)
				assert(g.phone and g.t==t and not b.stopped)
				key(KEY_C)
				key(KEY_A)
				assert(g.training_hold() and g.t==0 and g.book.signal_wait==0)
				key(KEY_ENTER)
				g._process(.05)
				await shot("deadline")
			elif trip==1:
				key(KEY_G)
				if shift==3:
					assert(b.brigade_open() and b.shield(b.selected) and b.guard==-1 and b.has_guard())
				else:
					assert(b.guard==b.selected)
				key(KEY_ENTER)
			elif trip==2:
				key(KEY_ENTER)
				assert(not b.shield(b.selected))
				g.t=g.last_signal()-.24
				g._process(.1)
				var lead=g.world.lead
				key(KEY_SPACE)
				assert(g.state=="red")
				assert(g.consequence.kind=="brake" and g.consequence.before==b.safe_pay(b.selected,false) and g.consequence.after==b.safe_pay())
				if shift==0:
					await shot("braking")
				for step in range(23):
					g._process(.1)
				assert((g.world.lead-lead)*b.direction()>=-.001)
			else:
				key(KEY_ENTER)
				if b.shield(b.selected):
					assert(b.clear_lane>=0)
				else:
					key(KEY_SPACE)
					g.t=2.3
					g._process(.1)
			assert(g.state=="switch")
			if shift==4 and trip==0:
				await shot("clear")
			var risk=b.risk(b.selected)
			g.t=6
			g._process(.1)
			assert(g.state=="cross")
			var before_salary=b.wage()
			var previewed=false
			for j in range(170):
				g._process(.1)
				if g.consequence.kind in ["fine","earn"] and not previewed:
					previewed=true
					assert(b.wage()==before_salary and g.consequence.after==before_salary+b.trip_pay())
					assert((g.consequence.kind=="fine")==(not b.lost.is_empty()))
					if shift==0 and trip==1:
						await shot("safe_pay")
				if g.state=="ticket":
					break
			assert(g.state=="ticket" and previewed and not g.consequence.kind)
			assert(b.wage()==before_salary+b.trip_pay())
			assert(g.world.cam.h_offset==0 and g.world.cam.v_offset==0)
			assert(b.slips.back().arrived==b.formatted(b.arrival_time()))
			assert(b.slips.back().late==maxi(0,b.arrival_time()-b.DUE_TIMES[trip]))
			last=[]
			for car in g.world.cars:
				last.append(car.position)
			g.act("dispatch")
			assert(g.state=="ticket")
			g.warning=0
			if shift==0:
				await shot("station"+str(trip))
			assert(abs(g.world.lead-g.crew.stops[b.selected][b.station(trip+1)]-7.47*b.direction())<.01)
			assert(b.slips.size()==trip+1 and b.messages.size()==shift*4+trip+2)
			if shift==0 and trip==0:
				assert(b.lost.size()>=8 and b.lost.size()==risk and b.slips.back().pay==-6*risk and b.wage()==9-6*risk)
				assert(b.reputation==0)
				assert(g.world.remains.size()==1)
				await shot("stub")
				assert(g.choices.local[0]==1 and g.choices.local[9]==1)
				click("compare")
				assert(g.choices.opened)
				await shot("results")
				click("profile")
				g.act("set_gender_woman")
				g.act("other_country")
				key(KEY_B)
				key(KEY_R)
				g.act("set_age_25-34")
				await shot("optional_profile")
				click("save_profile")
				assert(g.choices.survey.profile=={"gender":"woman","nation":"BR","age":"25-34"})
				assert(not g.choices.payload.has("profile"))
				g.act("cohorts")
				await shot("cohorts")
				# Dados efêmeros só para validar a paginação e os alvos da tabela.
				var counts=[5]
				for j in g.choices.labels.size():
					counts.append(j%6)
				g.choices.survey.receive(g.choices,{"gender":{"woman":counts}})
				await shot("test_groups")
				click("bucket_0")
				await shot("test_outcomes")
				click("more_people")
				assert(g.choices.survey.subpage==1)
				key(KEY_ESCAPE)
				g.choices.survey.groups.clear()
				key(KEY_ESCAPE)
				g.act("profile")
				g.act("erase_profile")
				assert(g.choices.survey.profile.is_empty())
				key(KEY_ESCAPE)
				assert(not g.choices.opened)
				await process_frame
				await process_frame
				click("influence")
				assert(g.influence)
				await shot("influence")
				key(KEY_ESCAPE)
			else:
				assert(b.lost.is_empty() and b.slips.back().pay==b.safe_pay())
			if shift==1 and trip in [1,2]:
				await shot("radio"+str(trip))
			if shift==3 and trip==0:
				await porto_receipt(b)
			if shift==1 and trip==0:
				assert(b.illness==[1,0] and b.price(2)==9 and b.price(3)==0)
				await shot("incoming")
			if trip<2:
				key(KEY_ENTER)
				assert(g.state=="brief" and b.day==trip+1 and g.dwell_left>0)
				key(KEY_ENTER)
				assert(g.state=="brief")
				key(KEY_1)
				assert(g.survey==b and b.day==trip+1)
				if shift==0:
					await shot("platform"+str(trip))
			for step in range(65):
				g._process(.1)
			key(KEY_ENTER)
			await process_frame
		assert(g.state=="street" and g.market.visible and not g.room.visible)
		if shift==0:
			await shot("lojas")
		key(KEY_1)
		if shift==0:
			assert(g.market.shop==0 and g.market.names[0]=="Bia Sá")
			assert(g.market.typed==0)
			g._process(.1)
			assert(g.market.typed>0)
			key(KEY_SPACE)
			assert(g.market.typed==g.market.speeches[0][0].length())
			key(KEY_ENTER)
			key(KEY_ENTER)
			for frame in range(12):
				g._process(.1)
			await shot("cantina")
			key(KEY_ENTER)
			assert(b.contacts.has("Bia Sá"))
		else:
			key(KEY_S)
		assert(b.total_cost()==0)
		await process_frame
		await process_frame
		click("take1")
		key(KEY_ESCAPE)
		key(KEY_2)
		key(KEY_S)
		if shift!=1:
			g.act("take2")
		g.act("take3")
		key(KEY_ESCAPE)
		assert(g.state=="street" and not g.paused)
		key(KEY_ENTER)
		assert(g.state=="checkin")
		for j in range(29):
			g._process(.1)
		if shift==1:
			await shot("canal")
		if shift==3:
			await shot("serra")
		if shift==4:
			g.t=4.3
			g._process(.1)
		else:
			key(KEY_ENTER)
		assert(g.state=="night" and g.room==g.rooms[b.lodging()])
		if shift==0:
			assert(not b.expenses[1])
			g.act("bill1")
			assert(g.state=="street" and g.market.shop==0 and g.market.visited[0])
			g.act("go_room")
			g.act("settle")
		g.act("bill0")
		g.warning=0
		if shift==2:
			await shot("sick")
		if shift==0:
			assert(b.wallet<0 and b.total_cost()==0 and not b.expenses[2])
			g.warning=0
			await shot("room")
		if shift==1:
			await shot("hotel")
			key(KEY_C)
			assert(g.phone)
			await shot("sms")
			key(KEY_LEFT)
			assert(g.sms_page==0)
			key(KEY_RIGHT)
			assert(g.sms_page==1)
			key(KEY_ESCAPE)
		if shift==3:
			assert(b.illness[1]>=1)
			await shot("motel")
		var old_balance=b.wallet
		var cost=b.total_cost()
		g.act("sleep")
		assert((g.consequence.kind=="expense")==bool(cost))
		assert(b.wallet==old_balance-cost)
		var path="user://duty_test_%d.cfg"%OS.get_process_id()
		assert(b.save_at_home(path)==OK)
		var copy=Duty.new()
		assert(copy.resume_home(path))
		assert(copy.contacts==b.contacts)
		assert(copy.wallet==b.wallet and copy.history==b.history and copy.complete==b.complete)
		assert(copy.illness==b.illness and copy.messages==b.messages and copy.last_paid==b.last_paid and copy.project==b.project and copy.reputation==b.reputation)
		if shift==1:
			g.book=copy
			b=copy
			g.restore_project()
			g.neighborhood.reset_crossers(copy.dead(copy.history))
			assert(g.design.rail_plan.snapshot().knots==copy.project.map.knots)
			assert(copy.dead(copy.history).has("Neide Cruz"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	assert(groups.size()==6)
	assert(g.state=="final" and b.dead(b.history).size()>=8 and cards.size()==42)
	await shot("contract")
	g.act("restart")
	assert(g.book.shift==0 and g.state=="morning" and g.book.wallet==6)
	var probe=Duty.new()
	probe.routes[0]=1
	probe.transmit(.15)
	assert(probe.failed and probe.selected==0)
	probe.project.signals=true
	probe.transmit(.15)
	assert(not probe.failed and probe.selected==1)
	var safe=Duty.new()
	for n in range(5):
		for i in range(3):
			safe.day=i
			safe.prepare()
			if i==0:
				assert(safe.has_guard())
				safe.guard=safe.selected
			else:
				assert(not safe.has_guard())
				safe.halt()
			safe.resolve(false,false)
			safe.file_trip()
			assert(safe.lost.is_empty())
		assert(safe.wage()==(35 if n%2==0 else 39))
		for i in [0,2,3,1]:
			safe.toggle(i)
		safe.sleep_home()
		assert(safe.wallet>=0)
	assert(safe.complete and safe.dead(safe.history).is_empty())
	var single=Duty.new()
	single.prepare()
	single.resolve(true,false)
	single.file_trip()
	assert(single.slips.back().pay==-6)
	single.file_trip()
	assert(single.wage()==3 and single.reputation==86)
	single.day=1
	single.prepare()
	single.halt()
	single.resolve(false,false)
	single.file_trip()
	assert(single.wage()==9 and single.reputation==91)
	single.day=2
	single.prepare()
	single.selected=1
	single.resolve(false,false)
	single.file_trip()
	assert(single.wage()==-3 and single.wallet==3 and single.reputation==63)
	print("Reprodução da captura: ",single.wage()," de salário, ",single.wallet," no bolso, ",single.reputation," de influência.")
	g.act("manager")
	assert(not g.working and g.state=="map" and g.design.editing)
	g.act("pause")
	g.act("contract")
	assert(g.state=="morning" and g.working)
	g.act("training")
	assert(not g.training)
	g.act("pause")
	g.act("training")
	g.act("pause")
	assert(g.training)
	g.act("work")
	g.act("auto")
	g.act("signals")
	g.act("buy")
	assert(g.state=="brief")
	g.act("right")
	g.act("order")
	g.act("revise")
	g.act("buy")
	assert(g.state=="brief" and g.book.routes[0]==1 and g.book.messages.size()==1)
	await shot("training_depart")
	click("assume")
	await shot("training_ride")
	click("advance")
	g._process(.1)
	for i in range(80):
		g._process(.1)
	assert(g.training_hold() and g.t==0)
	await shot("training_wait")
	click("guard")
	g._process(.1)
	assert(not g.training_hold() and g.book.guard==1 and g.t>0)
	await shot("training_guard")
	click("release")
	assert(g.state=="switch")
	for i in range(300):
		g._process(.1)
		if g.state=="ticket":
			break
	assert(g.state=="ticket" and g.book.slips.back().pay==12)
	for distance in g.crew.life.offsets:
		assert(distance>=3.0)
	await shot("training_pay")
	click("survey_next")
	assert(g.state=="brief" and g.dwell_left>0)
	# No modo reduzido a chegada começa no mesmo quadro da multa.
	g.act("effects")
	assert(g.reduced)
	for i in range(70):
		g._process(.1)
	key(KEY_D)
	key(KEY_ENTER)
	key(KEY_ENTER)
	g._process(.1)
	assert(g.state=="inspect")
	key(KEY_ENTER)
	for i in range(100):
		g._process(.1)
		if g.state=="arrival":
			break
	assert(g.state=="arrival" and g.consequence.kind=="fine" and g.consequence.after<g.consequence.before)
	await shot("salary_fine")
	for i in range(4):
		g._process(.1)
	assert(g.world.cam.h_offset==0 and g.world.cam.v_offset==0)
	key(KEY_ENTER)
	g._process(.1)
	assert(g.state=="ticket" and g.book.slips.back().pay==g.book.trip_pay())
	await alternate_streets()
	print("OK: cinco dias, 15 trens, multas, sinal, celular, saúde, lojas, diálogo, salvamento e gestão.")
	g.shutdown()
