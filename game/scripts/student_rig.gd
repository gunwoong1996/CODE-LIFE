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

var role="student"
var sprint=0.
var custom_colors=0
var scarf_tail
const HAIR=["512335","562538","682a35","753336","602438","752c36","8f3d38","9a443c","873638","793035","662639","712838","85343b"]
const SATCHEL=["60322c","ad6740","582e34","bd5e32","e49446","833d29","592635","ffdb82","ffd469"]
const FORMAL={"e98336":"efdfc2","b54b28":"542c36","ffb544":"b88048","ed8d33":"d4af76","143e59":"34354a","c74c34":"492e2e","238b88":"956044"}
const BERRY={"e98336":"ffc692","b54b28":"84364e","143e59":"802d50","238b88":"61428b","c74c34":"952949","bd5e32":"664777","e49446":"ac7794"}

func bind_student(source,identity="student",cache=null):
	role=identity
	paint.shader=preload("res://shaders/student.gdshader")
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://shaders/ink.gdshader")
	paint.next_pass=ink
	joint("hips","",Vector3(0,.815,0))
	joint("spine","hips",Vector3(0,.10,0))
	joint("head","spine",Vector3(0,.615,0))
	joint("blink","head",Vector3(0,-.02,0))
	for side in [-1,1]:
		var t=str(side+1)
		joint("thigh"+t,"hips",Vector3(side*.098,0,0))
		joint("shin"+t,"thigh"+t,Vector3(0,-.404,0))
		joint("foot"+t,"shin"+t,Vector3(0,-.315,0))
		joint("arm"+t,"spine",Vector3(side*.201,.317,0))
		joint("elbow"+t,"arm"+t,Vector3(0,-.30,0))
	var mesh
	if cache!=null and cache.has(role):
		mesh=cache[role][0]
		custom_colors=cache[role][1]
		paint=mesh.surface_get_material(0)
	else:
		if not source: source=load("res://models/student.glb").instantiate()
		mesh=assemble(source)
		source.free()
		if cache!=null: cache[role]=[mesh,custom_colors]
	attach_skin(mesh)

func assemble(source):
	piece(source,"torso","spine","hips",.915)
	piece(source,"head","head")
	piece(source,"eyes","blink")
	for side in [-1,1]:
		var t=str(side+1)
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
	return mesh

func attach_skin(mesh):
	var instance=MeshInstance3D.new()
	instance.mesh=mesh
	instance.skin=create_skin_from_rest_transforms()
	add_child(instance)
	instance.skeleton=NodePath("..")
	instance.custom_aabb=AABB(Vector3(-1,-.4,-1),Vector3(2,3,2))
	if role=="student":
		var pin=BoneAttachment3D.new()
		add_child(pin)
		pin.bone_name="spine"
		scarf_tail=Node3D.new()
		pin.add_child(scarf_tail)
		scarf_tail.position=Vector3(.16,.34,.16)
		for i in 2:
			var cloth=MeshInstance3D.new()
			var strip=SurfaceTool.new()
			strip.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in 10:
				var t=j/9.
				for edge in 3:
					var x=(edge-1)*(.034+.017*t)
					var y=.023*sin(t*5.+i)-.01*abs(edge-1)
					var z=t*(.32-i*.075)-(.055 if j==9 and edge==1 else 0.)
					strip.add_vertex(Vector3(x,y,z))
					if j and edge:
						var k=j*3+edge
						for idx in [k-4,k-1,k,k-4,k,k-3]: strip.add_index(idx)
			strip.generate_normals()
			var dye=StandardMaterial3D.new()
			dye.albedo_color=Color("ffb23f" if i==0 else "e57235")
			dye.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
			dye.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
			dye.cull_mode=BaseMaterial3D.CULL_DISABLED
			strip.set_material(dye)
			cloth.mesh=strip.commit()
			scarf_tail.add_child(cloth)
			cloth.position=Vector3(.032+i*.056,0,.0)
			cloth.rotation.y=.27+i*.45

