extends RefCounted

# Three continuous slopes. The nearer ridge falls away towards the lake.
static func build(parent, radius, lift):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise=FastNoiseLite.new()
	noise.seed=612
	noise.frequency=.085
	noise.fractal_octaves=4
	var palette=["477a66","497f8e","5b80a6"]
	var lights=["afc660","85b8a8","b2cedc"]
	for layer in 3:
		var start=layer*257*8
		for i in 257:
			var a=TAU*(i%256)/256.
			var unit=Vector3(cos(a),0,sin(a))
			var ridge=noise.get_noise_2d(unit.x*49.,unit.z*49.+layer*80.)
			var summit=(.54+.17*sin(5*a+layer)+.36*ridge+.065*sin(17*a))*(1.+layer*.52)
			for j in 8:
				var t=j/7.
				var r=radius*(.75+layer*.66+t*.52+.055*ridge)
				var p=unit*r
				var detail=noise.get_noise_2d(p.x*3,p.z*3)
				p.y=lift*(-.23+t*(summit+.11*detail)+.15*sin(t*PI))
				var tint=Color(palette[layer]).lerp(Color(lights[layer]),clampf(.15+t*.43+detail*.45+.18*cos(a*9),0,1))
				surface.set_color(tint)
				surface.add_vertex(p)
				if i and j:
					var v=start+i*8+j
					for k in [v-9,v-1,v,v-9,v,v-8]: surface.add_index(k)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	surface.set_material(mat)
	var hills=MeshInstance3D.new()
	hills.mesh=surface.commit()
	hills.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(hills)
	return hills
