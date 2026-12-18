extends RefCounted
# Coordenadas locais dos três corredores de domínio ferroviário.
const SIGNAL_COST=3200
var signals=false
var rail_plan=null
const PRICE=6
const STATION=600
const CROSSING=350
const MERGE=Vector3(39,0,-43)
const PORT=Vector3(109,0,-25)
const TOWNS=["Ipê","Pomar","Cedro"]
var bases=[]
var zones=[]
var sites=[-1,-1]
var points=[[],[],[]]
var gates={}
var history=[]
var tool="stations"
var editing=true
var length=0
var extra=0
var paid=0
var baseline=0.0
var projected={}
var step=0

func setup(w):
	var nara=w.hub-w.trunk*130
	bases=[nara,PORT]
	zones=[[nara+w.trunk*20,w.depot_point-w.trunk*15,13.0],
		[w.depot_point+w.trunk*24,w.hub-w.trunk*19,9.5],
		[MERGE,Vector3(87,0,-25),13.5]]
	baseline=w.exit_dist[0]-w.origin_d

func site(k,i):
	var dir=(zones[0][1]-zones[0][0]).normalized() if k==0 else Vector3.RIGHT
	return bases[k]+dir*((i-1)*6.8 if i>=0 else 0.0)

func axis(k):
	return (zones[k][1]-zones[k][0]).normalized()

func span(k):
	return zones[k][0].distance_to(zones[k][1])

func world_point(k,u,v):
	var a=axis(k)
	return zones[k][0]+u*a+v*Vector3(-a.z,0,a.x)

func locate(p,margin=0.0):
	for k in range(zones.size()):
		var a=axis(k)
		var u=(p-zones[k][0]).dot(a)
		var v=(p-zones[k][0]).dot(Vector3(-a.z,0,a.x))
		if u>=-margin and u<=span(k)+margin and absf(v)<=zones[k][2]+margin:
			return [k,clampf(u,4.5,span(k)-4.5),clampf(v,-zones[k][2],zones[k][2])]
	return []

func remember():
	history.append([sites.duplicate(),points.duplicate(true),gates.duplicate(),tool,signals])

func undo():
	if history.is_empty():
		return
	var prev=history.pop_back()
	sites=prev[0]
	points=prev[1]
	gates=prev[2]
	tool=prev[3]
	signals=prev[4]

func choose(k,i):
	remember()
	sites[k]=i
	if ready():
		tool="rail"

func ready():
	return not sites.has(-1)

func suggest():
	remember()
	sites=[1,1]
	points=[[],[],[]]
	gates={}
	tool="rail"

func place(p):
	if not ready():
		return "Escolha um terreno em cada cidade primeiro."
	var spot=locate(p,1.5)
	if spot.is_empty():
		return "Clique numa faixa verde entre as cidades."
	var k=spot[0]
	var u=spot[1]
	remember()
	if tool=="crossing":
		if gates.has(k) and absf(gates[k]-u)<4.0:
			gates.erase(k)
		else:
			gates[k]=u
	else:
		for pt in points[k].duplicate():
			if absf(pt.x-u)<6.5:
				points[k].erase(pt)
				if absf(pt.y-spot[2])<1.7:
					return ""
		points[k].append(Vector2(u,spot[2]))
		points[k].sort_custom(func(a,b):return a.x<b.x)
	return ""

func add_nodes(curve,k):
	for pt in points[k]:
		var p=world_point(k,pt.x,pt.y)
		curve.add_point(p,-axis(k)*2.1,axis(k)*2.1)

func measure(w):
	var total=w.exit_dist[0]-w.origin_d
	length=ceili(total)
	extra=clampi(ceili((total-baseline-.1)/4.0),0,18)
	projected.clear()
	for k in gates:
		projected[k]=snap(w,k,gates[k])

func snap(w,k,u):
	var route=w.paths[0]
	var d=route.get_closest_offset(zones[k][0])
	var end=route.get_closest_offset(zones[k][1])
	for j in range(16):
		var mid=(d+end)*.5
		if (route.sample_baked(mid)-zones[k][0]).dot(axis(k))<u:
			d=mid
		else:
			end=mid
	return [route.sample_baked(d),(route.sample_baked(d+.1)-route.sample_baked(d-.1)).normalized()]

func total_cost():
	if rail_plan:
		return rail_plan.cost
	return (2-sites.count(-1))*STATION+(length*PRICE if ready() else 0)+gates.size()*CROSSING+int(signals)*SIGNAL_COST

func can_buy(book):
	if book.has_method("dwell"):
		return ready() and (not rail_plan or not rail_plan.choices.has(-1)) and book.cash+paid>=total_cost()
	return ready() and book.cash+paid-total_cost()>=(100-book.fuel)*4+80+(2-book.day)*(400+4*extra)
