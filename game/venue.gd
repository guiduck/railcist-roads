extends "res://game/blocks.gd"
# Frente da loja em +Z. Todos os volumes ficam no lote, atrás da calçada.
const Blocks3D=preload("res://game/blocks.gd")
const Station=preload("res://game/station_style.gd")
const Walker=preload("res://game/walker.gd")
const WOOD="743b2c"
const IRON="232731"
const HONEY="ffbb64"
const PAPER="ffecbc"
const BRICK=["b45c39","366471","863d31","8a3028"]
const EXTRA={"Q":[7,5,5,7,1],"F":[7,4,6,4,4]}
const FABRIC=["ca4147","2d8b88","f1aa39","984a7a","9bb2bb"]
var lit=false
var people=[]
var flame
var steam=[]
var kites=[]

func build(story):
	lit=story.status in ["open","rental","medicine","archive"]
	var wall=BRICK[story.city]
	if story.status=="burnt":
		ruin()
	else:
		house(story,wall)
		if story.status=="fraud":
			tent()
		elif lit:
			interior(story)
		elif story.status in ["empty","waiting"]:
			for i in range(2):
				person(.45+i*.89,2.55,3+i*.44,"estudante" if i else "ferrovia",i+4,36)
		if story.id==0:
			tea()
		elif story.id==6:
			var y=1.16 if lit else .39
			box(1.56,y+.36,2.61,.59,.74,.48,"537275",1)
			box(1.56,y+.6,2.87,.65,.25,.192,"c87742",1)
			box(1.56,y+.266,2.89,.284,.24,.25,PAPER)
			box(.71,y+.197,2.7,.369,.36,.361,"77c2c6")
			box(.911,y+.21,2.7,.17,.178,.083,"77c2c6")
		if story.id in [2,8]:
			kite(-1.51,2.15,2.83,"39caff",lit)
			if lit:
				kite(1.47,2.24,2.83,"ff6d47",true)
		if story.id==11:
			clothes()
	if story.deaths:
		memorial(story.deaths)
	elif story.late:
		backlog(story.late,story.luggage)
	elif lit:
		garland()
	finish()

func label(word,y,z,tint):
	var size=minf(.145,4.55/(word.length()*4))
	var width=(word.length()*4+1)*size
	box(0,y,z,width+.18,size*5+.27,.158,"b18047")
	box(0,y,z+.09,width+.086,size*5+.18,.061,IRON)
	for j in range(word.length()):
		var ch=word[j].replace("Á","A").replace("Ê","E").replace("É","E")
		var glyph=EXTRA.get(ch,Station.EXTRA.get(ch,Station.LETTERS.get(ch)))
		var x=(j-(word.length()-1)*.5)*4*size
		for r in range(5):
			for c in range(3):
				if glyph[r] & (4>>c):
					box(x+(c-1)*size,y+(2-r)*size,z+.136,size*.94,size*.94,.041,tint,2)
		if word[j]!=ch:
			box(x,y+3*size,z+.145,size,size*.58,.033,tint,2)

func house(s,wall):
	box(0,1.84,0,5.45,3.74,3.46,wall)
	for j in range(3):
		box(0,.066+j*.112,.41,5.68-j*.146,.13,5.13-j*.35,"76645b" if j==2 else "4d4547")
	for d in [-1,1]:
		box(2.42*d,1.9,1.85,.32,3.8,.65,WOOD)
		for j in range(14):
			box(2.48*d,.39+j*.224,2.18,.45 if j%2 else .33,.204,.15,Color(wall).lightened(.09*(j%3)))
	box(0,1.69,1.806,4.55,2.68,.24,IRON)
	if lit:
		box(0,1.71,1.949,4.31,2.46,.091,"e78b42",2)
		box(0,1.586,2.035,1.53,1.92,.056,"4a2c2a")
		for j in range(-5,6):
			box(j*.38,1.76,2.02,.053,2.59,.056,WOOD)
		for y in [.52,1.08,2.36,2.89]:
			box(0,y,2.061,4.46,.078,.072,WOOD)
		box(0,.655,2.54,4.52,.89,.61,WOOD)
		for j in range(18):
			box((j-8.5)*.244,.676,2.887,.228,.784,.076,"9c5131" if j%3 else "ad6238")
		box(0,1.094,2.6,4.67,.101,.78,"d49354")
		lamp(0,2.41,3.21,"ffbf7b",1.05,4.35)
	else:
		for j in range(15):
			box(0,.444+.168*j,2.07,4.43,.161,.184,"363746" if j%4 else "494957")
		for d in [-1,1]:
			box(d*1.66,1.57,2.23,.132,2.52,.123,IRON)
		box(0,1.55,2.247,1.32,.85,.053,"d0b992")
		for j in range(4):
			box(-.07,1.795-j*.144,2.28,1.13-.14*(j%3),.058,.031,"884939" if not j else IRON)
		box(0,1.07,2.287,.26,.25,.128,"df9944")
		box(0,1.072,2.365,.069,.11,.041,IRON)
	for d in [-1,1]:
		for j in range(6):
			box(d*2.29,2.23+.092*j,2.47,.31+.068*min(j,5-j),.094,.34,IRON if j in [0,5] else "ff7529" if lit else "524453",2 if lit else 0)
		box(d*2.29,2.92,2.47,.061,.432,.061,WOOD)
	for j in range(7):
		var width=5.76-j*(.58 if s.city==1 else .078)
		var depth=5.71-j*(.17 if s.city==1 else .76)
		box(0,3.68+j*.17,.43,width,.187,depth,"a86a3f" if j==0 else ["7f3930","275568","285459","244354"][s.city])
		for k in range(12):
			box((k-5.5)*width/12,3.757+j*.17,.37+depth*.5,.084,.08,.213,"547274" if j%2 else "695454")
	for j in range(12):
		var tint=Station.ENAMEL[s.city] if j%2 else "e3b679"
		box((j-5.5)*.445,3.25,2.76,.444,.317+.105*(j%2),.35,tint if lit else "38343e")
	label(s.sign,3.37,3.37,PAPER if lit else "bc9679")
	if s.id in [3,10]:
		for w in [.21,.89]:
			box(2.19,2.55,3.09,w,1.1-w,.14,"5bf9c4" if lit else "7e5055",2 if lit else 0)

