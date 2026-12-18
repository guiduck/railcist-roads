extends Node3D
const Blocks=preload("res://game/blocks.gd")
const Train=preload("res://game/train.gd")
const BROWN="463331"
const BLACK="19222b"
const BULB="ffca71"
const GLOW="fff1a4"
var rng=RandomNumberGenerator.new()
var walkers:=[]
var lamps:=[]
var frames:=0.0

func pick(values):
	return values[rng.randi_range(0,values.size()-1)]

func lot(at:=Vector3.ZERO,a:=0.0):
	var m=Blocks.new()
	add_child(m)
	m.position=at
	m.rotation.y=a
	return m

func floor_tile(at,w,d,angle=0.0,river=false):
	var inst=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(w,d)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://game/rain_ground.gdshader")
	mat.set_shader_parameter("canal",river)
	plane.material=mat
	inst.mesh=plane
	inst.position=at
	inst.rotation.y=angle
	add_child(inst)
	return mat

func glow(at,width,depth,col,wet=false):
	add_child(glow_plane(at,width,depth,col,wet))

func glow_plane(at,width,depth,col,wet):
	var p=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(width,depth)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://game/pool.gdshader")
	mat.set_shader_parameter("tint",Color(col))
	mat.set_shader_parameter("ripple",wet)
	plane.material=mat
	p.mesh=plane
	p.position=at
	return p

func cable(b,p,q,slack,width=.032,tint="171720"):
	var prev:Vector3=p
	for i in range(1,15):
		var t=i/14.0
		var cur=p.lerp(q,t)-Vector3.UP*slack*4*t*(1-t)
		var m=(prev+cur)*.5
		var v=cur-prev
		var basis=Basis.looking_at(v.normalized(),Vector3.UP)
		b.batches[0].append([Transform3D(basis.scaled_local(Vector3(width,width,v.length()+.018)),m),Color(tint)])
		prev=cur

func wire_run(pts):
	var b=lot()
	var last
	for p in pts:
		b.box(p.x,2.5,p.z,.13,5,.13,BROWN)
		b.box(p.x,4.72,p.z,1.12,.12,.12,BLACK)
		for s in [-1,0,1]:
			var n=p+Vector3(s*.38,4.8,.19*s)
			b.box(n.x,n.y,n.z,.14,.24,.14,"364550")
			if last!=null:
				cable(b,last+Vector3(s*.38,4.8,.19*s),n,.32+.12*s)
		last=p
	b.finish()

func tank(b,x,y,z,s):
	for i in range(9):
		var w=s*(.95 if i==0 or i==8 else 1.12 if i%2==0 else 1.06)
		b.box(x,y+s*(i+.5)*.16,z,w,s*.16,w,BLACK,1)
		b.box(x,y+s*(i+.5)*.16,z,w*.94,s*.16,w*.94,"24303c",1,.785)
	b.box(x,y+s*1.5,z,.51*s,.12*s,.51*s,BLACK)

func leaves(b,p,r):
	for i in range(28):
		var q=p+Vector3(rng.randf_range(-r,r),rng.randf_range(-r,r),rng.randf_range(-r,r))*.74
		var s=rng.randf_range(.25,.66)*r
		b.box(q.x,q.y,q.z,s,s,s,pick(["20382f","173b31","24503c","577039","3a5d39","294926"]))

func palm(b,x,z,s):
	b.box(x,s*2.45,z,.24*s,s*4.9,.24*s,"513b2d")
	for i in range(8):
		var angle=i*TAU/8+.123
		for j in range(9):
			var radius=s*(j+1)*.208
			var y=4.97+.71*sin(j*.51)-j*.036
			b.box(x+cos(angle)*radius,y*s,z-sin(angle)*radius,.38*s,.22*s,(.52-.028*j)*s,pick(["1b4c38","2e6440","204332","394d31"]),0,angle)

