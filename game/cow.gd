extends Node3D
const Blocks=preload("res://game/blocks.gd")
const CREAM="fff1d5"
const SPOT="302731"
var body
var head
var tail
var legs=[]
var phase=0.0
var clock=0.0

func part(parent,p):
	var node=Blocks.new()
	parent.add_child(node)
	node.position=p
	return node

func build():
	body=part(self,Vector3.UP*1.03)
	body.box(0,0,0,.86,.79,1.75,CREAM)
	body.box(0,.411,0,.67,.14,1.54,CREAM)
	body.box(0,-.416,-.11,.66,.15,1.28,"dccbac")
	body.box(0,.16,-.56,.88,.58,.51,SPOT)
	body.box(0,.418,-.51,.69,.155,.52,SPOT)
	body.box(0,-.447,-.53,.38,.19,.36,"e49383")
	body.box(0,.25,.71,.75,.52,.48,SPOT)
	body.box(0,.27,.87,.78,.56,.134,"c9472c")
	body.box(0,-.083,.89,.22,.2,.19,"efaf31",1)
	body.box(0,-.18,.89,.285,.08,.23,"ffe092")
	head=part(body,Vector3(0,.39,.95))
	head.box(0,0,.15,.645,.58,.56,SPOT)
	head.box(0,.091,.44,.18,.419,.061,CREAM)
	head.box(0,-.209,.392,.466,.248,.26,CREAM)
	head.box(0,-.254,.542,.589,.236,.195,"ec9d91")
	for side in [-1,1]:
		body.box(side*.431,-.045,.21,.026,.43,.38,SPOT)
		body.box(side*.432,.064,.364,.027,.28,.394,SPOT)
		body.box(side*.431,-.153,-.622,.026,.26,.267,SPOT)
		head.box(side*.414,.145,.062,.256,.14,.21,SPOT)
		head.box(side*.42,.14,.174,.163,.081,.026,"d38672")
		head.box(side*.267,.321,.153,.139,.13,.162,"d6b685")
		head.box(side*.318,.411,.156,.089,.151,.096,"ffe9b9")
		head.box(side*.207,.06,.438,.108,.124,.045,"120e13")
		head.box(side*.226,.083,.466,.038,.044,.021,"ffffff",2)
		head.box(side*.156,-.247,.646,.078,.059,.024,"593337")
		for end in [-1,1]:
			var leg=part(self,Vector3(side*.293,.77,end*.64))
			leg.box(0,-.14,0,.23,.47,.23,SPOT if end==1 else CREAM)
			leg.box(0,-.498,0,.169,.381,.166,CREAM)
			leg.box(0,-.696,.035,.194,.149,.234,"241c24")
			leg.finish()
			legs.append(leg)
	tail=part(body,Vector3(0,.33,-.9))
	tail.box(0,-.42,0,.073,.853,.093,CREAM)
	tail.box(0,-.857,0,.146,.251,.157,SPOT)
	for batch in [head,body,tail]:
		batch.finish()

func animate(dt,speed,angle):
	clock+=dt
	phase+=dt*speed*4.3
	var weight=clampf(speed,0,1)
	rotation.y=lerp_angle(rotation.y,angle,1-exp(-dt*5))
	body.position.y=1.03+.016*sin(clock*2)+.056*absf(sin(phase))*weight
	head.rotation.x=.16+.39*(1-weight)*smoothstep(-.5,1,sin(clock*1.34))+.085*cos(phase)
	head.rotation.y=.19*sin(clock*1.6)
	tail.rotation.z=.38*sin(2.7*clock)+.11*sin(4.8*clock)
	for i in range(4):
		legs[i].rotation.x=sin(phase)*.46*weight*(1 if i in [0,3] else -1)