func person(x,z,angle,role,variant,age):
	var model=Walker.new()
	add_child(model)
	model.build(0,0,false,"none",variant,age,"",role)
	model.position=Vector3(x,.34,z)
	model.rotation.y=angle
	model.start_angle=angle
	people.append(model)
	return model

func interior(s):
	if s.status=="open":
		var staff=person(-.31,2.28,.17,Walker.Clothes.JOBS.get(s.role,""),s.variant,s.age)
		staff.arms[1].rotation.z=-.14
	elif s.status=="rental":
		person(-.27,2.29,.31,"estudante",21,29)
	else:
		person(-.27,2.29,.23,"saude" if s.id==10 else "livros",25,43)
	if s.id in [1,3,5,10]:
		for side in [-1,1]:
			for j in range(3):
				var y=1.22+j*.483
				box(side*1.483,y,2.21,1.24,.065,.472,WOOD)
				for n in range(6):
					var x=side*1.49+(n-2.5)*.187
					if s.id in [3,10]:
						box(x,y+.171,2.34,.138,.262,.153,PAPER,1)
						box(x,y+.319,2.34,.109,.068,.108,"21836e" if j%2 else "cb4142")
						box(x,y+.166,2.43,.128,.091,.059,"249c91")
					else:
						box(x,y+.214,2.33,.169,.313+n%3*.043,.2,FABRIC[(j+n)%5] if s.id==1 else "98592e")
						box(x,y+.144,2.441,.119,.049,.048,PAPER)
	elif s.id in [4,9]:
		for i in range(4):
			var x=.81+i*.337
			box(x,1.96,2.21,.176,.21,.081,HONEY,1)
			box(x,1.702,2.21,.071,.34,.071,HONEY,1)
			box(x+.066,1.587,2.21,.152,.07,.07,HONEY,1)
	elif s.id==7:
		for i in range(13):
			box(.46+i*.122,1.17,2.66,.117,.127,.47,PAPER)
			if i%7 in [1,2,4,5,6]:
				box(.39+i*.122,1.25,2.56,.066,.098,.28,IRON)
		box(1.1,1.53,2.35,.88,.48,.073,PAPER)
		for n in range(5):
			box(1.1,1.41+n*.065,2.41,.77,.025,.027,IRON)

func tea():
	var y=1.16 if lit else .89
	if not lit:
		box(1.36,.58,2.69,1.51,.56,.71,WOOD)
		box(1.36,.848,2.69,1.62,.085,.83,"b47649")
	for x in [.99,1.67]:
		box(x,y+.135,2.7,.31,.29,.312,PAPER)
		box(x,y+.28,2.7,.245,.018,.246,"723d20")
		box(x+.192,y+.14,2.7,.112,.134,.081,PAPER)
		box(x,y,2.7,.45,.038,.441,"e8b581")
		if lit:
			for j in range(3):
				var puff=Blocks3D.new()
				add_child(puff)
				puff.box(0,0,0,.072,.098,.076,"fcecc6")
				puff.finish()
				steam.append([puff,x,j*.333])

func kite(x,y,z,tint,flying):
	var k=Blocks3D.new()
	add_child(k)
	k.position=Vector3(x,y,z)
	for j in range(-6,7):
		var w=.096*(7-abs(j))
		for d in [-1,1]:
			k.box(d*w*.5,j*.102,0,w,.107,.073,tint if j*d>0 else "1d5c9e")
	k.box(0,0,.05,.041,1.36,.04,PAPER)
	k.box(0,0,.05,1.32,.046,.04,PAPER)
	for j in range(6):
		k.box(.052*j,-.74-j*.106,0,.181 if j%2 else .058,.104,.053,"f79b33")
	k.finish()
	if flying:
		kites.append(k)

