extends "res://game/blocks.gd"
# Fachadas e balcões em escala de rua. O mesmo passeio liga as duas lojas à via.
const Signs=preload("res://game/station_style.gd")
const DARK="222735"
const BRASS="bc8141"
const WOOD="80472e"
const BULB="ffe2a2"

func signboard(x,title,color):
	box(x,3.48,-1.53,5.46,.91,.19,BRASS,1)
	box(x,3.48,-1.41,5.38,.83,.1,color)
	for j in range(title.length()):
		var c=title[j]
		var glyph=Signs.EXTRA.get(c,Signs.LETTERS.get(c))
		for row in range(5):
			for col in range(3):
				if glyph[row] & (4>>col):
					box(x+(j-(title.length()-1)*.5)*.46+.104*(col-1),3.48+.103*(2-row),-1.333,.096,.096,.058,BULB,2)

func build(region,missing,theme=[],style=0):
	var timber=theme[3] if theme else ["864133","975334","345561"][region]
	for i in range(61):
		for j in range(34):
			box((i-30)*.79+.4*(j%2),-.13,(j-8)*.49,.78,.25,.48,["38414d","353849","343d47","444352"][(i*i+j*7)%4],1)
	for j in range(61):
		var x=(j-30)*.79
		box(x,.03,12.37,.78,.18,.32,"8a7e70")
		box(x,-.31,14.11,.26,.21,3.05,"483533")
		for side in [-1,1]:
			box(x,-.19,14.11+side,.38,.085,.37,"272329")
	box(0,-.54,14.5,50,.25,4,"222330")
	for z in [13.11,15.11]:
		box(0,-.14,z,50,.2,.11,"b9a795",1)
		box(0,-.036,z,50,.038,.16,"9fa8b0",1)
	for k in range(2):
		var x=-3.74+k*7.48
		var accent="175953" if k else theme[4] if theme else "a03929"
		box(x,4.56,-3.76,7.43,9.18,3.98,timber)
		for j in range(3):
			for v in range(2):
				var sx=x+(j-1)*2.27
				var y=5.22+v*2.41
				box(sx,y,-1.7,1.83,1.82,.32,DARK)
				for n in [-1,1]:
					box(sx+n*.394,y,-1.51,.72,1.43,.12,"ffad5c" if (j+v+k)%3 else "333749",2)
				box(sx,y-.14,-1.414,1.79,.071,.12,WOOD)
				box(sx,y-.93,-1.45,2.07,.16,.69,"533330")
				for p in range(7):
					box(sx+(p-3)*.285,y-.54,-1.06,.043,.72,.06,DARK,1)
				box(sx,y-.18,-1.06,2.05,.06,.076,DARK)
		box(x,1.52,-1.71,6.98,3,.34,DARK)
		signboard(x,"FARMACIA" if k else "CANTINA",accent)
		for j in range(6):
			box(x,2.93-j*.058,-1.42+j*.27,7.46,.16,.313,accent)
			for a in range(7):
				box(x-3.19+a*1.063,3.02-j*.058,-1.42+j*.27,.23,.035,.316,"edd29f")
		for side in [-1,1]:
			box(x+side*3.48,1.41,-.39,.27,2.84,.42,WOOD)
			box(x+side*3.48,.22,-.39,.38,.44,.55,BRASS)
			var cx=x+side*2.68
			box(cx,2.34,-.03,.06,.59,.06,DARK)
			box(cx,2.05,-.03,.36,.6,.37,"ff9241" if not k else "86e7c8",2)
			for y in [1.72,2.38]:
				box(cx,y,-.03,.43,.09,.45,DARK)
			lamp(cx,1.77,.22,"ff9a4f" if not k else "88ffdd",.8,3.7)
		for j in range(3):
			var y=.65+j*.567
			box(x,y,-1.34,6.6,.096,.54,WOOD)
			for i in range(16):
				var px=x-3+i*.4
				var h=.24+.054*((j+3*i)%4)
				box(px,y+h*.5+.05,-1.28,.28,h,.23,["d45e32","c99a5b","b1c698","e7cca3","427b79"][(i+j)%5])
				box(px,y+h+.06,-1.28,.18,.06,.2,"faf4de")
				box(px,y+.19,-1.144,.25,.095,.032,"eee2be")
		box(x,.43,.52,6.14,.83,.88,WOOD)
		for i in range(28):
			box(x-2.94+i*.218,.46,.973,.193,.71,.044,timber if i%3 else WOOD)
		box(x,.9,.56,6.41,.15,1.13,BRASS,1)
		box(x,.99,.55,6.44,.065,1.1,"c29976")
		lamp(x,2.21,1.42,"ffbb80",.86,5.4)
		if k:
			for a in range(2):
				box(x-2,1.55,.51,1.05 if a else .33,.33 if a else 1.05,.24,"8bffd3",2)
			for i in range(7):
				box(x+1.24+i*.245,1.22,.72,.21,.4,.31,"f7eacf")
				box(x+1.24+i*.245,1.19,.88,.21,.12,.04,accent)
		else:
			for j in range(3):
				for i in range(4):
					box(x-2.61+i*.34,1.13+j*.159,.69,.33,.205,.51,"d87c32" if j!=2 else "ffc577")
			for n in [-1,1]:
				box(x+2+n*.56,1.27,.52,.26,.12,.16,DARK)
			box(x+2,1.28,.52,.96,.52,.78,"505562",1)
			box(x+2,1.57,.52,1.03,.09,.83,"b59f83",1)
			box(x+2,1.66,.52,.2,.12,.17,DARK)
		if missing[k]:
			box(x-.86,1.22,.86,.135,.42,.16,"fff6d8")
			box(x-.86,1.51,.86,.075,.14,.085,"ffac43",2)
			lamp(x-.86,1.64,.98,"ff951f",.71,1.3)
	for side in [-1,1]:
		annex(side,timber,region)
		garden(8.6*side,7.2,2 if style==3 else region)
		for x in [5.7,12.35]:
			post(x*side,11.72)
		for j in range(10):
			box((j+1)*1.4*side,.004,5.0,1.34,.02,.08,BRASS)
	if style==0:
		fountain(region,theme[5] if theme else "60c6c2")
	else:
		monument(style,theme[5])
	decorate(style,theme[5])
	finish()

