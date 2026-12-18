extends SceneTree
const Choices=preload("res://game/choices.gd")
const Ledger=preload("res://game/ledger.gd")
func _initialize():
	run.call_deferred()

func run():
	var b=Ledger.new()
	var c=Choices.new()
	root.add_child(c)
	c.setup(false)
	var target=OS.get_environment("TEST_CHOICES_URL")
	var peer=Choices.new()
	root.add_child(peer)
	if target.begins_with("http://127.0.0.1:"):
		c.endpoint=target+"/v1/choices"
		peer.endpoint=c.endpoint
	c.handle("profile")
	c.handle("set_gender_woman")
	c.handle("set_nation_BR")
	c.handle("set_age_25-34")
	c.handle("save_profile")
	assert(c.survey.profile.size()==3)
	b.extra_wait=1
	b.eta=48
	c.record(b,false)
	assert(c.local[c.WAIT_OK]==1 and c.local[c.SAFE]==1)
	if c.endpoint:
		for n in range(2):
			c.share()
			while c.pending:
				await process_frame
			while c.fetching:
				await process_frame
			assert(c.display_shared and c.shared[0]==1 and c.others.is_empty())
	b.eta=51
	c.record(b,false)
	assert(c.local[c.WAIT_LATE]==1)
	b.lost=[1,2]
	b.selected=1
	c.record(b,false)
	assert(c.local[c.WAIT_LOSS]==1 and c.local[c.PEOPLE+1]==1 and c.local[0]==3)
	peer.record(b,false)
	if peer.endpoint:
		while peer.fetching:
			await process_frame
		assert(peer.others[0]==1 and peer.others[peer.SAFE]==1)
		peer.share()
		while peer.pending:
			await process_frame
		assert(peer.display_shared and peer.shared[0]==2 and peer.shared[peer.WAIT_OK]==1 and peer.shared[peer.WAIT_LOSS]==1)
		while peer.fetching:
			await process_frame
		assert(peer.others[0]==1 and not peer.others[peer.WAIT_LOSS])
		for i in range(4):
			c.record(b,false)
			c.share()
			while c.pending or c.fetching:
				await process_frame
			assert(c.sent and c.others[0]==i+2)
			assert(c.survey.groups.is_empty()==(i<3))
		for field in ["gender","nation","age"]:
			assert(c.survey.groups[field][0][1]==[5,0,4,4])
		c.handle("cohorts")
		c.handle("bucket_0")
		assert(c.survey.tab=="victims")
		c.handle("compare")
		assert(c.survey.tab=="groups")
		print("OK: dois clientes, comparação sem voto próprio e três recortes com cinco viagens.")
		var reports=[]
		for client in [c,peer]:
			var duty=preload("res://game/duty.gd").new()
			duty.prepare()
			if client==c:
				duty.halt()
			else:
				duty.selected=0
			duty.resolve(false)
			client.record(duty,true)
			while client.fetching:
				await process_frame
			client.share()
			while client.pending or client.fetching:
				await process_frame
			reports.append(duty)
		assert(not reports[0].history.back().census.has("others"))
		assert(reports[1].history.back().census.others==[1,1,1,0,0,0])
		c.fetch()
		while c.fetching:
			await process_frame
		assert(reports[0].history.back().census.others==[1,1,0,1,0,0])
		var report=preload("res://game/dossier.gd").new()
		report.prepare(reports[0])
		report.source=1
		report.recount()
		assert(report.matched==1 and report.sample==1 and report.deaths==0 and report.encounters==3)
		assert(report.rows.reduce(func(total,r):return total+r.other,0.0)==2)
		print("OK: dossiê HTTP com a partida do outro cliente, sem o voto próprio.")
	b.cases=true
	b.lost=[]
	c.record(b,false)
	while c.fetching:
		await process_frame
	assert(c.local[0]==1 and not c.survey.groups and not c.others)
	print("OK: esperas, mortes individuais e situações separadas.")
	quit()
