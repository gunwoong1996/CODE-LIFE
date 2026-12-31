extends Skeleton3D
# Bind the Blender pieces in one coordinate space, with two-bone blending at the joints.
var paint=ShaderMaterial.new()
var phase=0.0
var stride=0.0
var ids={}
var origins={}
var surfaces=[[],[]]

func joint(label,parent,origin):
	var id=get_bone_count()
	add_bone(label)
	ids[label]=id
	origins[label]=origins.get(parent,Vector3.ZERO)+origin
	if parent!="": set_bone_parent(id,ids[parent])
	set_bone_rest(id,Transform3D(Basis.IDENTITY,origin))
	set_bone_pose_position(id,origin)

func bind_student(source):
	paint.shader=preload("res://shaders/student.gdshader")
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://shaders/ink.gdshader")
	paint.next_pass=ink
	joint("hips","",Vector3(0,.815,0))
	joint("spine","hips",Vector3(0,.10,0))
	joint("head","spine",Vector3(0,.615,0))
	joint("blink","head",Vector3(0,-.02,0))
	piece(source,"torso","spine","hips",.915)
	piece(source,"head","head")
	piece(source,"eyes","blink")
	for side in [-1,1]:
		var t=str(side+1)
		joint("thigh"+t,"hips",Vector3(side*.098,0,0))
		joint("shin"+t,"thigh"+t,Vector3(0,-.404,0))
		joint("foot"+t,"shin"+t,Vector3(0,-.315,0))
		joint("arm"+t,"spine",Vector3(side*.201,.317,0))
		joint("elbow"+t,"arm"+t,Vector3(0,-.30,0))
		piece(source,"thigh","thigh"+t,"shin"+t,.411)
		piece(source,"shin","shin"+t,"thigh"+t,.411,"foot"+t)
		piece(source,"arm","arm"+t,"elbow"+t,.932)
		piece(source,"forearm","elbow"+t,"arm"+t,.932)
	var mesh=ArrayMesh.new()
	for group in surfaces:
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		var vertices=PackedVector3Array()
		var normals=PackedVector3Array()
		var colors=PackedColorArray()
		var bones=PackedInt32Array()
		var weights=PackedFloat32Array()
		var indices=PackedInt32Array()
		for item in group:
			var offset=vertices.size()
			for idx in item[5]: indices.append(idx+offset)
			vertices.append_array(item[0])
			normals.append_array(item[1])
			colors.append_array(item[2])
			bones.append_array(item[3])
			weights.append_array(item[4])
		arrays[Mesh.ARRAY_VERTEX]=vertices
		arrays[Mesh.ARRAY_NORMAL]=normals
		arrays[Mesh.ARRAY_COLOR]=colors
		arrays[Mesh.ARRAY_BONES]=bones
		arrays[Mesh.ARRAY_WEIGHTS]=weights
		arrays[Mesh.ARRAY_INDEX]=indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var mat=paint
		if mesh.get_surface_count()==2:
			mat=paint.duplicate()
			mat.next_pass=null
		mesh.surface_set_material(mesh.get_surface_count()-1,mat)
	surfaces.clear()
	var instance=MeshInstance3D.new()
	instance.mesh=mesh
	instance.skin=create_skin_from_rest_transforms()
	add_child(instance)
	instance.skeleton=NodePath("..")
	instance.custom_aabb=AABB(Vector3(-1,-.4,-1),Vector3(2,3,2))
	source.free()

