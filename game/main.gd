extends Node
const Ledger=preload("res://game/ledger.gd")
const Junction=preload("res://game/junction.gd")
const PanelUI=preload("res://game/panel.gd")
const Duty=preload("res://game/duty.gd")
var home=preload("res://game/home.gd").new()
const Lodging=preload("res://game/lodging.gd")
var rooms=[]
var room
var consequence=preload("res://game/consequence.gd").new()
var choices=preload("res://game/choices.gd").new()
var crew=preload("res://game/crew.gd").new()
var survey
var order_open=false
var training=true
var read_profile=false
var set_route=false

var dwell_left=0.0
var influence=false
var phone=false
var sms_page=0
var working=false
var desk=preload("res://game/route_desk.gd").new()
var market=preload("res://game/night_walk.gd").new()
var persistent=false
var region=preload("res://game/region.gd").new()
var depot=preload("res://game/depot.gd").new()
var state := "map"
var world=Junction.new()
var book=Ledger.new()
var ui=PanelUI.new()
var lens
var design=preload("res://game/blueprint.gd").new()
var tab="actions"
var profiles=preload("res://game/profiles.gd").new()
var directory=false
var page=0
var search=""
var matches=[]
var map_press=null
var moved=false
var neighborhood=preload("res://game/neighbors.gd").new()
var manifest=false
var feedback=false
var citizen=-1
var chase=true
var hide_ui=false
var train_exit=0.0
var switch_origin=-6.6
const DUTY_ORIGIN=-9.0
var view_clock=0.0
var coach_id:=""
var last_bend=999
var grade
var t:=0.0
var elapsed:=0.0

var plan:=1
var passage:=false
var repair:=false
var litres:=0
var valley:=false
var paused:=false
var details:=-1
var slow:=false
var mute:=false
var music:=true
var time_left:=4.0
var chosen:=false
var audio:={}
var message:=""
var warning:=0.0
var closing:=false
var closing_time:=0.0
var reduced:=false
var return_state:="map"
var wait_left:=0
var progress:=0.0
const SECTIONS={"travel":8.2,"approach":7.2,"bypass":16.0,"arrival":10.0}

const SETTINGS="user://preferencias.cfg"

func save_preferences(path=SETTINGS):
	if not persistent:
		return
	var config=ConfigFile.new()
	for key in ["mute","slow","reduced","music"]:
		config.set_value("jogo",key,get(key))
	config.set_value("jogo","shake",consequence.shake)
	if config.save(path)!=OK:
		warn("Não foi possível salvar as preferências.")

func load_preferences(path=SETTINGS):
	var config=ConfigFile.new()
	if not persistent or not FileAccess.file_exists(path) or config.load(path)!=OK:
		return
	for key in ["mute","slow","reduced","music"]:
		set(key,config.get_value("jogo",key,get(key))==true)
	consequence.shake=config.get_value("jogo","shake",true)==true
	AudioServer.set_bus_mute(0,mute)
	world.set_detail(reduced)

func _ready():
	get_window().title="Railcist Roads  |  Demo v"+ProjectSettings.get_setting("application/config/version")
	get_tree().auto_accept_quit=false
	add_child(world)
	design.setup(world)
	region.design=design
	region.network=world
	add_child(region)
	depot.position=world.depot_point-depot.pos(0,0)
	add_child(depot)
	add_child(neighborhood)
	neighborhood.setup(world,region,depot)
	lens=preload("res://game/lens.gd").new(world.cam)
	var film=CanvasLayer.new()
	film.layer=1
	add_child(film)
	var finish=ColorRect.new()
	finish.mouse_filter=Control.MOUSE_FILTER_IGNORE
	finish.size=Vector2(1600,900)
	grade=ShaderMaterial.new()
	grade.shader=preload("res://game/dusk.gdshader")
	finish.material=grade
	film.add_child(finish)
	consequence.setup(self)
	var top=CanvasLayer.new()
	top.layer=2
	add_child(top)
	top.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.game=self
	for sound in ["rain","engine","radio","cobre","ferro","key","horn","bell","strike"]:
		var a=AudioStreamPlayer.new()
		a.stream=load("res://assets/"+sound+".wav")
		add_child(a)
		audio[sound]=a
		if sound in ["rain","engine","radio","cobre","ferro"]:
			a.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			a.stream.loop_end=int(a.stream.get_length()*a.stream.mix_rate)
			a.volume_db=-40
			a.play()
	add_child(desk)
	desk.hide()
	add_child(market)
	market.position.z=65
	market.hide()
	rooms=[home,Lodging.new(),Lodging.new(true)]
	for r in rooms:
		add_child(r)
		r.position=Vector3(0,0,95)
		r.hide()
	room=home
	var sms=AudioStreamPlayer.new()
	add_child(sms)
	sms.stream=preload("res://game/phone.gd").chime()
	audio.sms=sms
	persistent=get_tree().current_scene==self and not OS.get_cmdline_user_args().has("--no-save")
	handoff.enabled=get_tree().current_scene==self
	add_child(choices)
	load_preferences()
	choices.setup(persistent)
	begin_contract()
	if not persistent and OS.get_cmdline_user_args().has("--smoke-demo"):
		get_tree().create_timer(1.0).timeout.connect(func():
			if state=="morning" and not ui.targets.is_empty():
				print("DEMO_READY")
			shutdown()
		)

var dossier=preload("res://game/dossier_ui.gd").new()
var handoff=preload("res://game/handoff.gd").new()

func start_project():
	if is_instance_valid(crew.shelter):
		crew.shelter.hide()
	design.editing=true
	design.tool="rail"
	design.sites=[1,1]
	design.points=[[],[],[]]
	design.gates={}
	design.rail_plan=desk.Plan.new()
	design.rail_plan.setup(book)
	design.signals=design.rail_plan.signals
	design.length=design.rail_plan.length
	change("project")

