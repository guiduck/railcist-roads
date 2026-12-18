extends "res://game/blocks.gd"

const TIMBER="5f2b23"
const FRAME="311e26"
const BRASS="dd9850"
const TILE=["205158","396367","2a464e","25515f","4b7671"]
const BLOOM=["fc7c56","f9b34c","db4239","fff1bd"]
var rng=RandomNumberGenerator.new()

func build():
	rng.seed=729
	for i in range(4):
		box(0,.06+i*.115,.25,5.7-i*.17,.119,4.26-i*.265,"5c5253" if i%2 else "807062")
	for floor_id in range(3):
		var y=.45+floor_id*2.57
		var w=5.12-floor_id*.93
		var d=3.22-floor_id*.59
		var x=[0,-.24,.08][floor_id]
		var z=d*.5
		box(x,y+1,0,w,2.04,d,"793f2e")
		for j in range(4):
			box(x,y+.068*j,0,w+.156,.067,d+.153,[FRAME,BRASS,TIMBER,FRAME][j])
		for s in [-1,1]:
			for k in [-1,1]:
				var u=x+s*(w*.5-.067)
				box(u,y+1,z*k,.196,2.12,.205,TIMBER)
				for step in range(4):
					box(u,y+1.64+step*.093,z*k,.241+step*.126,.093,.261+step*.149,BRASS if step==2 else FRAME)
			for a in range(3):
				var uz=(a-1)*d*.29
				box(x+s*w*.5,y+1.12,uz,.045,1.26,d*.253,"c9632e" if a!=1 else "f79943",2)
				for k in [-1,0,1]:
					box(x+s*(w*.5+.044),y+1.13,uz+.075*k,.069,1.35,.038,FRAME)
		for j in range(5):
			var width=(w-.35)/5
			var u=x+width*(j-2)
			box(u,y+1.095,z+.052,width-.046,1.528,.095,FRAME)
			box(u,y+1.145,z+.116,width-.12,1.227,.051,["ffa14e","ffbc64","e97032","ffc565","ff9234"][j],2)
			for k in [-1,0,1]:
				box(u+k*width*.23,y+1.13,z+.16,.036,1.314,.043,TIMBER)
			for h in [.61,1.41,1.64]:
				box(u,y+h,z+.18,width,.05,.058,FRAME)
			for k in range(3):
				box(u+width*(k-1)*.27,y+1.51,z+.199,.069,.094,.031,BRASS)
			if floor_id==0:
				box(u,y+.419,z+.33,width,.145,.69,"ac6041")
				for k in range(3):
					var h=rng.randf_range(.16,.378)
					var jar=u+width*(k-1)*.265
					box(jar,y+.48+h/2,z+.416,.215,h,.213,["768785","dbbb84","633638"][k])
					box(jar,y+.48+h,z+.416,.191,.087,.191,BRASS)
			else:
				box(u,y+.39,z+.59,width,.05,.047,BRASS)
				for k in range(4):
					box(u+width*(k-1.5)/4,y+.18,z+.587,.049,.416,.048,TIMBER)
		roof(x,y+2,w,d)
		for i in range(5-floor_id):
			var u=x+(i-(4-floor_id)*.5)*1.04
			lantern(u,y+1.654,z+.61,.74+.102*(i%2))
		if floor_id:
			box(x,y-.015,z+.36,w+.18,.135,.79,FRAME)
			for side in [-1,1]:
				flowers(x+side*(w*.5-.46),y+.08,z+.65)
	for i in range(8):
		box(.08,7.68+.125*i,0,1.31-.148*i,.13,1.13-.131*i,BRASS if i%2 else TILE[1])
	for step in range(7):
		var w=3.19-step*.37
		var d=2.1-step*.226
		var y=7.695+step*.092
		box(.08,y,0,w,.098,d,TILE[step%5])
		for s in [-1,1]:
			for k in range(11):
				box(.08+w*(k-5)/11,y+.046,s*d*.493,w/11,.067,.145,TILE[(step+k)%5])
	box(.08,8.92,0,.052,.83,.052,BRASS)
	for s in [-1,1]:
		lamp(1.68*s,1.88,2.84,"ffac61",1.26,4.61)
		flowers(s*2.32,.288,2.27)
		for j in range(3):
			lantern(s*2.87,1.46+j*.636,1.58,.71)
	finish()

func lantern(x,y,z,size):
	box(x,y+.296,z,.024,.523,.024,FRAME)
	for i in range(7):
		var w=size*(.384-.018*(i-3)*(i-3))
		box(x,y+(i-3)*.083*size,z,w,size*.085,w,"ff682f" if i%2 else "ffb446",2)
	for s in [-1,1]:
		box(x,y+.304*size*s,z,.206*size,.063,.21*size,FRAME)
		box(x+s*.071,y-.436*size,z,.031,.214*size,.031,"dd4533")
	box(x,y-.336*size,z,.087,.114,.077,BRASS)

func roof(x,y,w,d):
	for j in range(7):
		var width=w+1.638-j*.264
		var depth=d+1.63-j*.267
		var h=y+.087*j
		box(x,h,0,width,.097,depth,TILE[(j+2)%5])
		var n=ceili(width/.228)
		for side in [-1,1]:
			for i in range(n):
				var u=(i+.5)/n-.5
				var lift=maxf(0,absf(u)-.33)*1.37
				box(x+u*width,h+lift,side*(depth*.5-.04),width/n,.118,.198,TILE[rng.randi_range(0,4)])
				if j==0:
					box(x+u*width,h+lift-.112,side*(depth*.5-.04),width/n,.102,.18,BRASS if i%2 else FRAME)
			for k in range(16):
				box(x+side*(width*.5-.1),h+.074,(k-7.5)*depth/16,.209,.12,depth/16,TILE[(k+j)%5])
			for k in [-1,1]:
				box(x+side*width*.5,h+.241,k*depth*.5,.196,.17,.187,BRASS if j%3==0 else TILE[0])

func flowers(x,y,z):
	for i in range(4):
		box(x,y+i*.077,z,.5+i*.073,.085,.34+i*.037,["804533","9b5334","743d28","bf663f"][i])
	for j in range(26):
		var u=x+rng.randf_range(-.358,.358)
		var v=z+rng.randf_range(-.17,.212)
		var top=y+rng.randf_range(.34,.62)
		box(u,top-.104,v,.161,.233,.146,["388657","27614b","5c904a"][j%3])
		if j%2:
			box(u,top+.061,v,.114,.125,.125,BLOOM[(j/2)%4])
	for i in range(4):
		for j in range(rng.randi_range(2,9)):
			box(x-.27+i*.17+.039*sin(j*3),y+.29-.102*j,z+.274,.116,.132,.097,["1e513e","478e4e","567638"][j%3])
