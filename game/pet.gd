extends Node3D
const Blocks=preload("res://game/blocks.gd")
var body
var legs=[]
var tail
var phase:=0.0
var is_cat:=false
func part(v):
	var block=Blocks.new()
	add_child(block)
	block.position=v
	return block

func build(n):
	is_cat=n%2==1
	var fur=["c38c54","eeb95e","804832","deded5","63432f","988f89"][n%6]
	body=part(Vector3.UP*.36)
	body.box(0,0,0,.31,.312,.61,fur)
	body.box(0,.176,.283,.366,.366,.322,fur)
	body.box(0,.055,.31,.31,.122,.31,"fff2ce")
	body.box(0,.09,.493,.101,.067,.095,"18141d")
	body.box(0,.096,.167,.323,.335,.095,"d14536" if n%4<2 else "3c9caf")
	for side in [-1,1]:
		body.box(side*.091,.221,.45,.058,.062,.042,"180f15")
		body.box(side*.142,.37 if is_cat else .19,.257,.112,.174 if is_cat else .29,.138,"482d2c")
		if is_cat:
			body.box(side*.14,.474,.25,.065,.067,.098,fur)
		for j in [-1,1]:
			var leg=part(Vector3(side*.107,.294,.205*j))
			leg.box(0,-.126,0,.091,.257,.098,fur)
			leg.box(0,-.245,.014,.107,.101,.129,"f8dba3")
			leg.finish()
			legs.append(leg)
	body.finish()
	tail=part(Vector3(0,.398,-.27))
	tail.box(0,.151,-.044,.089,.32,.089,fur)
	tail.box(0,.325,-.073,.081,.121,.076,"f4e1b5")
	tail.finish()
	scale*=.74 if is_cat else 1.03
func animate(dt,speed,angle):
	phase+=dt*(3.5+speed*6.4)
	body.position.y=.365+absf(sin(phase))*.032*speed
	tail.rotation.z=sin(phase)*.56
	tail.rotation.x=-.19 if is_cat else -.69
	rotation.y=lerp_angle(rotation.y,angle,minf(1,dt*8))
	for i in range(4):
		legs[i].rotation.x=sin(phase)*minf(.63,speed*.32)*(1 if i in [0,3] else -1)