func post(x,z):
	box(x,1.45,z,.126,2.9,.126,DARK,1)
	for y in [.23,2.57,3.31]:
		box(x,y,z,.48,.16,.48,BRASS)
	box(x,2.93,z,.38,.61,.38,"ffc674",2)
	box(x,3.47,z,.24,.21,.24,DARK)
	lamp(x,2.77,z,"ffa756",1.82,5)

func garden(x,z,region):
	for y in [.13,.45]:
		box(x,y,z,2.34,.22,1.63,"796058")
	box(x,.52,z,2.11,.11,1.38,"304b38")
	box(x,1.23,z,.38,2.42,.4,WOOD)
	for i in range(5):
		var w=2.33-.32*i
		box(x+.14*sin(i),2.26+.36*i,z,w,.48,w*.86,["1c5241","a1522b","345459"][region] if i<4 else ["488456","dc893e","bfd1d1"][region])
	for i in range(7):
		box(x-.93+i*.3,.69,z+.49,.23,.24,.16,"ad523d" if i%2 else "ffc964")
	for a in [-1,1]:
		box(x+.78*a,.32,z+1.2,.14,.6,.47,DARK)
		box(x+.78*a,.74,z+.94,.14,.65,.12,DARK)
	for i in range(3):
		box(x,.59,z+1.04+.178*i,2.17,.094,.15,WOOD)
		box(x,.73+i*.16,z+.92,2.17,.13,.09,"975131")

func fountain(region,glow):
	var z=7.2
	for i in range(3):
		var w=3.46-i*.28
		box(0,.1+i*.14,z,w,.16,w,"626471" if i!=1 else "a09274")
	box(0,.49,z,2.74,.14,2.74,["208885","376875","508aa2"][region],1)
	for side in [-1,1]:
		box(side*1.48,.6,z,.24,.28,3.18,"ba9b74")
		box(0,.6,z+side*1.48,3.18,.28,.24,"ba9b74")
		for a in [-1,1]:
			box(side*1.47,.75,z+a*1.47,.33,.11,.33,BULB,2)
	for i in range(4):
		box(0,.68+.23*i,z,1.25-.2*i,.24,1.25-.2*i,"39575e")
	box(0,1.54,z,1.7,.19,1.7,BRASS,1)
	box(0,1.65,z,1.55,.045,1.55,"61ced0",2)
	for side in [-1,1]:
		for n in range(5):
			var v=.84+.07*n
			var y=1.59-.046*n*n
			for t in [-.31,.31]:
				box(side*v,y,z+t,.074,.12+n*.09,.07,"60c6c2",2)
				box(t,y,z+side*v,.07,.12+n*.09,.074,"60c6c2",2)
	box(0,1.99,z,.27,.68,.27,"60c6c2",2)
	lamp(0,2.5,z,glow,2.2,4.3)

