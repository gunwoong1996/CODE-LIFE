extends RefCounted

const WOOD="795039"
const BEAM="4c352e"
const CREAM="ffe5b2"
const BRASS="e6aa50"
const PINE="205556"
const INK="1c3542"

static func textile(r,rug):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/room_textiles.gdshader")
	mat.set_shader_parameter("carpet",rug)
	mat.set_shader_parameter("mint",0 in r.game.town.data.active)
	mat.set_shader_parameter("weave",r.game.preferences.values.quality>1)
	return mat

static func lay(r,mesh,mat,at,id):
	var obj=MeshInstance3D.new()
	obj.name=id
	obj.mesh=mesh
	obj.material_override=mat
	obj.position=at
	r.add_child(obj)

static func floorboards(r):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/oak_floor.gdshader")
	mat.set_shader_parameter("period",r.game.period)
	mat.set_shader_parameter("detailed",r.game.preferences.values.quality>0)
	var floor_mesh=PlaneMesh.new()
	floor_mesh.size=Vector2(12,8)
	lay(r,floor_mesh,mat,Vector3.ZERO,"OakFloor")

static func quilt(r):
	# A continuous padded surface. The last rows fold down over the foot and sides.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quality=r.game.preferences.values.quality
	var cols=24 if quality<2 else 48
	var rows=28 if quality<2 else 56
	for j in rows+1:
		var v=float(j)/rows
		for i in cols+1:
			var u=float(i)/cols
			var x=(u-.5)*2.3
			var edge=maxf(absf(x)-.96,0.)
			var end=maxf(v-.886,0.)
			var drop=maxf(1.82*edge,.31*end*9.)
			var px=clampf(x,-.96,.96)+sign(x)*.105*sin(edge*8.1)
			var pz=-1.48+2.76*minf(v,.886)+.12*sin(end*13.)
			var puff=.028*pow(sin(u*6.*PI)*sin(v*7.*PI),2.)
			var tuck=.069*exp(-pow((v-.083)*24.,2.))
			var py=.933+puff+tuck-drop+.016*sin(x*9.+v*4.)
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(px,py,pz))
			if i>0 and j>0:
				var k=j*(cols+1)+i
				for idx in [k-cols-2,k-cols-1,k,k-cols-2,k,k-1]: st.add_index(idx)
	st.generate_normals()
	lay(r,st.commit(),textile(r,false),Vector3(-4.48,0,0),"StitchedQuilt")

static func bed(r):
	r.contact(r,-4.47,.014,-.69,3.34,4.98)
	r.piece(-4.48,.32,-.7,2.05,.61,3.52,WOOD,"wood")
	r.piece(-4.48,.61,-.7,2.11,.09,3.59,BEAM,"wood")
	r.piece(-4.48,.75,-.7,2.01,.29,3.48,"faebce")
	for s in [-1,1]:
		for z in [-2.42,1.02]:
			r.piece(-4.48+s*.976,.32,z,.14,.64,.14,BEAM,"wood")
		r.piece(-4.48+s*.961,1.01,-2.45,.142,.97,.15,BEAM,"wood")
		r.piece(-4.48+s*.961,1.52,-2.45,.161,.077,.17,BRASS,"metal")
		r.piece(-4.48+s*.426,1.024,-1.99,.95,.366,.778,"ffebcb","ball",Basis(Vector3.UP,s*.105))
	for i in 8: r.piece(-5.36+i*.249,.36,1.079,.219,.414,.046,WOOD if i%2 else "9d6946","wood")
	quilt(r)
	r.solid(-4.48,-.7,2.05,3.52)
	r.item("bed","침대에서 쉬기",-3.11,.07)

static func pot(r,x,y,z,scale):
	r.piece(x,y+.12*scale,z,.32*scale,.24*scale,.32*scale,"b75638","pole")
	r.piece(x,y+.245*scale,z,.36*scale,.055*scale,.36*scale,CREAM,"pole")
	for j in 8:
		var a=j*2.4
		var axis=Vector3(sin(a),0,cos(a))
		r.piece(x+.116*scale*cos(a),y+scale*(.405+.056*sin(j)),z-.116*scale*sin(a),.138*scale,.41*scale,.119*scale,["246755","4b965e","9cb95b"][j%3],"ball",Basis(axis,-.78))

