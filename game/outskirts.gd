extends RefCounted
const Station=preload("res://game/station_style.gd")
const WALL=["ad7550","58717b","8d4736","884132"]
const ROOF=["754136","214653","31635d","204148"]
const INK="24242d"
const LIT="ffba60"
const WOOD="774632"

const FORECOURT=[
	["arvore","banca","mesas","jardim","banca","malas"],
	["malas","arvore","carga","banca","carga","jardim"],
	["carga","banca","arvore","malas","mesas","carga"],
	["jardim","mesas","banca","arvore","malas","jardim"]]

func build(h):
	h.rng.seed=49752+781*h.region_id
	for city in range(4):
		downtown(h,city)
	for segment in range(3):
		var access=h.sections[segment][0]
		var opposite=h.sections[segment][1]
		verges(h,access.paths[0],segment,access.keys_at[0],opposite.keys_at[0])

# Mais andares no centro, telhados e pátios baixos perto do maquinista.
func terrace(h,b,city,x,z,levels,span):
	var w=span
	var height=levels*2.51
	var palette=[WALL,["754031","ba643b","a05437","c37f4d"],["c6bea4","89b6ae","668888","96acbd"]][h.region_id]
	var walls=Color(palette[city]).darkened(h.rng.randf_range(.0,.34))
	b.box(x,height*.5-.25,z,w,height+.5,w*.78,walls)
	b.box(x,.21,z,w+.24,.51,w*.79,"514549")
	var front=z+.39*w
	for storey in range(levels):
		var y=storey*2.51
		b.box(x,y+2.4,z,w+.25,.17,w*.78+.3,INK)
		for j in [-1,0,1]:
			var wx=x+j*w*.29
			var lit=h.rng.randf()>.47
			b.box(wx,y+1.27,front,w*.197,1.43,.17,INK)
			b.box(wx,y+1.27,front+.096,w*.16,1.27,.11,h.pick(["ffc573","d88642","ed9e53"]) if lit else "283042",2 if lit else 0)
			b.box(wx,y+1.27,front+.17,.076,1.29,.09,WOOD)
			b.box(wx,y+.57,front+.11,w*.231,.1,.34,"b07a55")
			if city==2:
				b.box(wx,y+2,front+.08,w*.224,.16,.25,"b08563")
		for side in [-1,1]:
			b.box(x+side*w*.5,y+1.4,z,.11,.91,.77,"fcb65e" if storey%2 else "303646",2 if storey%2 else 0)
	roof(b,city,x,height,z,w)
	if city==2:
		b.box(x-w*.31,height+.84,z-.62,.73,2.46,.62,"773830")
		b.box(x-w*.31,height+2.07,z-.62,.88,.22,.74,"46383c")
	if levels==1 and city in [1,2] and h.rng.randf()<.55:
		b.box(x,1.01,front+.21,w*.54,2.07,.19,INK)
		for j in range(10):
			b.box(x,.13+j*.189,front+.337,w*.49,.153,.114,"396276" if city==1 else "905137")
		b.box(x,2.16,front+.58,w*.77,.119,.94,"342f36")
		b.box(x,2.03,front+.71,w*.25,.12,.093,"ffce78",2)
		for j in range(3):
			b.box(x+w*.34,j*.54+.29,front+.58,.61,.51,.72,["b46230","734734","bf8954"][j])
	elif levels==1:
		for j in range(8):
			var shade="ecc486" if j%2==1 else Station.ENAMEL[city]
			b.box(x+(j-3.5)*w*.114,2.16,front+.64,w*.117,.16,1.36,shade)
			b.box(x+(j-3.5)*w*.114,1.98,front+1.29,w*.117,.31,.09,shade)
		b.box(x,.47,front+1.06,w*.9,.89,.64,WOOD)
		for j in range(9):
			b.box(x+(j-4)*w*.09,1,front+1.08,w*.084,.19,.45,h.pick(["df9c40","a82b25","849142"]))
		b.box(x,1.96,front+1.21,w*.68,.06,.061,"ffe08c",2)

