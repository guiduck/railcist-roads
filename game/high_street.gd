extends "res://game/blocks.gd"
# Comércio da rua junto à passagem. Frente em +Z, lotes de 5,84 m.
const IRON="242935"
const BRASS="d6964d"
const MILK="ffe0a0"
const TIMBER="68382e"
const GLASS=["ffb450","ffc276","f28936","50363a","ffdd8b"]
const SIGNS=[
	["00011000","01011010","11111111","01111110","00011000","00111100","01111110"],
	["00000000","00011001","01111111","10111110","01111111","00011001","00000000"],
	["01100110","01100110","01111110","00111100","00011000","00011000","00011000"]]

func build(city,unit,side):
	var slot=unit*side+1
	for i in range(3):
		box(0,.05+i*.1,0,5.76-i*.13,.11,4.32-i*.18,"524348" if i%2 else "786554")
	match city:
		0: bazaar(slot)
		1: wharf(slot,side)
		2: foundry(slot,side)
	if slot==1:
		for d in [-1,1]:
			box(.66*d,2.74,2.56,.07,.09,1.52,IRON)
		box(0,2.64,3.23,2.08,1.33,.18,BRASS)
		box(0,2.64,3.34,1.96,1.2,.095,IRON)
		for r in range(7):
			for c in range(8):
				if SIGNS[city][r][c]=="1":
					box((c-3.5)*.17,3.08-r*.146,3.401,.17,.15,.04,MILK,2)
	lamp(0,2.13,2.66,"ffa352",1.75,4.5)
	finish()

func glass(x,y,w,h,col,rows):
	box(x,y,1.8,w+.18,h+.2,.24,IRON)
	box(x,y,1.94,w,h,.09,col,2)
	for k in range(-1,2):
		box(x+k*w*.24,y,2.01,.047,h,.066,IRON)
	for k in range(1,rows):
		box(x,y+h*(float(k)/rows-.5),2.017,w,.061,.062,IRON)
	box(x,y-h*.5-.09,2,w+.34,.15,.39,BRASS)

# Nara. Reboco pigmentado, arcos recortados e toldos sobre os balcões.
func bazaar(slot):
	var wall=["ad6441","bb8040","ab4250"][slot]
	var fabric=["137378","ba3631","694283"][slot]
	var h=[5.63,6.43,3.44][slot]
	box(0,h*.5,0,5.54,h,3.6,wall)
	for x in [-1.72,0,1.72]:
		glass(x,1.53,1.28,1.99,GLASS[(int(x)+slot+1)%5],2)
		if slot!=2:
			glass(x,4.38,1.06,1.59,GLASS[(int(x)+slot+3)%5],2)
			for side in [-1,1]:
				for j in range(5):
					box(x+side*(.71-j*.088),4.92+j*.115,2.14,.17,.13,.25,"efbc7c")
				box(x+side*.7,4.25,2.11,.12,1.35,.17,"ed9b61")
	if slot!=2:
		box(0,3.28,2,5.75,.21,1.37,TIMBER)
		box(0,4.05,2.56,5.72,.077,.1,BRASS)
		for j in range(27):
			box((j-13)*.21,3.69,2.56,.075,.71,.087,TIMBER)
			if j%7<4:
				box((j-13)*.21,3.83,2.644,.209,.55+.26*(j%2),.075,[fabric,"d78739","21786a","e6c382"][j/7])
	for j in range(4):
		box(0,h+.1+j*.12,0,5.81-j*.15,.13,4.54-j*.16,BRASS if j==1 else TIMBER)
	for j in range(14):
		var x=(j-6.5)*.405
		box(x,h+.57,1.89,.31,.28,.4,wall)
		for k in range(6):
			box(x,2.92-.093*k,1.84+.235*k,.405,.12,.266,fabric if j%2 else "ffce8a")
		box(x,2.33,3.05,.4,.26,.084,fabric if j%2 else "ffce8a")
	if slot==1:
		for j in range(9):
			var w=2.45-.029*j*j
			box(0,h+.61+j*.174,0,w,.18,w,"d09140" if j==0 else "309191" if j%3 else "287477")
		box(0,h+2.21,0,.12,.89,.12,BRASS)
	else:
		for j in range(5):
			box(1,h+.7+j*.19,0,1.35,.2,1.35,"295058" if j%2 else "17303b")
	box(0,.62,2.49,4.95,1.2,.78,TIMBER)
	for j in range(18):
		box((j-8.5)*.26,1.16,2.56,.246,.3,.64,["eb822e","ad352d","7b9a3c","edad50"][j%4])
		if j%3==0:
			box((j-8.5)*.26,1.38,2.58,.23,.18,.24,"feb54b")