func use_project():
	design.editing=false
	book.project={"sites":design.sites.duplicate(),"points":design.points.duplicate(true),"gates":design.gates.duplicate(),"paid":design.paid,"signals":design.signals}
	book.project.map=design.rail_plan.map_data()
	book.apply_project()
	book.local_links=book.project.map.links.count(true)
	book.route_extra=0
	crew.build(world,design,book)
	report_for_work()

func restore_project():
	if is_instance_valid(crew.shelter):
		crew.shelter.hide()
	var original=design.baseline
	design=preload("res://game/blueprint.gd").new()
	design.setup(world)
	design.baseline=original
	region.design=design
	if not book.project.is_empty():
		design.sites=book.project.sites.duplicate()
		design.points=book.project.points.duplicate(true)
		design.gates=book.project.gates.duplicate()
		design.paid=book.project.paid
		design.signals=book.project.get("signals",false)
		if book.project.has("map"):
			design.rail_plan=desk.Plan.new()
			design.rail_plan.setup(book)
	design.editing=false
	replan(true)
	if design.ready():
		crew.build(world,design,book)

func depart():
	chase=true
	book.transmit(randf())
	crew.start(world,book)
	audio.bell.play()
	change("depart")
	lens.frame(world.cars[0].position,32,true)
	lens.turn=crew.sign_dir*.24
	lens.update(2,world.cars[0].position)

func move_to_key(d):
	if working:
		crew.place(world,book.selected,d)
	else:
		world.set_train(d,book.selected)

func begin_contract(load_save=true):
	influence=false
	phone=false
	working=true
	paused=false
	details=-1
	world.clear_remains()
	book=Duty.new()
	if load_save and persistent and FileAccess.file_exists(Duty.SAVE):
		book.resume_home()
	plan=1
	restore_project()
	neighborhood.reset_crossers(book.dead(book.history))
	if book.complete:
		change("final")
	else:
		prepare_shift()

func training_hold():
	return working and training and state=="inspect" and book.day==0 and book.guard<0 and book.brigade().x<0

func prepare_shift():
	training=book.shift==0 and book.region==0
	read_profile=false
	set_route=false
	change("morning")

func active_book():
	return survey if state=="brief" and survey!=null else book

func survey_city(leg):
	crew.shelter.changes.reading=-1
	if leg<book.day or leg>=book.legs():
		return
	ui.lever.cancel()
	ui.targets.clear()
	if survey!=null and survey.day==leg:
		frame_crossing()
		return
	neighborhood.release_crossers()
	survey=book
	if leg!=book.day:
		# Fichas futuras não mudam o serviço em curso, o caixa nem o celular.
		survey=Duty.new()
		survey.set_region(book.region)
		survey.project=book.project
		survey.local_links=book.local_links
		survey.apply_project()
		survey.contacts=book.contacts
		survey.shift=book.shift
		survey.day=leg
		survey.routes=book.routes
		survey.history=book.history
		survey.prepare()
	survey.selected=book.routes[leg]
	survey.crowd=[]
	crew.view_access(world,survey)
	crew.life.visit(world,survey)
	world.build_people(survey)
	neighborhood.square.tick(0,"brief",survey)
	neighborhood.bind_crossers(survey)
	world.place_people(0,survey,"inspect",0)
	frame_crossing()
	lens.update(2,Vector3.ZERO)

func report_for_work(wait_time=0.0):
	dwell_left=wait_time
	# O editor pode ser reaberto antes da primeira partida.
	var revised=book.day==0 and book.messages.size()>book.shift*(book.legs()+1)
	var routes=book.routes
	book.prepare()
	if revised:
		book.routes=routes
		book.selected=routes[0]
	if book.day==0:
		crew.shelter.develop(book)
		crew.shelter.changes.restore(book)
		audio.sms.play()
		world.clear_remains()
	world.consist(book)
	crew.start(world,book)
	change("brief")
	survey_city(book.day)

func map_scale():
	if lens.goal>70:
		frame_crossing()
	else:
		lens.reset()