static func roof(b,city,x,y,z,w):
	match city:
		0:
			b.box(x,y+.12,z,w+.33,.24,.87*w,"904732")
			for side in [-1,1]:
				b.box(x,y+.41,z+side*w*.41,w,.46,.17,"c88252")
				b.box(x+side*w*.475,y+.41,z,.18,.46,.82*w,"c88252")
			for k in range(5):
				var width=w*(.34-.059*k)
				b.box(x-w*.2,y+.31+.244*k,z,width,.26,width,"b87836" if k==0 else "31817f")
			for k in range(5):
				b.box(x+w*.22,y+.38+k*.21,z-.37,w*.255,.21,w*.25,"24323e" if k%2 else "394a56")
		1:
			for layer in range(9):
				var width=w*(1.09-layer*.117)
				b.box(x,y+.14+layer*.228,z,width,.237,w*.87,"244553" if layer%2 else "356172")
				for s in [-1,1]:
					b.box(x+s*(width*.5-.11),y+.14+layer*.228,z+w*.438,.32,.243,.13,"d8ba97")
			b.box(x,y+.75,z+w*.438,w*.26,.64,.18,"152336")
			for k in range(3):
				b.box(x,y+.53+k*.2,z+w*.46,w*.23,.13,.08,"f4ae5f",2)
		2:
			b.box(x,y+.14,z,w+.31,.25,w*.84,"392e33")
			for t in [-1,1]:
				for k in range(5):
					var u=x+t*w*.25+(k-2)*w*.1
					b.box(u,y+.24+.087*k,z,w*.105,.31+.174*k,w*.815,"375456")
					b.box(u,y+.37+.174*k,z,w*.11,.15,w*.89,"547574")
					if k:
						b.box(u,y+.24+.083*k,z+w*.414,w*.081,.15*k,.07,"ea9f47",2)
		3:
			for layer in range(6):
				var depth=w*(.97-.15*layer)
				var height=y+.15+layer*.205
				b.box(x,height,z,w+.72-layer*.11,.225,depth,"1b3d49" if layer%2 else ROOF[city])
				for s in [-1,1]:
					b.box(x+s*(w*.5+.21-layer*.068),height+.18,z,.25,.29,depth+.12,"b6763a")
			b.box(x,y+1.35,z,w+.43,.18,.29,"d89f60")
			for s in [-1,1]:
				b.box(x+s*w*.39,y-.55,z+w*.44,.42,.76,.43,"ed602c",2)

func park(h,b,i,x,z,s):
	b.box(x,-.15,z,s*.84,.44,s*.95,"3b4132")
	if i==0:
		h.palm(b,x,z,s)
	elif i==2:
		h.pine(b,x,z,s)
	else:
		b.box(x,1.07*s,z,.33,2.37*s,.29,WOOD)
		for j in range(4):
			h.leaves(b,Vector3(x+cos(j*2)*s,2.4*s+j*.35*s,z+sin(j*2)*s),1.45*s)