# Porto Ipê. Entrepostos de tábua, empenas e boias no cais.
func wharf(slot,side):
	var wall=["326478","387987","934139"][slot]
	var h=[3.63,5.68,4.21][slot]+(.5 if side<0 and slot==2 else 0.0)
	box(0,h*.5,0,5.48,h,3.57,wall)
	for j in range(17):
		box((j-8)*.326,h*.5,1.81,.302,h,.079,Color(wall).lightened(.035*(j%3)))
	for d in [-1,1]:
		box(d*2.58,h*.51,1.96,.188,h,.182,"d6b487")
		glass(d*1.7,1.69,1.18,1.26,GLASS[slot],2)
		if slot==1:
			glass(d*1.19,4.38,1.94,1.23,GLASS[2+int(d)],2)
	box(0,1.4,1.92,1.53,2.48,.26,IRON)
	for j in range(9):
		box(0,.47+j*.223,2.07,1.32,.21,.1,"955130" if slot==0 else "456377")
	box(0,2.5,2.18,5.71,.14,1.28,"1e3541")
	for j in range(13):
		box(0,h+.092*j,0,5.67-.42*j,.186,3.8,wall)
		for d in [-1,1]:
			var x=d*(2.8-j*.222)
			box(x,h+.15+j*.116,0,.267,.19,4.6,["233842","4d6570","334655"][j%3])
			box(x,h+.12+j*.116,2.32,.27,.183,.12,"e8cda2")
	box(0,h+.36,1.95,1.24,.74,.14,IRON)
	for j in range(4):
		box(0,h+.16+j*.133,2.04,1.04,.068,.06,MILK,2)
	for j in range(12):
		box(1.78+.44*cos(j*PI/6),1.28+.44*sin(j*PI/6),2.35,.244,.239,.17,"fff2cf" if j%3==0 else "e24e28")
	for j in range(3):
		for k in range(2-j%2):
			box(-2.32+.65*j,.31+.58*k,2.52,.63,.55,.81,"956241")
			box(-2.32+.65*j,.31+.58*k,2.94,.63,.097,.034,BRASS)

# Cedro. Galpões de tijolo, claraboias industriais e tubulação de cobre.
func foundry(slot,side):
	var h=[5.52,4.42,6.34][slot]
	var wall=["72332c","984638","683435"][slot]
	box(0,h*.5,0,5.56,h,3.65,wall)
	for r in range(int(h/.22)):
		for c in range(4):
			var x=fposmod(c*1.36+r*.7,4.8)-2.42
			box(x,.11+r*.22,1.84,.43,.185,.055,Color(wall).lightened(.044*(c%3)))
	for k in range(3):
		var x=(k-1)*1.73
		glass(x,h-1.18,1.3,1.51,GLASS[(slot+k)%5],3)
		if k!=1:
			glass(x,1.45,1.15,1.39,GLASS[(slot+k+1)%5],3)
		for d in [-1,1]:
			box(x+d*.84,h*.5,1.96,.19,h,.42,wall)
			box(x+d*.84,h-.22,1.97,.31,.27,.47,BRASS)
		for j in range(8):
			var dx=side*(j-3.5)*.215
			box(x+dx,h+j*.117*.5,0,.22,.19+j*.117,3.68,"374d54")
			box(x+dx,h+.14+j*.117,0,.241,.17,4.09,"547071" if j%3 else IRON)
			if j>1:
				box(x+dx,h+.06*j,1.89,.17,.109*j,.05,"ff9e4c",2)
	box(0,1.29,2,1.39,2.47,.21,IRON)
	for k in range(8):
		box(0,.38+k*.25,2.13,1.3,.224,.07,"58626b")
	box(0,2.42,2.29,5.61,.18,.89,IRON)
	box(0,2.31,2.61,3.45,.08,.16,MILK,2)
	for k in range(2):
		var x=side*(2.53-k*.28)
		box(x,h*.5,2.27,.18,h,.18,"b36738",1)
		for j in range(5):
			box(x,.45+j*.91,2.27,.24,.09,.24,IRON)
	if slot!=1:
		box(-side*1.4,h+.84,-.85,.78,3.01,.87,wall)
		box(-side*1.4,h+2.39,-.85,.95,.24,1.02,IRON)