func piece(source,label,bone,neighbor="",height=0.,ankle=""):
	var mesh=source.find_child("CL_"+label,true,false).mesh
	var origin=Vector3.ZERO if label=="torso" else origins[bone]
	if label=="eyes": origin.y+=.02
	for i in mesh.get_surface_count():
		var arrays=mesh.surface_get_arrays(i)
		var v=arrays[Mesh.ARRAY_VERTEX]
		var tint=mesh.surface_get_material(i).albedo_color
		var colors=PackedColorArray()
		var weights=PackedFloat32Array()
		var bones=PackedInt32Array()
		for idx in v.size():
			v[idx]+=origin
			var other=neighbor
			var w=0.
			if neighbor!="":
				var h=v[idx].y-height
				var lower=label=="forearm" or label=="shin"
				if label=="torso": w=1.-smoothstep(.81,1.03,v[idx].y)
				else: w=smoothstep(-.075,.075,h if lower else -h)
				if ankle!="" and v[idx].y<.2:
					w=1.-smoothstep(.106,.2,v[idx].y)
					other=ankle
			colors.append(tint)
			bones.append_array(PackedInt32Array([ids[bone],ids.get(other,0),0,0]))
			weights.append_array(PackedFloat32Array([1.-w,w,0.,0.]))
		var fine=label=="eyes" or (label=="head" and v.size()<130)
		surfaces[1 if fine else 0].append([v,arrays[Mesh.ARRAY_NORMAL],colors,bones,weights,arrays[Mesh.ARRAY_INDEX]])

func lighting(sun):
	var direction=sun.global_transform.basis.z
	for i in 2:
		var mat=get_child(0).mesh.surface_get_material(i)
		mat.set_shader_parameter("key",direction)
		mat.set_shader_parameter("sunlight",Vector3(sun.light_color.r,sun.light_color.g,sun.light_color.b))

func rotate_joint(label,x,y=0.,z=0.):
	set_bone_pose_rotation(ids[label],Quaternion.from_euler(Vector3(x,y,z)))

func walk(dt,moving,run,tick):
	stride=move_toward(stride,moving,dt*6.)
	phase+=dt*(12.6 if run else 8.9)*stride
	var step=sin(phase)*stride
	var idle=sin(tick*2.3)*(1.-stride)
	var bob=(.036 if run else .021)*cos(phase*2.)*stride
	set_bone_pose_position(ids.hips,Vector3(.023*step,.824+bob+.004*idle,0))
	rotate_joint("hips",0,-step*.11,.035*step)
	rotate_joint("spine",-.04-stride*(.19 if run else .03),step*.24+.035*idle,-.06*step)
	rotate_joint("head",.035+.023*idle+stride*.04,-.11*step+.15*sin(tick*1.32)*(1.-stride),.025*idle)
	var blink=abs(fmod(tick+1.,3.7)-1.8)
	set_bone_pose_scale(ids.blink,Vector3(1,max(.075,smoothstep(.01,.095,blink)),1))
	for side in [-1,1]:
		var t=str(side+1)
		var wave=side*step
		var swing=max(0.,side*cos(phase))*stride
		var knee=.06+swing*(1.24 if run else .72)
		var hip=wave*(.73 if run else .49)+knee*.46
		rotate_joint("thigh"+t,hip)
		rotate_joint("shin"+t,-knee)
		rotate_joint("foot"+t,(knee-hip)*.8-.47*swing)
		rotate_joint("arm"+t,-wave*.64-.13-stride*.23,0,side*(.16+.025*idle))
		rotate_joint("elbow"+t,.26+stride*(.95 if run else .26)+.10*wave)

func uniform(index):
	var palette=[Vector3(.09,.49,.53),Vector3(.64,.18,.27),Vector3(.32,.25,.61)]
	paint.set_shader_parameter("jacket",palette[index])

func sit(t):
	stride=0.
	set_bone_pose_position(ids.hips,Vector3(0,.824-.25*t,0))
	rotate_joint("hips",0.)
	rotate_joint("spine",-.1*t)
	rotate_joint("head",.05*t)
	set_bone_pose_scale(ids.blink,Vector3.ONE)
	for side in [-1,1]:
		var suffix=str(side+1)
		rotate_joint("thigh"+suffix,1.48*t)
		rotate_joint("shin"+suffix,-1.48*t)
		rotate_joint("foot"+suffix,0.)
		rotate_joint("arm"+suffix,.46*t,0,side*.12)
		rotate_joint("elbow"+suffix,1.13*t)
