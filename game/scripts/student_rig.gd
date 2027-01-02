extends Skeleton3D
# All actors use the same mesh and rest pose. Each NPC owns its material overrides.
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
func bind_student(source,identity="student",cache=null):
	role=identity
	paint.shader=preload("res://shaders/student.gdshader")
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://shaders/ink.gdshader")
	paint.next_pass=ink
	if role=="student":
		ink.set_shader_parameter("width",.00165)
		paint.set_shader_parameter("plaid",true)
		uniform(0)
	joint("hips","",Vector3(0,.815,0))
	joint("spine","hips",Vector3(0,.10,0))
	joint("head","spine",Vector3(0,.57,0))
	joint("blink","head",Vector3(0,-.005,0))
	for side in [-1,1]:
		var t=str(side+1)
		joint("thigh"+t,"hips",Vector3(side*.098,0,0))
		joint("shin"+t,"thigh"+t,Vector3(0,-.404,0))
		joint("foot"+t,"shin"+t,Vector3(0,-.315,0))
		joint("arm"+t,"spine",Vector3(side*.18,.317,0))
		joint("elbow"+t,"arm"+t,Vector3(0,-.30,0))
	if role=="student":
		attach_skin(assemble())
		return
	var mesh=source.get_child(0).mesh
	if not cache.has(role):
		var base=mesh.surface_get_material(0).duplicate()
		base.set_shader_parameter("hair_tint",Vector3(.24,.26,.32) if role=="professor" else Vector3(.64,.32,.46))
		cache[role]=[mesh,base]
	attach_skin(mesh)
	paint=cache[role][1].duplicate()
	get_child(0).set_surface_override_material(0,paint)
	get_child(0).set_surface_override_material(1,mesh.surface_get_material(1).duplicate())
	uniform(1)
	surfaces.clear()

func assemble():
	preload("res://scripts/student_model.gd").new().build(self)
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
		if role=="student":
			var uv=PackedVector2Array()
			for p in vertices:
				uv.append(Vector2(p.x+.53*p.z,p.y))
			arrays[Mesh.ARRAY_TEX_UV]=uv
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
	preload("res://scripts/scenery.gd").contact(self,0,.059,0,.98,.66)
	instance.custom_aabb=AABB(Vector3(-1,-.4,-1),Vector3(2,3,2))

func lighting(sun):
	var direction=sun.global_transform.basis.z
	for i in 2:
		var mat=get_child(0).get_active_material(i)
		mat.set_shader_parameter("key",direction)
		mat.set_shader_parameter("sunlight",Vector3(sun.light_color.r,sun.light_color.g,sun.light_color.b))

func rotate_joint(label,x,y=0.,z=0.):
	set_bone_pose_rotation(ids[label],Quaternion.from_euler(Vector3(x,y,z)))

func walk(dt,moving,run,tick):
	stride=lerpf(stride,moving,1.-exp(-11.*dt))
	sprint=lerpf(sprint,1. if run and moving>0. else 0.,1.-exp(-13.*dt))
	if sprint<.001: sprint=0.
	phase=fmod(phase+dt*lerpf(8.9,12.6,sprint)*stride,TAU)
	var step=sin(phase)*stride
	var breath=tick*2.3+float(get_instance_id()%17)*.37
	var idle=sin(breath)*(1.-stride)
	var bob=lerpf(.023,.042,sprint)*cos(phase*2.)*stride
	set_bone_pose_position(ids.hips,Vector3(.032*step,.824+bob+.007*idle,0))
	rotate_joint("hips",0,-step*.11,.035*step)
	rotate_joint("spine",-.04-stride*lerpf(.03,.19,sprint),step*.24+.035*idle,-.06*step)
	rotate_joint("head",.035+.023*idle+stride*(.04+.095*sprint)-bob*.35,-.11*step+.15*sin(breath*.57)*(1.-stride),.025*idle+.026*step)
	var blink=abs(fmod(breath/2.3+1.,3.7)-1.8)
	set_bone_pose_scale(ids.blink,Vector3(1,max(.075,smoothstep(.01,.095,blink)),1))
	for side in [-1,1]:
		var t=str(side+1)
		var wave=side*step
		var swing=pow(max(0.,side*cos(phase)),1.5)*stride
		var knee=.06+swing*lerpf(.79,1.32,sprint)
		var hip=wave*lerpf(.49,.73,sprint)+knee*.46
		rotate_joint("thigh"+t,hip)
		rotate_joint("shin"+t,-knee)
		var push=maxf(0.,-wave)*maxf(0.,-side*cos(phase))
		rotate_joint("foot"+t,(knee-hip)*.8-.47*swing-.34*push)
		rotate_joint("arm"+t,-wave*.64-.13-stride*.23,0,side*(.16+.025*idle))
		rotate_joint("elbow"+t,.26+stride*lerpf(.26,.95,sprint)+.10*wave+.035*idle)

func typing(t):
	for side in [-1,1]:
		var tap=sin(t*18.+side*1.35)*(.65+.35*cos(t*4.+side))
		rotate_joint("arm"+str(side+1),.66+.04*tap,0,side*.16)
		rotate_joint("elbow"+str(side+1),.92-.12*tap)
	rotate_joint("spine",-.14+.015*sin(t*2.))
	set_bone_pose_scale(ids.blink,Vector3(1,maxf(.07,smoothstep(.01,.09,abs(fmod(t,3.3)-1.))),1))
	rotate_joint("head",.12+.055*sin(t*5.),.08*sin(t*3.))

func chat(t):
	walk(.04,0.,false,t)
	var beat=.5+.5*sin(t*3.7)
	rotate_joint("head",.09*beat,.1*sin(t*1.6))
	rotate_joint("arm2",.28*beat,0,.28+.39*beat)
	rotate_joint("spine",-.04-.085*beat,.12*beat)
	rotate_joint("elbow2",.62+.65*beat)

func uniform(index):
	var palette=[Vector3(.09,.49,.53),Vector3(.64,.18,.27),Vector3(.32,.25,.61),Vector3(.94,.48,.09)]
	paint.set_shader_parameter("jacket",Vector3(.17,.22,.32) if role=="professor" else palette[index])

func sit(t):
	stride=0.
	sprint=0.
	t=smoothstep(0.,1.,t)
	var lean=sin(t*PI)
	set_bone_pose_position(ids.hips,Vector3(0,.824-.25*t,-.09*lean))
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