func downtown(h,i):
	var p=h.centers[i]
	var b=h.lot(p)
	var start=-18 if i==0 else -68
	var end=18 if i==3 else 68
	# Faixa de serviço contínua, com bueiros e lajes de cais.
	for side in [-1,1]:
		var z=side*11.9
		for x in range(start,end):
			if i==1 and side==1 and abs(x)>26:
				continue
			b.box(x,-.03,z,1.015,.151,2.12,h.pick(["4a4446","424249","383843"]))
			b.box(x,.11,z-side*1.13,.97,.22,.22,"928372" if x%5 else "625952")
			if x%8==0:
				for k in range(6):
					b.box(x+(k-3)*.123,.054,z-side*.76,.069,.027,.42,INK)
			if x%11==0:
				b.box(x,.39,z+side*.79,2.4,.19,.57,WOOD)
				for d in [-1,1]:
					b.box(x+.85*d,.21,z+side*.79,.16,.34,.54,INK)
	for x in range(start+4,end-1,7):
		terrace(h,b,i,x,-22.4-h.rng.randf_range(.0,2.4),h.rng.randi_range(2,5) if abs(x)<32 else h.rng.randi_range(1,3),6.16)
		if i!=1 or abs(x)<23:
			if abs(x)%3==0 or abs(x)>56:
				park(h,b,i,x,16.1,h.rng.randf_range(.54,.91))
			else:
				terrace(h,b,i,x,19+h.rng.randf_range(0,1.8),1 if abs(x)>30 else 2,5.45)
	for x in range(-15,16,6):
		if x<start+2 or x>end-2:
			continue
		terrace(h,b,i,x,-16.31,h.rng.randi_range(1,3),5.47)
		match FORECOURT[i][int((x+15)/6)]:
			"arvore": park(h,b,i,x,8.37,.79)
			"banca": h.kiosk(p+Vector3(x,0,8.45),PI,Station.ENAMEL[i] if x<0 else "247975")
			"jardim": garden(h,b,i,x)
			"mesas": cafe(b,i,x)
			"malas": trolley(b,x)
			"carga": freight(b,i,x)
	Station.board(b,i,0,-1.87,h.towns[i])
	for sign_x in [-1,1]:
		if (sign_x==-1 and i==0) or (sign_x==1 and i==3):
			continue
		# Conectar a plataforma à praça e continuar depois da última loja.
		for x in [29,34,62,68]:
			terrace(h,b,i,sign_x*x,-9.34,1,4.61)
		for x in [20,27,34,39,56,61,66]:
			var z=8.35 if x<30 else 14.44
			if i!=1 or x<30:
				park(h,b,i,x*sign_x,z,.69 if x>30 else .57)
		Station.board(b,i,sign_x*59.55,-4.38,h.towns[i])
		h.glow(p+Vector3(sign_x*59.55,.05,-3.46),5.8,3.44,"ffac5b47",true)
		for x in [15,24,28,61,68]:
			var z=-5.5 if x<28 else -6.75
			var dx=sign_x*x
			b.box(dx,1.92,z,.108,3.9,.11,INK,1)
			b.box(dx,3.77,z+.31,.18,.17,.74,INK,1)
			b.box(dx,3.57,z+.64,.28,.38,.27,LIT,2)
			if x==28 or x==68:
				b.lamp(dx,3.25,z+.53,"ff9c49",2.1,6.8)
				h.glow(p+Vector3(dx,.048,z+1.5),4.4,6.5,"ffaf535f",true)
			if i==3:
				for j in range(4):
					b.box(dx,2.7+j*.19,z+.51,.56,.2,.59,"ff4a16" if j%2==0 else "ff8324",2)
				b.box(dx,2.45,z+.51,.086,.33,.09,LIT)
		district(h,b,i,sign_x)
	b.finish()
	h.crowd(p+Vector3(-13,.08,6.04),p+Vector3(13,.08,6.04),7,i)

func garden(h,b,i,x):
	for layer in range(4):
		b.box(x,.07+.099*layer,8.5,4.46-.19*layer,.115,2.8-.18*layer,"66534a" if layer%2 else "40373b")
	b.box(x,.49,8.5,3.86,.19,2.23,"475639")
	for k in range(7):
		var u=x+(k-3)*.47
		h.leaves(b,Vector3(u,.86,8.5),.43)
		b.box(u,.95,9.05,.16,.13,.14,"ed768f" if k%2 else "e6ae45")
	for d in [-1,1]:
		var u=x+1.61*d
		b.box(u,1.37,8.6,.12,2.16,.12,INK)
		b.box(u,2.07,8.6,.52,.69,.52,"ff6026" if i==3 else LIT,2)
		for k in range(3):
			b.box(u,2.46+.09*k,8.6,.83-.23*k,.109,.83-.23*k,ROOF[i])
	h.glow(h.centers[i]+Vector3(x,.06,8.5),6.4,4.3,"ff9b3a62",true)

func cafe(b,i,x):
	for side in [-1,1]:
		var u=x+1.35*side
		var shade=Station.ENAMEL[i] if side==1 else "d79634"
		b.box(u,1.3,8.5,.071,2.61,.073,WOOD)
		b.box(u,.85,8.5,1.16,.112,1.14,"bc7246")
		for k in range(5):
			var w=2.37-.425*k
			b.box(u,2.18+.12*k,8.5,w,.125,w,shade if k%3!=1 else "eebd83")
		for d in [-1,1]:
			b.box(u,.26,8.5+.88*d,.53,.49,.408,WOOD)
			b.box(u+.274*d,1.01,8.52,.169,.2,.16,"ffe2ad")
		b.box(u,2.04,8.58,.18,.23,.166,LIT,2)

