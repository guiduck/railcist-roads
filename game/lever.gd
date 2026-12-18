extends RefCounted
# O pivô é o mesmo nas duas cabines. As coordenadas são as do HUD (1600 x 900).
var pivot=Vector2(655,777)
const THROW=1.02
var grip=Rect2(578,695,154,110)
var angle=-THROW
var dragging=false
var moved=false
var start=Vector2.ZERO
var previous=-1
var changed_at=0
var from=0.0

func locked(g):
	return g.working and (g.book.failed or g.book.stopped)

func cancel():
	dragging=false
	moved=false
	previous=-1

func available(g):
	if g.working:
		return g.state in ["brief","depart","inspect","switch"] and not g.order_open and (g.state!="brief" or g.crew.shelter.changes.reading<0)
	if g.design.editing or (g.valley and g.state in ["post","fuel"]):
		return false
	return g.state in ["map","travel","post","fuel","approach","inspect","holding","switch"]

func input(g,e,free):
	if not free or not available(g) or locked(g):
		dragging=false
		return false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed and g.ui.at(e.position)=="crank":
			dragging=true
			moved=false
			start=e.position
			return true
		if dragging and not e.pressed:
			dragging=false
			var side=e.position.x-pivot.x
			if not moved and e.position.distance_to(start)<5:
				g.act("right" if g.active_book().selected==0 else "left")
			elif absf(side)>5:
				g.act("right" if side>0 else "left")
			previous=-1
			return true
	if e is InputEventMouseMotion and dragging:
		if not (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			dragging=false
			return true
		moved=moved or e.position.distance_to(start)>4
		if moved:
			var v=e.position-pivot
			angle=clampf(atan2(v.x,maxf(10,-v.y)),-THROW,THROW)
			if absf(v.x)>11 and int(v.x>0)!=g.active_book().selected:
				g.act("right" if v.x>0 else "left")
		return true
	return false

func draw(u,at=Vector2(655,777)):
	pivot=at
	grip.position=at-Vector2(77,82)
	var y=at.y-777
	var b=u.b
	var disabled=locked(u.game)
	var now=Time.get_ticks_msec()
	if previous!=b.selected:
		if previous<0:
			angle=THROW if b.selected else -THROW
		previous=b.selected
		changed_at=now
		from=angle
	if not dragging:
		angle=lerpf(from,THROW if b.selected else -THROW,smoothstep(0,144,now-changed_at))
	for k in range(2):
		var x=pivot.x-259+k*343
		var active=b.selected==k
		var label=b.lane(k) if u.game.working else ["Feira","Canal"][k]
		var risk=b.risk(k) if u.game.working else (0 if b.shield(k) else 1 if k==0 or b.cases else 2)
		var name=["left","right"][k] if not disabled else ""
		if name:
			u.targets.append([Rect2(x,y+701,175,105),name])
		var safe_choice=not risk and u.game.state in ["brief","inspect","switch"]
		var color_key=u.GOLD if active else u.GRAY if disabled else u.AQUA if safe_choice else u.BONE
		u.btn(name,x,y+710,175,51,"",1 if active else 3 if disabled else 5 if safe_choice else 0)
		var pin=Vector2(x+32,y+736)
		u.draw_circle(pin,16,color_key,active,-1 if active else 1.6,true)
		u.center(pin.x,pin.y+6,["A","D"][k],18,u.DARK if active else color_key)
		u.txt(x+56,y+742,label,19,color_key,null,111,HORIZONTAL_ALIGNMENT_CENTER)
		var status="Via livre" if risk==0 else "%d na via"%risk
		var color=u.AQUA if not risk else u.RED
		if u.game.state not in ["brief","inspect","switch","holding"]:
			status="Selecionada" if active else "Alternativa"
			color=u.GOLD if active else u.GRAY
		elif not u.game.working and risk:
			status="Até "+b.clock(b.WINDOWS[b.day][k].y)
		if u.game.working:
			status=b.formatted(b.arrival_time(k))+"   •   "+status
		u.center(x+87,y+791,status,16 if u.game.working else 17,color)
		if active:
			u.line(x+12,y+765,x+163,y+765,u.GOLD,3)
			u.draw_colored_polygon(PackedVector2Array([Vector2(x+80,y+765),Vector2(x+94,y+765),Vector2(x+87,y+772)]),u.GOLD)
	if not disabled:
		u.targets.append([grip,"crank"])
	var hot=not disabled and (dragging or grip.has_point(u.mouse))
	var metal=u.GRAY if disabled else u.GOLD if hot else Color("d79750")
	u.draw_arc(pivot,57,-2.7,-.44,45,Color("030c10"),21,true)
	u.draw_arc(pivot,68,-2.7,-.44,45,metal,2,true)
	for j in range(-6,7):
		var v=Vector2.UP.rotated(j*THROW/6)
		u.draw_line(pivot+v*49,pivot+v*(63 if j%3==0 else 56),metal,3 if j%3==0 else 1,true)
	var end=pivot+Vector2.UP.rotated(angle)*56
	var side=Vector2.RIGHT.rotated(angle)
	u.draw_line(pivot,end,Color("080f13"),18,true)
	u.draw_line(pivot,end,Color("86512f"),13,true)
	u.draw_line(pivot-side*2,end-side*2,metal,8,true)
	u.draw_line(pivot-side*4,end-side*4,Color("ffe0a0"),2,true)
	for r in range(4):
		u.draw_circle(pivot,[20,17,13,6][r],[u.DARK,metal,Color("523628"),u.BONE][r],true,-1,true)
	u.draw_line(pivot-Vector2(3,-1),pivot+Vector2(3,-1),u.DARK,2)
	u.draw_circle(end+Vector2(1,3),18,Color("03090b"),true,-1,true)
	u.draw_circle(end,16,metal,true,-1,true)
	u.draw_circle(end,13,u.GRAY if disabled else Color("b6371e"),true,-1,true)
	u.draw_circle(end+Vector2(-2,-3),10,Color("596466") if disabled else Color("fc6a32" if hot else "e35025"),true,-1,true)
	u.draw_circle(end+Vector2(-5,-7),3,Color("ffe8bb"),true,-1,true)
	if disabled:
		u.center(pivot.x,y+805,"TRAVADA",13,u.RED)
	else:
		for side_sign in [-1,1]:
			var a=pivot+Vector2(39*side_sign,0)
			var c=u.GOLD if (side_sign>0)==bool(b.selected) else u.GRAY
			u.draw_line(a+Vector2(-6*side_sign,-6),a,c,2,true)
			u.draw_line(a+Vector2(-6*side_sign,6),a,c,2,true)