func annex(side,timber,region):
	var x=side*11.22
	var accent="234552" if side<0 else "7d3429"
	var floors=1 if side<0 else 3
	var height=4.18+floors*2.33
	box(x,height*.5,-3.28,7.44,height,3.08,timber)
	for j in range(floors):
		var y=5.22+j*2.33
		for i in range(4):
			var sx=x-2.58+i*1.72
			box(sx,y,-1.78,1.46,1.76,.36,DARK)
			box(sx,y,-1.58,1.28,1.48,.07,"ffae5c" if (i+j)%3 else "373749",2)
			box(sx,y,-1.53,.073,1.47,.1,WOOD)
			box(sx,y+.25,-1.53,1.3,.07,.1,WOOD)
		box(x,y-1.04,-1.51,7.51,.19,.63,"533330")
	for i in range(5):
		box(x,height+.17*i,-3.11,7.98-.42*i,.21,4.25-.69*i,["653938","573832","435361"][region])
	signboard(x,"GUARITA" if side<0 else "PORTARIA",accent)
	box(x,1.5,-1.7,6.97,2.97,.19,DARK)
	box(x,1.61,-1.56,6.45,2.15,.1,"b97547",2)
	for i in range(13):
		box(x-3.21+i*.535,1.57,-1.45,.055,2.27,.11,WOOD)
	for j in range(4):
		box(x, .52+j*.71,-1.42,6.55,.075,.14,WOOD)
	box(x,.43,.43,5.93,.92,.98,accent)
	box(x,.94,.46,6.12,.11,1.19,BRASS,1)
	for s in [-1,1]:
		box(x+s*3.23,1.5,.35,.2,3,.23,WOOD)
		box(x+s*2.72,2.35,.28,.4,.58,.4,"ffc36a",2)
		box(x+s*2.72,2.77,.28,.06,.39,.06,DARK)
		for n in range(4):
			box(x+1.99*s,1.04+n*.09,.55,.65,.083,.62,["b18656","ddd5bf"][n%2])
	box(x,2.93,-.43,7.41,.24,2.51,accent)
	box(x,2.81,.78,7.4,.07,.11,BRASS)
	lamp(x,2.15,1.3,"ffc179",1.42,5.5)

