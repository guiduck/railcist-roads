extends "res://game/scenery.gd"
var hoses
var worker
var pump
var pointer
const A=.7157
func pos(x,z):
	return Vector3(x,0,z).rotated(Vector3.UP,A)+Vector3(-1.34,0,2.5)

func _ready():
	rng.seed=178
	floor_tile(pos(0,16),44,38,A)
	floor_tile(pos(0,-9)+Vector3.DOWN*.39,44,14,A,true)
	floor_tile(pos(0,-26),44,22,A)
	var b=lot(pos(0,0),A)
	for i in range(-48,49):
		var x=i*.46
		b.box(x,-.27,-2.73,.455,.82,.5,"544745")
		b.box(x,-.23,-15.37,.455,.81,.51,"6b5d52")
		b.box(x,.056,1.66,.454,.17,.4,"796863")
	for x in range(-21,20,4):
		b.box(x,.56,-2.69,.125,1.12,.14,BLACK)
		b.box(x+2,.88,-2.69,4,.06,.07,BLACK)
	for j in range(7):
		var x=-17+5.65*j
		house(pos(x,-19),A,2+j%3)
		if j%2:
			palm(b,x,-15.55,1.2)
		for i in range(8):
			var p=pos(x+rng.randf_range(-1.8,1.8),rng.randf_range(-15,-11))
			glow(p-Vector3.UP*.34,rng.randf_range(.17,.55),rng.randf_range(.5,2.9),"ffa532aa",true)
	# Depósito cilíndrico feito em seções de aço.
	for j in range(17):
		var angle=j*PI/17
		b.box(9,1.79,2.68,4.9,1.86,1.86,"594942",1)
		var z=2.68+.99*sin(angle)
		var y=1.79+.99*cos(angle)
		for s in [-1,1]:
			b.box(9,y,2.68+(z-2.68)*s,4.97,.18,.18,pick(["745343","65483d","856856"]),1)
			for x in [6.7,7.85,10.3,11.29]:
				b.box(x,y,2.68+(z-2.68)*s,.092,.265,.258,"423d3e",1)
	for x in [7.44,10.49]:
		b.box(x,.52,2.68,.46,.9,1.36,"685f55")
	for x in [8.63,9.23]:
		b.box(x,1.6,3.82,.065,3.13,.065,"cc8f36",1)
	for j in range(10):
		b.box(8.93,.18+j*.316,3.82,.61,.047,.048,"d4a455",1)
	for s in [-1,1]:
		b.box(4,.74+s*.66,3,.76,.11,.82,"7b2421",1)
	b.box(4,.76,3,.66,1.26,.73,"e3c9a0",1)
	b.box(4,1.02,3.38,.51,.36,.042,"3c3531")
	b.box(4,1.02,3.415,.43,.28,.027,"ffecaf",2)
	b.box(4,1.61,3,.12,.31,.12,"763536",1)
	b.box(4,1.82,3,.44,.44,.32,"ffcb70",2)
	b.box(4.84,1.56,3.26,.086,3.21,.084,BLACK)
	b.box(4.41,3.13,3.26,1.01,.096,.092,BLACK)
	b.box(4,3.04,3.26,.6,.13,.6,BLACK)
	b.box(4,2.94,3.26,.37,.12,.37,GLOW,2)
	b.lamp(4,2.6,3.37,"ffbd68",4,6)
	lamps.append(to_global(pos(4,3.26)+Vector3.UP*2.91))
	b.lamp(3,3,-2,"9fc5fb",1.26,7)
	pump=pos(4,3)
	pointer=lot(pos(4,3.442)+Vector3.UP*.984,A)
	pointer.box(0,.062,0,.036,.155,.024,"8e1215")
	pointer.finish()
	worker=preload("res://game/walker.gd").new()
	add_child(worker)
	worker.build(1,0,true)
	worker.parcel.hide()
	worker.position=pos(2.7,2.57)
	worker.start_angle=-1.64
	hoses=lot(pos(0,0),A)
	cable(hoses,Vector3(-.86,.81,1),Vector3(2.64,.94,2.55),.72,.092,"231b25")
	cable(hoses,Vector3(2.64,.94,2.55),Vector3(3.7,1.22,3),.36,.085,"231b25")
	hoses.finish()
	b.finish()
	var pole=lot(pos(14,1.9))
	pole.box(0,1.58,0,.15,3.16,.15,BLACK,1)
	pole.box(0,3,0,.48,.74,.33,BLACK)
	pole.box(0,3,.19,.27,.26,.15,"ff4425",2)
	pole.lamp(0,3,.42,"ff3121",2.6,2.4)
	pole.finish()
	glow(pos(14,1.9),1.1,5.4,"ff3315c5",true)
	var pots=lot(Vector3(4,0,9),-.7)
	for i in range(4):
		for j in range(6):
			pots.box(i*.79,j*.19+.1,0,.75,.198,.7,BLACK if j%3==0 else "853621",1)
		leaves(pots,Vector3(i*.79,1.26,0),.62)
	pots.finish()
	glow(pos(3.5,4.6)+Vector3.UP*.03,2.81,6.7,"ff962f98",true)
	glow(pos(1,2)+Vector3.UP*.03,4.2,3,"ffaf3c92",true)
	glow(pos(3,7)+Vector3.UP*.03,2.5,6.3,"ff9b33a6",true)
	for i in range(15):
		glow(pos(4.1+rng.randfn(0,.57),4.1+rng.randf_range(0,2.43))+Vector3.UP*.036,rng.randf_range(.1,.39),1.3,"ffd26cbb",true)
	office()
	wire_run([pos(-17,-16),pos(-7,-16),pos(2,-16),pos(11,-16)])
	wire_run([pos(6,6),pos(13,5),pos(19,5)])


