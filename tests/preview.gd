extends SceneTree
var g
func _initialize():
	g=load("res://game/main.tscn").instantiate()
	root.add_child.call_deferred(g)
	run.call_deferred()

func shot(n):
	for i in range(22):
		g.lens.update(.1,g.world.cars[0].position)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	frame.save_png(ProjectSettings.globalize_path("res://build/"+n+".png"))
	print(n)

func advance(mode):
	assert(g.state==mode)
	g.act("skip")
	await process_frame
	await process_frame

func click(p):
	for down in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=p
		e.pressed=down
		g._input(e)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func quick_line():
	g.act("auto")
	g.act("buy")

func run():
	g.act("manager")
	await create_timer(.3).timeout
	await shot("map")
	var d=g.design
	g.act("go")
	assert(g.state=="map")
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	for k in range(2):
		var target=g.world.screen(d.site(k,1))
		assert(g.ui.at(target)=="site"+str(k)+"1")
		await click(target)
	await shot("plan")
	assert(d.ready() and d.tool=="rail")
	var base=d.total_cost()
	for k in range(3):
		var point=d.world_point(k,d.span(k)*.48,-7.3)
		await click(g.world.screen(point))
		assert(d.points[k].size()==1)
		assert(g.world.paths[0].get_closest_point(point).distance_to(point)<.25)
	assert(d.total_cost()>base)
	await shot("bend")
	await click(Vector2(482,774))
	assert(d.tool=="crossing")
	for k in range(3):
		await click(g.world.screen(d.world_point(k,d.span(k)*.33,0)))
	assert(d.gates.size()==3)
	await shot("crossings")
	await click(Vector2(711,768))
	assert(d.gates.size()==2)
	await click(Vector2(1400,778))
	assert(g.book.cash==10000-d.paid and not d.editing)
	g.act("data")
	await shot("info")
	g.act("directory")
	await shot("residents")
	g.filter_people("Tariq Das")
	assert(g.matches.has(7))
	await shot("search")
	g.act("neighbor7")
	await shot("resident")
	g.act("locate")
	assert(g.citizen<0 and not g.directory)
	g.act("focus_v0")
	await shot("village")
	g.lens.frame(d.projected[0][0],15)
	await shot("gate")
	g.act("focus_region")
	g.act("shop")
	await shot("shopping")
	g.act("actions")
	await shot("dispatch")
	g.act("edit")
	quick_line()
	var built=g.book.cash
	assert(built==10000-base and g.book.route_extra==0)
	g.act("manifest")
	g.act("seats2")
	g.act("cases")
	g.act("later")
	await shot("booking")
	assert(g.book.riders()==31 and g.world.people.size()==2)
	g.act("earlier")
	g.act("civil")
	g.act("seats1")
	g.act("manifest")
	g.act("focus_market")
	for i in range(84):
		g.neighborhood.tick(.1,g.state,g.book,g.world.cam)
	print("Simulação: ",g.neighborhood.residents.size()," moradores / ",g.neighborhood.crossing_count," travessias")
	await shot("market")
	g.act("focus_cafe")
	await shot("tea")
	g.act("focus_families")
	await shot("families")
	var hotkey=InputEventKey.new()
	hotkey.pressed=true
	hotkey.keycode=KEY_H
	g._input(hotkey)
	g.neighborhood.square.phase=g.neighborhood.square.length*.228
	await shot("walk")
	g.lens.frame(Vector3(-2.64,0,-6.59),16.75)
	await shot("square")
	assert(g.hide_ui and g.ui.targets.is_empty())
	g._input(hotkey)
	g.act("neighbor182")
	await shot("expecting")
	g.act("close")
	var square=g.neighborhood.square
	assert(square.families.size()==6 and square.march.size()==7)
	for r in square.families:
		if r.node.stroller:
			assert(r.node.stroller.wheels.size()==4)
			for joint in r.node.elbows:
				assert(absf(joint[2].position.z-r.node.stroller.HANDLE.z)<.001)
	g.act("focus_rally")
	await shot("rally")
	g._input(hotkey)
	await shot("march")
	g._input(hotkey)
	g.act("focus_market")
	await shot("district")
	g.lens.wheel(Vector2(800,450),.42)
	await shot("street")
	g.act("neighbor1")
	await shot("neighbor")
	g.act("close")
	g.act("focus_train")
	await shot("nara")
	g.act("focus_region")
	g.act("both")
	await shot("both")
	assert(g.ui.at(Vector2(1450,609))=="right")
	await click(Vector2(1450,609))
	assert(g.book.selected==1)
	g.act(g.ui.at(Vector2(1410,788)))
	assert(g.state=="travel" and g.book.selected==1)
	g.act("skip")
	await process_frame
	await process_frame
	await shot("post")
	assert(g.book.selected==1)
	g.lens.orbit(.22)
	g.lens.wheel(Vector2(800,450),.76)
	await shot("post-orbit")
	assert(g.depot.visible and g.world.cam.size<20)
	g.act("view")
	await shot("overview")
	assert(g.region.visible and g.lens.size>160 and g.book.fuel==60)
	g.act("view")
	g.chase=true
	g.act("leave")
	await advance("approach")
	assert(g.state=="inspect")
	g.world.time=2
	for frame in range(18):
		g.world.place_people(.05,g.book,"inspect",frame*.05)
	await shot("inspect")
	assert(g.book.selected==1)
	await click(Vector2(655,770))
	assert(g.book.selected==0)
	var down=InputEventMouseButton.new()
	down.button_index=MOUSE_BUTTON_LEFT
	down.pressed=true
	down.position=Vector2(610,747)
	g._input(down)
	var motion=InputEventMouseMotion.new()
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	motion.position=Vector2(698,745)
	g._input(motion)
	down.pressed=false
	down.position=motion.position
	g._input(down)
	assert(g.book.selected==1 and g.state=="inspect")
	await click(Vector2(469,739))
	assert(g.book.selected==0)
	g.lens.orbit(-.16)
	await shot("local-orbit")
	g.act("view")
	assert(g.lens.goal>160 and g.region.visible and g.book.minute==34)
	g.act("view")
	g.act("person1")
	await shot("bio")
	g.act("close")
	g.act("release")
	g.t=1.2
	await shot("switch")
	g.t=4.1
	await process_frame
	await process_frame
	g.t=1.15
	await shot("cross")
	g.t=3.4
	await process_frame
	await process_frame
	assert(g.world.hit and g.world.fx.fragments.size()==7)
	for j in range(32):
		g.world.fx.update_fx(.01)
	await shot("fx")
	assert(absf(g.world.lead-g.world.crossings[0])<5.0)
	g.world.fx.elapsed=1.75
	await process_frame
	await process_frame
	await advance("arrival")
	await shot("report")
	assert(g.book.lost==[0])
	g.act("review")
	await shot("remains")
	assert(g.world.remains.size()==1)
	g.act("back")
	g.act("next")
	await shot("after-first")
	assert(g.neighborhood.square.day==1)
	g.act("focus_rally")
	await shot("housing")
	g.act(g.ui.at(Vector2(1200,130)))
	assert(g.feedback and g.book.reputation==86)
	await shot("reputation")
	g.act("feedback")
	g.act("go")
	g.act("skip")
	await process_frame
	await process_frame
	g.act("valley")
	g.act("minimum")
	assert(g.litres==20 and g.book.enough(g.litres,true))
	g.act("more")
	await shot("valley")
	g.act("leave")
	assert(g.state=="fuel")
	g.t=4.0
	await process_frame
	await process_frame
	assert(g.state=="bypass")
	g.act("skip")
	await process_frame
	await process_frame
	assert(g.book.fuel==10 and g.book.eta==54)
	g.act("next")
	g.act("go")
	g.act("skip")
	await process_frame
	await process_frame
	g.act("leave")
	await advance("approach")
	await shot("kites")
	assert(g.neighborhood.square.day==2)
	g.lens.frame(Vector3(5.6,0,-2.5),12)
	await shot("props")
	g.act("wait")
	assert(g.state=="holding")
	await shot("holding")
	for j in range(12):
		g.t=.55
		await process_frame
		await process_frame
	assert(g.state=="switch" and g.book.eta==54)
	for j in range(28):
		g.neighborhood.tick(.1,g.state,g.book,g.world.cam)
	assert(g.neighborhood.square.gathering==0)
	g.t=5
	await process_frame
	await process_frame
	g.t=6
	await process_frame
	await process_frame
	await advance("arrival")
	assert(g.state=="result")
	g.act("next")
	await shot("end")
	assert(g.book.cash==4360+g.book.tickets_paid+3000-base and g.state=="end")
	var closing=g.book.cash
	g.act("continue")
	assert(g.book.month==4 and g.book.debris==[1,0])
	g.act("review")
	g.act("clean")
	await shot("clean")
	assert(g.book.cash==closing+9790 and g.world.remains.is_empty())
	g.act("back")
	g.act("reset")
	quick_line()
	assert(g.book.cash==built and g.book.network==1)
	g.act("go")
	g.act("skip")
	await process_frame
	await process_frame
	g.act("leave")
	await advance("approach")
	g.act("release")
	g.act("right")
	g.t=4.5
	await process_frame
	await process_frame
	g.t=3.5
	await process_frame
	await process_frame
	assert(g.world.hit and g.world.fx.fragments.size()==14)
	assert(g.world.fx.spray.visible_instance_count==300)
	await shot("pair")
	g.world.fx.elapsed=1.8
	await process_frame
	await process_frame
	await advance("arrival")
	g.act("next")
	g.act("go")
	g.act("skip")
	await process_frame
	await process_frame
	g.act("leave")
	await advance("approach")
	g.act("release")
	g.act("left")
	g.t=4.6
	await process_frame
	await process_frame
	g.t=3.4
	await process_frame
	await process_frame
	g.world.fx.elapsed=1.8
	await process_frame
	await process_frame
	await advance("arrival")
	g.act("next")
	g.act("go")
	assert(g.state=="cleanup" and g.world.remains.size()==2)
	await shot("blocked")
	g.act("clean")
	g.act("back")
	assert(g.book.cleaning_paid==390 and g.book.debris==[0,0] and g.world.remains.is_empty())
	g.act("reset")
	quick_line()
	g.act("pause")
	g.act("effects")
	g.act("pause")
	g.act("go")
	g.act("skip")
	await process_frame
	await process_frame
	g.act("leave")
	await advance("approach")
	g.act("release")
	g.t=4.5
	await process_frame
	await process_frame
	g.t=3.5
	await process_frame
	await process_frame
	await advance("arrival")
	assert(g.state=="result" and not g.world.hit and g.book.lost.size()==1)
	g.act("reset")
	quick_line()
	g.act("cases")
	g.act("go")
	await advance("travel")
	g.act("leave")
	await advance("approach")
	await shot("cases")
	assert(g.neighborhood.crossing_count>0 and g.neighborhood.residents.size()==225)
	g.act("person0")
	await shot("otto")
	print("OK: mapa, câmera, mês, dois ramais, efeitos, manutenção, reinício e modo reduzido.")
	g.shutdown()