func decorate(style,trim):
	# O corredor entre o jardim e a plataforma permanece livre.
	for s in [-1,1]:
		var x=8.6*s
		for i in range(13):
			var xx=s*(i+.5)*1.14
			match style:
				0:
					var y=3.06-.56*sin(PI*(i%6)/6)
					box(xx,y,.38,1.22,.055,.067,"654428")
					for j in range(4):
						box(xx,y-.07-j*.085,.42,.42-j*.097,.09,.062,["df5941","ffc558","2eaca4"][i%3],2)
				1:
					box(xx,2.84,.46,.054,.6,.05,DARK)
					box(xx,2.31,.46,.39,.67,.41,"ff4121",2)
					for h in [-1,1]:
						box(xx,2.31+h*.34,.46,.33,.066,.42,BRASS)
					box(xx,1.86,.46,.082,.25,.08,"fcc451",2)
				2:
					for y in [3.13,3.76]:
						box(xx,y,-.8,1.18,.15,.17,"976344",1)
						box(xx,y,-.8,.13,.24,.26,BRASS,1)
					if i%3==0:
						box(xx,2.94,-.52,.5,.22,.36,"f7953e",2)
				3:
					for j in range(5):
						box(xx-.51+.23*j,2.94+.05*(j%3),.35,.28,.16+.093*((j+i)%4),.35,"bcd4e0")
					box(xx,.015,11.71,1.15,.087,.55+.184*(i%4),"a0b6c6")
				4:
					var y=2.53+.29*sin(i*2.4)
					box(xx,y,.4,.44,.058,.071,"ffd986",2)
					box(xx,y,.4,.061,.49,.074,"ffdf90",2)
					box(xx,(y+3.22)*.5,.4,.018,3.22-y,.02,BRASS)
				5:
					for j in range(4):
						box(xx,2.99-j*.079,.23+j*.23,1.14,.14,.29,"e1c4a0" if i%2 else "236178")
					box(xx,.026,11.61,1.12,.081,.92,"845648")
		if style==3:
			for j in range(5):
				box(x,2.56+j*.36,7.2,2.39-j*.32,.19,2.07-j*.32,"ebf6ff")
			for dx in range(9):
				box(x+.28*(dx-4),.094,8.8,.37,.21,.54+(.21 if dx%3 else 0),"b8d0de")
		elif style==0:
			for j in range(8):
				var a=TAU*j/8
				for k in range(4):
					var r=.6+.43*k
					box(x+r*cos(a),3.91-.087*k*k,7.2+r*sin(a),.57,.22,.71-.11*k,"398659" if k%2 else "28724d",0,-a)
		elif style==2:
			for i in range(3):
				var xx=s*(14.08+i*.37)
				box(xx,1.72,.21,.29,3.44,.3,"906344",1)
				for j in range(5):
					box(xx,.5+j*.64,.21,.36,.083,.38,"4b4a51")
		else:
			for j in range(3):
				box(x+.57*(j-1),1.58+.28*(j%2),7.72,.32,.45,.32,trim,2)
		lamp(x,2.04,8.28,trim,1.31,4.64)

func monument(style,trim):
	var z=7.2
	for i in range(3):
		box(0,.1+.19*i,z,3.5-.19*i,.2,3.5-.19*i,"735849" if i!=1 else BRASS)
	match style:
		1:
			for i in range(3):
				var w=2.54-i*.47
				box(0,1.04+i*.97,z,w-.53,.96,w-.53,"942f21")
				box(0,1.07+i*.97,z,w-.46,.45,w-.46,"ffa04d",2)
				for k in range(3):
					box(0,1.43+i*.97+.12*k,z,w+.49-k*.44,.15,w+.49-k*.44,"164c4b")
			box(0,3.96,z,.12,.91,.12,BRASS)
		2:
			box(0,1.67,z,1.15,2.34,1.28,DARK)
			for j in range(24):
				var a=j*TAU/24
				box(1.2*cos(a),2.02+1.2*sin(a),z,.36,.36,.54,"cb7641")
				if j%3==0:
					box(1.51*cos(a),2.02+1.51*sin(a),z,.41,.39,.37,BRASS)
			for y in [.0,.4]:
				box(0,2.02,z+.71+y,.79-y,.79-y,.34,"ff8b24",2)
		3:
			for i in range(7):
				var w=3.31-i*.43
				box(0,1+i*.43,z,w,.52,w,"144037")
				box(0,1.25+i*.43,z,w,.16,w,"deedf6")
				for s in [-1,1]:
					box(.26*w*s,1.04+i*.43,z+w*.5,.15,.16,.16,"ffaf60",2)
			box(0,4.12,z,.81,.13,.13,BULB,2)
			box(0,4.12,z,.13,.81,.13,BULB,2)
		4:
			for j in range(7):
				var w=2.2-absf(3-j)*.35
				box(0,1.03+.33*j,z,w,.36,w,"367686" if j%2 else "2b5884")
			for j in range(32):
				var a=TAU*j/32
				box(1.53*sin(a),2+.88*sin(a),z+1.38*cos(a),.29,.12,.28,trim,2)
		5:
			for j in range(5):
				box(0,.8+.16*j,z,1.8+.36*j,.18,.75+.21*j,"975034" if j%2 else "eee1bf")
			box(.06,2.29,z,.1,2.75,.12,BRASS)
			for j in range(10):
				box(-.68+j*.057,1.65+j*.18,z,1.21-.119*j,.19,.083,"f1be6b")
				box(.72-j*.055,1.65+j*.18,z,1.24-.12*j,.19,.081,"cf4f37")
	for s in [-1,1]:
		lamp(s*1.46,1.68,z+1.22,trim,1.82,4.68)
