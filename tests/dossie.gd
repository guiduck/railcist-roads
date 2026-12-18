extends "res://tests/duty.gd"

func pause_frames(n):
	for i in range(n):
		g._process(.1)
	await process_frame
	await process_frame

func run():
	await process_frame
	g.handoff.enabled=true
	var b=g.book
	await shot("turno_projetista")
	key(KEY_ENTER)
	assert(g.state=="project" and g.handoff.active)
	await pause_frames(11)
	await shot("mesa_projeto")
	key(KEY_ENTER)
	assert(not g.handoff.active and g.state=="project")
	g.act("economy")
	g.act("signals")
	await shot("planta_confirmada")
	g.act("buy")
	assert(g.state=="brief" and g.handoff.active)
	await pause_frames(14)
	await shot("entrega_obra")
	var cash=b.cash
	var sms=b.messages.size()
	key(KEY_ENTER)
	assert(g.state=="brief" and not g.handoff.active and b.cash==cash and b.messages.size()==sms)
	await shot("cabine_obra")
	g.prepare_shift()
	b.shift=1
	await shot("turno_maquinista")
	g.act("work")
	assert(g.handoff.active and not g.handoff.planning)
	await pause_frames(9)
	await shot("turno_retorno")
	await pause_frames(26)
	assert(g.state=="brief" and not g.handoff.active)
	var report=g.dossier
	b=Duty.new()
	var peer=Duty.new()
	var logbook=preload("res://game/choices.gd").new()
	root.add_child(logbook)
	for ledger in [b,peer]:
		for r in range(6):
			ledger.set_region(r)
			ledger.history=[]
			for shift in range(5):
				ledger.shift=shift
				ledger.slips=[]
				for day in range(ledger.legs()):
					ledger.day=day
					ledger.prepare()
					ledger.selected=day%2 if ledger==b else 1
					if ledger==b and (day==1 or shift==3):
						ledger.halt()
					else:
						ledger.wait_signal=false
					ledger.resolve(false)
					logbook.record(ledger,true)
					assert(ledger.history.back().census.has("key"))
			if r<5:
				ledger.archive.append({"history":ledger.history,"region":r,"nights":[]})
		ledger.complete=true
		ledger.day=ledger.legs()-1
	g.book=b
	g.change("final")
	await shot("fim_arquivo")
	assert(report.trips.size()==80 and report.deaths==b.dead(b.all_trips()).size())
	assert(report.encounters==224)
	var code=report.encode()
	assert(code.length()<1500 and "próprio" in report.import_code(code))
	var other=preload("res://game/dossier.gd").new()
	other.prepare(peer)
	assert("alterado" in report.import_code(other.encode()+"1"))
	key(KEY_TAB)
	assert(report.opened)
	await shot("dossie_geral")
	click("axis_1")
	await shot("dossie_fe")
	click("axis_2")
	await shot("dossie_idade")
	click("axis_3")
	await shot("dossie_trabalho")
	click("next_file")
	assert(report.page==1)
	await shot("dossie_trabalho2")
	click("axis_4")
	await shot("dossie_regioes")
	click("source_1")
	await shot("dossie_offline")
	assert(not report.matched)
	report.note=report.import_code(other.encode())
	assert(report.source==2 and report.matched==80 and report.own_wait>report.peer_wait)
	await shot("dossie_amigo")
	assert(is_equal_approx(report.rows.reduce(func(sum,r):return sum+r.other,0.0),float(other.encounters-other.deaths)))
	key(KEY_ESCAPE)
	assert(not report.opened)
	var save_path="user://dossier_test_%d.cfg"%OS.get_process_id()
	assert(b.save_at_home(save_path)==OK)
	var loaded=Duty.new()
	assert(loaded.resume_home(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	report.prepare(loaded)
	assert(report.encode()==code)
	loaded.history.back().erase("census")
	report.prepare(loaded)
	assert(report.covered==80 and report.trips.size()==79)
	print("OK: transições, 80 dilemas, dossiê, comparação por código, salvamento parcial.")
	g.shutdown()
