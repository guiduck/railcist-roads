extends SceneTree

# Roteiro pela interface pública. Sem alterar o livro, o relógio ou a câmera.
var g
var compare=OS.get_cmdline_user_args().has("--comparar")
func _initialize():
	g=load("res://game/main.tscn").instantiate()
	root.add_child.call_deferred(g)
	run.call_deferred()

func wait_for(place):
	for i in range(1500):
		if g.state==place:
			return
		await process_frame
	push_error("Esperava %s e vi %s"%[place,g.state])
	quit(1)

func snap(tag):
	await process_frame
	await RenderingServer.frame_post_draw
	var screen=root.get_texture().get_image()
	screen.save_png("res://build/"+("novo_" if compare else "turno_")+tag+".png")
	print("%.1f s  "%(Time.get_ticks_msec()/1000.0),tag,"  ",g.state)

func play(input):
	if input is float:
		await create_timer(input).timeout
	elif input is Vector2:
		for down in [true,false]:
			var mouse=InputEventMouseButton.new()
			mouse.button_index=MOUSE_BUTTON_LEFT
			mouse.pressed=down
			mouse.position=input
			root.push_input(mouse,true)
			await process_frame
	elif input is int:
		for down in [true,false]:
			var key=InputEventKey.new()
			key.keycode=input
			key.pressed=down
			root.push_input(key,true)
			await process_frame
	elif input.begins_with("@"):
		await wait_for(input.substr(1))
	else:
		await snap(input)

func run():
	await process_frame
	assert(not g.persistent)
	var steps=[0.5,"manha",Vector2(245,782),0.8,"projeto",KEY_2,0.55,"sugestao",
		Vector2(1086,48),0.4,"sinal",Vector2(1400,774),1.6,"via",KEY_D,0.5,"alternativa",KEY_A,KEY_ENTER,
		1.5,"viagem","@inspect",1.0,"guarda",KEY_G,0.8,"liberada",KEY_ENTER,"@ticket",0.4,"cedro",
		KEY_ENTER,0.7,"parada",5.6,KEY_ENTER,1.0,KEY_ENTER,"@inspect",1.2,"espera",KEY_ENTER,
		"@switch",0.5,"sirene",KEY_A if compare else KEY_SPACE,"@ticket",0.4,"porto",KEY_ENTER,
		1.1,"avisos",5.3,KEY_ENTER,0.7,KEY_ENTER,"@inspect"]
	if compare:
		steps.append_array([KEY_D,0.55,"radio",2.34,"livre"])
	else:
		steps.append(0.7)
	steps.append_array([KEY_ENTER,"@switch",0.4,KEY_SPACE,"@ticket",0.35,"nara",4.65,KEY_ENTER,"@street",1.0,"lojas",KEY_1,1.1,"cantina",KEY_S,0.5,Vector2(299,802),KEY_ESCAPE,KEY_ENTER,"@night",0.5,"contas"])
	for step in steps:
		await play(step)
	assert(g.book.slips.size()==3 and g.book.dead(g.book.slips).is_empty())
	if compare:
		assert(g.book.slips[1].pay==16 and g.book.slips[2].brigade)
	print("Salário do turno: ",g.book.wage())
	g.shutdown()
