extends Node3D
# Um lote por acabamento. Todas as peças do lote se movem com o nó pai.
var batches := [[], [], []]

func box(x,y,z,w,h,d,tint,kind:=0,angle:=0.0):
	var tr := Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(w,h,d)),Vector3(x,y,z))
	batches[kind].append([tr,Color(tint) if tint is String else tint])

func finish():
	for k in range(3):
		var data = batches[k]
		if data.is_empty():
			continue
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.72 if k == 0 else 0.28
		mat.metallic = 0.22 if k == 1 else 0.0
		if k == 2:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var mesh := BoxMesh.new()
		mesh.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = data.size()
		for i in range(data.size()):
			mm.set_instance_transform(i,data[i][0])
			mm.set_instance_color(i,data[i][1])
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		add_child(inst)
		data.clear()

func lamp(x,y,z,tint,energy,radius):
	var l := OmniLight3D.new()
	l.position = Vector3(x,y,z)
	l.light_color = Color(tint)
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 0.8
	add_child(l)
	return l
