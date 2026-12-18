extends Node3D
# Efeito visual local. A simulação já registrou o resultado antes da colisão.
const G=21.0
var fragments:=[]
var droplets:=[]
var rng=RandomNumberGenerator.new()
var spray:MultiMesh
var elapsed:=0.0
var stains:=[]

func _ready():
	rng.seed=107
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.28
	var cube=BoxMesh.new()
	cube.material=mat
	spray=MultiMesh.new()
	spray.transform_format=MultiMesh.TRANSFORM_3D
	spray.use_colors=true
	spray.mesh=cube
	spray.instance_count=320
	spray.visible_instance_count=0
	var node=MultiMeshInstance3D.new()
	node.multimesh=spray
	add_child(node)

func reserve(actors):
	if actors*150>spray.instance_count:
		spray.instance_count=actors*150
		spray.visible_instance_count=0

func scatter(actor,forward:Vector3,side:float,temporary=false):
	var lateral=Vector3(-forward.z,0,forward.x)*side
	var origin=actor.position+Vector3.UP*.89
	var stain=preload("res://game/blocks.gd").new()
	add_child(stain)
	stain.position=actor.position
	stain.position.y=.17
	stain.rotation.y=-atan2(forward.z,forward.x)
	for j in range(62):
		var x=rng.randfn(.22,.87)
		var z=rng.randfn(0,.53)
		var radius=rng.randf_range(.18,.56)*clampf(1-absf(z)*.38,.45,1)
		var col=["660616","810721","5d0a17","a20d22"][j%4]
		stain.box(x,j*.00035-.013,z,radius*1.27,.012,radius,col,1)
	stain.finish()
	stains.append(stain)
	var n=0
	for original in actor.pieces():
		var piece=original
		if temporary:
			piece=original.duplicate()
			add_child(piece)
			piece.global_transform=original.global_transform
		else:
			piece.reparent(self,true)
		var dir=1 if n%3!=1 else -1
		var vel=forward*rng.randf_range(1,4)+lateral*dir*rng.randf_range(3.6,6.4)
		vel.y=9.7 if n==0 or n==3 else rng.randf_range(4.3,8.5)
		var spin=Vector3(rng.randf_range(-10,10),rng.randf_range(-7,7),rng.randf_range(-8,8))
		fragments.append([piece,vel,spin,0])
		n+=1
	if not temporary:
		actor.struck=true
	actor.hide()
	for i in range(150):
		var v=forward*rng.randf_range(-1.8,6)+lateral*rng.randf_range(-7.3,8.6)
		v.y=rng.randf_range(1.0,9.6)
		var r=rng.randf_range(.044,.136)
		var tint=Color(["b50921","88091b","75091b","d82432"][i%4])
		spray.set_instance_color(droplets.size(),tint)
		droplets.append([origin+Vector3.UP*rng.randf_range(-.36,.52),v,r,false])
	spray.visible_instance_count=droplets.size()
	update_fx(0)

func update_fx(dt):
	elapsed+=dt
	if elapsed<1.0:
		for pool in stains:
			var w=lerpf(.12,1,smoothstep(0,.83,elapsed))
			pool.scale=Vector3(w,1,w)
	for part in fragments:
		if part[3]>=3:
			continue
		var body=part[0]
		var v:Vector3=part[1]
		body.position+=v*dt-Vector3.UP*G*dt*dt*.5
		v.y-=G*dt
		body.rotation+=part[2]*dt
		if body.position.y<.25 and v.y<0:
			body.position.y=.25
			v=Vector3(v.x*.4,-v.y*.32,v.z*.4)
			part[2]*=.31
			part[3]+=1
		part[1]=v
	for i in range(droplets.size()):
		var drop= droplets[i]
		if drop[3]:
			continue
		var p:Vector3=drop[0]
		var v:Vector3=drop[1]
		var s:float=drop[2]
		p+=v*dt-Vector3.UP*G*dt*dt*.5
		v.y-=G*dt
		var basis=Basis(Vector3.FORWARD,v.y*.45).scaled_local(Vector3(s,s*1.32,s))
		if p.y<=.075:
			p.y=.057+.003*(i%6)
			basis=Basis.from_scale(Vector3(s*2.45,.032,s*1.98))
			drop[3]=true
		drop[0]=p
		drop[1]=v
		spray.set_instance_transform(i,Transform3D(basis,p))
