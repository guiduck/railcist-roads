extends SceneTree
var g
var errors=0
func check(ok,description):
	if not ok:
		push_error(description)
		errors+=1

func _initialize():
	g=load("res://game/main.tscn").instantiate()
	root.add_child.call_deferred(g)
	run.call_deferred()

func run():
	g.act("manager")
	await process_frame
	var d=g.design
	for i in range(3):
		for j in range(3):
			g.act("site0"+str(i))
			g.act("site1"+str(j))
			var path=g.world.paths[0]
			check(path.sample_baked(g.world.origin_d).distance_to(d.site(0,i))<.1,"pátio de Nara")
			check(path.sample_baked(g.world.exit_dist[0]).distance_to(d.site(1,j))<.1,"Linhai")
			check(g.world.valley.sample_baked(g.world.valley.get_baked_length()).distance_to(d.site(1,j))<.1,"final do vale")
			await process_frame
	g.act("clear")
	g.act("buy")
	check(d.editing and g.book.cash==10000,"linha incompleta")
	g.act("site00")
	g.act("site12")
	for k in range(3):
		d.place(d.world_point(k,d.span(k)*.49,-5.2))
		g.act("crossing")
		d.place(d.world_point(k,d.span(k)*.68,0))
		g.act("rail")
	g.replan()
	var bill=d.total_cost()
	check(bill==d.length*6+1200+1050 and d.extra>0,"custos dinâmicos")
	g.book.cash=bill
	g.act("buy")
	check(d.editing and g.book.cash==bill,"reserva operacional")
	g.book.cash=10000
	g.act("buy")
	check(g.book.cash==10000-bill and g.book.requests()==37,"obras e acesso")
	check(g.region.gates.size()==6 and d.projected.size()==3,"cancelas")
	for k in range(3):
		check(g.world.paths[0].get_closest_point(d.projected[k][0]).distance_to(d.projected[k][0])<.1,"faixa sobre os trilhos")
	g.act("go")
	g.act("skip")
	await process_frame
	await process_frame
	check(g.state=="post" and g.world.cars[0].position.distance_to(g.world.depot_point)<.25,"posto")
	g.act("leave")
	g.act("skip")
	await process_frame
	await process_frame
	check(g.state=="inspect","desvio")
	g.book.avoid()
	g.act("release")
	g.t=6
	await process_frame
	await process_frame
	g.t=6
	await process_frame
	await process_frame
	g.act("skip")
	await process_frame
	await process_frame
	check(g.state=="result" and g.world.cars[0].position.distance_to(d.site(1,2))<.25,"chegada")
	check(g.book.fuel==20-d.extra,"combustível")
	print("Linha personalizada, nove pares de terrenos e viagem completa. Falhas: ",errors)
	g.shutdown()
	if errors:
		quit(1)
