extends "res://game/blocks.gd"
# Fachada em camadas. Os recuos separam o passeio, as vitrines e a galeria superior.
const FRAME="47252b"
const WOOD="854530"
const EDGE="e39349"
const TILE=["193d43","25515b","336067","294751","355859"]
const FRUIT=["ffaf28","c84f26","b3ac55","bd3151"]
const STONE=["44434b","5f5550","655951","504c4b"]
const CLOTH=["af4436","296477","be6932","942e38"]

func build(city,seed_value,levels=2):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value+553
	for step in range(4):
		box(0,.064+step*.124,.07,5.68-step*.19,.127,4.21-step*.35,STONE[step])
	for row in range(4):
		for col in range(13):
			box((col-6)*.416+row%2*.119,.012,2.21+row*.345,.409,.053,.338,STONE[rng.randi_range(0,3)])
	for h in range(levels):
		var base=h*2.63+.48
		var w=4.89-h*.59
		var depth=2.78-h*.48
		var z=depth/2
		var x=(1 if seed_value%2 else -1)*h*.24
		box(x,base+1.12,0,w,2.24,depth,WOOD)
		for j in range(5):
			var px=x+(j-2)*w/5
			var shade=["ffb451","ffda83","ff9b3e","ffcc71","ff9146"][rng.randi_range(0,4)]
			box(px,base+1.15,z+.03,w*.19,1.78,.14,FRAME)
			box(px,base+1.16,z+.11,w*.17,1.58,.045,shade if j!=seed_value%5 else "34282b",2)
			for n in [-1,0,1]:
				box(px+n*w*.044,base+1.16,z+.149,.041,1.61,.046,FRAME)
			for n in [.59,1.57,1.79]:
				box(px,base+n,z+.176,w*.19,.047,.042,FRAME)
			for n in range(3):
				box(px+(n-1)*.17,base+1.69,z+.196,.076,.077,.043,EDGE)
			if h:
				box(px,base+.68,z+.52,w*.2,.073,.11,EDGE)
				for t in [-1,0,1]:
					box(px+t*w*.063,base+.31,z+.52,.052,.65,.062,FRAME)
		for side in [-1,1]:
			var a=x+side*w*.49
			box(a,base+1,z+.11,.177,2.31,.27,FRAME)
			for n in range(5):
				box(a,base+1.76+n*.098,z+.16,.22+n*.121,.101,.31+n*.142,EDGE if n==2 else WOOD)
			for m in range(3):
				box(a+side*.075,base+1,(m-1)*depth*.259,.07,1.12,depth*.207,"dd7c39",2)
			for m in range(10):
				box(a+side*.112,base+1,(m-4.5)*depth*.081,.066,1.13,.041,FRAME)
		for n in range(6):
			var eave=z+.95-n*.145
			var width=w+1.07-n*.126
			var y=base+2.17+n*.108
			box(x,y,0,width,.115,eave*2,TILE[n%5])
			for side in [-1,1]:
				box(x,y+.043,side*eave,width,.105,.119,EDGE if n==0 else TILE[(n+2)%5])
				for r in range(3):
					box(x+side*(width/2-.11-.18*r),y+.073*(3-r),0,.185,.119,eave*2,TILE[(n+r)%5])
			for t in range(23):
				box(x+(t-11)*width/23.0,y+.077,eave-.055,.077,.079,.247,TILE[(t+n)%5])
		for j in range(21):
			box(x+(j-10)*w/21.0,base+2.055,z+.41,.119,.14,1.03,WOOD if j%2 else FRAME)
	for side in [-1,1]:
		for j in range(2):
			var x=side*(2.22-j*.57)
			box(x,2.26,2,.04,.94,.04,FRAME)
			for n in range(7):
				var r=.409-.032*abs(3-n)
				box(x,1.82+n*.103,2,r,.101,r,FRAME if n in [0,6] else "ff5523" if j else "ff9e2f",2)
			box(x,1.64,2,.061,.28,.054,EDGE)
		lamp(side*1.85,1.98,2.45,"ff8c39",1.45,4.4)
	box(0,.67,2.22,3.15,.72,.76,WOOD)
	for j in range(15):
		box((j-7)*.207,.68,2.62,.196,.63,.07,WOOD if j%2 else FRAME)
	for j in range(4):
		var x=(j-1.5)*.78
		box(x,1.046,2.24,.757,.138,.83,"d89253")
		for a in range(4):
			for b in range(3):
				box(x+(a-1.5)*.155,1.163+rng.randf_range(0,.088),2.23+(b-1)*.18,.141,.163,.144,FRUIT[(j+city)%4])
	for j in range(6):
		box((j-2.5)*.46,2.36,2.23,.441,.453+(j%2)*.09,.053,CLOTH[city])
		box((j-2.5)*.46,2.25,2.27,.395,.045,.023,"ffd682")
	finish()