func duty_input(action):
	if state=="street":
		market.handle(self,action)
		ui.targets.clear()
		return
	if action=="atlas" or state=="atlas":
		desk.handle(self,action)
		return
	if state=="final" and action=="transfer" and book.transfer():
		world.clear_remains()
		neighborhood.reset_crossers([])
		restore_project()
		prepare_shift()
		checkpoint()
		return
	if state=="brief":
		var changes=crew.shelter.changes
		if action=="revisit" and not changes.stories.is_empty():
			changes.focus(self,changes.latest(survey.station(survey.day+1)))
			return
		if action.begins_with("visit_"):
			changes.focus(self,int(action.trim_prefix("visit_")))
			return
		if changes.reading>=0:
			if action in ["previous_visit","next_visit"]:
				changes.focus(self,changes.reading+(-1 if action=="previous_visit" else 1))
			elif action=="return_view":
				ui.targets.clear()
				frame_crossing()
			return
		if action=="center_view":
			frame_crossing()
			return
		if action=="clean_view":
			hide_ui=true
			ui.targets.clear()
			return
		if action.begins_with("city_"):
			survey_city(int(action.right(1)))
			return
		if action=="scale":
			map_scale()
			return
		if action=="order":
			order_open=not order_open
			ui.targets.clear()
			return
	if action=="influence" and state in ["brief","ticket","night","morning","final","inspect"]:
		influence=not influence
		warning=0
		ui.targets.clear()
	elif action=="phone" and state in ["brief","ticket","night","morning","final","inspect"] and not book.messages.is_empty():
		phone=not phone
		warning=0
		sms_page=book.messages.back()[0]
		book.read_count=book.messages.size()
		ui.targets.clear()
	elif phone:
		if action=="older":
			sms_page=maxi(0,sms_page-1)
		elif action=="newer":
			sms_page=mini(book.messages.back()[0],sms_page+1)
	elif action=="work" and state=="morning":
		if design.ready():
			report_for_work()
		else:
			start_project()
	elif action=="revise" and state in ["morning","brief"] and book.day==0:
		neighborhood.release_crossers()
		start_project()
	elif action=="advance" and state in ["depart","arrival"]:
		if state=="depart":
			for i in range(17):
				neighborhood.tick(.1,state,book,world.cam)
		t=crew.duration
	elif action=="restart" and state=="final":
		begin_contract(false)
		checkpoint()
	elif action=="assume" and state=="brief":
		if survey!=book:
			survey_city(book.day)
		elif dwell_left<=0:
			depart()
	elif action=="release" and state=="inspect":
		start_cross()
	elif action=="guard" and state=="inspect" and book.has_guard() and not book.stopped:
		if book.shield(book.selected) and not book.reports.has(book.name_card(book.selected)[0]):
			warn("Via livre. O guarda continua disponível.")
			return
		book.guard=book.selected
		world.reaction=1
		audio.horn.play()
	elif action=="halt" and state=="switch" and not book.shield(book.selected):
		book.halt()
		audio.bell.play()
		world.reaction=1
		change("red")
		consequence.post("brake","Frenagem   •   Atraso","Valor do trecho",book.safe_pay(book.selected,false),book.trip_pay())
	elif action=="survey_next" and state=="ticket" and not book.last_leg():
		var remaining=maxf(0,book.dwell()-t)
		book.day+=1
		report_for_work(remaining)
	elif action=="dispatch" and state=="ticket":
		if t<book.dwell():
			warn("Aguarde o fim da parada obrigatória na plataforma.")
			return
		if book.last_leg():
			change("street")
		else:
			book.day+=1
			report_for_work()
	elif action=="settle" and state=="checkin":
		change("night")
	elif action=="shops" and state=="night":
		change("street")
	elif action.begins_with("bill") and state=="night":
		warning=0
		if not book.regular_price(int(action.right(1))):
			return
		if action!="bill0":
			change("street")
			market.handle(self,"shop0" if action=="bill1" else "shop1")
			return
		if not book.toggle(int(action.right(1))):
			var shortfall=book.price(int(action.right(1)))-book.wallet+book.total_cost()
			warn("Faltam $ %d para incluir essa conta."%shortfall)
		home.set_bills(book.expenses)
	elif action=="sleep" and state=="night":
		var pocket=book.wallet
		book.sleep_home()
		if book.complete:
			change("final")
		else:
			prepare_shift()
		consequence.cash("Contas pagas","No bolso",pocket,book.wallet)
		checkpoint()

func checkpoint():
	if persistent and book.save_at_home()!=OK:
		warn("Falha ao salvar o contrato neste computador.")

func duty_key(code):
	if state=="final" and code==KEY_TAB:
		act("dossier")
		return
	if state=="atlas":
		if code==KEY_ENTER:
			act("launch")
		elif code in [KEY_LEFT,KEY_RIGHT]:
			act("phase"+str(posmod(desk.selected+(1 if code==KEY_RIGHT else -1),book.REGIONS.size())))
		return
	if state=="final" and code==KEY_ENTER and book.has_next():
		act("atlas")
		return
	if state=="street":
		act({KEY_TAB:"streets",KEY_1:"shop0",KEY_2:"shop1",KEY_3:"walk2",KEY_4:"walk3",KEY_F:"errand",KEY_ENTER:"talk" if market.shop>=0 or market.inside>=0 else "go_room",KEY_SPACE:"talk",KEY_S:"skip_line",KEY_BACKSPACE:"shops"}.get(code,""))
		return
	match code:
		KEY_TAB: act("scale")
		KEY_O: act("order")
		KEY_1,KEY_2,KEY_3:
			if state=="brief":
				survey_city(code-KEY_1)
		KEY_I: act("influence")
		KEY_C: act("phone")
		KEY_A,KEY_LEFT: act("left")
		KEY_D,KEY_RIGHT: act("right")
		KEY_SPACE: act("halt")
		KEY_G: act("guard")
		KEY_F:
			if state in ["depart","arrival"]:
				chase=true
				lens.frame(world.cars[0].position,31,true)
			elif state in ["brief","inspect","switch","cross","red"]:
				frame_crossing()
		KEY_ENTER: act({"morning":"work","brief":"assume","depart":"advance","arrival":"advance","inspect":"release","ticket":"survey_next" if not book.last_leg() else "dispatch","checkin":"settle"}.get(state,""))

func watch_limit():
	return book.window()*(2 if slow else 1)

func last_signal():
	return (book.signal_seconds() if working else 4.0)*(2 if slow else 1)

func duty_tick(dt):
	if state in ["project","atlas"]:
		return true
	if state=="street":
		market.tick(self,dt)
		return true
	if state in ["brief","depart","inspect","switch","red","cross","arrival","ticket"]:
		crew.life.tick(dt,state,active_book())
	if state in ["morning","night","final","checkin"]:
		room.animate(dt)
		if state=="checkin":
			lens.turn=(.22-.15*smoothstep(0,4.2,t))*(-1 if book.lodging()==1 else 1)
			lens.goal=9.7-1.16*smoothstep(0,4.2,t)
			if t>=4.2:
				change("night")
		return true
	if state=="brief":
		dwell_left=maxf(0.0,dwell_left-dt)
		neighborhood.tick(dt,"inspect",survey,world.cam)
		world.place_people(dt,survey,"inspect",t)
		return true
	if state=="depart":
		world.place_people(dt,book,"inspect",t)
		progress=crew.move(world,book,t,true)
		if progress>=1:
			change("inspect")
	if state=="inspect":
		var previous=book.clear_lane
		book.watch(t/watch_limit())
		if book.clear_lane>=0 and previous!=book.clear_lane and book.guard!=book.clear_lane:
			audio.bell.play()
		move_to_key(lerpf(DUTY_ORIGIN,-6.6,minf(1.0,t/watch_limit())))
		if t>=watch_limit():
			start_cross()
	if state=="red":
		world.place_people(dt,book,"holding",t)
		if t>=2.2:
			start_cross()
	return false

