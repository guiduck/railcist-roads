extends "res://tests/duty.gd"

func run():
	await process_frame
	assert(not g.persistent)
	var last=""
	var b=g.book
	g.reduced=true
	for r in range(6):
		assert(b.region==r and b.archive.size()==r)
		assert(b.legs()==[3,2,3,3,2,3][r])
		assert(g.room==g.rooms[b.biome()])
		await shot("regiao"+str(r))
		for shift in range(5):
			assert(g.state=="morning" and b.shift==shift)
			assert(not last or b.origin()==last)
			g.act("work")
			if g.state=="project":
				g.act("economy")
				g.act("signals")
				g.act("buy")
			g.training=false
			for j in range(b.legs()):
				assert(g.state=="brief" and b.day==j)
				assert(not last or b.origin()==last)
				last=b.destination()
				g.dwell_left=0
				if shift==0 and not j:
					g.act("scale")
					await shot("linha"+str(r))
					g.act("center_view")
				if shift==2 and j==0:
					assert(b.name_card(0)[0] in b.contacts)
					if not r:
						await shot("reencontro")
				g.act("assume")
				g.act("advance")
				g._process(.1)
				assert(g.state=="inspect")
				var incident=shift==2 and not j and r==1
				if incident:
					g.act("left")
				else:
					b.halt()
				g.act("release")
				for count in range(12):
					if g.state=="ticket":
						break
					g.t=6.0 if g.state!="arrival" else g.crew.duration
					g._process(.1)
				assert(g.state=="ticket",str([r,shift,j,g.state,g.t,b.lost,g.progress,g.crew.duration]))
				assert(b.messages.size()==shift*(b.legs()+1)+j+2)
				assert(b.slips.back().has("delivery")==b.last_leg())
				g.t=8.0
				key(KEY_ENTER)
				await process_frame
			assert(g.state=="street")
			if shift==0:
				for frame in range(14):
					g._process(.1)
				await shot("rua"+str(r))
			if shift==2:
				assert((g.market.absent[0]!="")==bool(r==1))
				if r==1:
					g.act("shop0")
					g.act("talk")
					await shot("ausencia")
					g.act("shops")
			var before=b.wallet
			for k in range(2):
				g.act("shop"+str(k))
				if shift==0 and k==0:
					g.act("talk")
					g.act("talk")
					g.act("talk")
					await shot("conversa"+str(r))
					click("ask")
					assert(b.contacts[g.market.names[0]].heard)
					g.act("talk")
					g.act("talk")
				else:
					g.act("skip_line")
				assert(b.wallet==before and g.market.visited[k])
				for i in ([1] if not k else [2,3]):
					if b.price(i):
						if i==1 and shift==0:
							g.act("take1")
							assert(b.expenses[1] and b.total_cost()==b.price(1))
							g.act("take1")
							assert(not b.expenses[1] and b.total_cost()==0)
						g.act("take"+str(i))
				g.act("shops")
			if shift==1 and b.expenses[2]:
				assert(b.contacts[g.market.names[1]].note=="Atendeu você na farmácia.")
			g.act("go_room")
			g.act("settle")
			g.act("bill0")
			var cost=b.total_cost()
			assert(g.state=="night")
			if not shift:
				await shot("hospedagem"+str(r))
			g.act("sleep")
			assert(b.wallet==before-cost)
			var path="user://regional_%d.cfg"%OS.get_process_id()
			assert(b.save_at_home(path)==OK)
			var loaded=Duty.new()
			assert(loaded.resume_home(path))
			assert(not loaded.complete or loaded.slips.size()==b.legs())
			if shift==0 and not r:
				var legacy=ConfigFile.new()
				assert(legacy.load(path)==OK)
				legacy.erase_section("linha")
				assert(legacy.save(path)==OK)
				var old=Duty.new()
				assert(old.resume_home(path) and old.region==0 and old.wallet==b.wallet and old.contacts.is_empty())
			assert(loaded.region==r and loaded.STOPS==b.STOPS and loaded.archive==b.archive and loaded.contacts==b.contacts)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			await process_frame
		assert(b.complete and g.state=="final" and b.history.size()==5*b.legs())
		assert(b.slips.size()==b.legs())
		if r<5:
			var wallet=b.wallet
			var influence=b.reputation
			key(KEY_ENTER)
			assert(g.state=="atlas" and g.desk.selected==r+1)
			if r==2:
				await shot("transferencia")
			key(KEY_ENTER)
			assert(g.state=="morning" and b.project.is_empty())
			assert(b.wallet==wallet and b.reputation==influence and b.contacts.is_empty())
	assert(b.summary_trips().size()==80 and not b.transfer())
	var file=g.dossier
	assert(file.trips.size()==80 and file.encounters>224 and file.deaths==b.dead(b.summary_trips()).size())
	assert(file.trips.all(func(s):return s.census.roll.size()<=32 and s.census.has("key")))
	assert(file.encode().length()<1500)
	key(KEY_TAB)
	assert(file.opened)
	await shot("dossie_campanha")
	key(KEY_ESCAPE)
	assert("de 30 malotes" in b.delivery_record())
	await shot("rede_final")
	print("OK: 6 fases, 30 plantões, 80 trechos, transferências, reencontro, ausência, compras e salvamento.")
	quit()
