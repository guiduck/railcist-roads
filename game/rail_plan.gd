extends RefCounted
# Plano e viagem usam metros no mesmo referencial. Z=0 no mapa é Z=-900 na linha.
const WIDTH=340.0
const LIMIT=241.0
const EDGE=62.0
const SIGNALS=3200
const EXTRA_TOWNS=[
	[["Jade","Porto Ipê","Salina"],["Bambu","Cedro","Anil"]],
	[[],["Forja","Pedra","Argila"]],
	[["Névoa","Pontal","Lago"],["Gelo","Pinhal","Mina"]],
	[["Luar","Passo","Vento"],["Monte","Rios","Borda"]],
	[[],["Aço","Ponte","Silo"]],
	[["Porto","Jardim","Cais"],["Lima","Estrela","Mata"]]
]
const VILLAGES=[
	["Lótus","Duna","Figo"],["Canal","Ouro","Barro"],["Abrigo","Pinho","Nuvem"],
	["Vela","Neve","Alce"],["Sal","Trigo","Cobre"],["Cana","Mel","Rosa"]
]
const RELIEF=[
	[38,-12,20,-32],[-32,34,-28,15],[34,-25,15,51],
	[-44,31,12,-20],[26,-34,32,-15],[-12,43,-22,25]
]
var chapter=0
var first=0
var terminals=[]
var choices=[1,1,1,1]
var knots=[[],[],[]]
var signals=false
var history=[]
var tracks=[]
var minutes=[]
var premiums=[]
var served=[]
var cuts=[]
var length=0
var cost=0

func setup(book):
	chapter=book.region
	first=3-book.legs()
	terminals=book.zone()[4].duplicate()
	signals=book.project.get("signals",false)
	if book.project.is_empty():
		for i in range(first+1,3):
			choices[i]=-1
	elif book.project.has("map"):
		choices=book.project.map.choices.duplicate()
		knots=book.project.map.knots.duplicate(true)
	recalculate()

func connected(j):
	return choices[j]>=0 and choices[j+1]>=0

func city(i,pick_value=-1):
	if i<=first or i==3:
		return terminals[i]
	if pick_value<0 and choices[i]<0:
		return "?"
	return EXTRA_TOWNS[chapter][i-1][choices[i] if pick_value<0 else pick_value]

func center(i,pick_value=-1):
	var choice=choices[i] if pick_value<0 else pick_value
	var z=RELIEF[chapter][i] if choice in [-1,1] else (-169 if choice==0 else 181)+RELIEF[chapter][i]*.3
	return Vector2((i-(3+first)*.5)*WIDTH,z)

func terrain_noise():
	var field=FastNoiseLite.new()
	field.seed=813+119*chapter
	field.frequency=.005
	return field

func river(z):
	return center(1).x+150+14*sin(z*.015+chapter)

func on_land(x,z,n):
	var reach=absf(center(3).x)
	var rim=absf(z)+maxf(0,absf(x)-reach)*1.24
	if first==1 and x< -reach:
		# O pátio de manobra a oeste fica fora da concessão.
		return x>=-735+22*n and absf(z)<maxf(81,316+(x+reach)*.94)+22*n
	return rim<=352+76*n and absf(x)<=reach+76+24*n and absf(x-river(z))>=12

func village(j):
	return Vector2(center(j).x+WIDTH*.57,(-107 if (chapter+j)%2 else 111))

func ridge(j):
	return Vector2(center(j).x+WIDTH*.41,(37 if (chapter+j)%2 else -42))

func snapshot():
	return {"choices":choices.duplicate(),"knots":knots.duplicate(true),"signals":signals}

func remember():
	history.append(snapshot())
	if history.size()>80:
		history.pop_front()

func undo():
	if history.is_empty():
		return
	var s=history.pop_back()
	choices=s.choices
	knots=s.knots
	signals=s.signals
	recalculate()

func preset(kind):
	remember()
	choices=[1,1,1,1]
	knots=[[],[],[]]
	for j in range(first,3):
		if kind=="local":
			knots[j]=[village(j)]
		elif kind=="economy":
			var r=ridge(j)
			knots[j]=[Vector2(r.x,-signf(r.y)*35)]
	recalculate()

func segment(x):
	return clampi(floori((x-center(first).x)/WIDTH)+first,first,2)

func clamp_point(p,j):
	return Vector2(clampf(p.x,center(j).x+EDGE+14,center(j+1).x-EDGE-14),clampf(p.y,-LIMIT,LIMIT))

func put(p,j):
	var point=clamp_point(p,j)
	if point.distance_to(village(j))<17:
		point=village(j)
	for other in knots[j].duplicate():
		if absf(point.x-other.x)<24:
			knots[j].erase(other)
	knots[j].append(point)
	knots[j].sort_custom(func(a,b):return a.x<b.x)

# Tangentes horizontais nas duas agulhas. Os três ramais compartilham toda a parte editável.
func spine(j):
	var c=Curve3D.new()
	c.bake_interval=1.2
	var path=[center(j)+Vector2.RIGHT*EDGE]+knots[j]+[center(j+1)-Vector2.RIGHT*EDGE]
	for i in range(path.size()):
		var p=path[i]
		var a=path[maxi(0,i-1)]
		var b=path[mini(path.size()-1,i+1)]
		var t=Vector3.RIGHT
		if i>0 and i<path.size()-1:
			t.z=clampf((b.y-a.y)/(b.x-a.x),-1.6,1.6)
		c.add_point(Vector3(p.x,0,p.y),-t*minf(28,(p.x-a.x)*.37),t*minf(28,(b.x-p.x)*.37))
	return c

func recalculate():
	served=[false,false,false]
	cuts=[false,false,false]
	minutes=[0,0,0]
	premiums=[0,0,0]
	tracks=[null,null,null]
	length=0
	cost=1200+int(signals)*SIGNALS
	for j in range(first,3):
		if not connected(j):
			continue
		var c=spine(j)
		tracks[j]=c
		var town=village(j)
		var rock=ridge(j)
		served[j]=c.get_closest_point(Vector3(town.x,0,town.y)).distance_to(Vector3(town.x,0,town.y))<19
		cuts[j]=c.get_closest_point(Vector3(rock.x,0,rock.y)).distance_to(Vector3(rock.x,0,rock.y))<53
		var meters=ceili(c.get_baked_length()+2*EDGE)
		length+=meters
		cost+=meters*4+int(cuts[j])*420+int(served[j])*180
		minutes[j]=floori((meters-WIDTH)/65.0)
		premiums[j]=int(served[j])*4
		if j>first and choices[j]!=1:
			premiums[j]+=5 if choices[j]==0 else 3
			cost+=340 if choices[j]==0 else -200

func map_data():
	var names=terminals.duplicate()
	for i in range(first,4):
		names[i]=city(i)
	var data=snapshot()
	data.towns=names
	data.minutes=minutes.duplicate()
	data.premiums=premiums.duplicate()
	data.links=served.duplicate()
	data.length=length
	return data