func replan(build=false):
	warning=0
	world.layout(0,design,build)
	design.measure(world)
	if working and design.ready():
		design.length=crew.measure(design)
	region.construction(build)
	neighborhood.connect_villages(design,build)
	last_bend=0
	refresh()
	ui.targets.clear()

func construction_action(action):
	if action=="signals" and working:
		design.remember()
		design.signals=not design.signals
	elif action=="edit":
		design.editing=true
		lens.reset()
	elif action=="auto":
		design.suggest()
	elif action=="undo":
		design.undo()
	elif action=="clear":
		design.remember()
		design.sites=[-1,-1]
		design.points=[[],[],[]]
		design.gates={}
		design.signals=false
		design.tool="stations"
	elif action in ["stations","rail","crossing"]:
		if action!="stations" and not design.ready():
			warn("Escolha uma estação em Nara e outra em Linhai.")
			return
		design.tool=action
		return
	elif action.begins_with("site"):
		design.choose(int(action[4]),int(action[5]))
	elif action=="buy":
		if working and design.rail_plan.choices.has(-1):
			warn("Escolha as cidades da linha ou use um traçado inicial.")
			return
		if not design.can_buy(book):
			warn("A linha ultrapassa a verba. Tente contornar a serra." if working else "Faltam estações ou saldo para operar as três viagens.")
			return
		var balance=book.cash
		book.cash+=design.paid-design.total_cost()
		design.paid=design.total_cost()
		book.network=1
		book.local_links=design.gates.size()
		book.route_extra=design.extra
		book.eta=book.preview(0,false)
		design.editing=false
		if working:
			use_project()
			consequence.cash("Obras da linha","Cooperativa",balance,book.cash)
			return
		tab="actions"
		replan(true)
		consequence.cash("Obras da linha","Caixa da linha",balance,book.cash)
		return
	replan()

func refresh():
	if last_bend!=book.bend:
		if world.layout_bend!=book.bend:
			world.layout(book.bend)
		last_bend=book.bend
	var id=str(book.seats)+":"+str(book.riders())
	if id!=coach_id:
		world.consist(book)
		coach_id=id
	region.extra.visible=plan==2 and not design.editing
	world.set_train(world.origin_d-world.switch_d,book.selected)

func focus_place(area):
	warning=0
	chase=false
	match area:
		"region": lens.reset()
		"market": frame_crossing()
		"families": lens.frame(Vector3(-4.89,0,-3.75),10.55)
		"cafe": lens.frame(Vector3(-5.11,0,-14.44),15.65)
		"rally": lens.frame(Vector3(2.02,1.04,-4.63),10.85)
		"station": lens.frame(depot.position,21)
		"train":
			chase=true
			lens.frame(world.cars[0].position,22,true)
		"nara": lens.frame(world.stops[0],29)
		"linhai": lens.frame(world.stops[3],29)
		"north": lens.frame(region.NORTH,36)
		"v0","v1","v2":
			var k=int(area.right(1))
			lens.frame(region.hamlets[k]-Vector3(0,0,2),17)
			lens.orbit(-atan2(design.axis(k).z,design.axis(k).x)+1.32)

func frame_crossing():
	if working:
		crew.shelter.changes.reading=-1
	lens.frame(crew.focus if working else Vector3.ZERO,25 if working else 21)
	if working:
		var view=active_book()
		lens.turn=[-.24,.155,-.19,.22][view.station(view.day+1)]*crew.sign_dir

func change(next:String):
	var return_from=state
	handoff.begin(self,return_from,next)
	dossier.opened=false
	if next=="final":
		dossier.prepare(book)
	if not (state=="cross" and next=="arrival" and consequence.kind=="fine"):
		consequence.clear()
	order_open=false
	if next!="brief":
		survey=null
	if next not in ["switch","inspect","post","approach","travel","fuel","holding"]:
		ui.lever.cancel()
	if state=="cross" and next=="arrival":
		train_exit=world.lead
		world.preserve(reduced)
	lens.wide=design.rail_plan!=null
	lens.touring=working and next in ["brief","ticket","depart","inspect","switch","cross","arrival","red"]
	if not lens.touring:
		world.approach={}
		for car in world.cars:
			car.show()
	desk.visible=next in ["project","atlas"]
	if desk.visible:
		desk.open(self,next=="atlas")
	var indoors=next in ["morning","night","final","checkin"]
	for scenery in [world,region,depot,neighborhood]:
		scenery.visible=not indoors and not desk.visible and next!="street" and (not lens.touring or scenery in [world,neighborhood])
	room.hide()
	lens.plaza=false
	market.visible=next=="street"
	if market.visible:
		market.open(self,return_from=="night")
	if indoors:
		var previous=next=="morning" and book.shift>0
		var place=book.shift-int(previous)
		room=rooms[book.lodging(place)]
		room.show()
		room.set_morning(next=="morning")
		if room==home:
			home.set_health(book.illness)
		elif next=="checkin":
			room.enter()
		home.set_bills(book.last_paid if next=="morning" else book.expenses)
		if next=="checkin":
			lens.frame(room.position+Vector3(0,0,-2.45),9.7)
			lens.turn=-.22 if book.lodging()==1 else .22
		else:
			lens.frame(room.position+Vector3(-2.7,0,-2.1),8.6)
		if state!="checkin":
			lens.update(2,Vector3.ZERO)
	state=next
	hide_ui=false
	t=0
	warning=0
	depot.hoses.visible=next in ["post","fuel"]
	if next=="map":
		chosen=false
		refresh()
		world.build_people(book)
		lens.reset()
	if next=="inspect":
		if working:
			chase=true
		book.travel(.74)
		book.minute=book.crossing_time()
		move_to_key(DUTY_ORIGIN if working else -6.6)
		chosen=chosen or working
		time_left=last_signal()
		if chase:
			frame_crossing()
	if next=="arrival" and working:
		if book.lost.is_empty():
			consequence.post("earn","Chegada antecipada" if book.trip_pay()>book.TRAIN_PAY else "Chegada com atraso" if book.trip_pay()<book.TRAIN_PAY else "Chegada no prazo","Salário previsto",book.wage(),book.wage()+book.trip_pay())
		crew.finish(world,book)
		chase=true
		lens.frame(world.cars[0].position,31,true)
		lens.turn=crew.sign_dir*.29
	if next=="ticket":
		lens.frame(world.cars[1].position+Vector3(0,0,13.5),38)
	if next=="travel":
		book.feed(0)
		chase=true
	if next in SECTIONS:
		progress=0
		if chase and not working:
			lens.frame(world.cars[0].position,27.0,true)
	if next=="post" and chase:
		lens.frame(depot.position,21)
	if next=="cleanup":
		frame_crossing()
		world.set_detail(reduced)
	if next=="switch":
		frame_crossing()
	if next=="ticket" or (next=="result" and return_from not in ["cleanup","result"]):
		choices.record(book,working)
	if next in ["result","end"]:
		lens.tracking=false
	ui.targets.clear()
	ui.queue_redraw()