func office():
	var b=lot(Vector3(10.8,0,4.5),-.53)
	b.box(0,.21,0,7.53,.42,4.9,"4c4c54")
	b.box(0,1.93,0,7,3.2,4.11,"946444")
	for s in [-1,1]:
		for j in range(12):
			b.box(3.53*s,1.4,-1.71+j*.31,.08,1.96,.26,pick(["774f3e","8d5d3d","624639"]))
		b.box(s*3.48,1.95,2.12,.29,3.3,.21,BROWN)
		b.box(s*3.52,2.22,.14,.11,1.45,2.92,BULB,2)
		for j in range(7):
			b.box(s*3.6,2.24,-1.32+j*.49,.09,1.66,.075,BROWN)
		b.box(s*1.63,2,2.14,2.79,1.87,.24,BULB,2)
		for j in range(6):
			b.box(s*1.63-1.4+j*.56,2,2.3,.083,2,.09,BROWN)
		b.box(s*1.62,2.57,2.28,2.76,.08,.08,BROWN)
		b.box(s*1.62,1.18,2.39,2.86,.12,.54,"623a28")
		b.box(s*2.84,1.87,3.19,.12,3.21,.12,BROWN)
		b.lamp(s*1.62,2.24,2.96,"ffac42",2.7,4.7)
	for j in range(34):
		var x=-3.85+j*.232
		var tint=pick(["723325","723d2e","513b38","594044","644841"])
		for i in range(9):
			b.box(x,4.2-.12*i,-2.35+i*.71,.241,.129,.78,tint,1)
			b.box(x+.106,4.28-.12*i,-2.35+i*.71,.036,.055,.78,"503132",1)
	for i in range(3):
		b.box(.27,.14+i*.14,3.35-i*.28,1.74,.15,.33,"544233")
	for i in [0,1]:
		b.box(-2.12+i*.53,1.37,2.52,.21,.25,.21,"fff5c3")
	b.box(0,2.05,2.61,.84,.87,.15,"ead3a1")
	b.finish()
	var label=Label3D.new()
	label.text="17"
	label.pixel_size=.011
	label.font_size=52
	label.outline_size=0
	label.modulate=Color("172335")
	b.add_child(label)
	label.position=Vector3(0,2.05,2.71)
	kiosk(Vector3(14.3,0,10.1),-.58,"642927")
	house(Vector3(16,0,15),-.66,1)
	house(Vector3(11,0,18),-.66,1)

func tick(dt,pct):
	animate(dt)
	worker.pose(dt,frames,.5,-1.45,0)
	pointer.rotation.z=lerpf(.85,-.85,pct)
