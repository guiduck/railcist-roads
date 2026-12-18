extends "res://game/blocks.gd"

const STEEL = "455061"
const DARK = "171c25"
var livery := "9f2920"
var unit := "T17"
const GLYPHS={"T":[7,2,2,2,2],"C":[7,4,4,4,7],"1":[2,6,2,2,7],"2":[7,1,7,4,7],"4":[5,5,7,1,1],"6":[7,4,7,5,7],"7":[7,1,1,2,2]}
const TRIM = "eead57"

func build(engine:bool,freight=false,occupied=18,code="T17"):
	unit=code
	if unit.begins_with("C"):
		livery="2e6975"
	var paint := livery if engine else "117073"
	box(0,.53,0,7.25,.31,1.78,DARK,1)
	box(0,.74,0,7.16,.12,1.96,"66717c",1)
	box(0,.31,0,5,.41,1.12,"232735",1)
	for s in [-1,1]:
		box(3.71*s,.48,0,.36,.22,.26,DARK,1)
		box(3.6*s,.36,0,.13,.46,1.62,paint,1)
		for i in range(3):
			var x = (1.48+i*.66)*s
			for side in [-1,1]:
				box(x,.29,.71*side,.51,.55,.22,DARK,1)
				box(x,.29,.74*side,.60,.37,.21,STEEL,1)
				box(x,.29,.86*side,.27,.26,.08,"1e2731",1)
				box(x,.29,.91*side,.11,.11,.05,"9c896d",1)
		for i in range(4):
			box((1.26+i*.51)*s,.47,0,.16,.13,1.88,"4c4c48",1)
	if engine:
		locomotive()
	elif freight:
		cargo()
	else:
		coach(occupied)
	finish()

# Chapa esmaltada com a matrícula e as asas da cooperativa.
func plate(x,y,s,z):
	box(x,y,z*s,1.02,.365,.042,"ffc471",1)
	box(x,y,(z+.025)*s,.952,.309,.026,"34212b")
	var glyphs=[GLYPHS[unit[0]],GLYPHS[unit[1]],GLYPHS[unit[2]]]
	for digit in range(3):
		for j in range(5):
			for col in range(3):
				if glyphs[digit][j] & (4>>col):
					box(x+s*((digit-1)*.231+(col-1)*.055),y+(2-j)*.052,(z+.046)*s,.054,.051,.017,"ffd581",2)
	for side in [-1,1]:
		for j in range(3):
			var length=.33-.084*j
			box(x+side*(.52+.5*length),y+.108-.081*j,z*s,length,.045,.027,TRIM,1)

func locomotive():
	box(-.28,1.43,0,6.01,1.27,1.48,livery,1)
	box(-.28,1.32,0,6.05,.11,1.52,TRIM,1)
	box(-.28,2.12,0,6.12,.13,1.55,"64221d",1)
	for x in [-2.64,-1.34,-.04]:
		box(x,2.21,0,1.17,.13,1.35,"432326",1)
		for i in range(7):
			box(x-.47+i*.155,2.29,0,.096,.05,1.2,STEEL,1)
	box(.8,2.3,0,.46,.28,.71,"292e39",1)
	box(.8,2.47,0,.54,.08,.77,"171922",1)
	box(2.1,1.61,0,1.66,1.63,1.84,livery,1)
	box(2.14,2,0,1.68,.6,1.87,"1b2431",1)
	box(2.1,2.49,0,1.88,.15,2.03,"692122",1)
	box(2.1,2.6,0,1.78,.09,1.76,livery,1)
	box(3.16,1.24,0,.69,.9,1.42,livery,1)
	box(3.2,1.38,0,.64,.1,1.46,TRIM,1)
	for s in [-1,1]:
		box(2.09,1.38,s*.94,1.68,.09,.03,TRIM)
		plate(2.09,1.135,s,.949)
		for x in [1.33,2.86]:
			box(x,1.65,s*.988,.054,1.47,.067,"e6a14e",1)
		box(2.09,2.33,s*1.026,1.77,.066,.19,"622422",1)
		box(2.09,2.30,s*1.084,1.72,.036,.056,"ffb056",2)
		for x in [1.63,2.37]:
			box(x,1.99,s*.945,.61,.48,.04,"965031",1)
			box(x,2.13,s*.97,.5,.09,.015,"ffbb59",2)
			box(x+.33,2,s*.97,.07,.58,.04,livery)
		box(2.99,2,.43*s,.05,.46,.7,"ffd27d",2)
		box(3.04,2,.43*s,.05,.24,.47,"582e26")
		for i in range(13):
			var x = -3.1+i*.33
			box(x,1.68,.755*s,.266,.47,.04,"421f22")
			for j in range(5):
				box(x,1.49+.085*j,.786*s,.241,.036,.041,"873229",1)
			box(x,.98,.755*s,.23,.29,.045,"762623",1)
		for i in range(10):
			box(-3.45+i*.53,1.08,.94*s,.037,.68,.037,"eaa65a",1)
		box(-1.07,1.43,.94*s,4.82,.043,.046,TRIM,1)
		for j in range(3):
			box(3.23,.32+j*.17,s*.94,.57,.085,.22,STEEL,1)
		box(3.46,1.12,.93*s,.05,.7,.05,TRIM)
		box(3.55,.98,s*.48,.04,.11,.16,"ff5b27",2)
	# O losango no nariz acompanha a faixa de latão.
	for j in range(-4,5):
		box(3.519,1.4+j*.057,0,.043,.059,(5-abs(j))*.118,"ffce73")
		if abs(j)<3:
			box(3.547,1.4+j*.057,0,.022,.059,(3-abs(j))*.118,"7a1426")
	for s in [-1,1]:
		for j in range(3):
			box(3.536,1.45-j*.07,s*.445,.036,.038,.38-j*.06,"f8ae4b")
	box(3.02,2.38,0,.21,.4,.57,"39262a",1)
	box(3.16,2.4,0,.13,.31,.4,"ffdd87",2)
	box(3.23,2.4,0,.04,.21,.29,"fffdd4",2)
	lamp(3.7,2.35,0,"ffae55",3.2,4.6)
	lamp(5.5,1.5,0,"ffba71",1.7,4.0)