func warn(s):
	message=s
	warning=3

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		shutdown()

func shutdown():
	if closing:
		return
	closing=true
	set_process_input(false)
	for player in audio.values():
		if is_instance_valid(player):
			player.stop()

func filter_people(query):
	search=query
	page=0
	matches.clear()
	for i in range(neighborhood.residents.size()):
		var row=neighborhood.story(i)
		var detail=profiles.describe(neighborhood,i)
		if query.strip_edges().is_empty() or (" ".join(row)+" "+detail[1]).to_lower().contains(query.strip_edges().to_lower()):
			matches.append(i)
	ui.targets.clear()

func act(action:String):
	if dossier.opened:
		dossier.handle(action)
		ui.targets.clear()
		return
	if action=="dossier" and working and state=="final" and not (paused or phone or influence):
		dossier.opened=true
		ui.targets.clear()
		return
	if choices.opened or action=="compare":
		if state in ["ticket","result"] and not paused and not influence and not phone:
			choices.handle(action)
			ui.targets.clear()
		return
	if influence and action not in ["influence","mute"]:
		return
	if phone and action not in ["phone","older","newer","mute"]:
		return
	if action=="" or action=="panel":
		return
	if action=="locate" and citizen>=0:
		chase=false
		lens.frame(neighborhood.residents[citizen].node.position,11)
		citizen=-1
		directory=false
		return
	if directory and not action.begins_with("neighbor") and action not in ["directory","prev_page","next_page","close"]:
		return
	if feedback and action not in ["feedback","mute"]:
		return
	if paused and action not in ["music","shake","training","pause","slow","mute","reset","exit","effects","manager","contract"]:
		return
	if (details>=0 or citizen>=0) and action not in ["close","mute"]:
		return
	if action in ["manifest","go","leave","next","release","wait","reset","close","pause"]:
		ui.targets.clear()
	audio.key.play()
	if action=="contract":
		begin_contract()
		return
	if action=="manager" and working:
		if is_instance_valid(crew.shelter):
			crew.shelter.hide()
		neighborhood.reset_crossers([])
		working=false
		action="reset"
	if action=="music":
		music=not music
		save_preferences()
		return
	if action=="shake":
		consequence.shake=not consequence.shake
		save_preferences()
		consequence.neutral()
		return
	if working and action=="training":
		training=not training
		ui.targets.clear()
		return
	if working and state=="brief" and survey==book:
		if action.begins_with("person") or action.begins_with("neighbor"):
			read_profile=true
		elif action in ["left","right"]:
			set_route=true
	if working and state=="brief" and crew.shelter.changes.reading>=0 and action not in ["previous_visit","next_visit","return_view","pause","mute","effects","slow","shake","manager","exit","training"]:
		return
	if working and action in ["left","right"]:
		if state=="brief":
			survey.selected=int(action=="right")
			book.routes[survey.day]=survey.selected
			world.set_signals(survey.selected)
			return
		if not ui.lever.available(self):
			return
		if ui.lever.locked(self):
			warn("Chave travada. Use o guarda ou freie no último sinal.")
			return
	if working and state in ["brief","inspect"] and action.begins_with("street"):
		var actor=crew.life.actors[int(action.trim_prefix("street"))]
		lens.frame(actor.global_position,12)
		return
	if working and state in ["brief","inspect"] and action.begins_with("neighbor"):
		citizen=int(action.trim_prefix("neighbor"))
		return
	if working and state=="project" and action not in ["mute","effects","pause","slow","exit","close"]:
		if action=="buy":
			construction_action("buy")
		else:
			desk.handle(self,action)
		return
	if working and action not in ["mute","effects","pause","slow","exit","close","left","right"] and not action.begins_with("person"):
		duty_input(action)
		return
	if state=="map" and (action in ["edit","auto","undo","clear","stations","rail","crossing","buy"] or action.begins_with("site")):
		if design.editing or (action=="edit" and book.bills.is_empty() and book.month==3):
			construction_action(action)
		return
	match action:
		"actions","shop","data":
			warning=0
			tab=action
		"directory":
			directory=not directory
			if directory:
				filter_people("")
		"prev_page": page=maxi(0,page-1)
		"next_page": page=mini(page+1,int((matches.size()-1)/8.0))
		"mute":
			mute=not mute
			save_preferences()
			AudioServer.set_bus_mute(0,mute)
		"feedback": feedback=not feedback
		"manifest": manifest=not manifest
		"seats0","seats1","seats2":
			book.seats=int(action.right(1))
			refresh()
		"earlier","later":
			book.delay=clampi(book.delay+(1 if action=="later" else -1),0,12)
			book.minute=book.delay
			book.eta=book.preview(0,false)
		"civil","cases":
			book.cases=action=="cases"
			world.build_people(book)
		"view":
			if lens.goal>80:
				focus_place("station" if state in ["post","fuel"] else "market" if state in ["inspect","switch","cross","cleanup"] else "train")
			else:
				focus_place("region")
		"minute":
			if state=="inspect":
				book.hold_minute()
		"effects":
			reduced=not reduced
			world.set_detail(reduced)
			save_preferences()
		"review":
			return_state=state
			change("cleanup")
		"back": change(return_state)
		"clean":
			var price=book.clean_price()
			var due=book.cleaning_due
			var balance=book.cash
			if book.clean(return_state=="map"):
				world.clear_remains()
				consequence.cash("Limpeza","Caixa da linha",balance,book.cash)
				warn("Limpeza concluída   ·   $ %d   ·   $ %d nos fretes"%[price,book.cleaning_due-due])
		"continue":
			book.next_month()
			progress=0
			change("map")
		"slow":
			slow=not slow
			save_preferences()
			if state=="switch" or (working and state=="inspect"):
				t*=2.0 if slow else .5
				if state=="switch":
					time_left=maxf(0,last_signal()-t)
		"pause": paused=not paused
		"exit": shutdown()
		"close":
			details=-1
			citizen=-1
		"reset":
			coach_id=""
			chase=true
			world.clear_remains()
			manifest=false
			paused=false
			details=-1
			book=Ledger.new()
			var original=design.baseline
			design=preload("res://game/blueprint.gd").new()
			design.setup(world)
			design.baseline=original
			region.design=design
			directory=false
			tab="actions"
			plan=1
			repair=false
			passage=false
			valley=false
			last_bend=999
			change("map")
			replan()
		"direct": plan=maxi(book.network,1)
		"both": plan=2
		"walk": passage=book.walk or not passage
		"bridge": repair=book.bridge or not repair
		"go":
			if design.editing:
				warn("Construa a linha antes de despachar.")
				return
			if book.blocked():
				act("review")
				return
			if not book.start(plan,passage,repair,book.selected):
				warn("Deixe saldo para o combustível das viagens restantes.")
				return
			litres=0
			valley=false
			progress=0
			audio.horn.play()
			change("travel")
			consequence.cash("Despacho do T17","Caixa da linha",book.departure,book.cash)
		"market": valley=false
		"valley":
			if book.network<2:
				warn("O contorno do vale ainda não foi construído.")
				return
			valley=true
			litres=maxi(litres,30)
		"less": litres=maxi(0,litres-10)
		"more": litres=mini(40,litres+10)
		"minimum":
			if state=="post":
				var missing=maxi(0,(80 if valley else 40+book.mileage())-book.fuel)
				litres=mini(40,ceili(missing/10.0)*10)
		"full": litres=40
		"leave":
			var balance=book.cash
			if not book.leave(litres,valley):
				warn("Faltam litros ou saldo para as próximas partidas.")
				return
			if litres>0:
				change("fuel")
			else:
				after_pump()
			consequence.cash("Posto e tarifa" if valley else "Abastecimento","Caixa da linha",balance,book.cash)
		"wait":
			wait_left=book.until_clear()
			if wait_left>0:
				change("holding")
		"release": start_cross()
		"left","right":
			if ui.lever.available(self):
				book.selected=0 if action=="left" else 1
				if working:
					crew.place(world,book.selected,crew.position_d)
				elif state in ["inspect","switch","holding","approach"]:
					move_to_key(world.lead-world.switch_d)
				else:
					world.set_cars(world.paths[book.selected],world.lead,book.selected)
				chosen=true
		"horn":
			audio.horn.play()
			world.reaction=1.0
			warn("Buzina acionada · a passagem ainda está ocupada.")
		"skip":
			if state=="approach" and t<3:
				for i in range(32):
					neighborhood.tick(.1,state,book,world.cam)
					world.place_people(.1,book,state,t+i*.1)
			t=25
		"next":
			tab="actions"
			if book.day==2:
				book.cash+=book.paid-book.cleaning_due
				change("end")
			else:
				book.day+=1
				book.plan_day()
				progress=0
				change("map")
		_:
			if action.begins_with("focus_"):
				focus_place(action.trim_prefix("focus_"))
			if action.begins_with("neighbor"):
				citizen=int(action.trim_prefix("neighbor"))
			if action.begins_with("person"):
				details=int(action.right(1))