func house(pos,angle,floors,scale_factor=1.0,city=-1):
	var b=lot(pos,angle)
	b.scale=Vector3.ONE*scale_factor
	var plaster=pick(["a37454","7c6759","596770","68504d","47636a","997b58","a18469"])
	if city>=0:
		plaster=Color(preload("res://game/outskirts.gd").WALL[city]).lightened(.045*(floors%4))
	b.box(0,1.56*floors,0,5.42,floors*3.12,4.6,plaster)
	for floor_id in range(floors):
		var y=floor_id*3.12
		b.box(0,y+.14,0,5.64,.28,4.82,"484046")
		for j in range(3):
			b.box(0,y+2.842+j*.074,0,5.49+j*.126,.075,4.69+j*.103,["493036","b8804f","483940"][j])
		for j in range(19):
			b.box(-2.61+j*.29,y+2.765,2.437,.13,.16,.214,"794d36" if j%3 else "915839")
		for side in [-1,1]:
			b.box(side*2.58,y+1.6,2.34,.24,2.92,.2,plaster)
			for j in range(6):
				b.box(side*2.73,y+1+j*.18,.2,.07,.14,1.34,pick(["3c3337","231f26","483232"]))
		for x in [-1.75,0,1.75]:
			var lit=rng.randf()<.62
			var glass=pick([BULB,"e98636","ff9e47","a54d2f","ffdf8d"])
			b.box(x,y+1.54,2.32,1.27,1.79,.14,BROWN)
			b.box(x,y+1.54,2.41,1.095,1.6,.07,glass if lit else "192531",2 if lit else 1)
			for i in [-1,0,1]:
				b.box(x+i*.328,y+1.54,2.46,.045,1.64,.046,BLACK)
			b.box(x,y+1.95,2.46,1.11,.066,.05,BROWN)
			b.box(x,y+2.53,2.52,1.4,.13,.46,"493c3a")
			for k in range(5):
				b.box(x,y+2.57-k*.06,2.47+k*.102,1.485,.067,.136,["1c3941","2b5455","345361","25424c","955735"][k])
			for side in [-1,1]:
				for k in range(4):
					b.box(x+side*(.51-k*.052),y+2.039+k*.074,2.516,.144,.079,.1,"734630")
			if floor_id:
				b.box(x,y+.585,2.52,1.3,.124,.494,"70412e")
			if lit and rng.randf()<.61:
				b.box(x+.14,y+1.17,2.485,.33,.77,.11,"482922")
				b.box(x+.14,y+1.69,2.485,.24,.29,.13,"312022")
		if floor_id>0:
			b.box(0,y+.21,2.87,5.82,.26,1.2,"55515a")
			b.box(0,y+1.22,3.41,5.74,.074,.075,"382832",1)
			for i in range(25):
				b.box(-2.76+i*.23,y+.75,3.42,.045,.91,.053,"312836")
			for j in range(3):
				var x=rng.randf_range(-2.4,2.4)
				if rng.randf()<.7:
					b.box(x,y+.88,3.47,.52,.8,.081,pick(["8e3731","754e84","205569","dc8a48","ae9181"]))
				else:
					b.box(x,y+.54,3.13,.46,.47,.47,BROWN)
					leaves(b,Vector3(x,y+.96,3.21),.44)
	var h=floors*3.12
	if city>=0:
		preload("res://game/outskirts.gd").roof(b,city,0,h,0,5.59)
		b.finish()
		return
	b.box(0,h,0,5.68,.32,4.9,"39343b")
	b.box(0,h+.38,2.33,5.61,.47,.19,plaster)
	for s in [-1,1]:
		b.box(s*2.69,h+.33,0,.16,.43,4.56,plaster)
	# Telhado habitado, com claraboia, calhas e jardineiras suspensas.
	for j in range(15):
		var a=2.45-j*.34
		b.box(a,h+.623,2.33,.318,.113,.314,"5b4242" if j%2 else "885b43")
	for z in [-1.48,-.89,-.3,.29,.88]:
		b.box(1.08,h+.53,z,1.64,.57,.557,"634a3e")
		b.box(1.08,h+.831,z,1.58,.044,.512,"ffb756" if floors%2 else "325667",2)
		b.box(1.08,h+.889,z,.064,.081,.584,BLACK)
	for j in range(7):
		var y=h+1.46-.104*j
		b.box(1.08,y,-.21+j*.244,2.14,.117,.27,["21505a","2e6064","305158"][j%3])
		for k in [-1,1]:
			b.box(1.08+k*.95,y+.067,-.21+j*.244,.115,.09,.27,"b87437")
	for side in [-1,1]:
		b.box(2.51*side,h*.5,2.57,.079,h,.112,"322f34",1)
		for floor_id in range(floors):
			b.box(2.51*side,floor_id*3.12+.71,2.57,.15,.09,.14,"ba7741",1)
		for j in range(12):
			var x=side*(2.17-.17*(j%4))
			var y=h+.67-.127*(j/4)
			b.box(x,y,2.58,.21,.17,.23,["31533e","2e633f","5f793b"][j%3])
			if j%4==0:
				b.box(x,y+.066,2.731,.099,.12,.102,"db5e37" if j%3 else "ffb636")
	tank(b,-1,h+.2,.2,rng.randf_range(.84,1.28))
	b.box(1.72,h+.99,1.44,.052,2,.052,BLACK)
	b.box(1.72,h+1.8,1.44,1.13,.064,.051,BLACK)
	b.finish()

