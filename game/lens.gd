extends RefCounted
const CENTER=Vector2(800,450)
const HOME=Vector3(6,0,9)
const FAR=184.0
const NEAR=8.25
var touring=false
var wide=false
var plaza=false
var extra_tilt=0.0
func overview_span():
	return 684 if wide else 440
func bound(p):
	if touring:
		return Vector3(clampf(p.x,-585,585),0,clampf(p.z,-1220,-580))
	return Vector3(clampf(p.x,-146,152),0,clampf(p.z,-137,106))

var cam:Camera3D
var target=HOME
var current=HOME
var size:=FAR
var goal:=FAR
var turn:=0.0
var yaw:=0.0
var tracking=false
var anchor
var anchor_pixel
var target_yaw:=0.0

func _init(camera):
	cam=camera
	cam.far=2300
	cam.near=.5
	update(0,Vector3.ZERO)

func surface(pixel):
	var a=cam.project_ray_origin(pixel)
	var b=cam.project_ray_normal(pixel)
	return a-b*(a.y/b.y)

func frame(pos,span,follow=false):
	anchor=null
	target=pos
	goal=span
	tracking=follow
	turn=0

func reset():
	if touring:
		frame(Vector3(0,0,-862),overview_span())
		if wide:
			turn=-.365
	else:
		frame(HOME,FAR)

func wheel(p,ratio):
	if anchor==null or anchor_pixel.distance_to(p)>1.0:
		anchor=surface(p)
		anchor_pixel=p
	tracking=false
	var limit=overview_span() if touring else FAR
	goal=clampf(goal*ratio,NEAR,limit)
	if goal>=limit:
		reset()

func drag(delta):
	anchor=null
	tracking=false
	target+=surface(CENTER)-surface(CENTER+delta)
	current=target

func orbit(dx):
	anchor=null
	turn=wrapf(turn+dx,-PI,PI)

func update(dt,engine):
	var a=1-exp(-dt*6.6)
	if tracking:
		target=engine
	size=exp(lerpf(log(size),log(goal),a))
	if absf(goal-size)<.015:
		size=goal
	current=current.lerp(target,a)
	var far_frac=smoothstep(23,175,size)
	target_yaw=.365*far_frac+turn
	yaw=lerp_angle(yaw,target_yaw,a)
	var sin_t=lerpf(.43,.57,smoothstep(8,26,size))+.133*far_frac
	extra_tilt=lerpf(extra_tilt,.155 if plaza else 0.0,a)
	sin_t+=extra_tilt
	var arm=Vector3(0,sin_t,sqrt(1.0-sin_t*sin_t)).rotated(Vector3.UP,yaw)
	cam.size=size
	cam.position=current+arm*(65+size*1.32)
	cam.look_at(current)
	if anchor!=null:
		var diff=anchor-surface(anchor_pixel)
		current+=diff
		target=current
		cam.position+=diff
		if size==goal:
			anchor=null
	var clipped=bound(current)
	cam.position+=clipped-current
	current=clipped
	target=bound(target)