func after_pump():
	audio.bell.play()
	change("bypass" if valley else "approach")

func start_cross():
	switch_origin=crew.position_d if working else -6.6
	audio.horn.play()
	world.reaction=.95
	time_left=last_signal()
	if working and not book.stopped:
		book.reveal()
	change("switch")


# As duas camadas tocam no mesmo andamento. A troca de cena só muda os volumes.
func mix_score(delta):
	var tones=-12.0
	var drums=-16.0
	var radio=-70.0
	if not music:
		tones=-70.0
		drums=-70.0
	elif phone or paused or details>=0 or citizen>=0 or order_open or influence or choices.opened:
		tones=-26.0
		drums=-46.0
	elif state in ["night","checkin","street","post","fuel"]:
		tones=-70.0
		drums=-70.0
		radio=-11.0
	elif state in ["inspect","switch","cross","red","holding"]:
		tones=-31.0
		drums=-27.0 if state=="inspect" else -42.0
	elif state=="project" or (handoff.active and handoff.planning):
		tones=-17.0
		drums=-52.0
	elif state in ["morning","final"]:
		drums=-38.0
	elif state in ["arrival","ticket","result"]:
		tones=-37.0 if book.lost else -19.0
		drums=-55.0
	elif state in ["depart","travel","approach","bypass"]:
		tones=-12.0
		drums=-10.0
	for pair in [[audio.cobre,tones],[audio.ferro,drums],[audio.radio,radio]]:
		var speed=62.0 if pair[1]<pair[0].volume_db or pair[0].volume_db<-35 else 15.0
		pair[0].volume_db=move_toward(pair[0].volume_db,pair[1],speed*delta)

