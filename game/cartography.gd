extends "res://game/blocks.gd"
# Maquetes em relevo da central. Posições em metros, norte para cima.
const SEAS=["102c3d","103342","173748"]
const SOIL=[["285242","326149","416743","47754e"],["643f35","895038","996044","875737"],["395564","57777e","8babb2","b0c3c7"]]
const TILE=["a83b28","284755","305158"]
const ATLAS=[Vector2(-393,-128),Vector2(-10,-177),Vector2(394,-111),Vector2(406,151),Vector2(11,106),Vector2(-375,160)]
var rng=RandomNumberGenerator.new()

func sea():
	box(0,-19,0,2100,16,1600,"0a2232")
	for i in range(1800):
		box(rng.randf_range(-684,684),-10.8,rng.randf_range(-480,480),rng.randf_range(2,17),.24,1.1,SEAS[i%3],2)

func pine(x,y,z,k):
	var r=rng.randf_range(2.0,4.4)
	box(x,y+r,z,1.3,r*2.4,1.3,"3a2e28")
	for i in range(3):
		box(x,y+r*(2+i),z,r*(2-i*.45),r*1.2,r*(2-i*.45),"afc6cb" if k==2 and i==2 else ["163c39","21503d","326345"][i])

func terrain(x,z,cell,k,n):
	var y=snappedf(clampf(n*8,-5.5,6.0),1.5)
	var tone=Color(SOIL[k][clampi(roundi(n*2+1.5),0,3)]).lightened(rng.randf_range(0,.05))
	box(x,(y-16)*.5,z,cell+.14,16+y,cell+.14,tone)
	if rng.randf()<.084:
		for j in range(2):
			pine(x+rng.randf_range(-3,3),y,z+rng.randf_range(-4,4),k)

func town(p,k,radius,level=0):
	var tint=["a56039","754136","5c7482"][k]
	var kind=posmod(roundi(p.x*.41+p.y*.33),4)
	for i in range(27+level*6):
		var a=i*2.4
		var r=radius*sqrt(float(i)/31)
		var x=p.x+cos(a)*r*1.14
		var z=p.y+sin(a)*r*.92
		var h=rng.randf_range(5,12+3*kind)+level*1.6
		var w=radius*.265
		box(x,0,z,w+2.1,9,w+2.3,"33353c")
		box(x,4+h*.5,z,w,h,w,tint)
		for n in range(3):
			box(x,4.4+h+n*1.8,z,w*(1.15-n*.27),1.96,w*(1.15-n*.27),TILE[k] if i%3 else ["693832","235058","9b6742","525556"][kind])
		for dx in [-1,1]:
			for j in range(1,ceili(h/4)):
				box(x+dx*w*.24,4+j*4,z+w*.5,w*.23,2.12,.62,"ffbb59" if j%2 else "ffda8e",2)
	if radius>=36 and k==1:
		for i in range(3):
			var x=p.x-16+i*14
			for j in range(7-i):
				box(x,7+j*7,p.y,8,7.1,8,"823f33" if j%2 else "ddb482")
			box(x,53-i*7,p.y,10,1.5,10,"ff9844",2)
	elif radius>=36 and k==0:
		for j in range(4):
			box(p.x,12+j*10,p.y,23-j*4,9,23-j*4,"813121")
			box(p.x,13+j*10,p.y,24-j*4,4,24-j*4,"ffba60",2)
			box(p.x,18+j*10,p.y,35-j*5,3,35-j*5,"244248")
		box(p.x,54,p.y,2,14,2,"eeae64")
	elif radius>=36:
		box(p.x,22,p.y,12,43,11,"87644e")
		for n in range(6):
			box(p.x,44+n*2,p.y,16-n*2.3,2.24,16-n*2.3,TILE[k])
		box(p.x,39,p.y+5.7,6,6,.55,"ffcc80",2)
	lamp(p.x,22,p.y+14,"ffa553",3,74)

func peak(p,k):
	for j in range(22):
		var x=p.x+rng.randf_range(-37,37)
		var z=p.y+rng.randf_range(-32,32)
		var height=rng.randi_range(3,8)
		for t in range(height):
			var w=21-1.76*t
			box(x,t*5.4+2,z,w,6.1,w,["44444a","625144","596673"][k] if t<height-2 else "ccd8d7" if k==2 else "817367")

func district(b,d):
	rng.seed=2312+d.chapter
	sea()
	var field=d.terrain_noise()
	var k=b.biome()
	for x in range(-670,671,10):
		for z in range(-430,421,10):
			var n=field.get_noise_2d(x,z)
			if d.on_land(x,z,n):
				terrain(x,z,10,k,n)
	for j in range(d.first,3):
		peak(d.ridge(j),k)
		town(d.village(j),k,19)
	for i in range(d.first,4):
		for v in ([1] if i==d.first or i==3 else [0,1,2]):
			town(d.center(i,v),k,42 if i==3 or i==d.first else 32,b.prosperity(d.city(i,v)))
	finish()

func globe(b):
	rng.seed=931
	sea()
	var field=FastNoiseLite.new()
	field.frequency=.007
	for k in range(3):
		var cx=(k-1)*400
		for x in range(-211,212,9):
			for z in range(-340,331,9):
				var n=field.get_noise_2d(x+cx,z)
				var shore=Vector2(x/174.0,z/296.0).length()
				if k==0:
					shore=minf(Vector2((x+41)/132.0,(z+102)/154.0).length(),Vector2((x-26)/148.0,(z-140)/136.0).length())
					shore=minf(shore,Vector2((x+111)/48.0,(z-88)/59.0).length())
				elif k==1:
					shore=Vector2((x+z*.16)/153.0,z/315.0).length()
					if absf(z+22+sin(x*.026)*26)<10:
						continue
				else:
					shore=Vector2((x+46*sin(z*.016))/155.0,z/289.0).length()
					shore=minf(shore,Vector2((x-145)/47.0,(z-132)/93.0).length())
				if shore<.98+n*.32:
					terrain(cx+x,z,9,k,n)
		if k==0:
			peak(Vector2(cx-99,-66),k)
		elif k==1:
			for i in range(3):
				peak(Vector2(cx-99+i*87,-95+i*7),k)
		else:
			for i in range(5):
				peak(Vector2(cx-81+i*32,83-i*48),k)
	for i in range(6):
		town(ATLAS[i],b.BIOMES[i],46,2 if i<b.region+int(b.complete) else 0)
		var a=ATLAS[i]
		var v=ATLAS[(i+1)%6]-a
		var yaw=-v.angle()
		for j in range(1,40):
			var p=a+v*(j/40.0)
			box(p.x,8,p.y,v.length()/39,3,9,"3a3031",0,yaw)
			box(p.x,9.7,p.y,v.length()/41,1,2.4,"ffce79" if i<b.region+int(b.complete) else "8d8372",2,yaw)
			if j%3==0:
				box(p.x,0,p.y,5,18,7,"513c33")
	finish()