func trolley(b,x):
	for side in [-1,1]:
		for d in [-1,1]:
			b.box(x+side*1.26,.24,8.42+d*.61,.42,.449,.14,INK)
			b.box(x+side*1.26,.24,8.42+d*.717,.21,.203,.095,"aa855e")
		b.box(x-1.65,.9,8.42+side*.615,.099,1.32,.1,INK)
	b.box(x-1.65,1.54,8.42,.12,.11,1.44,WOOD)
	b.box(x,.502,8.42,3.66,.2,1.59,"a66139")
	for j in range(4):
		for k in range(1+j%3):
			var u=x-1.14+j*.821
			var y=.852+k*.51
			b.box(u,y,8.42,.784,.481,.98,["805339","327070","923540","ce8e32"][(j+k)%4])
			for d in [-1,1]:
				b.box(u+d*.23,y,8.42,.061,.492,.992,"dcb079")
			b.box(u,y,8.93,.156,.083,.055,INK)

func freight(b,i,x):
	for n in range(5):
		b.box(x,.084,7.69+n*.43,4.52,.19,.4,WOOD)
	for j in range(3):
		for layer in range(1+posmod(j+int(x),3)):
			var u=x+(j-1)*1.36
			var y=.554+layer*.775
			b.box(u,y,8.5,1.29,.75,1.86,"2a6573" if i==1 else "804438")
			for k in range(4):
				b.box(u,y-.24+k*.165,9.46,1.18,.142,.077,"337e8c" if i==1 else "a25f3a")
			for d in [-1,1]:
				b.box(u+d*.394,y,8.5,.08,.767,1.99,INK)
			b.box(u,y+.132,9.53,.28,.204,.056,"fff0bc")

func district(h,b,i,s):
	var x=63*s
	if i==0:
		for n in range(4):
			h.palm(b,x-n*s*4.6,-18,1.14+n*.09)
		for n in range(30):
			var y=4.29-.74*absf(sin(n*PI/15))
			var u=s*(30+n*.54)
			b.box(u,y,-5.9,.55,.07,.066,WOOD)
			b.box(u,y-.27,-5.9,.39,.5,.062,["8e232f","ed8c35","34948c"][n%3])
			b.box(u,y-.53,-5.9,.14,.09,.059,LIT,2)
	elif i==1:
		# Guindaste sobre o cais e escada de acesso à cabine.
		for d in [-1,1]:
			b.box(x+d*.7,3,16,.29,6.3,.39,"ac5626")
		for j in range(13):
			b.box(x, .36+j*.39,16,1.28,.085,.18,INK)
		b.box(x,5.23,16,2.57,1.83,1.68,"b96a32")
		b.box(x,5.53,16.88,2.11,.63,.08,LIT,2)
		for hgt in [6.4,7.34]:
			b.box(x-s*2,hgt,16,9.3,.23,.49,"c47b38")
		for j in range(12):
			b.box(x+s*(2.37-j*.8),6.9,16,.126,.92,.21,INK)
		b.box(x-6*s,5.1,16,.074,3.09,.077,INK)
		b.box(x-6*s,3.52,16,.41,.4,.34,"d29950")
	elif i==2:
		for idx in range(2):
			var u=x+s*(idx*2.21+1)
			for j in range(16-idx*4):
				var w=1.48-j*.041
				b.box(u,.46+j*.92,-16,w,.93,w,"894331" if j%5 else "af795b")
			b.box(u,14.71-idx*3.68,-16,1.28,.42,1.28,INK)
			b.box(u,15.06-idx*3.68,-16,.2,.24,.2,"ff4e20",2)
		for j in range(4):
			b.box(x-3*s,2.52+j*.27,-13.39,10.4,.235,.28,"a56c38",1)
	else:
		for level in range(3):
			var w=5.67-level*.84
			var y=4.3+level*2.9
			b.box(x,y-1.3,-15,w-1,3.35,w-1,"992f27")
			b.box(x,y-.92,-15+(w-1)*.5,w-1.44,1.11,.16,"ff9a40",2)
			for j in range(-3,4):
				b.box(x+j*(w-1.33)/7,y-.92,-15+(w-1)*.5+.09,.09,1.16,.09,WOOD)
			for j in range(6):
				b.box(x,y+j*.19,-15,w-j*.44,.198,w-j*.44,"bb7b3c" if j==0 else "124349")
		b.box(x,11.8,-15,.18,2.7,.18,"db9c53")

