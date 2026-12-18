extends "res://tests/duty.gd"

func mouse(point,button,pressed):
	var e=InputEventMouseButton.new()
	e.button_index=button
	e.pressed=pressed
	e.position=point
	g._input(e)

func move(point):
	var e=InputEventMouseMotion.new()
	e.position=point
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(e)

func contracts():
	var count=0
	for chapter in range(6):
		var b=Duty.new()
		b.set_region(chapter)
		var d=preload("res://game/rail_plan.gd").new()
		d.setup(b)
		d.preset("economy")
		var budget=10000 if b.legs()==3 else 8400
		assert(d.cost+d.SIGNALS<=budget)
		for a in ([1] if d.first else [0,1,2]):
			for v in range(3):
				d.preset("auto")
				d.choices=[1,a,v,1]
				d.recalculate()
				assert(d.cost<=budget)
				count+=1
				b.project={"map":d.map_data()}
				b.apply_project()
				for shift in [0,1]:
					b.shift=shift
					for leg in range(b.legs()):
						b.day=leg
						var j=mini(b.station(leg),b.station(leg+1))
						assert(b.route_value("minutes")==d.minutes[j] and b.route_value("premiums")==d.premiums[j])
						assert(b.destination()==d.city(b.station(leg+1)))
						assert(b.origin()==d.city(b.station(leg)))
		d.preset("local")
		assert(d.served.count(true)==b.legs())
		if chapter==5:
			assert(b.date(4)=="28 FEV 1998")
	print("OK: ",count," combinações de cidades nos dois sentidos, prazos, adicionais e sugestões.")

func run():
	contracts()
	await process_frame
	var b=g.book
	g.act("atlas")
	await shot("mundo")
	g.act("phase4")
	key(KEY_ENTER)
	assert(g.state=="atlas" and b.region==0)
	g.act("phase0")
	await shot("fase_atual")
	click("launch")
	assert(g.state=="project")
	await shot("projeto_pais")
	var d=g.design.rail_plan
	assert(d.choices.count(-1)==2)
	key(KEY_ENTER)
	assert(g.state=="project")
	g.act("auto")
	var before=d.cost
	g.act("undo")
	await shot("montagem")
	click("town20")
	assert(d.city(2)=="Bambu")
	await shot("alternativa_norte")
	click("town11")
	await shot("linha_livre")
	click("village0")
	assert(d.served[0])
	await shot("projeto_vila")
	click("village0")
	assert(not d.served[0])
	key(KEY_Z)
	assert(d.served[0])
	g.act("atlas")
	key(KEY_ESCAPE)
	assert(g.state=="project" and g.design.rail_plan==d)
	var p=g.desk.screen(g.ui,Vector2(-60,82))
	mouse(p,1,true)
	move(p+Vector2(42,18))
	move(p+Vector2(88,2))
	mouse(p,1,false)
	assert(d.knots[1].size()>=2)
	await shot("projeto_curva")
	var curve=d.snapshot()
	var pin=g.desk.screen(g.ui,d.knots[1][0])
	mouse(pin,1,true)
	move(pin+Vector2(0,-40))
	mouse(pin,1,false)
	assert(curve!=d.snapshot())
	key(KEY_Z)
	assert(curve==d.snapshot())
	mouse(pin,2,true)
	assert(d.knots[1].size()==curve.knots[1].size()-1)
	key(KEY_Z)
	assert(curve==d.snapshot())
	await shot("projeto_escolha")
	click("economy")
	assert(d.cost<before)
	g.act("undo")
	assert(d.snapshot()==curve)
	assert(d.cost<=10000)
	g.act("signals")
	assert(d.cost>10000)
	key(KEY_ENTER)
	assert(g.state=="project" and b.cash==10000)
	key(KEY_Z)
	g.act("buy")
	assert(b.STOPS[2]=="Bambu" and b.local_links>=1)
	assert(b.cash==10000-d.cost and b.wallet==6)
	assert(g.state=="brief" and b.route_value("premiums")>=5)
	g.act("scale")
	await shot("tracado_real")
	for j in range(3):
		for v in d.knots[j]:
			for branch in g.crew.shelter.sections[j]:
				for c in branch.paths:
					var spot=Vector3(v.x,0,v.y-900)
					assert(c.get_closest_point(spot).distance_to(spot)<.1)
	var preview=b.arrival_time()
	key(KEY_2)
	assert(g.survey.destination()==b.STOPS[1])
	assert(g.survey.project==b.project)
	key(KEY_1)
	var funds=b.cash
	g.act("revise")
	assert(g.state=="project" and g.design.rail_plan.snapshot()==curve)
	g.act("buy")
	assert(b.cash==funds and b.arrival_time()==preview)
	print("OK: atlas, desenho, seleção de cidades, vilas, previsão, edição, caixa e geometria do T17.")
	g.shutdown()
