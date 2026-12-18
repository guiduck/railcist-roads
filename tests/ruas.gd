extends "res://tests/praca.gd"

const Atlas=preload("res://game/rail_plan.gd")

func check_addresses(m):
	var towns={}
	for region in Duty.REGIONS:
		for station in region[4]:
			if station!="Pátio":
				towns[station]=true
	for chapter in Atlas.EXTRA_TOWNS:
		for branch in chapter:
			for city in branch:
				towns[city]=true
	assert(towns.size()==36 and m.Town.TOWNS.size()==36)
	var addresses={}
	var kinds={}
	for city in towns:
		var town=m.Town.new()
		town.setup(city)
		assert(not addresses.has(town.row[1]))
		addresses[town.row[1]]=true
		for i in range(3):
			assert(not town.owners[i].is_empty())
			kinds[town.row[2][i]]=true
			var desk=town.doors[i]+Vector2(0,1.46)
			for start in [Vector2(-3,9.96),Vector2(-5,-13.4)]:
				var route=m.navigate(start,desk)
				assert(not route.is_empty() and route[-1].is_equal_approx(desk))
				for step in route:
					assert(m.clear_segment(start,step))
					start=step
	assert(kinds.size()==12)
	print("OK: endereços e caminhos até 108 portas em 36 cidades.")

func walk_end():
	for i in range(245):
		g._process(.1)
		if not g.market.walking() and i>2:
			break
	assert(not g.market.walking())
	for i in range(39):
		g._process(.1)
	await process_frame
	await process_frame

func run():
	await process_frame
	var b=g.book
	var m=g.market
	b.wallet=30
	shift_end(b)
	g.change("street")
	await walk_end()
	assert(m.town.city=="Nara")
	check_addresses(m)
	await shot("ruas_praca")
	click("east")
	await walk_end()
	assert(m.floor_point().distance_to(Vector2(18.4,-17.58))<.09)
	await shot("ruas_leste")
	click("visit_hall2")
	await walk_end()
	assert(m.inside==2)
	await shot("ruas_flores")
	click("inspect_item")
	await walk_end()
	assert(m.talking and b.album.size()==1)
	await shot("ruas_mira")
	click("gift")
	assert(b.gift_today().kind==2)
	await walk_end()
	await shot("ruas_ramo")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	await walk_end()
	assert(m.inside==-1 and not m.talking)
	key(KEY_TAB)
	await shot("ruas_mapa")
	click("visit_hall0")
	await walk_end()
	assert(m.inside==0)
	await shot("ruas_padaria")
	click("host")
	await walk_end()
	g.act("gift")
	assert(b.gift_today().kind==2 and b.album.size()==2)
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	await walk_end()
	key(KEY_TAB)
	await shot("ruas_bonde")
	click("tram1")
	await walk_end()
	assert(m.away and m.town.city==b.destination(0))
	await shot("ruas_cedro")
	g.act("visit_hall1")
	await walk_end()
	assert(m.inside==1)
	await shot("ruas_oficina")
	g.act("shops")
	await walk_end()
	key(KEY_1)
	await walk_end()
	assert(m.shop==0 and not m.away and m.square.visible)
	key(KEY_ESCAPE)
	await walk_end()
	key(KEY_TAB)
	await process_frame
	await process_frame
	click("tram1")
	await walk_end()
	assert(m.away and not m.square.visible)
	g.act("plaza")
	await walk_end()
	assert(not m.away and m.town.city=="Nara" and m.floor_point().distance_to(Vector2(0,4.2))<.02)
	assert(b.wallet==30 and b.contacts.is_empty())
	g.act("go_room")
	g.act("settle")
	assert("flores" in b.conversation())
	await shot("ruas_em_casa")
	g.act("sleep")
	var file="user://ruas_%d.cfg"%OS.get_process_id()
	assert(b.save_at_home(file)==OK)
	var copy=Duty.new()
	assert(copy.resume_home(file) and copy.album==b.album and copy.gift_today().is_empty())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	for idx in range(6):
		b.set_region(idx)
		b.shift=0
		shift_end(b)
		g.change("street")
		await walk_end()
		await shot("ruas_base"+str(idx))
		g.act("west")
		await walk_end()
		m.walk_to(Vector2(5.76,-13.1),-1)
		await walk_end()
		await shot("ruas_centro"+str(idx))
		g.act("visit_hall1")
		await walk_end()
		assert(m.inside==1)
		await shot("ruas_loja"+str(idx))
		g.act("leave_hall")
		await walk_end()
	print("OK: ruas, interiores, bonde, seis centros, lembrança da família, salvamento e retorno.")
	quit()
