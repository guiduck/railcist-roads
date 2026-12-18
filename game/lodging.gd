extends "res://game/blocks.gd"
# Cenários na mesma escala do quarto da família. A janela tem planos de relevo próprios.
const Blocks=preload("res://game/blocks.gd")
var motel=false
var time=0.0
var morning=false
var light
var bedside
var guest
var arrival_time=4.0
var boat
var drops=[]
var sunrise=Blocks.new()

func _init(is_motel=false):
	motel=is_motel

func _ready():
	var trim="693036" if motel else "472826"
	var wall="843c49" if motel else "25545e"
	var stripe="b04b54" if motel else "226278"
	var wx=1.35 if motel else -1.35
	var bx= -2.27 if motel else 2.27
	box(0,-.32,0,8.76,.55,6.5,"181820")
	for j in range(22):
		for k in range(4):
			box(-3.21+k*2.14,-.07,-3.04+j*.29,2.13,.13,.28,["613a39","6a413a","704438"][(j*3+k*j)%3] if motel else ["685039","72563d","604739"][(j+k)%3])
	for i in range(22):
		var x=-4.02+i*.384
		box(x,1.97,-3.13,.38,4,.19,wall)
		box(x,.51,-2.98,.35,1,.2,trim)
		if motel:
			for y in range(7):
				box(x,1.28+y*.4,-3,.068,.16,.04,"a65e57")
		else:
			box(x,2.48,-3.01,.025,2.9,.04,"38666c")
	for x in [-4.22,4.22]:
		box(x,1.97,0,.19,4,6.42,wall)
		for z in [-3.0,3.12]:
			box(x,2,z,.26,4.1,.24,trim)
		box(x,3.96,0,.33,.2,6.56,trim)
	for y in [.18,1.03,3.84,4]:
		box(0,y,-2.92,8.43,.12,.24,trim)
	# Janela, persianas e chuva.
	box(wx,2.4,-2.83,4.38,2.73,.21,"18182b")
	box(wx,2.4,-2.69,4.11,2.43,.09,"341f47" if motel else "15365c",2)
	add_child(sunrise)
	sunrise.box(wx,2.4,-2.63,4.1,2.43,.02,"b97f71",2)
	sunrise.box(wx+.87,2.95,-2.6,.43,.43,.02,"ffe3a0",2)
	sunrise.finish()
	if motel:
		for j in range(32):
			var h=.54+.16*abs(8-j%16)
			box(wx-1.98+j*.128,1.2+h*.5,-2.56,.13,h,.05,"252439",2)
		# Letreiro de beira de estrada em pequenos tubos de néon.
		var glyphs=["1000111011101011000110001","0111010001100011000101110","1111100100001000010000100","1111110000111101000011111","1000010000100001000011111"]
		box(wx,2.63,-2.48,3.55,.86,.07,"201229",2)
		for j in range(5):
			for k in range(25):
				if glyphs[j][k]=="1":
					box(wx-1.64+j*.696+(k%5)*.112,2.92-int(k/5.0)*.134,-2.4,.104,.116,.05,"ff4878",2)
		for j in range(6):
			box(wx-1.52+j*.598,1.59,-2.48,.34,.066,.055,"feb049",2)
	else:
		box(wx,1.53,-2.55,4.11,.74,.045,"15607c",2)
		for j in range(17):
			var h=.31+(j*7%11)*.084
			var x=wx-1.92+j*.24
			box(x,1.91+h*.5,-2.54,.243,h,.05,"162336",2)
			for k in range(3):
				if (k+j)%3:
					box(x,1.98+h-k*.137-.18,-2.485,.074,.068,.04,"ffc76a",2)
					box(x,1.81-k*.18,-2.47,.116+.043*k,.034,.045,"4391a2" if j%2 else "cf9756",2)
		for k in range(2):
			box(wx+1.05+.36*k,2.67,-2.465,.09,1.66,.04,"0f2032",2)
		box(wx+1.12,3.44,-2.47,1.57,.083,.05,"0f2032",2)
		boat=Blocks.new()
		add_child(boat)
		boat.box(0,1.47,-2.39,.89,.15,.08,"0e2434",2)
		boat.box(.05,1.6,-2.39,.54,.15,.08,"ffb84f",2)
		boat.box(.1,1.735,-2.39,.72,.092,.08,"271d29",2)
		boat.finish()
	for j in range(24):
		var rain=Blocks.new()
		add_child(rain)
		rain.box(wx-1.94+(j*13%24)*.166,0,-2.29,.012,.075+(j%5)*.026,.012,"78a0b6" if not motel else "a36a93",2)
		rain.finish()
		drops.append(rain)
	for s in [-1,1]:
		box(wx+s*2,2.39,-2.21,.096,2.62,.12,trim)
		for j in range(6):
			box(wx+s*(2.03+j*.083),2.1,-2.06+j%2*.083,.115,3.34+.028*j,.18,["692238","872a48"][j%2] if motel else ["a87949","d59963"][j%2])
	for j in range(4):
		box(wx,3.64-j*.102,-2.16,4.42,.065,.18,trim)
	if not motel:
		box(wx,2.38,-2.17,.077,2.61,.122,trim)
	box(wx,1.12,-2.15,4.53,.11,.53,trim)
	# Cabeceira estofada, lençóis e passadeira.
	box(bx,1.05,-2.23,2.84,1.97,.23,trim)
	for i in range(7):
		box(bx+(i-3)*.38,1.46,-2.06,.364,1.01,.14,stripe)
		box(bx+(i-3)*.38,1.51,-1.976,.055,.055,.045,"e8bc65")
	box(bx,.34,.13,2.69,.51,4.15,trim)
	box(bx,.67,.13,2.62,.23,4.08,"eae0be")
	for k in [-1,1]:
		box(bx+k*.618,.906,-1.48,1.13,.245,.71,"ffebc1")
	for j in range(16):
		box(bx,.829,-.88+.196*j,2.71,.16,.197,stripe if j not in [0,1,11,13] else "f1c482")
	for s in [-1,1]:
		box(bx+s*1.322,.597,.586,.09,.56,3.12,stripe)
	for j in range(9):
		box(bx+(j-4)*.277, .927,1.47,.131,.04,.131,"ffcc7a",0,.785)
	# Mala com tiras de couro.
	box(bx+.19,1.106,.52,1.277,.342,.815,"512e25")
	for k in [-1,1]:
		box(bx+.19+.374*k,1.113,.52,.095,.371,.837,"bb7541")
		box(bx+.19+.374*k,1.12,.95,.122,.118,.042,"fcc763",1)
	box(bx+.19,1.11,1.007,.304,.077,.117,"201922")
	box(bx+.046,1.293,.603,.295,.028,.191,"f5cd80",0,.176)
	# Mesa, rádio-relógio, caneca e papel timbrado.
	var dx=wx+.36
	for x in [dx-1.17,dx+1.17]:
		for z in [-1.85,-.82]:
			box(x,.50,z,.117,1,.12,trim)
	box(dx,1,-1.3,2.69,.145,1.44,"8f5537")
	box(dx+.59,1.11,-1.02,.61,.044,.64,"f9e6c2",0,.12)
	for j in range(4):
		box(dx+.54,1.145,-1.19+.083*j,.37,.012,.024,"735142")
	box(dx-.41,1.21,-1.02,.249,.30,.244,"f5de9b")
	box(dx-.41,1.367,-1.02,.196,.022,.183,"461e14")
	box(dx+.68,1.268,-1.72,.82,.39,.386,"231821")
	for j in range(9):
		box(dx+.37+.07*j,1.267,-1.515,.032,.135,.02,"ff5734" if j%3 else "b5232a",2)
	box(dx-.94,1.141,-1.64,.42,.12,.42,trim)
	box(dx-.94,1.58,-1.64,.066,.95,.066,"dca24f",1)
	for j in range(5):
		box(dx-.94,2.284-.096*j,-1.64,.45+j*.082,.102,.45+j*.082,"ffb453" if j<4 else "ffda86",2)
	bedside=lamp(dx-.94,1.739,-1.53,"ffac54",1.71,5.3)
	light=lamp(wx,2.41,-.74,"ff3964" if motel else "42baff",1.38,6)
	box(wx,.019,1.12,3.51,.028,2.15,stripe)
	for j in range(14):
		for z in [.241,2.001]:
			box(wx-1.558+j*.24,.045,z,.144,.021,.132,"e1a65f",0,.79)
	finish()
	guest=preload("res://game/walker.gd").new()
	add_child(guest)
	guest.build(0,0,false,"none",9,35)
	var handset=Blocks.new()
	guest.arms[1].add_child(handset)
	handset.box(0,.025,0,.135,.284,.067,"162631")
	handset.box(0,.079,-.038,.105,.097,.019,"c1ed88",2)
	handset.box(.041,.19,0,.027,.107,.029,"2d3031")
	for j in range(3):
		handset.box(0,-.01-.026*j,-.038,.095,.015,.022,"a9aaaa")
	handset.position=Vector3(0,-.37,.329)
	handset.rotation.x=.66
	handset.finish()
	guest.position=Vector3(wx,.058,1.06)
	guest.start_angle=-.59 if motel else .63

func set_morning(value):
	morning=value
	if value:
		arrival_time=4
	sunrise.visible=value
	light.light_color=Color("ffd495" if value else "ff3964" if motel else "42baff")
	bedside.light_energy=.43 if value else 1.71

func enter():
	arrival_time=0
	guest.initialized=false
	guest.rotation.y=-PI
	guest.position.z=2.72

func animate(dt):
	time+=dt
	arrival_time+=dt
	guest.position.z=lerpf(2.72,1.06,smoothstep(.12,1.81,arrival_time))
	guest.pose(dt,time,guest.position.z,PI,0)
	guest.head.rotation.x+=.17*smoothstep(2.08,2.65,arrival_time)
	guest.arms[1].rotation.x-=.69*smoothstep(2.12,2.87,arrival_time)
	light.light_energy=1.78 if morning else 1.26+.16*sin(time*4.1)
	if not motel:
		boat.position.x=-1.35+1.48*sin(.33*time)
	for i in range(drops.size()):
		drops[i].position.y=1.29+fposmod(i*.79-time*(1.83+i%3)*.37,2.1)
