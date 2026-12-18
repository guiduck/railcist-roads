extends RefCounted

# Um aviso por fato consumado. Os valores vêm da simulação e nunca a alteram.
const DURATION=2.6
const SHAKE_TIME=.34
const COLORS={"fine":Color("ff8062"),"brake":Color("ffc064"),"earn":Color("75e1bf"),"expense":Color("ffcb81"),"refund":Color("99dfff")}
var shake=true
var kind=""
var age=0.0
var power=0.0
var reason=""
var account=""
var before=0
var after=0
var chime=AudioStreamPlayer.new()
var sounds={}
var camera:Camera3D
var film:ShaderMaterial

func setup(g):
	camera=g.world.cam
	film=g.grade
	g.add_child(chime)
	for key in ["fine","brake","earn"]:
		sounds[key]=notes({"fine":[294,147],"brake":[392,294],"earn":[523,784]}[key])

# Dois toques de metal, descendentes na perda e ascendentes na passagem segura.
func notes(pitch):
	var sound=AudioStreamWAV.new()
	sound.format=AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate=22050
	var data=PackedByteArray()
	data.resize(22050)
	for i in range(11025):
		var t=i/22050.0
		var sample=0.0
		for j in range(2):
			var time=t-.114*j
			if time<0:
				continue
			var wave=TAU*time*pitch[j]
			sample+=(sin(wave)+.27*sin(wave*2.01)+.13*sin(wave*4.34))*minf(1,time*220)*exp(-time*12)
		data.encode_s16(i*2,int(4700*sample*(1-smoothstep(.45,.5,t))))
	sound.data=data
	return sound

func neutral():
	camera.h_offset=0
	camera.v_offset=0
	film.set_shader_parameter("consequence",Color.TRANSPARENT)

func clear():
	if kind:
		neutral()
		kind=""
		power=0

func post(event,caption,source,old,new_value):
	if old==new_value:
		return
	reason=caption
	kind=event
	account=source
	before=old
	after=new_value
	age=0.0
	power=0.0
	match kind:
		"fine": power=minf(8.0,4.5+absf(after-before)*.09)
		"brake": power=3.6
		"expense": power=1.6
	if sounds.has(kind):
		chime.stream=sounds[kind]
		chime.play()

func cash(caption,source,old,new_value):
	post("expense" if new_value<old else "refund",caption,source,old,new_value)

func tick(dt):
	if not kind:
		return
	age+=dt
	if age>=DURATION:
		clear()
		return
	# Deslocamento em pixels lógicos. Não altera o alvo, zoom ou órbita da câmera.
	var f=clampf(age/SHAKE_TIME,0.0,1.0)
	if shake and power>0 and f<1:
		var kick=power*(1.0-f)*(1.0-f)*camera.size/900.0
		camera.h_offset=kick*sin(phase(f,3.2))
		camera.v_offset=kick*.68*cos(phase(f,4.4))
	else:
		camera.h_offset=0
		camera.v_offset=0
	var tint=COLORS[kind]
	var strength=.36 if kind=="fine" else .17 if kind=="brake" else .105
	tint.a=strength*(1.0-smoothstep(.04,.63,age))
	film.set_shader_parameter("consequence",tint)

func phase(f,cycles):
	return (f*cycles+.21*f*f)*TAU

func money(value):
	return ("−$ " if value<0 else "$ ")+str(absi(value))

func draw(u):
	if not kind:
		return
	var g=u.game
	if g.paused or g.phone or g.influence or g.order_open or g.details>=0 or g.citizen>=0 or g.choices.opened or g.directory or g.feedback or g.manifest:
		return
	var x=507
	var y=603
	if g.state=="arrival":
		x=42
		y=154
	elif kind in ["fine","brake"]:
		y=750
	elif g.state in ["morning","final"]:
		x=803
		y=290 if g.state=="final" else 112
	elif g.state=="brief":
		y=615
	elif g.state=="map" or g.state=="cleanup":
		x=392 if g.state=="map" else 507
		y=553
	var amount=after-before
	var tone=COLORS[kind]
	var fade=1.0-smoothstep(DURATION-.35,DURATION,age)
	var rise=(1.0-smoothstep(0,.16,age))*13.0
	u.draw_set_transform(Vector2(x,y+rise),0,Vector2.ONE)
	# Desenho direto evita guardar um StyleBox diferente por quadro da animação.
	var bg=Color("301a1c") if kind=="fine" else Color("0a1b20")
	u.draw_rect(Rect2(0,0,586,94),Color(bg,.97*fade))
	u.draw_rect(Rect2(0,0,586,94),Color(tone,.67*fade),false,1.5)
	u.draw_rect(Rect2(0,0,6,94),Color(tone,fade))
	u.symbol("warning" if kind=="fine" else "halt" if kind=="brake" else "check" if amount>0 else "order",37,46,28,Color(tone,fade))
	u.txt(65,37,reason,19,Color(tone,fade))
	u.txt(65,69,account+"    "+money(before)+"  →  "+money(after),18,Color(u.BONE,fade))
	u.line(405,17,405,77,Color(tone,.48*fade))
	var pop=1.0-smoothstep(.04,.32,age)
	u.center(495,58,("− " if amount<0 else "+ ")+"$ "+str(absi(amount)),30+roundi(6*pop),Color(tone,fade))
	u.line(7,93,7+578*(1.0-age/DURATION),93,Color(tone,.74*fade),2)
	u.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
