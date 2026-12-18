extends "res://game/blocks.gd"
const Blocks=preload("res://game/blocks.gd")
const R=.144
const HANDLE=Vector3(.257,.934,.491)
var wheels=[]

func build(index,skin):
	var fabric=Color(["19868f","b4483c","8650a3","2b607f"][index%4])
	var gold="eeb76d"
	var frame="404354"
	for side in [-1,1]:
		var x=.306*side
		for z in [.782,1.356]:
			var wheel=Blocks.new()
			add_child(wheel)
			wheel.position=Vector3(x,R,z)
			for j in range(12):
				var a=TAU*j/12
				wheel.box(0,.122*cos(a),.122*sin(a),.084,.053,.053,"202032")
				wheel.box(.043*side,.093*cos(a),.093*sin(a),.014,.04,.04,"d2c8b2")
			wheel.box(.046*side,0,0,.047,.123,.119,frame)
			wheel.box(.072*side,0,0,.016,.077,.077,gold)
			wheel.box(.082*side,.059,0,.018,.043,.022,"fff8d1")
			wheel.finish()
			wheels.append(wheel)
		for j in range(12):
			var a=j/11.0
			box(x*.87,.169+.426*a,.765+.585*a,.059,.065,.073,frame)
			box(x*.87,.169+.426*a,1.35-.585*a,.052,.063,.074,gold)
			box(x*.84,.484+.45*a,.949-.452*a,.046,.056,.054,"ded8bf",1)
		box(x,.366,1.056,.074,.091,.092,gold)
		box(x,.59,1.05,.057,.118,.77,fabric.darkened(.36))
		box(x,.727,1.07,.049,.038,.86,gold)
	box(0,HANDLE.y,HANDLE.z,.61,.063,.068,"492e31")
	box(0,.338,1.062,.46,.1,.512,"623d38")
	for j in range(6):
		box(0,.5+.043*j,1.055,.491+j*.021,.045,.69+j*.039,fabric.lightened(.025*j))
	box(0,.752,1.04,.589,.041,.871,"fff0d6")
	# Cobertor, rosto com touca e capota de tecido em degraus.
	box(0,.785,1.005,.48,.123,.548,"f7dda1")
	for j in range(4):
		box(0,.85,.81+j*.102,.466,.022,.033,"eba361")
	box(0,.849,1.272,.291,.214,.235,skin)
	box(0,.956,1.336,.32,.112,.158,"f1ede0")
	for s in [-1,1]:
		box(.065*s,.897,1.149,.048,.019,.012,"462e26")
		box(.151*s,.912,1.282,.039,.119,.172,"fff6e5")
	for j in range(9):
		var h=.79+sin(j*.191)*.444
		var z=1.516-(1-cos(j*.191))*.438
		box(0,h,z,.592,.096,.092,fabric.lightened(.09 if j%3 else .19))
		for side in [-1,1]:
			box(.287*side,(h+.741)*.5,z,.06,h-.68,.091,fabric.darkened(.1))
			box(.324*side,h,z,.023,.086,.094,gold)
	box(0,1.212,1.046,.653,.08,.135,"ffedbe")
	finish()

func roll(distance):
	for wheel in wheels:
		wheel.rotation.x=wrapf(distance/R,0,TAU)