func kiosk(pos,angle,shade):
	var b=lot(pos,angle)
	for s in [-1,1]:
		b.box(1.48*s,1.14,.41,.072,2.49,.072,BROWN)
		b.box(1.48*s,1.14,-1,.072,2.49,.072,BROWN)
	b.box(0,.51,.28,3.22,.96,1.24,"73412b")
	b.box(0,1,.28,3.47,.12,1.39,"a06a3b")
	for j in range(17):
		b.box(-1.505+.188*j,.538,.915,.175,.779,.067,["854228","a75a37","723f2b"][j%3])
	for h in [.202,.825]:
		b.box(0,h,.977,3.29,.053,.083,"492931")
		for j in range(10):
			b.box(-1.46+.325*j,h,1.025,.031,.031,.014,"cea456")
	for side in [-1,1]:
		for k in range(4):
			b.box(1.57*side,.134+k*.196,.276,.11,.13,1.27,"b9824a")
	for n in range(10):
		var tint=shade if n%3 else Color(shade).lightened(.125)
		for j in range(5):
			b.box(-1.53+n*.34,2.6-.081*j,-1.1+j*.48,.35,.122,.49,tint)
		b.box(-1.53+n*.34,2.16,1,.347,rng.randf_range(.18,.4),.12,tint)
	for j in range(3):
		var x= (j-1)*1.025
		b.box(x,1.136,.49,.96,.175,.97,"a37041")
		var tint=["e55d14","7d9b28","d0321f"][j]
		for f in range(24):
			var v=Color(tint).lightened(rng.randf_range(0,.15))
			b.box(x+rng.randf_range(-.37,.37),rng.randf_range(1.26,1.42),rng.randf_range(.18,.81),.182,.19,.176,v)
		b.box(x,1.91,.41,.16,.24,.16,GLOW,2)
	b.lamp(0,1.84,1.16,"ff9e41",3.4,4.1)
	b.finish()
	glow(b.to_global(Vector3(0,.035,1.98)),2.2,4.1,"ff8c3a9d",true)
	lamps.append(b.to_global(Vector3(0,1.94,.51)))

func crowd(start,end,count,city):
	for j in range(count):
		var walker=preload("res://game/walker.gd").new()
		add_child(walker)
		walker.scale=Vector3.ONE*rng.randf_range(.8,.97)
		var id=walkers.size()+1
		var styles=walker.Clothes.STREETS[city]
		var role=styles[(id+city*3)%styles.size()]
		walker.build(j%3,j%3,false,"none",id,25+id%4*12,"",role)
		walker.scale*=Vector3(1.02+.06*(id%4),1.04+.045*(id%3),1.08)
		walker.start_angle=.33 if id%2 else -.42
		var offset=(end-start).normalized().cross(Vector3.UP)*rng.randf_range(-.53,.53)
		walkers.append([walker,start+offset,end+offset,TAU*(j+.12+rng.randf_range(-.11,.11))/count,rng.randf_range(.105,.198)])
	animate(0)

func animate(dt):
	frames+=dt
	for data in walkers:
		var person=data[0]
		var a=frames*data[4]+data[3]
		var direction=(data[2]-data[1])
		person.position=data[1].lerp(data[2],.5+.5*sin(a))
		var facing=atan2(direction.x,direction.z)+(PI if cos(a)<0 else 0.0)
		person.pose(dt,frames+data[3],sin(a)*direction.length()*.5,facing,0)