func piece(source,label,bone,neighbor="",height=0.,ankle=""):
	var mesh=source.find_child("CL_"+label,true,false).mesh
	var origin=Vector3.ZERO if label=="torso" else origins[bone]
	if label=="eyes": origin.y+=.02
	for i in mesh.get_surface_count():
		var arrays=mesh.surface_get_arrays(i)
		var v=arrays[Mesh.ARRAY_VERTEX]
		var material=mesh.surface_get_material(i)
		var tint=material.albedo_color
		var key=material.resource_name.to_lower()
		var hair=label=="head" and key in HAIR
		if role=="professor" and label=="torso" and key in SATCHEL: continue
		if role!="student":
			var palette=FORMAL if role=="professor" else BERRY
			if hair:
				tint=Color("364157" if role=="professor" else "cd7741").lightened(tint.r*.19)
				custom_colors+=1
			elif palette.has(key):
				tint=Color(palette[key])
				custom_colors+=1
		var colors=PackedColorArray()
		var weights=PackedFloat32Array()
		var bones=PackedInt32Array()
		for idx in v.size():
			if role=="professor" and label in ["head","eyes"]:
				v[idx].x*=.94
				if hair and v[idx].z>0: v[idx].y=max(v[idx].y,-.066)
			elif role=="yuna" and hair and v[idx].z>.025:
				v[idx].y-=.135*smoothstep(.0,.15,-v[idx].y)
				v[idx].z+=.043
			if role=="professor" and label=="torso" and v[idx].y<.92:
				v[idx].y-=.13*smoothstep(.0,.14,.92-v[idx].y)
				v[idx].x*=1.09
			if label in ["head","eyes"]:
				# Keep pupils and lashes registered to the face in every pose.
				v[idx].x*=.91
				v[idx].z*=.95
				if label=="eyes": v[idx].z-=.004
				if hair and role=="student":
					var curl=smoothstep(.015,.2,-v[idx].y)
					v[idx].x*=1.+.09*curl
					v[idx].z+=.038*curl
					v[idx].y-=.048*curl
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
			colors.append(Color(tint.r,tint.g,tint.b,.25 if hair else (.5 if key=="ffd2a9" else (.75 if label=="eyes" else 1.))))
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
	stride=lerpf(stride,moving,1.-exp(-11.*dt))
	sprint=move_toward(sprint,1. if run and moving>0. else 0.,dt*4.3)
	phase=fmod(phase+dt*lerpf(8.9,12.6,sprint)*stride,TAU)
	var step=sin(phase)*stride
	var idle=sin(tick*2.3)*(1.-stride)
	var bob=lerpf(.023,.042,sprint)*cos(phase*2.)*stride
	if scarf_tail:
		scarf_tail.rotation.x=.86-.69*stride+.11*sin(tick*3.)+.16*step
		scarf_tail.rotation.y=.14*sin(tick*2.)+.23*step
	set_bone_pose_position(ids.hips,Vector3(.023*step,.824+bob+.004*idle,0))
	rotate_joint("hips",0,-step*.11,.035*step)
	rotate_joint("spine",-.04-stride*lerpf(.03,.19,sprint),step*.24+.035*idle,-.06*step)
	rotate_joint("head",.035+.023*idle+stride*.04,-.11*step+.15*sin(tick*1.32)*(1.-stride),.025*idle)
	var blink=abs(fmod(tick+1.,3.7)-1.8)
	set_bone_pose_scale(ids.blink,Vector3(1,max(.075,smoothstep(.01,.095,blink)),1))
	for side in [-1,1]:
		var t=str(side+1)
		var wave=side*step
		var swing=pow(max(0.,side*cos(phase)),1.5)*stride
		var knee=.06+swing*lerpf(.72,1.24,sprint)
		var hip=wave*lerpf(.49,.73,sprint)+knee*.46
		rotate_joint("thigh"+t,hip)
		rotate_joint("shin"+t,-knee)
		rotate_joint("foot"+t,(knee-hip)*.8-.47*swing)
		rotate_joint("arm"+t,-wave*.64-.13-stride*.23,0,side*(.16+.025*idle))
		rotate_joint("elbow"+t,.26+stride*lerpf(.26,.95,sprint)+.10*wave)

func uniform(index):
	var palette=[Vector3(.09,.49,.53),Vector3(.64,.18,.27),Vector3(.32,.25,.61)]
	paint.set_shader_parameter("jacket",Vector3(.17,.22,.32) if role=="professor" else palette[index])

func sit(t):
	stride=0.
	sprint=0.
	var lean=sin(t*PI)
	if scarf_tail: scarf_tail.rotation.x=.86
	set_bone_pose_position(ids.hips,Vector3(0,.824-.25*t,-.065*lean))
	rotate_joint("hips",0.)
	rotate_joint("spine",-.1*t-.29*lean)
	rotate_joint("head",.05*t+.17*lean)
	set_bone_pose_scale(ids.blink,Vector3.ONE)
	for side in [-1,1]:
		var suffix=str(side+1)
		rotate_joint("thigh"+suffix,1.48*t)
		rotate_joint("shin"+suffix,-1.48*t)
		rotate_joint("foot"+suffix,0.)
		rotate_joint("arm"+suffix,.46*t+.32*lean,0,side*(.12+.18*lean))
		rotate_joint("elbow"+suffix,1.13*t)