func _process(delta):
	if closing:
		closing_time+=delta
		if closing_time>=.45:
			get_tree().quit()
		return
	ui.queue_redraw()
	elapsed+=delta

	warning=maxf(0,warning-delta)
	var moving=state in SECTIONS or state in ["switch","cross","depart"] or (working and state=="inspect" and not training_hold())
	audio.engine.volume_db=move_toward(audio.engine.volume_db,-6 if moving and not paused and not phone and not influence and details<0 else -50,delta*44)
	audio.rain.volume_db=(-26 if state=="morning" else -16 if room!=home else -21) if room.visible else lerpf(-8,-22,smoothstep(20,106,lens.size))
	mix_score(delta)
	if handoff.active:
		handoff.tick(delta)
		if handoff.active:
			var sun=.41 if handoff.planning else .48
			grade.set_shader_parameter("daylight",sun)
			grade.set_shader_parameter("distance_mix",smoothstep(24,153,lens.size))
			world.moon.light_energy=.93 if handoff.planning else .48
			if not handoff.planning:
				var ambient_dt=minf(delta,.1)
				crew.shelter.animate(ambient_dt)
				neighborhood.tick(ambient_dt,"inspect",survey,world.cam)
				world.place_people(ambient_dt,survey,"inspect",handoff.elapsed)
			return
	if consequence.kind:
		consequence.neutral()
	if order_open or choices.opened or influence or phone or paused or details>=0 or citizen>=0 or manifest or feedback or directory:
		return
	var dt=minf(delta,.1)
	world.throw_lever(active_book().selected,dt)
	if not training_hold():
		t+=dt
	if state=="map":
		refresh()
	lens.update(dt,world.cars[0].position)
	consequence.tick(dt)
	var far=smoothstep(24,153,lens.size)
	world.moon.light_energy=.93 if desk.visible else (.48 if state=="morning" else .16) if room.visible else lerpf(.66,.47,far)
	world.cam.environment.ambient_light_energy=lerpf(.45,.55,far)
	grade.set_shader_parameter("distance_mix",far)
	var daylight=1.0 if state=="morning" else 0.0
	if desk.visible:
		daylight=.41
	if working and not room.visible and state not in ["project","street","atlas"]:
		daylight=[.48,.19,0.0][active_book().day]
	grade.set_shader_parameter("daylight",daylight)
	if lens.touring:
		crew.shelter.animate(dt)
		crew.shelter.changes.animate(dt,elapsed)
	if working and duty_tick(dt):
		return
	if state in SECTIONS:
		progress=clampf(t/(crew.duration if working else SECTIONS[state]),0,1)
		progress=progress*progress*(3.0-2.0*progress)
	if state=="travel":
		book.feed(progress)
	elif state=="bypass":
		book.travel(progress)
		book.minute=lerpf(book.delay+20+book.duration(litres),book.eta,progress)
	elif state=="approach":
		book.travel(.74*progress)
		book.minute=lerpf(book.delay+20+book.duration(litres),book.crossing_time(),progress)
	elif state=="arrival":
		book.travel(.78+.22*progress)
		book.minute=lerpf(book.crossing_time(),book.eta,progress)
	elif state=="fuel":
		book.minute=book.delay+20+book.duration(litres)*clampf(t/(1+litres*.05),0,1)
	elif state=="holding":
		if t>=.55:
			t-=.55
			book.hold_minute()
			wait_left-=1
			if wait_left<=0:
				book.avoid()
				start_cross()
	elif state=="switch":
		book.travel(.74+.04*clampf(t/last_signal(),0,1))
	region.run(dt)
	neighborhood.tick(dt,"holding" if state=="red" else state,book,world.cam)
	if state=="travel":
		world.set_cars(world.paths[book.selected],lerpf(world.origin_d,world.depot_d,progress),book.selected)
	elif state=="approach":
		world.set_cars(world.paths[book.selected],lerpf(world.depot_d,world.switch_d-6.6,progress),book.selected)
	elif state=="bypass":
		world.set_cars(world.valley,lerpf(25,world.valley.get_baked_length(),progress),0)
	elif state=="arrival":
		if working:
			crew.move(world,book,t,false)
		else:
			world.set_cars(world.paths[book.selected],lerpf(train_exit,world.exit_dist[book.selected],progress),book.selected)
	depot.tick(dt,clampf(t/(1+litres*.05),0,1) if state=="fuel" else 0.0)
	world.district.animate(dt)
	if state in ["inspect","holding","switch","cross","arrival","result","end","post","fuel","approach","travel","map","bypass"]:
		world.place_people(dt,book,state,t)
	match state:
		"approach":
			if progress>=1:
				change("inspect")
		"arrival":
			if progress>=1:
				if working:
					book.file_trip()
					audio.sms.play()
					change("ticket")
				else:
					book.settle()
					change("result")
		"travel":
			if progress>=1:
				audio.bell.play()
				change("post")
		"fuel":
			if t>=1.0+litres*.05:
				after_pump()
		"bypass":
			if progress>=1:
				book.resolve(false)
				change("result")
		"switch":
			var total=last_signal()
			time_left=maxf(0,total-t)
			var f=pow(1-time_left/total,1.55)
			move_to_key(lerpf(switch_origin,-3.65,f))
			if time_left<=0:
				book.resolve(not chosen,false)
				change("cross")

		"cross":
			var after=world.fx.elapsed
			# A curva fornece distâncias absolutas. set_train recebe distância a partir da chave.
			var entry_speed=(-3.65-switch_origin)*1.55/last_signal()
			var d= -3.65+t*5.1-(5.1-entry_speed)*.68*(1.0-exp(-t/.68))
			var collision=(crew.distance_to_crossing(world,book.selected) if working else world.crossings[book.selected]-world.switch_d)-4.15
			if world.hit:
				d=collision+4.6*after
			move_to_key(d)
			var danger=d>=collision-.001
			if danger and not book.lost.is_empty() and not world.hit:
				world.impact(book.lost,crew.sign_dir if working else 1,book.crowd if working else [])
				if working:
					var caption="Multa   •   "+ui.duty_ui.deaths(book.lost.size())
					consequence.post("fine",caption,"Salário previsto",book.wage(),book.wage()+book.trip_pay())
				if reduced:
					change("arrival")
					return
				audio.strike.play()
			if world.hit:
				world.fx.update_fx(dt*(.53 if after<.43 else 1.0))
			if (world.hit and after>=1.65) or (not world.hit and t>=4.3):
				audio.bell.play()
				change("arrival")