func verges(h,c,j,start,end):
	var mid=c.sample_baked((start+end)*.5)
	var b=h.lot(mid)
	var prev=null
	var count=ceili((end-start)/.52)
	for r in range(count+1):
		var d=lerpf(start,end,r/float(count))
		var from_edge=minf(d-start,end-d)
		var town=j if d-start<end-d else j+1
		var p=c.sample_baked(d)-mid
		var dir=(c.sample_baked(d+.2)-c.sample_baked(d-.2)).normalized()
		var normal=dir.cross(Vector3.UP)
		var a=-atan2(dir.z,dir.x)
		var rural=smoothstep(0,32,from_edge)
		var bridge=j==1 and absf(p.x)<22
		if bridge:
			if r%12==0:
				b.box(p.x,-.97,p.z,1.38,1.5,5.11,"4e4240",0,a)
			continue
		# Lastro, drenos e capim se intercalam antes e depois da periferia.
		for sign_z in [-1,1]:
			var q=p+normal*sign_z*1.77
			b.box(q.x,-.09,q.z,.58,.16,1.34,h.pick(["47403d","383839","4e4b48","323139"]),0,a)
			for pebble in range(3):
				var rock=p+normal*sign_z*h.rng.randf_range(1.36,2.67)
				b.box(rock.x,.019,rock.z,.17,.079,.196,h.pick(["6f6251","474039","33353b"]),0,a)
			var verge=p+normal*sign_z*(3.2+1.45*rural+sin(r*.15)*.27)
			if h.rng.randf()<.29+.51*rural:
				for idx in range(5):
					var pos=verge+normal*h.rng.randf_range(-1.1,1.1)
					var size=h.rng.randf_range(.13,.48)
					b.box(pos.x,size*.36,pos.z,.22,size,.18,h.pick(["607140","546344","36472f","234036"]),0,a)
					if idx==1 and r%4==0:
						b.box(pos.x,size*.83,pos.z,.108,.142,.115,"e2a94c")
			if from_edge<24 and r%17!=0:
				var fence=p+normal*sign_z*4.42
				if r%4==0:
					b.box(fence.x,.42,fence.z,.15,1.11,.17,WOOD,0,a)
				for y in [.28,.7]:
					b.box(fence.x,y,fence.z,.573,.106,.116,"88553d",0,a)
			if r%8==2 and from_edge>8:
				var soil=p+normal*sign_z*h.rng.randf_range(6.9,9.3)
				var closest=c.get_closest_point(soil+mid)-(soil+mid)
				if closest.length()<5.6 or (j==1 and absf(soil.x)<21):
					continue
				if sign_z<0 and from_edge<26 and r%16==2 and not (j==1 and absf(p.x)<27):
					terrace(h,b,town,soil.x,soil.z,1,3.54)
				elif h.rng.randf()<.78:
					park(h,b,town if from_edge<23 else [0,1,2][j],soil.x,soil.z,h.rng.randf_range(.52,.91))
		if r%20==0:
			var pole=p-normal*5.5
			b.box(pole.x,2.57,pole.z,.163,5.34,.17,WOOD)
			b.box(pole.x,4.84,pole.z,.174,.139,1.47,INK)
			for dk in [-.55,.55]:
				var cap=pole+Vector3(0,5.02,dk)
				b.box(cap.x,cap.y,cap.z,.17,.28,.17,"86aaa0")
				if prev!=null and prev.distance_to(pole)<15:
					h.cable(b,prev+Vector3(0,5.02,dk),cap,.54+.12*dk,.044)
			prev=pole
	b.finish()