static func decorate(r,sea):
	bed(r)
	var rug=PlaneMesh.new()
	rug.size=Vector2(4.44,2.68)
	lay(r,rug,textile(r,true),Vector3(1,.03,1.37),"WovenRug")
	for s in [-1,1]:
		for j in 42: r.piece(1+s*2.264,.023,.105+j*.062,.132,.019,.032,CREAM)
		for y in [.135,3.93]:
			r.piece(s*5.81,y,0,.17,.22,8.04,BEAM,"wood")
			r.piece(s*5.71,y+.11,0,.046,.047,8.04,BRASS,"metal")
	# Painted wall panelling and a built-in lintel over the entry.
	for j in 17:
		r.piece(-5.63+.52*j,.69,-3.87,.5,1.38,.085,PINE,"wood")
	for y in [.19,1.35,3.89]:
		r.piece(-1.38,y,-3.792,9.12,.102,.123,WOOD,"wood")
	for x in [3.27,5.43]:
		r.piece(x,1.57,-3.72,.17,3.14,.26,BEAM,"wood")
		r.piece(x,1.57,-3.56,.041,3.06,.045,BRASS,"metal")
	r.piece(4.35,3.08,-3.74,2.41,.176,.24,WOOD,"wood")
	for i in 5: r.piece(4.35,.041,-3.43+i*.174,1.71,.02,.036,"eaa85b")
	if not sea:
		for i in 3: pot(r,-4.88+i*.427,1.018,-3.31,.72+.17*sin(i))
	else:
		for s in [-1,1]:
			r.piece(-4.1+s*1.57,2.38,-3.49,.115,2.48,.12,WOOD,"wood")
		r.piece(-4.1,1.19,-3.41,3.38,.106,.42,WOOD,"wood")
		pot(r,-5.25,1.25,-3.37,.91)
	# A rail with pinned notes, a desk mat and a brass reading lamp.
	r.piece(-1.13,2.276,-3.746,2.4,.95,.133,BEAM,"wood")
	r.piece(-1.13,2.276,-3.66,2.29,.838,.052,"ba8051")
	for i in 5:
		var x=-2.016+i*.44
		var y=2.25+.11*sin(i*2.)
		r.piece(x,y,-3.606,.35,.436,.029,[CREAM,"a6d7c6","f0b575"][i%3],"box",Basis(Vector3.BACK,.086*sin(i*4.)))
		r.piece(x,y+.17,-3.566,.05,.052,.054,PINE,"ball")
		for j in 3: r.piece(x,y+.052-.078*j,-3.573,.213-j*.03,.014,.01,INK)
	r.piece(-1.15,.878,-2.43,1.51,.008,.625,PINE)
	r.piece(-2.03,.904,-2.89,.3,.054,.3,INK,"pole")
	r.piece(-2.03,1.214,-2.89,.051,.612,.051,BRASS,"metal")
	r.piece(-2.127,1.607,-2.89,.045,.325,.045,BRASS,"metal",Basis(Vector3.BACK,.706))
	r.piece(-2.24,1.659,-2.89,.386,.277,.386,PINE,"cone")
	r.piece(-2.24,1.517,-2.89,.316,.05,.316,"ffe199","lantern")
	var shelf=1.3 if sea else 1.63
	r.piece(shelf,2.832,-3.49,2.16,.1,.78,BEAM,"wood")
	pot(r,shelf-.54,2.89,-3.38,1.14)
	for k in 3:
		r.piece(shelf+.13+k*.21,3.03,-3.43,.186,.28,.33,[PINE,"a7583f",CREAM][k])
		r.piece(shelf+.13+k*.21,3.09,-3.254,.127,.055,.025,BRASS)
	for y in [.13,.78,1.43,2.08]:
		r.piece(shelf,y,-3.045,2.06,.046,.047,BRASS,"metal")
	for s in [-1,1]:
		r.piece(shelf+s*.98,1.43,-3.14,.098,2.78,.116,BEAM,"wood")
	if r.game.preferences.values.quality>0:
		var lamp=OmniLight3D.new()
		r.add_child(lamp)
		lamp.position=Vector3(-2.24,1.42,-2.7)
		lamp.light_color=Color("ffce8c")
		lamp.omni_range=1.89
		lamp.light_energy=.44 if r.game.period==2 else .18