func cargo():
	box(0,.87,0,7.06,.32,1.94,"41241f",1)
	for s in [-1,1]:
		for i in range(10):
			box(-3.28+i*.728,1.34,.96*s,.081,1.05,.084,"7d4530",1)
		for j in range(4):
			box(0,1.05+j*.188,.906*s,7.09,.16,.071,"9e502b")
	for row in range(4):
		for col in range(2):
			var x=-2.55+1.7*row
			var z=col*.836-.418
			var tint=["97623a","be8d54","785236","c99c59"][(row+col)%4]
			var y=2.06-.18*((row+col*3)%3)
			box(x,(1+y)*.5,z,1.59,y-1,.795,tint)
			for end in [-1,1]:
				box(x+.49*end,y+.018,z,.083,.073,.805,"513531")
			for j in range(6):
				box(x-.62+j*.243,y+.012,z,.207,.022,.777,Color(tint).lightened(.058))
			box(x,y+.03,z,.29,.027,.28,"e1c38e")

func coach(occupied):
	box(0,1.53,0,7,1.5,1.89,"116266",1)
	box(0,1.36,0,7.03,.07,1.92,"e7b46f")
	box(0,2.19,0,7.02,.12,1.95,"f1c987")
	for s in [-1,1]:
		plate(0,1.10,s,.962)
		for i in range(9):
			var x = -2.6+i*.65
			box(x,1.8,.958*s,.55,.58,.045,"132130",1)
			box(x,1.8,.984*s,.46,.47,.013,"ffc266" if i%4!=1 else "b07445",2)
			if i*2+int(s>0)<occupied:
				var profile=i*2+int(s>0)
				var skin=["ac6540","e09c6c","74422a","b98255","ffd197"][profile%5]
				var hair=["231a1c","383436","442928","726456"][profile%4]
				var coat=["733a39","10535a","485666","bc7833","503457","274738"][profile%6]
				var t=(i%3-1)*.036
				box(x+t,1.615,s*1.005,.35,.134,.04,coat)
				box(x+t,1.788,s*1.012,.227,.222,.05,skin)
				box(x+t,1.911,s*1.029,.25,.083,.067,hair)
				box(x+t-.094,1.837,s*1.035,.056,.107,.048,hair)
				for side in [-1,1]:
					box(x+t+.053*side,1.791,s*1.047,.027,.03,.017,DARK)
			box(x,2.006,1.066*s,.49,.036,.04,STEEL)
		for edge in [-1,1]:
			box(s*3.17,1.46,.96*edge,.43,1.3,.03,"164554")
			box(s*3.17,1.8,.98*edge,.3,.43,.03,"ffa851",2)
	box(0,2.31,0,7.11,.16,2.02,"343948",1)
	box(0,2.43,0,7.02,.13,1.68,"465061",1)
	box(0,2.5,0,6.98,.09,1.27,"555c67",1)
	for i in range(26):
		box(-3.37+i*.27,2.5,0,.04,.115,1.51,"333f51",1)
	for x in [-2,0,2]:
		box(x,2.6,0,.58,.14,.63,"282f39",1)
