extends Node3D

var game
const SURFACES={"wood":1,"glass":2,"water":3,"reed":4,"brick":5,"metal":6,"stone":7,"cloth":8,"leaf":9,"lantern":10,"slate":11,"banner":12}
const PALETTE=["214755","317669","b45940","edb762","fff0cf"]
var batches={}
var primitives={}
var detail=-1

func set_quality(q):
	detail=q
	for mat in finishes.values():
		mat.set_shader_parameter("quality",q)
		mat.set_shader_parameter("simple",q<2)

func light_cycle(period,cloudy):
	var dusk=period>=2
	var tint=[Vector3(.97,.91,.78),Vector3(.86,.96,1.),Vector3(1.,.62,.38),Vector3(.22,.32,.54)][period]
	finish("glass").set_shader_parameter("sky_tone",tint*(.74 if cloudy else 1.))
	finish("lantern").set_shader_parameter("glow",1.18 if dusk else .12)
	finish("water").set_shader_parameter("sky_tone",tint)
	finish("slate").set_shader_parameter("glow",.77 if dusk else .0)

static func contact(parent,x,y,z,w,d):
	var shadow=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(w,d)
	shadow.mesh=plane
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/contact.gdshader")
	shadow.material_override=mat
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.position=Vector3(x,y,z)
	parent.add_child(shadow)
	return shadow
var finishes={}

func finish(kind):
	var style=SURFACES.get(kind,0)
	if not finishes.has(style):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/neighborhood.gdshader")
		mat.set_shader_parameter("surface_kind",style)
		if detail<0: detail=game.preferences.values.quality
		mat.set_shader_parameter("simple",detail<2)
		mat.set_shader_parameter("quality",detail)
		finishes[style]=mat
	return finishes[style]

func piece(x,y,z,w,h,d,c,kind="box",rotation=Basis.IDENTITY):
	# Batch illuminated window panes with the lamp on the same facade.
	if c=="ffe49a" and kind=="box": kind="lantern"
	if not batches.has(kind): batches[kind]=[]
	var matrix=Transform3D(rotation*Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,z))
	batches[kind].append([matrix,Color(c)])

func flush_geometry():
	for kind in batches:
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_colors=true
		match kind:
			"box","wood","glass","water","reed","brick","metal","stone","cloth","lantern","slate","banner": batch.mesh=game.cube
			"ball","leaf": batch.mesh=game.orb
			_:
				if not primitives.has(kind):
					var pole=CylinderMesh.new()
					pole.height=1
					pole.radial_segments=8
					pole.rings=0
					if kind=="cone": pole.top_radius=0
					primitives[kind]=pole
				batch.mesh=primitives[kind]
		var entries=batches[kind]
		batch.instance_count=entries.size()
		for i in entries.size():
			batch.set_instance_transform(i,entries[i][0])
			batch.set_instance_color(i,entries[i][1])
		var group=MultiMeshInstance3D.new()
		group.multimesh=batch
		if kind in ["leaf","reed","water","slate","lantern"]: group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.material_override=finish(kind)
		add_child(group)
	batches.clear()