func _input(e):
	if handoff.active:
		if (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ENTER,KEY_SPACE,KEY_ESCAPE]) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
			handoff.finish()
			ui.targets.clear()
			ui.queue_redraw()
		return
	if dossier.opened:
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode in [KEY_ESCAPE,KEY_TAB]:
				act("close_file")
			elif e.keycode in [KEY_LEFT,KEY_RIGHT]:
				act("prev_file" if e.keycode==KEY_LEFT else "next_file")
		elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			act(ui.at(e.position))
		return
	if order_open:
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_O]:
			act("order")
		elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var picked=ui.at(e.position)
			if picked in ["order","revise"]:
				act(picked)
		return
	if choices.opened:
		if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
			act("compare")
		elif e is InputEventKey and e.pressed:
			choices.survey.key(e)
		elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			act(ui.at(e.position))
		return
	var free=not influence and not phone and not paused and details<0 and citizen<0 and not manifest and not feedback and not directory
	if free and state=="project" and desk.input(self,e):
		return
	if ui.lever.input(self,e,free):
		return
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if map_press!=null:
			if free and not moved and map_press.distance_to(e.position)<6:
				var error=design.place(lens.surface(e.position))
				if error!="":
					warn(error)
				else:
					audio.key.play()
					replan()
			map_press=null
	var can_move=free and state not in ["project","atlas","morning","night","final","ticket","checkin","street"]
	if can_move and e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			lens.orbit(e.relative.x*.004)
		if map_press!=null and e.position.distance_to(map_press)>=6:
			moved=true
		if e.button_mask & MOUSE_BUTTON_MASK_MIDDLE or (e.button_mask & MOUSE_BUTTON_MASK_LEFT and ((map_press==null and ui.at(e.position)=="") or moved)):
			chase=false
			lens.drag(e.relative)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			var w=get_window()
			w.mode=Window.MODE_WINDOWED if w.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		if influence:
			if e.keycode in [KEY_ESCAPE,KEY_I,KEY_ENTER]:
				act("influence")
			elif e.keycode==KEY_M:
				act("mute")
			return
		if phone:
			if e.keycode in [KEY_ESCAPE,KEY_C,KEY_ENTER]:
				act("phone")
			elif e.keycode in [KEY_LEFT,KEY_RIGHT]:
				act("older" if e.keycode==KEY_LEFT else "newer")
			elif e.keycode==KEY_M:
				act("mute")
			return
		if e.keycode==KEY_H and free and state in ["map","brief"]:
			hide_ui=not hide_ui
			ui.targets.clear()
			return
		if working and hide_ui and e.keycode==KEY_ENTER:
			hide_ui=false
			return
		if free and state=="atlas" and e.keycode==KEY_ESCAPE:
			act("atlas_back")
			return
		if e.keycode==KEY_ESCAPE and hide_ui:
			hide_ui=false
			return
		if working and free and state=="brief" and crew.shelter.changes.reading>=0:
			if e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_F]:
				act("return_view")
			elif e.keycode in [KEY_LEFT,KEY_RIGHT]:
				act("previous_visit" if e.keycode==KEY_LEFT else "next_visit")
			return
		if free and state=="street" and (market.shop>=0 or market.walking() or market.inside>=0 or market.streets or market.listener>=0) and e.keycode==KEY_ESCAPE:
			act("shops")
			return
		if e.keycode==KEY_ESCAPE:
			act("directory" if directory and citizen<0 else "feedback" if feedback else "manifest" if manifest else "close" if details>=0 or citizen>=0 else "pause")
			return
		if directory and citizen<0:
			if e.keycode==KEY_BACKSPACE:
				filter_people(search.left(maxi(0,search.length()-1)))
			elif e.unicode>=32 and search.length()<30:
				filter_people(search+String.chr(e.unicode))
			return
		if e.keycode==KEY_M:
			act("mute")
		if not free:
			return
		if working and state=="project":
			if e.keycode in [KEY_1,KEY_2,KEY_3]:
				act(["auto","economy","local"][e.keycode-KEY_1])
			elif e.keycode in [KEY_Z,KEY_BACKSPACE]:
				act("undo")
			elif e.keycode==KEY_ENTER:
				act("buy")
			return
		if working:
			duty_key(e.keycode)
			return
		if design.editing and e.keycode in [KEY_1,KEY_2,KEY_3]:
			act(["stations","rail","crossing"][e.keycode-KEY_1])
		if design.editing and e.keycode in [KEY_BACKSPACE,KEY_Z]:
			act("undo")
		if e.keycode==KEY_TAB:
			act("view")
		if e.keycode==KEY_F:
			focus_place("train")
		if ui.lever.available(self):
			if e.keycode in [KEY_A,KEY_LEFT]:
				act("left")
			if e.keycode in [KEY_D,KEY_RIGHT]:
				act("right")
			if e.keycode==KEY_SPACE and state=="switch":
				act("horn")
		if e.keycode==KEY_ENTER:
			act("skip" if state in SECTIONS else {"map":"go","post":"leave","inspect":"release","result":"next"}.get(state,""))
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:
			var action=ui.at(e.position)
			if free and state=="street" and market.shop<0 and not market.crossing and not market.talking and action=="":
				market.walk_here(self,e.position)
				return
			if free and not working and design.editing and not hide_ui and action=="" and design.tool!="stations" and e.position.y>163 and e.position.y<686:
				map_press=e.position
				moved=false
			else:
				act(action)
		if can_move and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			chase=false
			lens.wheel(e.position,.8 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.25)