func clothes():
	for j in range(6):
		var x=(j-2.5)*.714
		var y=2.35+.14*abs(x)
		box(x,y,2.75,.75,.045,.061,WOOD)
		if j in [2,3]:
			continue
		box(x,y-.42,2.75,.44,.81,.093,FABRIC[j%5])
		box(x,y-.246,2.75,.67,.283,.1,FABRIC[j%5])

func ruin():
	for x in range(-6,7):
		var height=.56+abs(x)*.63+.34*sin(x*4)
		box(x*.401,height*.5,0,.397,height,3.54,"34292b" if x%2 else "221f26")
		for j in range(int(height/.29)):
			box(x*.401,j*.284,1.81,.38,.252,.197,"5a3d35" if (x+j)%3 else "392b2a")
	for i in range(46):
		box(2.34*cos(i*17),.135+.094*(i%3),1.95+.68*sin(i*4),.454,.29,.363,"332d32" if i%3 else "713b2c",0,i*.5)
	for x in [-2.46,2.46]:
		box(x,1.64,2.56,.21,3.44,.26,IRON)
		box(x,3.33,2.56,.293,.18,.27,"ff5424",2)
	label("ARQUIVO",2.6,2.61,"cd8751")
	for j in range(24):
		box((j-11.5)*.216,1.35+.102*cos(j*.27),2.7,.22,.202,.087,"ffb83b" if j%2 else IRON)
	for j in range(5):
		box(j*.34-.3,.157,3,.29,.233,.414,"995e37")
		box(j*.34-.3,.292,3,.235,.027,.33,PAPER)
	lamp(0,1.96,2.55,"f47d38",1.6,4.5)

func tent():
	for d in [-1,1]:
		for j in range(7):
			var x=d*(1.3-j*.2)
			box(x,.32+j*.182,2.89,.228,.197,1.32,"196d7a" if j%2 else "398695")
			box(x,.3+j*.091,3.5,.221,.16+j*.18,.09,"1b2935")
	person(-1.86,2.94,.73,"estudante",12,35)

func memorial(count):
	box(-.88,.419,3.31,3.29,.429,.706,"35323c")
	for side in [-1,1]:
		for j in range(11):
			var x=-.885+side*1.27+.217*cos(j*4)
			box(x,.728+.155*sin(j*2),3.27+.187*sin(j*4),.184,.16,.171,"2d6652")
			box(x,.831+.155*sin(j*2),3.29+.18*sin(j*4),.121,.139,.146,"ff784b" if j%4 else PAPER)
	box(-.885,1.18,3.19,.943,1.03,.11,"ad8146")
	box(-.885,1.18,3.26,.821,.887,.073,IRON)
	for j in range(6):
		box(-.885+.086*j,1.454-.078*j,3.31,.12,.11,.045,"d8d1bd")
		box(-.885-.073*j,1.454-.078*j,3.31,.12,.11,.045,"d8d1bd")
	flame=Blocks3D.new()
	add_child(flame)
	for j in range(count):
		var x=-.886+(j-(count-1)*.5)*minf(.295,1.95/count)
		var h=.89+.061*(j%3)
		box(x,.749,3.577,.128,2*(h-.749),.135,PAPER)
		flame.box(x,h+.069,3.577,.085,.142,.079,"ffca43",2)
		flame.box(x,h+.12,3.577,.04,.099,.04,"fff9b5",2)
	flame.finish()
	flame.lamp(-.9,1.14,3.79,"ff932d",1.65,3.6)

func backlog(minutes,luggage):
	for i in range(minutes):
		var x=1.88-i%3*.64
		var y=.384+.586*floori(i/3.0)
		if luggage:
			var leather=["b9612d","7c3542","296d71"][i%3]
			box(x,y,3.39,.599,.466,.396,leather)
			box(x,y+.27,3.39,.222,.107,.076,IRON)
			for d in [-1,1]:
				box(x+d*.158,y,3.39,.048,.476,.417,"d49652")
			box(x,y+.1,3.611,.088,.085,.04,HONEY)
			continue
		box(x,y,3.39,.615,.568,.737,"a3632d" if i%2 else "855032")
		for d in [-1,1]:
			box(x+d*.17,y,3.39,.061,.578,.751,"482e26")
		box(x,y+.094,3.782,.201,.117,.021,PAPER)

func garland():
	for j in range(22):
		var x=(j-10.5)*.243
		var y=2.94-.246*abs(sin(j*PI/10.5))
		box(x,y,3.125,.255,.042,.051,IRON)
		box(x,y-.154,3.125,.19,.253,.054,FABRIC[j%5])
		if j%3==0:
			box(x,y-.037,3.176,.096,.101,.087,HONEY,2)

func animate(dt,clock):
	for p in people:
		p.pose(dt,clock,0,p.start_angle,0)
	for k in kites:
		k.rotation.z=.125*sin(2.6*clock+k.position.x)
	if flame:
		flame.position.y=.014*sin(13*clock)
		flame.rotation.z=.014*sin(16*clock)
	for puff in steam:
		var t=fposmod(clock*.86+puff[2],1.0)
		puff[0].position=Vector3(puff[1]+.07*sin(clock*4+t*4),1.45+t*.66,2.7)
		puff[0].scale=Vector3.ONE*(1.0-.92*t)
