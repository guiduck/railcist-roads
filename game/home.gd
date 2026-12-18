extends "res://game/blocks.gd"
const Walker=preload("res://game/walker.gd")
var family=[]
var dinner=preload("res://game/blocks.gd").new()
var medicine=preload("res://game/blocks.gd").new()
var rent=preload("res://game/blocks.gd").new()
var clock=0.0
var morning=false
var sunlight
var dawn=preload("res://game/blocks.gd").new()
var resting=[false,false]
var bulb
var wood=["6a4333","764933","694332","85573c"]

func _ready():
	# Quarto 6, na pensão atrás da estação.
	box(0,-.37,0,8.64,.58,6.36,"221d25")
	for i in range(20):
		for j in range(3):
			box(-2.84+j*2.84,-.075,-2.97+i*.312,2.823,.14,.30,wood[(i*i+3*j+i/5)%4])
	for i in range(17):
		box(-4+i*.5,1.86,-3.16,.49,3.75,.18,"315157" if i%3 else "33565b")
		box(-4+i*.5,.54,-3.01,.48,1.1,.12,wood[i%4])
	for x in [-4.19,4.19]:
		for i in range(12):
			box(x,1.88,-2.78+i*.5,.2,3.75,.484,"354449" if i%2 else "394a50")
		box(x,3.82,0,.34,.2,6.38,"382323")
		box(x,1.86,3.05,.35,3.78,.33,"402528")
	for y in [.13,1.1,3.74]:
		box(0,y,-2.94,8.48,.145,.24,"402529")
	for x in [-4,-1.9,1.22,4]:
		box(x,1.84,-2.92,.18,3.8,.25,"45292a")
	# Vidraça e skyline de Nara.
	box(-.3,2.31,-2.91,2.68,2.15,.16,"171e31")
	box(-.3,2.29,-2.8,2.5,1.94,.06,"365278",2)
	add_child(dawn)
	for i in range(8):
		dawn.box(-.3,1.445+.24*i,-2.763,2.5,.241,.006,Color("ec945c").lerp(Color("77789c"),i/8.0),2)
	dawn.box(.36,2.714,-2.756,.36,.36,.005,"ffe6a9",2)
	dawn.finish()
	for i in range(11):
		var h=.32+.13*(i*i%5)
		box(-1.41+.22*i,1.35+h/2,-2.75,.23,h,.04,"1b2737",2)
		for j in range(2):
			if (i+j)%3:
				box(-1.42+.22*i,1.22+h-j*.15,-2.7,.066,.083,.02,"df9745",2)
	for i in range(20):
		box(-1.42+.119*i,2.14+(i*7%13)*.073,-2.694,.014,.12+.05*(i%4),.015,"6084a5",2)
	for x in [-1.58,-.3,.98]:
		box(x,2.29,-2.66,.09,2,.1,"322127")
	for y in [1.31,2.29,3.29]:
		box(-.3,y,-2.61,2.81,.1,.26,"472828")
	for x in [-1.55,1]:
		for j in range(5):
			box(x+(j-2)*.094,2.27,-2.49+(j%2)*.056,.12,2.25-.04*(j%3),.11,"9f4136" if j%2 else "773039")
	# Armário, chaleira, potes, fogão.
	box(-2.96,.49,-2.27,1.94,1,1.12,"25414b")
	for x in [-3.44,-2.48]:
		box(x,.53,-1.69,.85,.8,.07,"3f7168")
		box(x,.74,-1.61,.28,.06,.08,"efb457",1)
	box(-2.94,1.04,-2.23,2.06,.13,1.31,"aa7647")
	for y in [1.95,2.67]:
		box(-3,y,-2.58,1.86,.11,.53,"a96a42")
		for j in range(5):
			var h=.24+.075*(j%3)
			box(-3.68+j*.34,y+.07+h/2,-2.56,.235,h,.26,["c07537","fff2c7","556f5d"][j%3])
			box(-3.68+j*.34,y+.08+h,-2.56,.26,.065,.28,"583127")
	box(-3.34,1.19,-2.12,.62,.14,.63,"282230")
	box(-3.34,1.42,-2.12,.49,.32,.49,"c56537",1)
	box(-3.34,1.61,-2.12,.35,.08,.35,"403134")
	box(-3.63,1.52,-2.12,.2,.12,.12,"c56537",1)
	# Folhagem em degraus e um vaso de barro junto à janela.
	for i in range(3):
		box(-2.39,1.15+.094*i,-2.07,.27+i*.055,.09,.27+i*.055,["963e29","bb6239","f2a858"][i])
	for j in range(7):
		var angle=j*TAU/7.0
		for i in range(4):
			var radius=.065*i
			box(-2.39+radius*cos(angle),1.35+.086*i-.03*maxi(0,i-1)*(j%3),-2.07+radius*sin(angle),.118,.103,.103,["316b54","518347","98af55","b9c95f"][i])
	# Cama, coberta e tapete.
	box(2.86,.25,-.24,1.93,.43,3.8,"492627")
	box(2.86,.54,-.24,1.88,.22,3.76,"e2ceae")
	box(2.86,.72,-1.59,1.37,.17,.58,"fff0cf")
	for i in range(13):
		box(2.86,.71,-.81+.203*i,2,.24,.206,["c0593d","c0593d","e6b164","985042"][i%4])
	box(-.75,.018,1.04,4.17,.04,2.76,"813635")
	for i in range(17):
		for z in [-.18,2.26]:
			box(-2.66+.24*i,.044,z,.146,.022,.119,"deb06c",0,.785)
	# Franja e desenho geométrico do tapete da família.
	for side in [-1,1]:
		for j in range(20):
			box(-.75+side*2.11,.025,-.24+.134*j,.16,.03,.044,"c69667")
		for j in range(9):
			for width in [0,1]:
				box(-.75+side*1.87,.044,-.05+.275*j,.145-.068*width,.014+width*.004,.145-.068*width,"de9053" if not width else "753638",0,.785)
		for i in range(6):
			box(-.75+side*(.2+i*.19),.045,1.08,.24,.015,.24,["a94634","c76135","dc8945"][i%3],0,.785)
	for x in [-1.23,.18]:
		for z in [.67,1.66]:
			box(x,.46,z,.12,.9,.12,"553529")
	for i in range(6):
		box(-.51,.91,.58+i*.23,1.99,.14,.224,wood[i%4])
	for x in [-1.08,.08]:
		box(x,1.04,1.03,.46,.086,.45,"d8b88f")
		box(x,1.085,1.03,.36,.04,.36,"9e7459")
		dinner.box(x,1.14,1.03,.327,.1,.318,"ffecb2")
		dinner.box(x,1.21,1.03,.21,.05,.22,"ed7825")
		box(x,1.1,1.56,.184,.235,.19,"9db9ae")
		box(x,1.22,1.56,.138,.02,.14,"4d2e22")
	add_child(dinner)
	dinner.finish()
	box(-.48,3.76,.72,.038,1.15,.038,"2a1717")
	for i in range(4):
		box(-.48,3.25-i*.09,.72,.3+i*.2,.095,.3+i*.2,"d79834",1)
	box(-.48,2.88,.72,.42,.17,.42,"ffe292",2)
	# Rádio de pilha e retrato do T17 feito por Lia.
	box(2.68,1.54,-2.69,2.45,.13,.54,"71412a")
	box(2.31,1.94,-2.66,1.13,.68,.36,"45262a")
	box(2.31,1.94,-2.452,1,.57,.05,"995737")
	for i in range(8):
		box(1.94+i*.054,1.94,-2.412,.028,.43,.04,"211923")
	box(2.55,2.04,-2.415,.31,.117,.04,"f4ab49",2)
	box(2.6,2.04,-2.385,.026,.095,.03,"af3222")
	for x in [2.46,2.66]:
		box(x,1.83,-2.405,.095,.096,.061,"251d29")
	box(1.99,2.61,-2.66,.025,.682,.044,"aaa48b",1)
	box(3.45,2.73,-2.82,.92,.75,.06,"e3cb94")
	box(3.4,2.63,-2.76,.56,.14,.018,"a3252a")
	box(3.62,2.74,-2.76,.13,.16,.018,"a3252a")
	for i in range(3):
		box(3.18+.21*i,2.54,-2.75,.089,.087,.02,"2d2933")
	box(3.49,3.06,-2.74,.15,.11,.035,"b19464")
	# Remédio na mesa e comprovante do aluguel sob o desenho.
	add_child(medicine)
	medicine.box(-.48,1.14,1.23,.16,.32,.16,"773418",1)
	medicine.box(-.48,1.14,1.23,.168,.146,.168,"eadcc8")
	medicine.box(-.48,1.326,1.23,.12,.086,.12,"f3e9b1")
	medicine.box(-.48,1.14,1.321,.086,.033,.02,"a82b2b")
	medicine.box(-.48,1.14,1.321,.03,.09,.02,"a82b2b")
	medicine.finish()
	add_child(rent)
	rent.box(3.43,1.86,-2.73,.53,.49,.18,"eee1ae")
	for j in range(3):
		rent.box(3.41,2.01-j*.065,-2.63,.344,.016,.02,"4c3942")
	rent.box(3.55,1.747,-2.62,.111,.11,.021,"b33927")
	rent.finish()
	# Pequeno tapete tecido e trem de brinquedo.
	for i in range(11):
		for j in [0,1]:
			box(-2.39+.346*i, .051,.055+1.94*j,.203,.011,.062,"ca7950")
	for i in range(2):
		var px=1.76+i*.64
		box(px,.129,2.17,.575,.17,.255,"a32829" if i==0 else "254333")
		for s in [-1,1]:
			box(px+s*.184,.082,2.312,.128,.126,.065,"28202b")
	box(1.94,.299,2.17,.205,.21,.25,"ae3525")
	box(1.94,.426,2.17,.266,.046,.31,"261a1e")
	box(1.59,.277,2.17,.081,.147,.081,"342525")
	# Livros, caderno de escala e lápis. As contas continuam aparecendo na estante.
	for i in range(4):
		box(-3.58,.064+i*.092,.43,.56,.089,.409,["b75b36","39726e","925537","bc9f74"][i],0,.13*i)
		box(-3.58,.064+i*.092,.447,.535,.057,.421,"d8bc88",0,.13*i)
	box(-3.58,.461,.43,.039,.05,.42,"ba4632",0,.72)
	for j in range(3):
		var px=1.39+j*.115
		box(px,1.814,-2.63,.105,.39+.042*j,.23,["9b3c2c","498c8a","db8a49"][j])
		box(px,1.88,-2.501,.09,.039,.018,"f6be67")
	bulb=lamp(-.48,2.59,.72,"ffc070",1.4,6.4)
	sunlight=lamp(-.33,2.38,-2.21,"78acff",1.1,4)
	finish()
	for i in range(2):
		var person=Walker.new()
		add_child(person)
		person.build(i,0,false,"none",5 if i==0 else 1)
		if i==1:
			for side in [-1,1]:
				person.head.box(.255*side,.344,-.064,.145,.167,.202,"362323")
				person.head.box(.268*side,.437,-.054,.14,.072,.138,"ef8b38")
			person.head.finish()
		person.position=[Vector3(-1.92,.06,.63),Vector3(.88,.06,.83)][i]
		person.start_angle=.92 if i==0 else -.82
		if i==1:
			person.scale=Vector3.ONE*.69
		family.append(person)

func set_bills(choices):
	rent.visible=choices[0]
	dinner.visible=choices[1]
	medicine.visible=choices[2] or choices[3]

func set_morning(value):
	dawn.visible=value
	morning=value
	sunlight.light_color=Color("ffe2a1" if value else "78acff")
	sunlight.light_energy=2.75 if value else 1.1

func set_health(condition):
	for i in range(2):
		var actor=family[i]
		resting[i]=condition[1-i]>0
		actor.start_angle=(.92 if i==0 else -.82) if not resting[i] else 0.0
		actor.rotation=Vector3.ZERO
		if resting[i]:
			actor.position=Vector3(2.86+(.39 if i else -.38),.94,-1.5+1.45*actor.scale.y)
		else:
			actor.position=[Vector3(-1.92,.06,.63),Vector3(.88,.06,.83)][i]

func animate(dt):
	clock+=dt
	bulb.light_energy=.5 if morning else 1.38+.08*sin(clock*3)
	for i in range(2):
		var p=family[i]
		p.pose(dt,clock,0,p.start_angle,0)
		if resting[i]:
			p.rotation=Vector3(-1.48,0,0)
