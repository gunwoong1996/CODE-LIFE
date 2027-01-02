extends Node3D

var hero = Node3D.new()
var body = Node3D.new()
var camera = Camera3D.new()

const VERSION="v0.24.14"
var coach=preload("res://scripts/coach.gd").new()
var tryout=preload("res://scripts/tryout.gd").new()
var town=preload("res://scripts/town.gd").new()
var festival=preload("res://scripts/festival.gd").new()
var academics=preload("res://scripts/academics.gd").new()
var level_effect
var skin=preload("res://scripts/study_ui.gd").new()
var journey=preload("res://scripts/journey.gd").new()
var hud_bar
var welcome_bar
var result_title
var cursor_status
var npc_meshes={}
var npc_timeout=Timer.new()
var mats = {}
var orb=SphereMesh.new()
var cube=BoxMesh.new()
var life=preload("res://scripts/college.gd").new()
var profile={"student":"","style":0}
var inactive=false
var active_until=0
var period=0
var obstacles = []
var yaw = -0.27
var pitch = 0.078
var zoom = 5.5
var tick = 0.0
var marker
var hud
var lesson
var editor
var output
var prompt
var goal
var hint
var guide
var stage = 0
var send_button
var next_button
var font = SystemFont.new()
var testing = "--check-campus" in OS.get_cmdline_user_args() or "--check-life" in OS.get_cmdline_user_args()

func part(parent, pos, size, color, kind="box"):
	var m = MeshInstance3D.new()
	match kind:
		"ball":
			m.mesh=orb
		"cone","pole":
			m.mesh = CylinderMesh.new()
			m.mesh.height = 1
			m.mesh.radial_segments = 8
			if kind=="cone": m.mesh.top_radius=0
		_: m.mesh=cube
	if not mats.has(color):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		mats[color] = mat
	m.material_override = mats[color]
	parent.add_child(m)
	m.position = pos
	m.scale = size
	return m

func block(x,y,z,w,h,d,c,k="box"):
	return part(self,Vector3(x,y,z),Vector3(w,h,d),c,k)

var plaza_art=preload("res://scripts/scenery.gd").new()

func _ready():
	seed(82)
	add_child(npc_timeout)
	npc_timeout.one_shot=true
	npc_timeout.wait_time=45.
	npc_timeout.timeout.connect(func(): npc_meshes.clear())
	orb.radial_segments=12
	orb.rings=7
	font.font_names = PackedStringArray(["Malgun Gothic","맑은 고딕"])
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://shaders/clouds.gdshader")
	env.sky.process_mode=Sky.PROCESS_MODE_REALTIME
	env.sky.radiance_size=Sky.RADIANCE_SIZE_32
	env.sky.sky_material=sky
	env.background_color = Color("77caff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e5ff")
	env.ambient_light_energy = 0.47
	env.fog_enabled=true
	env.fog_sky_affect=.12
	env.fog_aerial_perspective=.32
	env.fog_density=0.009
	env.fog_light_color=Color("b1e2ff")
	get_viewport().world_3d.environment=env

	add_child(sun)
	sun.rotation_degrees=Vector3(-49,-34,0)
	sun.light_energy=0.29
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=42
	sun.shadow_blur=1.35
	sun.shadow_normal_bias=.75
	sun.light_color=Color("fff2d5")
	campus()
	arcade()
	batch_scenery()
	add_child(plaza_art)
	plaza_art.game=self
	preload("res://scripts/outdoors.gd").plaza(plaza_art)
	student()
	add_child(camera)
	camera.fov=58
	var fill=DirectionalLight3D.new()
	camera.add_child(fill)
	fill.rotation_degrees=Vector3(-18,15,0)
	fill.light_color=Color("ffe9c8")
	fill.light_energy=0.24
	interface()
	opening()
	add_child(life)
	life.setup(self)
	town.contacts.setup(self)
	festival.update_world()
	if "--check-life" in OS.get_cmdline_user_args(): verify_life()
	elif testing: verify()

var welcome=CanvasLayer.new()
var sun=DirectionalLight3D.new()

var motes=[]
var banner

func opening():
	add_child(welcome)
	welcome.layer=3
	hud.hide()
	hero.rotation.y=PI-.34
	var veil=TextureRect.new()
	welcome.add_child(veil)
	veil.size=Vector2(1280,720)
	var texture=GradientTexture2D.new()
	texture.gradient=Gradient.new()
	texture.gradient.offsets=PackedFloat32Array([0,.32,.65,1])
	texture.gradient.colors=PackedColorArray([Color("071e32fa"),Color("0b263ce5"),Color("0b263c17"),Color.TRANSPARENT])
	veil.texture=texture
	var ink=Color("ffe0a3")
	for side in [-1,1]:
		var page=Polygon2D.new()
		page.polygon=PackedVector2Array([Vector2(1,-5),Vector2(11,-11),Vector2(23,-12),Vector2(23,9),Vector2(12,10),Vector2(1,15)])
		page.scale.x=side
		page.color=ink
		page.position=Vector2(105,134)
		welcome.add_child(page)
		var mark=Line2D.new()
		mark.points=PackedVector2Array([Vector2(15,-6),Vector2(8,0),Vector2(15,5)])
		mark.width=2.5
		mark.scale.x=side
		mark.default_color=Color("123547")
		mark.position=page.position
		welcome.add_child(mark)
	words(welcome,"P Y T H O N      /      캠퍼스",141,118,480,18).modulate=ink
	var logo=words(welcome,"CODE LIFE",74,155,590,82)
	var face=SystemFont.new()
	face.font_names=PackedStringArray(["Georgia","Times New Roman"])
	face.font_weight=700
	logo.add_theme_font_override("font",face)
	logo.modulate=Color("fff6df")
	words(welcome,"Python으로 시작하는 캠퍼스 생활",81,280,490,26)
	banner=words(welcome,"",82,361,505,18)
	banner.modulate=Color("b5efe2")
	welcome_bar=skin.bar(welcome,82,402,356,5)
	refresh_banner()
	var main=button(welcome,"이어서 실습     ·     Tab" if completed else "첫 실습 시작     ·     Tab",80,418,360,begin.bind(true))
	main.size.y=62
	main.get_child(-1).position=Vector2(41,31)
	main.get_child(-1).scale=Vector2.ONE*1.35
	skin.decorate(main,"primary")
	main.add_theme_font_size_override("font_size",22)
	button(welcome,"캠퍼스   Enter",80,496,204,begin.bind(false))
	button(welcome,"설정   Esc",296,496,144,preferences.open)
	button(welcome,"자유 실습실     ·     F4",80,555,360,func(): begin(true); switch_practice())
	words(welcome,"CODE LIFE     /     "+VERSION,81,638,380,15).modulate=Color("b2c9d5")
	preview_camera()

func refresh_banner():
	if is_instance_valid(banner):
		if welcome_bar: welcome_bar.value=passed(chapter())
		banner.text="%d일차    ·    %s     /     %s" % [chapter()+1,levels[chapter()],tasks[stage][0]]

func preview_camera():
	camera.fov=45.
	camera.position=hero.position+Vector3(-1.11+.06*sin(tick*.37),1.29,2.14)
	camera.look_at(hero.position+Vector3(-.81,.815,-.39))

func begin(study):
	welcome.hide()
	camera.fov=58.
	hero.rotation.y=0
	hud.show()
	_process(0.0)
	if study: toggle()
	elif profile.student.is_empty(): life.open("profile")
	var curtain=CanvasLayer.new()
	add_child(curtain)
	curtain.layer=8
	var tint=ColorRect.new()
	curtain.add_child(tint)
	tint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tint.color=Color("102c40")
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tween=create_tween()
	tween.tween_property(tint,"modulate:a",0.0,.23)
	tween.tween_callback(curtain.queue_free)

func courtyard():
	for side in [-1,1]:
		var x=side*4.22
		for z in [-2.4,6.1]:
			for j in 4:
				block(x+side*(j-1.5)*.165,.52,z,.15,.085,2.38,"ad6339")
			for j in 3:
				block(x+side*.32,.77+j*.17,z,.09,.14,2.38,"bd7646")
			for dz in [-.91,.91]:
				block(x,.445,z+dz,.79,.11,.11,"284550")
				block(x+side*.3,.63,z+dz,.085,1.17,.085,"284550")
				block(x-side*.25,.25,z+dz,.085,.48,.085,"284550")
			for dz in [-.83,0,.83]: obstacles.append(Vector3(x,0,z+dz))
		for z in [-5,4]:
			for i in [-1,1]:
				block(side*3+i*.195,2.68,z,.034,.62,.034,"264957")
				block(side*3+i*.195,2.68,z+.195,.034,.62,.034,"264957")
			block(side*3,2.37,z,.54,.08,.54,"294653")
			block(side*3,.21,z,.32,.42,.32,"294653","pole")
			block(side*3,3.33,z,.12,.2,.12,"e0aa45","ball")
		var px=side*3.9
		for dx in [-.93,.93]:
			block(px+dx,1.16,.97,.115,2.32,.12,"6c4633")
			obstacles.append(Vector3(px+dx,0,.97))
		obstacles.append(Vector3(px,0,.97))
		block(px,1.52,.97,2.16,1.34,.14,"613f32")
		block(px,1.52,1.05,1.98,1.16,.05,"b6804a")
		block(px,2.25,.97,2.36,.17,.52,"245963")
		for i in 4:
			var sheet=block(px-.7+i*.46,1.56+sin(i)*.14,1.1,.39,.59,.025,["fff4cd","9fd2c8","efb488","ffecb3"][i])
			sheet.rotation.z=.12*cos(i*4)
			block(sheet.position.x,sheet.position.y+.23,1.135,.06,.06,.05,"872937","ball")
		for x1 in [3,5,7]:
			for j in 6:
				var t=j*PI/5
				block(side*x1+.65*cos(t),4.76+.36*sin(t),-8.14,.34,.19,.29,"ffedca").rotation.z=t-PI/2
			block(side*x1,3.1,-8.02,1.47,.2,.43,"ac5337")
			for j in 8:
				block(side*x1-.61+j*.17,3.26+sin(j)*.034,-8.01,.29,.24,.34,"51914a","ball")
				block(side*x1-.61+j*.17,3.36,-7.93,.13,.134,.12,"ffd391" if j%2 else "ff8497","ball")
	for j in 60:
		var petal=block(randf_range(-7,7),randf_range(.2,6),randf_range(-6,8),.068,.012,.035,"ffe5ba","ball")
		petal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		motes.append(petal)

func breeze(dt):

	for i in motes.size():
		var p=motes[i]
		p.position.y=wrapf(p.position.y-dt*(.39+.17*sin(i)),.07,6.4)
		p.position.x=wrapf(p.position.x+dt*(.45+.3*cos(tick*2+i)),-7.,7.)
		p.rotation.z=tick*2+i
		p.rotation.x=tick+i


var leaves=[]
func foliage():
	var batch=MultiMesh.new()
	var leaf=SphereMesh.new()
	leaf.radial_segments=5
	leaf.rings=2
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://shaders/canopy.gdshader")
	leaf.material=paint
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	batch.mesh=leaf
	batch.instance_count=leaves.size()*34
	for i in batch.instance_count:
		var cluster=leaves[i/34]
		var a=i*2.39996
		var h=randf_range(-.78,.95)
		var r=1.31*sqrt(1-h*h)
		var pos=cluster.position+Vector3(r*cos(a),h,r*sin(a))
		var basis=Basis(Vector3.FORWARD,randf_range(-.6,.6)).scaled(Vector3(.68,.36,.64))
		batch.set_instance_transform(i,Transform3D(basis,pos))
		var c=Color("225846").lerp(Color("b4d94e"),clamp((pos.y-2.9)/4.4+randf_range(-.19,.19),0,1))
		batch.set_instance_color(i,c)
	var n=MultiMeshInstance3D.new()
	n.multimesh=batch
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func cobbles():
	var stone=ShaderMaterial.new()
	stone.shader=Shader.new()
	stone.shader.code="""shader_type spatial;
render_mode diffuse_lambert_wrap;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(37.1,71.7)))*4697.3);}
float wash(vec2 p){
	vec2 i=floor(p), f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 p=world.xz;
	float grain=wash(p*4.)*.6+wash(p*21.)*.3+wash(p*80.)*.1;
	vec2 tile=p*vec2(1.22,1.95);
	tile.x+=floor(tile.y)*.5;
	tile+=.035*(grain-.5);
	vec2 q=abs(fract(tile)-.5)-vec2(.40,.35);
	float edge=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.);
	float border=smoothstep(.086,.104,edge);
	vec3 sandstone=mix(vec3(.59,.49,.36),vec3(.94,.84,.64),.6*hash(floor(tile))+.4*grain);
	ALBEDO=mix(sandstone,vec3(.39,.32,.21),border*.56)*(.81+.35*grain);
	float shade=wash(p*.47+vec2(.09*TIME,0.))+.19*wash(p*3.);
	ALBEDO*=mix(vec3(.66,.76,.86),vec3(1.04,1.02,.97),smoothstep(.34,.47,shade));
	ROUGHNESS=1.;
}"""
	var path=block(0,0,0,4.8,0.052,25,"dec39c")
	path.material_override=stone

func terrace():
	# East reading terrace, connected to the courtyard by a crosswalk.
	block(6.1,.008,1.8,8,.06,1.9,"e1c596")
	block(12.5,-.19,1.8,5.4,.42,6.6,"c99c68")
	for j in 13: block(12.5,.035,-1.2+j*.5,5.38,.04,.476,"e4bd88" if j%2 else "dbb07b")
	for x in [10.55,14.55]:
		for z in [-1.,4.6]:
			block(x,1.65,z,.22,3.3,.22,"29555b")
			obstacles.append(Vector3(x,0,z))
		block(x,3.31,1.8,.32,.25,6.6,"22615f")
	for i in 12: block(12.55,3.5,-1.25+i*.56,5.5,.16,.32,"ba6243")
	for z in [-.5,4.1]:
		block(12.5,.76,z,2.4,.12,.83,"804c36")
		for j in [-1,0,1]:
			block(12.5+j,.38,z,.12,.76,.61,"274758")
			obstacles.append(Vector3(12.5+j,0,z))
		for j in 4: block(12.8,.86+j*.069,z,.53,.065,.37,["227576","e8b355","ffdcb2","e45b48"][j])
	for y in [.42,.88]: block(15.,y,1.8,.13,.13,6.5,"916345")
	for j in 5: block(15,.55,j*1.55-1.3,.12,1.1,.12,"855333")

func campus():
	terrace()
	meadow()
	var wash=ShaderMaterial.new()
	wash.shader=preload("res://shaders/wash.gdshader")
	block(0,-.65,0,26,1.25,26,"91c457").material_override=wash
	for i in 28:
		var a=i*TAU/28
		block(18*cos(a),-1,18*sin(a),12,5+2*sin(7*a),12,"91c457","ball").material_override=wash
	block(0,-2,0,260,0.1,260,"46add0")
	preload("res://scripts/hills.gd").build(self,23.,10.)
	cobbles()
	for side in [-1,1]:
		for i in 5:
			var x=side*randf_range(6.4,9.8)
			var z=i*4.9-10
			obstacles.append(Vector3(x,0,z))
			var height=randf_range(3.7,5.4)
			var trunk=block(x,height/2,z,0.78,height,0.78,"71513c","pole")
			trunk.mesh.top_radius=0.22
			for j in 6:
				var angle=j*TAU/6+i
				var dx=cos(angle)
				var dz=sin(angle)
				var branch=block(x+dx*.75,height-1,z+dz*.75,.26,2.28,.26,"75513c","pole")
				branch.quaternion=Quaternion(Vector3.UP,Vector3(dx,1,dz).normalized())
				for k in 4:
					var x1=x+dx*(2-k*.42)+randf_range(-.6,.6)
					var z1=z+dz*(2-k*.42)+randf_range(-.6,.6)
					var leaf=block(x1,height-.42+k*.55+randf_range(-.4,.4),z1,2.95,2.02,2.71,["336b50","408343","69a744","8ebd47"][k],"ball")
					leaves.append(leaf)
					leaf.rotation.z=randf_range(-.42,.42)
		for i in 9:
			var x=side*randf_range(12,18)
			if side==1 and i in [4,5]: x=18
			block(x,1.75,i*3-12,1.6,randf_range(4,9),1.6,"347368","ball")
		for i in 12:
			if side==1 and i in [5,6,7,8]: continue
			block(side*11,0.52,i*2-11,0.16,1.1,0.16,"805236")
		for y in [0.38,0.85]:
			if side==1:
				block(11,y,-7,.12,.11,10,"ba874e")
				block(11,y,8.75,.12,.11,6.5,"ba874e")
			else: block(-11,y,0,.12,.11,24,"ba874e")
		for i in 54:
			var x=side*randf_range(2.55,5.7)
			var z=randf_range(-7,11)
			block(x,0.12,z,0.045,0.28,0.045,"588e39")
			var petal=["fff9e4","ff9c93","e9beff"].pick_random()
			for j in 5:
				block(x+cos(j*1.257)*.07,.28,z+sin(j*1.257)*.07,.102,.066,.102,petal,"ball")
			block(x,.31,z,.10,.065,.1,"ffa527","ball")
		for z in [-5,4]:
			block(side*3,1.3,z,0.105,2.6,0.105,"264957","pole")
			for y in [.23,2.32,2.99]:
				block(side*3,y,z,.24,.105,.24,"ffbe61","pole")
			for dx in [-.17,.17]:
				block(side*3+dx,2.68,z,.036,.61,.42,"254955")
			block(side*3,2.68,z,0.39,0.58,0.39,"ffe49a")
			block(side*3,3.1,z,0.72,0.4,0.72,"254955","cone")
			obstacles.append(Vector3(side*3,0,z))
	foliage()
	courtyard()
	# The opening between the posts lines up with the street entrance.
	for side in [-1,1]:
		block(side*2.52,1.54,10.54,.68,3.08,.68,"fff0ce")
		block(side*2.52,3.1,10.54,.87,.2,.87,"255961")
		block(side*2.52,3.49,10.54,.53,.53,.53,"ffbe61","ball")
		for j in 10:
			block(side*(3.28+j*.78),.47,10.54,.57,.63,.34,"fff0ce")
			block(side*(3.28+j*.78),.47,10.54,.43,.49,.36,"255961")
		for y in [.18,2.68,2.86]:
			block(side*2.52,y,10.54,.77,.09,.77,"255961")
		block(side*6.87,.48,10.54,8.08,.96,.31,"cf9361")
		block(side*6.87,1.01,10.54,8.13,.13,.46,"fff0ce")
	# Academy facade and clock
	block(0,2.65,-11,17,5.4,5,"f2dcae")
	block(0,5.42,-11,18,0.22,6,"fff3da")
	for s in [-1,1]:
		block(0,6.2,-11+s*1.5,18,0.28,3.6,"b54f36").rotation.x=s*0.49
	for x in [-7,-5,-3,3,5,7]:
		for y in [1.55,4]:
			block(x,y,-8.44,1.42,1.92,0.18,"fff7df")
			block(x,y,-8.32,1.19,1.65,0.12,"41809c")
			block(x,y,-8.23,0.08,1.7,0.1,"f9edcc")
			block(x,y+0.25,-8.23,1.22,0.08,0.1,"f9edcc")
	block(0,4.15,-9.9,4.2,8.3,3.9,"ebbf83")
	block(0,8.32,-9.9,4.65,0.32,4.4,"fff1cc")
	block(0,10,-9.9,6.6,3.5,6.6,"286477","cone").mesh.radial_segments=4
	get_child(-1).rotation.y=PI/4
	for i in 12:
		var a=i*TAU/12
		block(.87*sin(a),6.68+.87*cos(a),-7.68,.058,.148,.045,"275364").rotation.z=-a
	for side in [-1,1]:
		for floor_y in [1.55,4.]:
			for j in 3:
				var col=side*(3+j*2.)
				block(col,floor_y-.89,-8.21,1.51,.12,.45,"fff0ce")
	block(0,6.68,-7.9,2.26,2.26,0.22,"275364","ball")
	block(0,6.68,-7.81,2,2,0.22,"fff1cc","ball")
	block(0,7,-7.68,0.075,0.7,0.08,"22364a")
	block(0.2,6.59,-7.68,0.55,0.08,0.08,"22364a").rotation.z=-0.45
	block(0,1.65,-7.8,3,3.3,0.34,"653928")
	for s in [-1,1]:
		block(s*0.68,1.64,-7.57,1.27,3.04,0.13,"23556a")
		block(s*0.19,1.45,-7.45,0.09,0.53,0.1,"ffcf67")
	block(0,3.99,-7.73,4.1,0.93,0.27,"174855")
	var label=Label3D.new()
	add_child(label)
	label.text="공학관  ·  PYTHON"
	label.font=font
	label.font_size=76
	label.pixel_size=0.006
	label.position=Vector3(0,4,-7.55)
	marker=block(0,2.3,-6.8,0.48,0.48,0.48,"ffca36")
	marker.rotation.z=PI/4
	mats["ffca36"].emission_enabled=true
	mats["ffca36"].emission=Color("ffb400")

var rig=preload("res://scripts/student_rig.gd").new()

func student():
	add_child(preload("res://models/academy.glb").instantiate())
	add_child(hero)
	hero.position=Vector3(-1.65,0,6)
	hero.add_child(body)
	body.add_child(rig)
	rig.bind_student(null)
	rig.lighting(sun)

var headwear
var outfit=Vector2i(-1,-1)

func dress(hair,gear):
	if outfit==Vector2i(hair,gear): return
	outfit=Vector2i(hair,gear)
	if headwear: headwear.free()
	headwear=BoneAttachment3D.new()
	rig.add_child(headwear)
	headwear.bone_name="head"
	if hair==1:
		part(headwear,Vector3(0,.096,.103),Vector3(.103,.1,.106),"f4c366","ball")
		part(headwear,Vector3(0,.069,.096),Vector3(.108,.024,.098),"255961","pole")
	elif hair==2:
		for side in [-1,1]:
			part(headwear,Vector3(side*.087,-.055,.081),Vector3(.077,.19,.093),"f4c366","ball").rotation.z=side*.24
			part(headwear,Vector3(side*.082,-.006,.081),Vector3(.084,.022,.092),"be4852","pole")
	if gear==1:
		for side in [-1,1]:
			part(headwear,Vector3(side*.11,-.034,-.002),Vector3(.044,.095,.085),"214454","ball")
			part(headwear,Vector3(side*.129,-.034,-.002),Vector3(.014,.061,.058),"ffc066","ball")
			part(headwear,Vector3(side*.107,.045,0),Vector3(.017,.15,.03),"214454").rotation.z=side*.17
		part(headwear,Vector3(0,.126,0),Vector3(.2,.015,.029),"214454")
	elif gear==2:
		part(headwear,Vector3(0,.105,.007),Vector3(.25,.157,.262),"255961","ball")
		part(headwear,Vector3(0,.067,-.088),Vector3(.249,.019,.185),"ffbe61","ball")

func animate(dt,moving,run):
	rig.walk(dt,moving,run,tick)

func batch_scenery():
	var groups={}
	for node in get_children():
		if not node is MeshInstance3D or node==marker or node in motes: continue
		var mesh=node.mesh
		var key=[mesh.get_class(),node.material_override]
		if mesh is CylinderMesh: key.append_array([mesh.top_radius,mesh.radial_segments])
		if not groups.has(key): groups[key]=[]
		groups[key].append(node)
	for nodes in groups.values():
		if nodes.size()<3: continue
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=nodes[0].mesh
		var material=nodes[0].material_override

		batch.instance_count=nodes.size()
		for i in nodes.size():
			batch.set_instance_transform(i,nodes[i].transform)
			nodes[i].free()
		var group=MultiMeshInstance3D.new()
		group.multimesh=batch
		group.material_override=material
		add_child(group)
	leaves.clear()

func arcade():
	for side in [-1,1]:
		for bay in [2,4,6,8]:
			var x=side*bay
			block(x,1.32,-7.87,.33,2.64,.38,"fff3da","pole")
			for y in [.19,2.49]:
				block(x,y,-7.87,.5,.27,.52,"e8ba82")
			block(x,4,-8.24,.16,2.7,.28,"fff3da")
			if bay==8: continue
			for i in 15:
				var a=PI*i/14
				block(x+side+cos(a),2.28+.76*sin(a),-7.88,.265,.245,.4,"fff3da").rotation.z=a-PI/2
			block(x+side,6.16,-9.06,1,.96,.88,"ffe6ba")
			block(x+side,6.19,-8.59,.59,.73,.08,"255669")
			for j in [-1,1]:
				block(x+side+.31*j,6.74,-9.05,.94,.15,1.12,"214b60").rotation.z=-j*.68
		block(side*5,3.13,-7.98,6.2,.15,.76,"ba6243")
		block(side*1.91,6.4,-7.88,.19,3.77,.23,"fff3da")
		block(side*1.54,5.98,-7.77,.55,2.06,.1,"136073")
		block(side*1.54,5.95,-7.7,.29,.29,.07,"ffd678").rotation.z=PI/4
	for i in 12:
		var a=i*TAU/12
		block(.83*sin(a),6.68+.83*cos(a),-7.67,.054,.17,.05,"784532").rotation.z=-a
	block(0,11.71,-9.9,.34,.42,.34,"ffd678","ball")
	block(0,12.13,-9.9,.076,1,.076,"784532")
	block(.46,12.41,-9.9,.91,.47,.05,"e76448")

var preferences=preload("res://scripts/settings.gd").new()

var crossing=false

func travel(change,force_animation=false):
	if crossing: return
	if testing and not force_animation:
		change.call()
		return
	crossing=true
	var layer=CanvasLayer.new()
	layer.layer=18
	add_child(layer)
	var veil=ColorRect.new()
	veil.color=Color("102536")
	veil.modulate.a=0.
	layer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tween=create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(veil,"modulate:a",1.,.16)
	tween.tween_interval(.04)
	tween.tween_callback(change)
	tween.tween_interval(.06)
	tween.tween_property(veil,"modulate:a",0.,.26)
	tween.tween_callback(func():
		layer.queue_free()
		crossing=false)

func _input(event):
	if is_instance_valid(journey) and journey.is_inside_tree() and journey.visible:
		if event is InputEventKey:
			if event.pressed and not event.echo and event.keycode in [KEY_J,KEY_ESCAPE]: journey.close()
			get_viewport().set_input_as_handled()
		return
	if crossing:
		get_viewport().set_input_as_handled()
		return
	if coach.is_inside_tree() and coach.visible:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
			coach.close()
			get_viewport().set_input_as_handled()
		return
	if is_instance_valid(tryout.veil) and tryout.veil.visible:
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
			tryout.veil.hide()
			get_viewport().set_input_as_handled()
		return
	if town.visible:
		town.handle(event)
		return
	if festival.visible:
		festival.handle(event)
		return
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		active_until=Time.get_ticks_msec()+1100
	if life.visible:
		life.handle(event)
		return
	if not is_instance_valid(chooser) or chooser.visible or confirm_load.visible or message_box.visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F11:
			get_viewport().set_input_as_handled()
			preferences.change("fullscreen",0)
			return
		if preferences.visible and event.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			preferences.close()
			return
		if not lesson.visible and not transcript.visible and event.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			preferences.open()
			return
	if preferences.visible: return
	if not transcript.visible and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F4 and not event.alt_pressed:
		get_viewport().set_input_as_handled()
		if welcome.visible: begin(true)
		elif not lesson.visible: toggle()
		switch_practice()
		return
	if welcome.visible:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_TAB]:
			get_viewport().set_input_as_handled()
			begin(event.keycode==KEY_TAB)
		return
	if transcript.visible:
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			hide_roster()
		return
	if lesson.visible and suggestions.handle(event):
		get_viewport().set_input_as_handled()
		return
	if lesson.visible and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		commit_input()
	if event is InputEventKey and event.pressed and not event.echo:
		if lesson.visible:
			if event.keycode==KEY_ESCAPE and not editor.has_ime_text(): toggle()
			elif event.keycode==KEY_F6:
				get_viewport().set_input_as_handled()
				expand_code()
			elif event.keycode==KEY_F5 and not event.echo:
				get_viewport().set_input_as_handled()
				submit(false)
			elif event.ctrl_pressed and event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
				get_viewport().set_input_as_handled()
				submit()
		elif event.keycode==KEY_J:
			journey.show_task()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_B:
			town.open()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_M:
			get_viewport().set_input_as_handled()
			travel(life.open.bind("city"))
		elif event.keycode==KEY_F and contact_id()>=0:
			get_viewport().set_input_as_handled()
			town.contacts.meet(town,contact_id())
		elif event.keycode==KEY_F and hero.position.x>10.:
			toggle()
		elif event.keycode==KEY_H or (event.keycode==KEY_F and near()):
			get_viewport().set_input_as_handled()
			travel(life.open.bind("home" if event.keycode==KEY_H else ("street" if by_gate() else "lobby")))
		elif event.keycode==KEY_TAB:
			get_viewport().set_input_as_handled()
			toggle()
	if lesson.visible: return
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		yaw-=event.relative.x*0.00005*preferences.values.sensitivity
		pitch=clamp(pitch+event.relative.y*0.00004*preferences.values.sensitivity,-0.05,0.85)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==4: zoom=max(2.6,zoom-0.5)
		if event.button_index==5: zoom=min(8,zoom+0.5)

var mini
var next_draw=0.

func local_map(parent,y):
	var box=panel(parent,1056,y,200,168)
	mini=ui(box,Control.new(),0,0,200,168)
	mini.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mini.draw.connect(draw_local.bind(mini))

func draw_local(view):
	var street=view!=campus_map
	if street and (not life.room or life.room.zone!="street"): return
	var pos=hero.position-life.room.position if street else hero.position
	var scale_map=Vector2(10,7) if street else Vector2(6,6)
	var center=Vector2(100,78)
	view.draw_rect(Rect2(87,13,26,137),Color("536b70"))
	if street:
		for action in life.room.actions:
			if not action[0].begins_with("store"): continue
			var right=action[2].x>0
			var point=Vector2(124 if right else 11,74+action[2].z*7)
			view.draw_rect(Rect2(point,Vector2(65,24)),Color("336064"))
			view.draw_string(font,point+Vector2(5,17),["편의점","카페","전자","미용실","가구"][int(action[0].right(1))],HORIZONTAL_ALIGNMENT_LEFT,61,13)
	else:
		view.draw_rect(Rect2(108,61,78,15),Color("536b70"))
		view.draw_string(font,Vector2(133,57),"열람대",HORIZONTAL_ALIGNMENT_LEFT,55,14)
		for npc in town.contacts.actors:
			view.draw_circle(center+Vector2(npc.position.x,npc.position.z)*scale_map,3.6,Color("79ffbd"))
	view.draw_string(font,Vector2(79,18),"정문" if street else "공학관",HORIZONTAL_ALIGNMENT_LEFT,77,14,Color("ffe7ae"))
	view.draw_string(font,Vector2(81,160),"도심" if street else "대학가",HORIZONTAL_ALIGNMENT_LEFT,78,14,Color("ffe7ae"))
	var p=center+Vector2(pos.x,pos.z)*scale_map
	var arrow=Vector2.UP.rotated(-hero.rotation.y)
	view.draw_circle(p,5.,Color.WHITE)
	view.draw_line(p,p+arrow*12,Color.WHITE,3.)

var campus_map

func contact_id():
	if near() or hero.position.x>10.: return -1
	return town.Contacts.nearest(town.contacts.actors,hero.position)

func by_gate():
	return hero.position.distance_to(Vector3(0,0,10))<2.2

func near():
	return by_gate() or hero.position.distance_to(Vector3(0,0,-7))<2.9

func _process(dt):
	if job.is_started(): finish_execution()
	var reading=journey.visible or coach.visible or town.visible or festival.visible or lesson.visible or transcript.visible or preferences.visible or (life.visible and not life.room)
	var dormant=inactive or (DisplayServer.get_name()!="headless" and get_window().mode==Window.MODE_MINIMIZED)
	var fps=60
	if dormant: fps=5
	elif reading and Time.get_ticks_msec()>active_until: fps=15
	elif not reading and (welcome.visible or preferences.values.economy): fps=30
	if Engine.max_fps!=fps: Engine.max_fps=fps
	var suspend=coach.visible or town.visible or festival.visible or lesson.visible or dormant or preferences.visible or transcript.visible
	if get_viewport().disable_3d!=suspend: get_viewport().disable_3d=suspend
	if reading or dormant or crossing: return
	tick+=dt
	if tick>=next_draw:
		next_draw=tick+.09
		if not life.visible: campus_map.queue_redraw()
		elif life.room and life.room.zone=="street" and is_instance_valid(mini): mini.queue_redraw()
	if life.visible:
		life.advance(dt)
		return
	breeze(dt)
	if welcome.visible:
		animate(dt,0,false)
		preview_camera()
		return
	town.contacts.advance(self,dt)
	marker.position.y=2.3+0.13*sin(tick*3)
	marker.rotate_y(dt)
	var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,yaw)
	var run=Input.is_key_pressed(KEY_SHIFT)
	animate(dt,dir.length(),run)
	if dir.length()>0:
		hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-dir.x,-dir.z),min(1,dt*13))
		var p=hero.position+dir*min(dt,0.05)*lerpf(3.5,6.,rig.sprint)
		for npc in town.contacts.actors:
			if p.distance_squared_to(npc.position)<.27 and p.distance_squared_to(npc.position)<hero.position.distance_squared_to(npc.position):
				p=npc.position+(p-npc.position).normalized()*.52
		for o in obstacles:
			if p.distance_to(o)<0.61: p=o+(p-o).normalized()*0.61
		if hero.position.x>10.: p.z=clampf(p.z,-1.19,4.8)
		hero.position=p.clamp(Vector3(-10,0,-6.9),Vector3(14.6 if p.z>=-1.2 and p.z<=4.81 else 10.,0,10))
	var focus=hero.position+Vector3.UP*1.12
	var offset=Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)*zoom
	if focus.z+offset.z < -7.37:
		var ratio=(-7.37-focus.z)/offset.z
		offset*=ratio
		offset.y+=2.55*(1-ratio)
	for o in obstacles:
		var t=clamp((o-focus).dot(offset)/offset.length_squared(),0,1)
		if (focus+offset*t-o-Vector3.UP*2).length()<1.42 and t>0.28:
			offset*=max(0.28,t-0.16)
	camera.position=focus+offset
	camera.look_at(focus)
	var person=contact_id()
	prompt.text="F   "+town.Contacts.PEOPLE[person][0]+"와 대화" if person>=0 else "F   야외 열람대에서 공부하기" if hero.position.x>10. else "F   정문 밖 대학가" if by_gate() else "F   공학관 로비" if near() else "WASD   이동     Shift   달리기     우클릭 드래그   시점     휠   확대"

func ui(parent,node,x,y,w,h,sz=18):
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	if node is Label: node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font",font)
	node.add_theme_font_size_override("font_size",sz)
	return node

func panel(parent,x,y,w,h):
	var n=ui(parent,Panel.new(),x,y,w,h)
	var style=StyleBoxFlat.new()
	style.bg_color=Color("10293af9")
	style.shadow_color=Color("0717224a")
	style.shadow_size=5
	style.set_corner_radius_all(14)
	style.set_border_width_all(1)
	style.border_color=Color("4d6972")
	n.add_theme_stylebox_override("panel",style)
	return n

func words(parent,msg,x,y,w,sz=18):
	var n=ui(parent,Label.new(),x,y,w,34,sz)
	n.text=msg
	return n

func button(parent,msg,x,y,w,action):
	var n=ui(parent,Button.new(),x,y,w,48)
	n.text=msg
	if parent==welcome or parent==hud:
		var kind="code"
		if action==preferences.open: kind="gear"
		elif action==show_roster: kind="book"
		elif w==204: kind="gate"
		elif msg.begins_with("자취방"): kind="home"
		elif msg=="학생증": kind="card"
		skin.badge(n,kind,23,24)
		n.text="     "+msg
	n.focus_mode=Control.FOCUS_NONE
	n.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	skin.decorate(n)
	n.pressed.connect(action)
	return n

var tasks=[]
var concepts=["print(\"봄\")처럼 글자는 따옴표로 감싸요. 숫자는 따옴표 없이 쓸 수 있어요.", "name = \"봄\"으로 값을 저장하고 print(name)으로 읽어요.", "곱셈과 나눗셈이 덧셈보다 먼저예요. 괄호로 계산 순서를 정해요.", "if 조건: 다음 줄을 네 칸 들여써요. 조건이 거짓이면 else: 아래를 실행해요.", "range(1, 4)는 1, 2, 3을 차례로 만들어요. 마지막 숫자는 포함하지 않아요.", "문자열의 첫 칸은 0번이에요. s[1:3]은 1번부터 3번 직전까지 잘라요.", "문자열 메서드는 점 뒤에 써요. \" ab \".strip()은 양끝 공백을 없애요.", "리스트는 순서가 있는 값의 모음이에요. a[0]은 첫 값, sum(a)는 합계예요.", "append는 끝에 추가해요. pop은 꺼내면서 지워요. 변경 뒤에는 목록을 따로 출력해요.", "for x in items: 아래에 들여쓴 코드는 항목마다 한 번씩 실행돼요.", "튜플은 순서대로 값을 묶어요. x, y = point처럼 한 번에 풀 수 있어요.", "집합은 중복을 없애요. 출력 순서가 필요하면 sorted로 정렬하세요.", "딕셔너리는 키와 값을 짝지어요. d[\"키\"]로 읽고 d.get(\"키\", 0)으로 기본값을 정해요.", "for k, v in d.items(): 로 키와 값을 함께 순회해요.", "문자열과 목록을 오갈 때 split으로 나누고 구분자.join(목록)으로 합쳐요.", "while은 조건이 참인 동안 반복해요. 매번 변수를 갱신해 종료 조건에 다가가세요.", "def 이름(값): 아래에 동작을 들여쓰고 이름(값)으로 호출해요.", "return은 계산한 값을 호출한 곳으로 돌려줘요. print(함수(값))로 확인해요.", "f 문자열은 따옴표 앞에 f를 쓰고 중괄호 안에 변수나 식을 넣어요.", "[식 for x in 목록]은 각 항목에 식을 적용한 새 리스트예요. 뒤에 if로 조건을 붙일 수 있어요.", "sorted는 정렬된 새 목록을 줘요. reverse=True는 큰 값부터 정렬해요.", "zip(a, b)는 같은 위치의 값들을 짝으로 묶어요. dict는 그 쌍을 사전으로 바꿔요.", "import math를 먼저 쓰고 math.sqrt(9)처럼 함수를 불러요.", "class는 객체의 설계도예요. 메서드의 첫 매개변수 self는 호출한 객체를 가리켜요.", "객체가 기억할 값은 self에 저장해요. 메서드를 호출해 값을 바꾸고 결과를 확인해요."]
var levels=["출력", "변수", "계산", "조건", "반복", "문자열", "문자 정리", "목록 읽기", "목록 편집", "목록 반복", "튜플", "집합", "사전", "사전 반복", "중간 정리", "while 반복", "함수 기초", "반환값", "문자열 조립", "축약 표현", "정렬과 탐색", "데이터 연결", "수학 모듈", "클래스", "학기 프로젝트"]
var completed={}
var drafts={}
var previous
var title
var tip
var python_path=""
var save_path="user://progress.cfg"
var program=""
const SAMPLE="scores = [72, 88, 96]\nfor score in scores:\n    print(score)"
var scratch=SAMPLE
var scratch_pos=Vector2i.ZERO
var playground=false
var practice_button
var target_title
var run_button
var job=Thread.new()
var job_context=[]
var save_delay=Timer.new()
var save_note
const HASH="7a81e95e5d28752c0a22b3eb6511738ce22749c78d58785bcd41678477b1be50"

func prepare():
	if testing: save_path="user://sandbox-test.cfg"
	for row in FileAccess.get_file_as_string("res://course/lessons.txt").split("\n",false):
		if not row.begins_with("#"):
			tasks.append(row.strip_edges().replace("\\n","\n").split("|"))
	if FileAccess.get_sha256("res://python.bin")!=HASH: return
	var archive=ZIPReader.new()
	if archive.open("res://python.bin")!=OK: return
	var folder=ProjectSettings.globalize_path("user://python-3.15.3/")
	DirAccess.make_dir_recursive_absolute(folder)
	for path in archive.get_files()+PackedStringArray(["runner.py"]):
		if not path in ["python.exe","python315.dll","python315.zip","python315._pth","vcruntime140.dll","vcruntime140_1.dll","LICENSE.txt","_ctypes.pyd","libffi-8.dll","libtommath.dll","unicodedata.pyd","runner.py"]: continue
		var dest=folder+path
		var data=FileAccess.get_file_as_bytes("res://course/runner.py") if path=="runner.py" else archive.read_file(path)
		if data.is_empty(): return
		if FileAccess.file_exists(dest):
			var hash=HashingContext.new()
			hash.start(HashingContext.HASH_SHA256)
			hash.update(data)
			if FileAccess.get_sha256(dest)==hash.finish().hex_encode(): continue
		var stream=FileAccess.open(dest,FileAccess.WRITE)
		if not stream: return
		stream.store_buffer(data)
		stream.close()
	archive.close()
	program=folder+"runner.py"
	python_path=folder+"python.exe"

var positions={}
var transcript
var rows=[]
var points_label
var campus_status
var suggestions=preload("res://scripts/suggestions.gd").new()
var help_buttons=[]
var header
var day_colors=["#a6e3ff","#ffe7b9","#b9deff","#f5c9b7","#ffa9a1"]

func commit_input():
	if editor.has_ime_text(): editor.apply_ime()

# Every block keeps the original 30 practice + 5 assessment layout.
var page_index=0
var page_previous
var page_next
var page_label
var review_button
var review_summary
var error_row=-1
var attempts={}
var missed={}
var hint_level=0

func first_of(unit):
	return int(unit/5.0)*35+(unit%5)*6

func exam_of(unit):
	return int(unit/5.0)*35+30+unit%5

func is_exam():
	return stage%35>=30

func chapter():
	return unit_for(stage)

func unit_for(index):
	var local=index%35
	return int(index/35.0)*5+(local-30 if local>=30 else int(local/6.0))

func exam_name(unit):
	return "중간고사" if unit%5==2 else ("기말고사" if unit%5==4 else "단원 시험")

func change_page(delta):
	page_index=clampi(page_index+delta,0,4)
	refresh_roster()

func choose_row(row,exam):
	enroll(page_index*5+row,exam)

func review_plan():
	var counts={}
	var best=-1
	for idx in missed:
		var unit=unit_for(idx)
		counts[unit]=counts.get(unit,0)+1
	for idx in missed:
		if best<0:
			best=idx
			continue
		var diff=counts[unit_for(idx)]-counts[unit_for(best)]
		if diff==0: diff=attempts.get(idx,0)-attempts.get(best,0)
		if diff>0 or (diff==0 and idx<best): best=idx
	if best<0: return {}
	return {"index":best,"unit":unit_for(best),"count":counts[unit_for(best)]}

func review_next():
	var plan=review_plan()
	if plan.is_empty(): return
	go_to(plan.index)
	hide_roster()
	lesson.show()
	hud.hide()
	editor.grab_focus()

func passed(unit):
	var count=0
	for i in range(first_of(unit),first_of(unit)+6):
		if completed.has(i): count+=1
	return count

# Portable progress uses plain JSON with fixed lesson slots, never executable resources.
var chooser
var confirm_load
var message_box
var pending={}
const LIMIT=4194304

func transfer_controls(sheet):
	button(sheet,"내보내기",22,69,204,choose_file.bind(true))
	button(sheet,"불러오기",239,69,204,choose_file.bind(false))
	chooser=FileDialog.new()
	chooser.access=FileDialog.ACCESS_FILESYSTEM
	chooser.use_native_dialog=true
	chooser.filters=PackedStringArray(["*.clsave ; CODE LIFE"])
	chooser.file_selected.connect(file_selected)
	add_child(chooser)
	confirm_load=ConfirmationDialog.new()
	confirm_load.title="학습 기록 불러오기"
	confirm_load.ok_button_text="백업 후 교체"
	confirm_load.cancel_button_text="취소"
	confirm_load.confirmed.connect(restore_file)
	confirm_load.canceled.connect(func(): pending={})
	add_child(confirm_load)
	message_box=AcceptDialog.new()
	message_box.title="CODE LIFE   ·   학습 기록"
	message_box.ok_button_text="확인"
	add_child(message_box)
	for dialog in [message_box,confirm_load]:
		var t=Theme.new()
		t.default_font=font
		t.default_font_size=17
		dialog.theme=t

func notify_user(msg):
	message_box.dialog_text=msg
	message_box.popup_centered()

func choose_file(exporting):
	if tryout.active:
		preferences.status.text="테스트 중에는 저장 파일을 옮길 수 없어요."
		return
	chooser.file_mode=FileDialog.FILE_MODE_SAVE_FILE if exporting else FileDialog.FILE_MODE_OPEN_FILE
	chooser.title="학습 기록 내보내기" if exporting else "학습 기록 불러오기"
	chooser.current_dir=OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	chooser.current_file=("CodeLife-"+Time.get_datetime_string_from_system().replace(":","-")+".clsave") if exporting else ""
	chooser.popup_centered_ratio(0.7)

func snapshot():
	var slots=[]
	for i in tasks.size():
		var pos=positions.get(i,Vector2i.ZERO)
		slots.append([completed.has(i),drafts.get(i,null),pos.x,pos.y,attempts.get(i,0),missed.has(i)])
	return {"format":"code-life-python","version":2,"town":town.data.duplicate(true),"festival":festival.data.duplicate(true),"scratch":scratch,"profile":profile.duplicate(),"stage":stage,"slots":slots}

func index_ok(n,maximum):
	return typeof(n) in [TYPE_FLOAT,TYPE_INT] and n>=0 and n<=maximum and int(n)==n

func read_profile(value):
	if value is Dictionary and value.get("student") is String and value.student.length()<=12 and not value.student.contains("\n") and not value.student.contains("\r") and index_ok(value.get("style"),2):
		if not value.get("plaid",true) is bool: return {}
		if not index_ok(value.get("hair",0),2) or not index_ok(value.get("gear",0),2): return {}
		return {"student":value.student.strip_edges(),"style":int(value.style),"plaid":value.get("plaid",true),"hair":int(value.get("hair",0)),"gear":int(value.get("gear",0))}
	return {}

func unpack(data):
	if not data is Dictionary or data.get("format")!="code-life-python" or (data.get("version")!=1 and data.get("version")!=2): return {}
	if not index_ok(data.get("stage"),tasks.size()-1): return {}
	var slots=data.get("slots")
	var legacy=data.version==1
	if not slots is Array or slots.size()!=(35 if legacy else tasks.size()) or data.stage>=slots.size(): return {}
	var record={"stage":int(data.stage),"completed":{},"drafts":{},"positions":{},"attempts":{},"missed":{}}
	record.scratch=data.get("scratch",SAMPLE)
	record.festival=festival.parse(data.get("festival",festival.fresh()))
	if record.festival.is_empty(): return {}
	if not record.scratch is String: return {}
	record.profile=read_profile(data.get("profile",{"student":"","style":0}))
	if record.profile.is_empty(): return {}
	for i in slots.size():
		var row=slots[i]
		if not row is Array or row.size()!=(4 if legacy else 6) or not row[0] is bool: return {}
		if not index_ok(row[2],LIMIT) or not index_ok(row[3],LIMIT): return {}
		if not legacy:
			if not index_ok(row[4],1000000000) or not row[5] is bool: return {}
			if row[4]>0: record.attempts[i]=int(row[4])
			if row[5]: record.missed[i]=true
		if row[0]: record.completed[i]=true
		if row[1]!=null:
			if not row[1] is String: return {}
			record.drafts[i]=row[1]
			record.positions[i]=Vector2i(int(row[2]),int(row[3]))
	record.town=town.model.parse(data.get("town",town.model.fresh()),self,record.completed)
	if record.town.is_empty(): return {}
	return record

func read_record(path):
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>LIMIT: return {}
	var doc=JSON.new()
	if doc.parse(f.get_as_text())!=OK: return {}
	return unpack(doc.data)

func write_record(path):
	if tryout.active: return false
	var json=JSON.stringify(snapshot())
	if json.to_utf8_buffer().size()>LIMIT: return false
	var temp=path+"."+str(Time.get_ticks_usec())+".tmp"
	var f=FileAccess.open(temp,FileAccess.WRITE)
	if not f: return false
	f.store_string(json)
	f.close()
	if FileAccess.get_file_as_string(temp)==json and DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))==OK:
		return true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	return false

func file_selected(path):
	if chooser.file_mode==FileDialog.FILE_MODE_SAVE_FILE:
		if path.get_extension().to_lower()!="clsave": path+=".clsave"
		if write_record(path):
			notify_user("내보내기 완료\n"+path+"\n\n학생 이름과 작성한 코드가 포함된 파일입니다. 개인적으로 보관하세요.")
		else: notify_user("파일을 저장하지 못했어요. 저장 위치와 여유 공간을 확인하세요.")
		return
	pending=read_record(path)
	if pending.is_empty():
		notify_user("지원하지 않거나 손상된 파일입니다. 현재 진도는 유지됩니다.")
		return
	confirm_load.dialog_text="현재 완료   %d / 175     →     불러올 기록   %d / 175\n\n과제와 자유 실습 코드, 진도를 교체합니다.\n기존 기록은 자동으로 백업합니다." % [completed.size(),pending.completed.size()]
	confirm_load.popup_centered()

func apply_record(record):
	town.data=record.town.duplicate(true)
	festival.data=record.festival.duplicate(true)
	festival.update_world()
	scratch=record.scratch
	scratch_pos=Vector2i.ZERO
	profile=record.profile
	stage=record.stage
	completed=record.completed
	attempts=record.attempts
	missed=record.missed
	positions=record.positions
	drafts=record.drafts
	question()

func import_record(record,backup):
	if tryout.active: return false
	if record.is_empty() or not write_record(backup): return false
	var old=unpack(snapshot())
	apply_record(record)
	if save_progress(): return true
	apply_record(old)
	return false

func restore_file():
	var backup="user://before-"+Time.get_datetime_string_from_system().replace(":","-")+"-"+str(Time.get_ticks_usec())+".clsave"
	if import_record(pending,backup):
		notify_user("학습 기록을 불러왔어요.\n이전 기록 백업\n"+ProjectSettings.globalize_path(backup))
	else:
		notify_user("백업이나 저장에 실패했어요. 현재 학습 기록을 유지합니다.")
	pending={}

func check_transfer():
	var file="user://test-transfer.clsave"
	var backup="user://test-backup.clsave"
	var old=snapshot()
	old.version=1
	old.slots.resize(35)
	for row in old.slots: row.resize(4)
	var migrated=unpack(JSON.parse_string(JSON.stringify(old)))
	var ok=not migrated.is_empty() and migrated.stage==34 and migrated.completed.size()==35 and migrated.drafts[21]==drafts[21] and migrated.positions[21]==positions[21]
	print("LEGACY ",ok)
	ok=ok and write_record(file)
	var record=read_record(file)
	ok=ok and record.get("stage")==34 and record.completed.size()==35 and record.scratch==scratch
	var bad=snapshot()
	bad.slots[0][1]=123
	ok=ok and unpack(bad).is_empty()
	bad=snapshot()
	bad.version=3
	ok=ok and unpack(bad).is_empty()
	if not ok:
		print("TRANSFER INVALID ",record.keys())
		return false
	completed={}
	stage=3
	drafts={3:'print("파이썬 " + "입문")'}
	positions={3:Vector2i(16,0)}
	question()
	ok=ok and import_record(record,backup) and points_label.text.contains("600 XP")
	var previous_record=read_record(backup)
	ok=ok and previous_record.stage==3 and previous_record.positions[3].x==16
	ok=ok and previous_record.drafts[3]=='print("파이썬 " + "입문")'
	ok=ok and not import_record({},backup) and completed.size()==35
	for path in [file,backup]: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return ok

func roster():
	transcript=CanvasLayer.new()
	transcript.layer=4
	add_child(transcript)
	var shade=ColorRect.new()
	shade.color=Color("061226b8")
	transcript.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sheet=panel(transcript,26,64,912,584)
	academics.build(self)
	sheet.get_theme_stylebox("panel").bg_color=Color("102331")
	page_label=words(sheet,"",36,24,410,23)
	page_label.modulate=Color("ffe1a3")
	page_previous=button(sheet,"← 이전",451,22,130,change_page.bind(-1))
	page_next=button(sheet,"다음 →",595,22,130,change_page.bind(1))
	button(sheet,"닫기   Esc",739,22,140,hide_roster)
	points_label=words(sheet,"",36,77,820,18)
	for i in 5:
		var row=panel(sheet,32,132+i*76,848,66)
		var caption=words(row,"",18,16,292,18)
		var progress=skin.bar(row,307,29,121,8)
		var attend=button(row,"실습",456,9,165,choose_row.bind(i,false))
		var exam=button(row,"시험",635,9,193,choose_row.bind(i,true))
		rows.append([caption,attend,exam,progress,row])
	review_summary=words(sheet,"",36,525,550,16)
	review_button=button(sheet,"오답 복습",599,516,280,review_next)
	transcript.hide()

func show_roster():
	commit_input()
	save_progress()
	editor.release_focus()
	page_index=int(chapter()/5.0)
	refresh_roster()
	transcript.show()

func refresh_roster():
	var total=0
	var tests=0
	var submitted=0
	for count in attempts.values(): submitted+=count
	page_previous.disabled=page_index==0
	page_next.disabled=page_index==4
	var academic=academics.summary(completed)
	academics.refresh(academic,page_index)
	page_label.text="%s   ·   %s" % [academics.term_name(page_index),["기초","문자와 목록","자료 구조","함수와 표현","프로젝트"][page_index]]
	var plan=review_plan()
	review_summary.text="실습 6개를 마치면 시험과 다음 수업이 열려요."
	if not plan.is_empty():
		review_summary.text="추천   %d일차 %s   ·   오답 %d개   ·   선택 문제 제출 %d회" % [plan.unit+1,levels[plan.unit],plan.count,attempts.get(plan.index,0)]
	review_button.text="추천 복습   ·   전체 오답 %d개" % missed.size()
	review_button.disabled=missed.is_empty()
	for unit in levels.size():
		var count=passed(unit)
		total+=count
		var done=completed.has(exam_of(unit))
		if done: tests+=1
		var i=unit-page_index*5
		if i<0 or i>=5: continue
		rows[i][0].text="%d일   %s   ·   %d / 6" % [unit+1,levels[unit],count]
		rows[i][1].text="복습" if count==6 else "이어서 풀기"
		rows[i][3].value=count
		rows[i][4].get_theme_stylebox("panel").border_color=Color("ffd393" if chapter()==unit else "375360")
		skin.decorate(rows[i][1],"primary" if chapter()==unit else "plain")
		rows[i][1].disabled=unit>0 and passed(unit-1)<6
		rows[i][2].disabled=count<6
		rows[i][2].text=exam_name(unit)+(" ✓" if done else (" 잠김" if count<6 else ""))
	var xp=academic.xp
	var rank="과정 수료" if xp==3000 else "Lv. %d" % academic.level
	points_label.text="%s    %d XP    ·    실습 %d / 150    ·    시험 %d / 25    ·    누적 제출 %d회" % [rank,xp,total,tests,submitted]
	hud_bar.value=passed(chapter())
	period=2 if completed.has(exam_of(chapter())) else (1 if passed(chapter())>=3 else 0)
	goal.text="%s   ·   %s   ·   %s" % [academics.term_name(int(academic.day/5.0)),["아침","오후","저녁"][period],rank]
	town.look()
	campus_status.text="%d일차    /    %s    ·    %d / 6" % [chapter()+1,levels[chapter()],passed(chapter())]
	refresh_banner()
	sun.rotation_degrees=Vector3([-43,-54,-61,-41,-29][chapter()%5],[-37,-21,12,30,48][chapter()%5],0)
	sun.light_color=Color(["fff2d5","ffe9bd","fffaf2","ffdba6","ffb388"][chapter()%5])
	var env=get_viewport().world_3d.environment
	var horizon=Color(day_colors[chapter()%5])
	if period==2:
		sun.rotation_degrees=Vector3(-18,56,0)
		sun.light_color=Color("ffae76")
		horizon=Color("ff987c")
	elif period==1:
		sun.rotation_degrees=Vector3(-54,22,0)
		sun.light_color=Color("fff5df")
	env.sky.sky_material.set_shader_parameter("dusk",float(period==2))
	env.ambient_light_color=Color("c6b8df" if period==2 else "d6e5ff")
	env.ambient_light_energy=.39 if period==2 else .47
	mats["41809c"].albedo_color=Color("ffc16f" if period==2 else "41809c")
	for key in ["41809c","ffe49a"]:
		mats[key].emission_enabled=period==2
		mats[key].emission=Color("ffb758")
		mats[key].emission_energy_multiplier=.42
	env.sky.sky_material.set_shader_parameter("horizon",Vector3(horizon.r,horizon.g,horizon.b))
	var overcast=chapter()==2
	env.sky.sky_material.set_shader_parameter("storm",float(overcast))
	env.fog_density=.019 if overcast else .009
	env.fog_light_color=horizon
	sun.light_energy=.16 if overcast else .29
	plaza_art.light_cycle(period,overcast)
	rig.lighting(sun)

func hide_roster():
	transcript.hide()
	if lesson.visible: editor.grab_focus()

func enroll(unit,exam):
	var target=first_of(unit)
	while target<first_of(unit)+5 and completed.has(target) and passed(unit)<6: target+=1
	if exam: target=exam_of(unit)
	go_to(target)
	transcript.hide()
	lesson.show()
	hud.hide()
	editor.grab_focus()

func go_to(index):
	commit_input()
	save_progress()
	playground=false
	stage=index
	question()
	save_progress()

func backward():
	if is_exam(): show_roster()
	else: move(-1)

func forward():
	if is_exam() or stage%35==29: show_roster()
	else: move(1)

func read_progress(path):
	var cfg=ConfigFile.new()
	if cfg.load(path)!=OK: return null
	if not cfg.has_section("course"): return null
	if not cfg.get_value("course","completed",{}) is Dictionary or not cfg.get_value("course","drafts",{}) is Dictionary: return null
	return cfg

func load_progress():
	if tryout.active: return
	var config=read_progress(save_path)
	if not config:
		config=read_progress(save_path+".previous")
		if config:
			backup_ready=true
			if not testing: notify_user.call_deferred("기본 저장을 읽지 못해 직전 자동 저장으로 복구했어요.")
	if config:
		var event_data=festival.parse(config.get_value("course","festival",festival.fresh()))
		festival.data=festival.fresh() if event_data.is_empty() else event_data
		var practice=config.get_value("course","scratch",SAMPLE)
		if practice is String: scratch=practice
		var saved=read_profile(config.get_value("course","profile",{}))
		if not saved.is_empty(): profile=saved
		stage=clampi(config.get_value("course","stage",0),0,tasks.size()-1)
		attempts=config.get_value("course","attempts",{})
		missed=config.get_value("course","missed",{})
		positions=config.get_value("course","positions",{})
		completed=config.get_value("course","completed",{})
		drafts=config.get_value("course","drafts",{})
		var state=town.model.parse(config.get_value("course","town",town.model.fresh()),self,completed)
		town.data=town.model.fresh() if state.is_empty() else state
		town.look()

func save_progress():
	save_delay.stop()
	if not tryout.active and not testing and not backup_ready and FileAccess.file_exists(save_path):
		if not preserve_previous(save_path):
			save_note.text="백업 실패 · 저장 보류"
			return false
	backup_ready=true
	var pos=Vector2i(editor.get_caret_column(),editor.get_caret_line())
	if playground:
		scratch=editor.text
		scratch_pos=pos
	else:
		drafts[stage]=editor.text
		positions[stage]=pos
	if tryout.active:
		save_note.text="테스트 · 저장 안 함"
		return true
	var config=ConfigFile.new()
	config.set_value("course","scratch",scratch)
	config.set_value("course","festival",festival.data)
	config.set_value("course","town",town.data)
	config.set_value("course","profile",profile)
	config.set_value("course","positions",positions)
	config.set_value("course","attempts",attempts)
	config.set_value("course","missed",missed)
	config.set_value("course","stage",stage)
	config.set_value("course","completed",completed)
	config.set_value("course","drafts",drafts)
	var temp=save_path+".tmp"
	var ok=config.save(temp)==OK
	if ok and read_progress(save_path):
		var old=ProjectSettings.globalize_path(save_path)
		ok=DirAccess.copy_absolute(old,old+".previous.tmp")==OK and DirAccess.rename_absolute(old+".previous.tmp",old+".previous")==OK
	ok=ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(save_path))==OK
	save_note.text="자동 저장됨" if ok else "저장 실패"
	save_note.modulate=Color("9de3c5" if ok else "ff987a")
	return ok

func interface():
	add_child(town)
	town.setup(self)
	add_child(festival)
	festival.setup(self)
	add_child(save_delay)
	save_delay.one_shot=true
	save_delay.wait_time=0.35
	save_delay.timeout.connect(save_progress)
	prepare()
	if not testing: load_progress()
	hud=CanvasLayer.new()
	add_child(hud)
	local_map(hud,90)
	campus_map=mini
	var card=panel(hud,24,23,318,105)
	skin.badge(card,"book",32,32,1.15)
	campus_status=words(card,"",57,14,255,17)
	campus_status.modulate=Color("ffe0a2")
	goal=words(card,"",21,49,280,17)
	hud_bar=skin.bar(card,21,87,276)
	add_child(journey)
	journey.setup(self)
	button(hud,"학교",521,23,116,journey.browse.bind(journey.Section.SCHOOL,0))
	button(hud,"커리어",648,23,130,journey.browse.bind(journey.Section.CAREER,0))
	button(hud,"생활 B",789,23,125,town.open)
	button(hud,"설정",925,23,118,preferences.open)
	skin.decorate(button(hud,"실습   Tab",1056,23,200,toggle),"primary")
	prompt=words(panel(hud,330,634,620,56),"",0,10,620,17)
	prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	lesson=CanvasLayer.new()
	add_child(lesson)
	var backdrop=ColorRect.new()
	backdrop.color=Color("081827")
	lesson.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg=panel(lesson,32,26,1216,668)
	skin.rule(bg,24,73,1168,1)
	skin.rule(bg,384,90,1,550)
	skin.rule(bg,29,95,4,23,"ffc783")
	bg.get_theme_stylebox("panel").bg_color=Color("102232fa")
	title=words(bg,"",30,18,550,21)
	title.modulate=Color("ffda87")
	save_note=words(bg,"",586,18,142,15)
	button(bg,"목표",724,12,92,journey.show_task)
	button(bg,"설정",824,12,94,preferences.open)
	button(bg,"시간표",926,12,100,show_roster)
	button(bg,"Esc   돌아가기",1034,12,150,toggle)
	hint=words(bg,"",45,89,320,23)
	guide=words(bg,"",30,137,338,18)
	guide.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	guide.size.y=134
	guide.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	var target=panel(bg,28,277,342,150)
	target.get_theme_stylebox("panel").bg_color=Color("0a1c2c")
	skin.rule(target,18,43,306,1)
	target_title=words(target,"목표 출력",17,8,270,16)
	target_title.modulate=Color("75e7c8")
	tip=words(target,"",17,51,305,19)
	tip.size.y=86
	tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tip.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	help_buttons.append(button(bg,"힌트",28,444,152,func(): show_tip(false)))
	help_buttons.append(button(bg,"풀이와 해설",191,444,178,func(): show_tip(true)))
	practice_button=button(bg,"자유 실습실    F4",28,518,341,switch_practice)
	previous=button(bg,"← 이전",28,594,132,backward)
	next_button=button(bg,"다음 문제  →",174,594,195,forward)
	skin.badge(bg,"code",414,96)
	header=words(bg,"",437,79,382,16)
	wide_button=button(bg,"확대   F6",827,79,126,expand_code)
	wide_button.size.y=34
	wide_button.add_theme_font_size_override("font_size",15)
	cursor_status=words(bg,"",972,79,208,15)
	cursor_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	cursor_status.modulate=Color("9bc2ce")
	editor=ui(bg,CodeEdit.new(),400,117,784,364,23)
	style_editor(editor)
	tip.add_theme_font_override("font",editor.get_theme_font("font"))
	editor.caret_changed.connect(update_cursor)
	editor.text_changed.connect(changed)
	result_title=words(bg,"",402,482,700,17)
	results_panel=panel(bg,400,517,784,67)
	results_panel.get_theme_stylebox("panel").border_color=Color("395367")
	results_button=button(bg,"결과 펼치기",1031,482,153,resize_result)
	results_button.size.y=33
	results_button.add_theme_font_size_override("font_size",15)
	output=ui(bg,RichTextLabel.new(),416,521,752,59)
	output.add_theme_font_override("normal_font",font)
	output.add_theme_font_size_override("normal_font_size",18)
	output.selection_enabled=true
	skin.decorate(button(bg,"코드 초기화",400,594,160,reset_code),"quiet")
	add_child(coach)
	coach.setup(self)
	button(bg,"학습 도구",574,594,172,coach.open)
	run_button=button(bg,"실행   F5",760,594,132,func(): submit(false))
	send_button=button(bg,"제출    Ctrl + Enter",906,594,278,submit)
	skin.decorate(send_button,"primary")
	bg.add_child(suggestions)
	suggestions.setup(editor,font)
	add_child(tryout)
	add_child(preferences)
	preferences.setup(self)
	roster()
	question()
	lesson.hide()

var wide_button
var results_panel
var results_button

func resize_result():
	var offset=126 if editor.size.y>300 else 0
	editor.size.y=364-offset
	result_title.position.y=482-offset
	results_button.position.y=482-offset
	results_button.text="결과 접기" if offset else "결과 펼치기"
	results_panel.position.y=517-offset
	results_panel.size.y=67+offset
	output.position.y=521-offset
	output.size.y=59+offset
	suggestions.hide()

func expand_code():
	commit_input()
	suggestions.hide()
	var wide=editor.position.x>100
	editor.position.x=28 if wide else 400
	editor.size.x=1156 if wide else 784
	wide_button.text="축소   F6" if wide else "확대   F6"
	editor.grab_focus()

func toggle():
	commit_input()
	if lesson.visible: editor.release_focus()
	lesson.visible=not lesson.visible
	hud.visible=not lesson.visible
	if lesson.visible: editor.grab_focus.call_deferred()
	else:
		save_progress()
		if life.back_to!="": life.resume()

func switch_practice():
	commit_input()
	if not save_progress(): return
	playground=not playground
	question()

func reset_code():
	commit_input()
	var starter=SAMPLE if playground else tasks[stage][2]
	if editor.text==starter:
		editor.grab_focus()
		return
	editor.begin_complex_operation()
	editor.select_all()
	editor.delete_selection()
	editor.insert_text_at_caret(starter)
	editor.end_complex_operation()
	place_cursor(false)
	editor.grab_focus()
	save_progress()
	result_state.call_deferred("초기화 완료   ·   Ctrl + Z로 되돌리기")

func update_cursor():
	cursor_status.text="%d행    %d열" % [editor.get_caret_line()+1,editor.get_caret_column()+1]

func result_state(text,color="85dece"):
	result_title.text=text
	result_title.modulate=Color(color)
	output.scroll_to_line(0)

func show_tip(solution):
	if playground or is_exam(): return
	var task=tasks[stage]
	suggestions.hide()
	if solution:
		result_state("풀이와 해설   ·   "+task[0],"ffda87")
		output.text=task[7]+"\n\n"+task[4]+"\n\n출력\n"+task[5]
	else:
		hint_level=hint_level%3+1
		result_state("힌트 %d / 3   ·   %s" % [hint_level,["개념","접근 방법","핵심 원리"][hint_level-1]],"ffda87")
		output.text=[concepts[chapter()]+"\n힌트를 다시 누르면 다음 단계로 넘어가요.",task[3],task[7]][hint_level-1]
	editor.grab_focus()

func clear_error_row():
	if error_row>=0 and error_row<editor.get_line_count():
		editor.set_line_background_color(error_row,Color.TRANSPARENT)
	error_row=-1

func changed():
	clear_error_row()
	result_state("실행 결과")
	output.text=""
	save_note.text="저장 중…"
	save_delay.start()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and DisplayServer.get_name()!="headless": inactive=true
	if what==NOTIFICATION_APPLICATION_FOCUS_IN: inactive=false
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(editor) and editor.has_focus():
		commit_input()
		save_progress()
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(editor):
		save_progress()

func move(delta):
	if delta>0 and not completed.has(stage): return
	if stage%35+delta<0 or stage%35+delta>=30: return
	go_to(stage+delta)

func update_progress():
	refresh_roster()
	practice_button.text="수업으로 돌아가기    F4" if playground else "자유 실습실    F4"
	target_title.text="실행 제한" if playground else "목표 출력"
	run_button.visible=not playground
	previous.visible=not playground
	next_button.visible=not playground
	send_button.text="실행    Ctrl + Enter" if playground else "제출    Ctrl + Enter"
	if playground:
		title.text="자유 실습실    /    Python 3.15.3"
		header.text="main.py    ·    채점 없이 실행"
		for b in help_buttons: b.hide()
		return
	var exam=is_exam()
	var label=exam_name(chapter()) if exam else "실습 %d / 6" % ((stage%35)%6+1)
	title.text="%d일차    /    %s     ·     %s     %s" % [chapter()+1,levels[chapter()],label,"✓ 완료" if completed.has(stage) else ""]
	header.text="main.py    /    시험 중에는 힌트와 풀이가 없어요." if exam else "main.py    /    Python 3.15.3    ·    "+coach.difficulty(stage)
	for b in help_buttons: b.visible=not exam
	previous.text="시간표" if exam else "← 이전"
	previous.disabled=stage%35==0
	next_button.text="성적 보기" if exam or stage%35==29 else "다음 문제  →"
	next_button.disabled=not completed.has(stage)

func place_cursor(restore):
	var last=editor.get_line_count()-1
	var line=editor.get_line(last)
	var col=line.length()
	for pair in ['""',"''","()"," )"]:
		if line.contains(pair): col=line.rfind(pair)+1; break
	if restore and playground:
		last=clampi(scratch_pos.y,0,last)
		col=clampi(scratch_pos.x,0,editor.get_line(last).length())
	elif restore and positions.has(stage):
		last=clampi(positions[stage].y,0,last)
		col=clampi(positions[stage].x,0,editor.get_line(last).length())
	editor.set_caret_line(last)
	editor.set_caret_column(col)
	update_cursor()
	result_state("실행 결과")

func question():
	if editor.size.y<300: resize_result()
	if editor.position.x<100: expand_code()
	clear_error_row()
	suggestions.hide()
	hint_level=0
	var task=tasks[stage]
	hint.text="내 코드 연습장" if playground else task[0]
	guide.text="리스트, 딕셔너리, 반복문, 함수와 클래스를 연습해 보세요. math 모듈을 쓸 수 있어요. 과제와 별도로 자동 저장돼요." if playground else task[1]
	tip.add_theme_font_size_override("font_size",16 if not playground and task[5].length()>23 else 19)
	tip.text="2초   ·   4,096자\n출력 100회 / 8,000자\n파일·네트워크 사용 불가" if playground else task[5]
	editor.deselect()
	editor.text=scratch if playground else drafts.get(stage,task[2])
	editor.clear_undo_history()
	place_cursor(true)
	if lesson.visible: editor.grab_focus.call_deferred()
	if playground: output.text="Ctrl + Enter로 실행하세요. input() 대신 코드 안에서 직접 값을 지정하세요."
	elif missed.has(stage): output.text="오답 복습    ·    지금까지 %d회 제출했어요. 정답을 제출하면 오답 목록에서 빠져요." % attempts.get(stage,0)
	elif is_exam(): output.text=exam_name(chapter())+"    ·    다시 풀어도 감점은 없어요."
	elif coach.guided: output.text=concepts[chapter()]
	else: output.text="코드를 직접 써 보세요. 막히면 힌트를 열어 보세요."
	update_progress()

func evaluate(source,tracing=false):
	if python_path.is_empty(): return {"error":"내장 Python을 준비하지 못했어요. 저장 공간을 확인하세요."}
	if source.strip_edges().is_empty(): return {"error":"먼저 코드를 입력하세요."}
	if source.length()>4096: return {"error":"4096자까지 입력할 수 있어요."}
	var lines=[]
	var flags=["-I","-S",program,Marshalls.utf8_to_base64(source)]
	if tracing: flags.append("--trace")
	var status=OS.execute(python_path,flags,lines)
	if status==0 and lines.size():
		var parsed=JSON.parse_string(lines[0])
		if parsed is Dictionary: return parsed
	return {"error":"내장 Python 실행 실패. 게임을 다시 열어 주세요."}

func _exit_tree():
	if job.is_started(): job.wait_to_finish()

func finish_execution():
	if not job.is_started() or job.is_alive(): return
	var result=job.wait_to_finish()
	var context=job_context
	job_context=[]
	run_button.disabled=false
	send_button.disabled=false
	if result==null: result={"error":"실행을 마치지 못했어요."}
	if context[0]==stage and context[1]==playground and context[2]==editor.text:
		display_result(result,context[3])

func submit(grade=true):
	if job.is_started(): return
	suggestions.hide()
	clear_error_row()
	if editor.has_ime_text(): editor.apply_ime()
	editor.grab_focus()
	grade=grade and not playground
	if testing and not playground:
		display_result(evaluate(editor.text),grade)
		return
	job_context=[stage,playground,editor.text,grade]
	if job.start(evaluate.bind(editor.text))!=OK:
		job_context=[]
		result_state("실행을 시작하지 못했어요","ffad9b")
		return
	send_button.disabled=true
	run_button.disabled=true
	result_state("실행 중…")
	output.text=""

func mismatch(want,actual):
	var pos=0
	while pos<mini(want.length(),actual.length()) and want[pos]==actual[pos]: pos+=1
	var prefix=want.left(pos)
	var row=prefix.count("\n")+1
	var col=pos-prefix.rfind("\n")
	var a=want[pos].replace(" ","␣").replace("\n","↵").replace("\t","⇥") if pos<want.length() else "끝"
	var b=actual[pos].replace(" ","␣").replace("\n","↵").replace("\t","⇥") if pos<actual.length() else "끝"
	var hint_text=""
	if coach.guided and not is_exam() and attempts.get(stage,0)>=2: hint_text="\n접근 방법  ·  "+tasks[stage][3]
	return "%d행 %d번째 글자부터 달라요. 기대 [%s]   내 출력 [%s]\n␣ 공백   ↵ 줄바꿈   ⇥ 탭" % [row,col,a,b]+hint_text

func display_result(result,grade):
	clear_error_row()
	if grade:
		attempts[stage]=mini(1000000000,attempts.get(stage,0)+1)
		var correct=not result.has("error") and result.get("text")==tasks[stage][5]
		for tag in tasks[stage][6].split(" ",false):
			if tag not in result.get("tags",[]): correct=false
		if correct: missed.erase(stage)
		else:
			missed[stage]=true
			save_progress()
	if result.has("error"):
		var line=result.get("line")
		if line!=null and line>=1 and line<=editor.get_line_count():
			error_row=int(line)-1
			editor.set_line_background_color(error_row,Color("b945485c"))
			editor.set_caret_line(error_row)
			editor.set_caret_column(editor.get_line(error_row).length()-editor.get_line(error_row).lstrip(" \t").length())
			editor.center_viewport_to_caret()
			suggestions.hide()
		result_state(("오류  ·  %d행" % (error_row+1)) if error_row>=0 else "실행 오류","ffad9b")
		output.text=result.error
		if grade and coach.guided and not is_exam() and attempts.get(stage,0)>=2: output.text+="\n접근 방법  ·  "+tasks[stage][3]
		return
	result_state("실행 결과")
	output.text=result.text if result.text!="" else "출력이 없어요. print를 사용해 보세요."
	if not grade: return
	if result.text!=tasks[stage][5]:
		result_state("목표 출력과 달라요","ffcc85")
		output.text=mismatch(tasks[stage][5],result.text)+"\n내 출력\n"+result.text
		return
	for tag in tasks[stage][6].split(" ",false):
		if tag not in result.tags:
			result_state("필수 문법 확인","ffcc85")
			output.text="출력은 맞았어요! 이번엔 문제에서 요청한 방법을 써 보세요.\n"+(tasks[stage][3] if not is_exam() else "")
			return
	var reward=0 if completed.has(stage) else (48 if is_exam() else 12)
	var before=academics.summary(completed)
	completed[stage]=true
	save_progress()
	update_progress()
	result_state("정답   ·   다음 단계로 이동할 수 있어요")
	var after=academics.summary(completed)
	if after.level>before.level:
		result_state("레벨 업!   Lv. %d  →  Lv. %d     ·     시간표에서 성장 확인" % [before.level,after.level],"ffda87")
		if level_effect: level_effect.kill()
		result_title.pivot_offset=Vector2(0,17)
		level_effect=create_tween()
		level_effect.tween_property(result_title,"scale",Vector2(1.08,1.08),0.16)
		level_effect.tween_property(result_title,"scale",Vector2.ONE,0.32)
	output.text=result.text+"\n정답!   "+("+%d XP" % reward if reward else "복습 완료")
	if reward: output.text+="    ·    +800원"
	if after.credits>before.credits: output.text+="    ·    3학점 취득!"
	if int(after.day/5.0)>int(before.day/5.0): output.text+="\n새 학기 시작!   "+academics.term_name(int(after.day/5.0))
	if is_exam(): output.text+="    ·    성적 보기에서 다음 수업을 골라 보세요."
	elif (stage%35)%6==5: output.text+="    ·    시간표에서 단원 시험을 볼 수 있어요."

func capture_test(name):
	if DisplayServer.get_name()=="headless": return
	var folder=ProjectSettings.globalize_path("user://checks")
	DirAccess.make_dir_recursive_absolute(folder)
	get_viewport().get_texture().get_image().save_png(folder.path_join(name))

func verify_suggestions():
	var original=editor.text
	var ok=true
	for pair in [["pr","print()"],["score = 7\nprint(sc","score = 7\nprint(score"],["점수 = 9\nㅈㅅ","점수 = 9\n점수"],["ㅊㄹ","print()"],["출력","print()"],["items.바꾸기","items.replace()"],["def total(n):\n    return n\ntot","def total(n):\n    return n\ntotal()"],["items.ap","items.append()"],["math.sq","math.sqrt()"]]:
		editor.text=pair[0]
		editor.set_caret_line(editor.get_line_count()-1)
		editor.set_caret_column(editor.get_line(editor.get_caret_line()).length())
		suggestions.refresh(true)
		if not suggestions.visible:
			print("NO SUGGESTION ",pair[0])
			ok=false
			continue
		var accept_key=InputEventKey.new()
		accept_key.pressed=true
		accept_key.keycode=KEY_TAB
		get_viewport().push_input(accept_key,true)
		if editor.text!=pair[1]:
			print("COMPLETION MISMATCH ",editor.text)
			ok=false
		if pair[0]=="pr":
			ok=ok and editor.get_caret_column()==6
			editor.undo()
			ok=ok and editor.text=="pr"
	editor.text="pr2"
	editor.set_caret_column(2)
	suggestions.refresh(true)
	ok=ok and not suggestions.visible
	for sample in ["# pr","print('pr","x = \"pr"]:
		editor.text=sample
		editor.set_caret_column(sample.length())
		suggestions.refresh(true)
		ok=ok and not suggestions.visible
	editor.text=""
	editor.insert_text_at_caret("pri")
	await get_tree().process_frame
	await get_tree().process_frame
	ok=ok and suggestions.visible
	var escape=InputEventKey.new()
	escape.keycode=KEY_ESCAPE
	escape.pressed=true
	get_viewport().push_input(escape,true)
	ok=ok and not suggestions.visible and lesson.visible
	editor.text="s = 2\nprint(s"
	editor.set_caret_line(1)
	editor.set_caret_column(7)
	suggestions.refresh()
	ok=ok and not suggestions.visible
	editor.text="pr()"
	editor.set_caret_column(2)
	var manual=InputEventKey.new()
	manual.pressed=true
	manual.ctrl_pressed=true
	manual.keycode=KEY_SPACE
	get_viewport().push_input(manual,true)
	await get_tree().process_frame
	ok=ok and suggestions.visible
	var enter=InputEventKey.new()
	enter.pressed=true
	enter.keycode=KEY_ENTER
	get_viewport().push_input(enter,true)
	ok=ok and editor.text=="print()" and editor.get_caret_column()==6
	editor.text=original
	editor.clear_undo_history()
	place_cursor(false)
	print("COMPLETION ",ok)
	return ok

func verify():
	await get_tree().create_timer(0.35).timeout
	capture_test("title5.png")
	print("WINDOW ",get_window().size)
	for width in preferences.WIDTHS:
		var bounds=Rect2(Vector2.ZERO,Vector2(width,width*9./16.))
		for layer in [welcome,hud]:
			for widget in layer.get_children():
				if widget is Button:
					var rect=widget.get_rect()
					if not bounds.encloses(Rect2(rect.position*width/1280.,rect.size*width/1280.)):
						push_error("Button outside viewport: "+widget.text)
	var tab=InputEventKey.new()
	tab.keycode=KEY_TAB
	tab.pressed=true
	get_viewport().push_input(tab,true)
	await get_tree().process_frame
	var direct=lesson.visible and not welcome.visible and editor.has_focus()
	if lesson.visible: toggle()
	await get_tree().create_timer(.38).timeout
	capture_test("day5.png")
	toggle()
	await get_tree().create_timer(0.15).timeout
	var ok=direct and get_window().size.x<=1024 and tasks.size()==175 and editor.has_focus() and editor.get_caret_column()==7
	ok=await verify_suggestions() and ok
	editor.text='print("파이썬 " + "입문")'
	await get_tree().process_frame
	capture_test("click.png")
	for sample in [7,9,-14,14,16,18]:
		var col=absi(sample)
		# The returned rectangle spans the preceding glyph. Its right edge is the insertion point.
		var cell=editor.get_rect_at_line_column(0,col)
		for down in [true,false]:
			var click=InputEventMouseButton.new()
			click.position=editor.global_position+Vector2(cell.position)+Vector2(cell.size.x-1,cell.size.y/2.0)
			click.button_index=MOUSE_BUTTON_LEFT
			click.pressed=down
			click.alt_pressed=sample<0
			get_viewport().push_input(click,true)
		await get_tree().process_frame
		print("CLICK ",cell, " ", col," -> ",editor.get_caret_column())
		ok=ok and editor.get_caret_column()==(9 if sample<0 else col) and editor.get_caret_count()==1
	editor.set_caret_column(16)
	save_progress()
	question()
	ok=ok and editor.get_caret_column()==16 and not editor.caret_multiple
	for code in ["import os","while True: pass","print(1/0)","for i in range(999): print(i)","print(x)","print("]:
		ok=ok and evaluate(code).has("error")
	editor.text='print("반가워")'
	changed()
	await get_tree().create_timer(0.48).timeout
	ok=ok and drafts.get(0)==editor.text
	submit()
	ok=ok and completed.is_empty() and "반가워" in output.text
	for idx in 30:
		editor.text=tasks[idx][4]
		submit()
		if not completed.has(idx):
			print("FAIL ",idx," ",output.text)
			get_tree().quit(1)
			return
		if idx==21:
			await get_tree().create_timer(0.12).timeout
			capture_test("lesson20.png")
		move(1)
	show_roster()
	for unit in 5:
		enroll(unit,true)
		ok=ok and not help_buttons[0].visible
		editor.text=tasks[stage][4]
		submit()
		submit()
		show_roster()
	ok=ok and points_label.text.contains("600 XP")
	await get_tree().create_timer(0.15).timeout
	capture_test("term.png")
	completed.clear()
	drafts.clear()
	stage=0
	load_progress()
	ok=ok and completed.size()==35 and stage==34 and drafts.get(21)==tasks[21][4]
	hide_roster()
	preferences.open()
	preferences.change("brightness",15)
	preferences.change("window_size",1)
	preferences.change("size",3)
	preferences.change("sensitivity",20)
	preferences.change("blink",0)
	preferences.change("pairs",0)
	preferences.change("indent",0)
	preferences.values=preferences.DEFAULTS.duplicate()
	preferences.read_options()
	preferences.apply_options()
	ok=ok and preferences.visible and editor.get_theme_font_size("font_size")==26 and not editor.caret_blink
	ok=ok and not editor.indent_automatic and not editor.auto_brace_completion_enabled and preferences.values.sensitivity==120
	ok=ok and preferences.values.brightness==115 and preferences.light_filter.visible and preferences.values.window_size==2
	await get_tree().create_timer(.16).timeout
	capture_test("lit.png")
	print("SIZE TEST ",get_window().size," BRIGHTNESS ",preferences.values.brightness)
	preferences.reset_options()
	ok=ok and not preferences.light_filter.visible and preferences.values.window_size==1
	await get_tree().create_timer(0.15).timeout
	capture_test("settings40.png")
	ok=ok and editor.indent_automatic and editor.caret_blink and editor.auto_brace_completion_enabled
	ok=check_transfer() and ok
	preferences.close()
	ok=ok and editor.has_focus() and completed.size()==35
	DirAccess.remove_absolute(ProjectSettings.globalize_path(preferences.path))
	print("CHECK ",ok," completed=",completed.size())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+".previous"))
	get_tree().quit(0 if ok else 1)

var grass_batch
func meadow():
	var grass=MultiMeshInstance3D.new()
	add_child(grass)
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var blade=ArrayMesh.new()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	var points=PackedVector3Array()
	var normals=PackedVector3Array()
	for j in 5:
		var a=j*2.4
		var out=Vector3(cos(a),0,sin(a))
		var width=Vector3(-out.z,0,out.x)*.026
		var root=out*.063-Vector3.UP*.11
		var middle=root+out*.032+Vector3.UP*.16
		var tip=middle+out*.062+Vector3.UP*(.11+.052*sin(a))
		for v in [root-width,root+width,middle-width*.72,middle-width*.72,root+width,middle+width*.72,middle-width*.72,middle+width*.72,tip]:
			points.append(v)
			normals.append(Vector3.UP)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=normals
	blade.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var paint=ShaderMaterial.new()
	paint.shader=Shader.new()
	paint.shader.code="""shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/breeze.gdshaderinc"
void vertex(){
	float tip=smoothstep(-.08,.12,VERTEX.y);
	VERTEX.x+=tip*(.052*wind_at(MODEL_MATRIX[3].xyz,TIME)+.035);
	COLOR.rgb=mix(COLOR.rgb*vec3(.45,.62,.58),COLOR.rgb*1.12+vec3(.08,.045,.0),tip);
}
void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=1.;}"""
	blade.surface_set_material(0,paint)
	batch.mesh=blade
	batch.instance_count=6800
	for i in batch.instance_count:
		var z=randf_range(-10,10.5)
		var edge=2.35+.095*sin(z*1.7)+.065*cos(z*4.1)
		var x=(edge+9.5*pow(randf(),1.48))*(1 if i%2 else -1)
		var pos=Vector3(x,0.048,z)
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.FORWARD,randf_range(-0.6,0.6)).scaled(Vector3.ONE*randf_range(0.65,1.35)),pos))
		batch.set_instance_color(i,Color("568e36").lerp(Color("dbee77"),.42*randf()+.29+.15*sin(x*2.)+.14*cos(pos.z*1.7)))
	grass.multimesh=batch
	grass_batch=batch

func verify_practice():
	var saved_source=editor.text
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_F4
	get_viewport().push_input(event,true)
	var ok=playground and not help_buttons[0].visible
	var code="""import math
class Group:
    def __init__(self, scores):
        self.scores = scores
    def total(self):
        return sum(self.scores)
data = {"학점": [1, 2, 3]}
group = Group(data["학점"])
i = 0
while i < 2:
    i += 1
print(group.total(), math.sqrt(9), i)
""".replace("\r", "")
	editor.text=code
	submit()
	while job.is_started(): await get_tree().process_frame
	ok=ok and output.text=="6 3.0 2" and completed.is_empty()
	print("PRACTICE ",ok)
	get_viewport().push_input(event,true)
	ok=ok and not playground and editor.text==saved_source and scratch==code
	var portable=snapshot()
	ok=ok and unpack(portable).scratch==code
	portable.erase("scratch")
	ok=ok and unpack(portable).scratch==SAMPLE
	var memory=evaluate("x = [0] * 20000000")
	ok=ok and memory.has("error")
	print("MEMORY ",memory.get("error","missing").left(40))
	var failure=evaluate("a = []\nprint(a[1])")
	ok=ok and "IndexError" in failure.get("error","") and "2행" in failure.error
	ok=ok and "SyntaxError" in evaluate("if True").get("error","")
	ok=ok and evaluate("import os").has("error") and evaluate("open('x')").has("error")
	var timeout=evaluate("while True: pass")
	ok=ok and "TimeoutError" in timeout.get("error","")
	ok=ok and evaluate("print(42)").get("text")=="42"
	print("LIMITS ",ok)
	return ok

func verify_life():
	await get_tree().process_frame
	begin(false)
	await get_tree().process_frame
	var ok=life.visible and life.page=="profile"
	var student_mesh=rig.get_child(0).mesh
	var full_body=student_mesh.get_aabb()
	var model_ok=student_mesh.get_surface_count()==2 and full_body.size.y>1.6 and full_body.size.y<1.65
	for k in 2:
		var surface=student_mesh.surface_get_arrays(k)
		if surface[Mesh.ARRAY_TEX_UV].size()!=surface[Mesh.ARRAY_VERTEX].size(): model_ok=false
		for idx in surface[Mesh.ARRAY_VERTEX].size():
			var color=surface[Mesh.ARRAY_COLOR][idx]
			if color.a>.9 and color.g>color.r*2. and color.b>.4:
				var joint=rig.get_bone_name(surface[Mesh.ARRAY_BONES][idx*4])
				if joint not in ["hips","spine","arm0","arm2","elbow0","elbow2"]: model_ok=false
			if not surface[Mesh.ARRAY_VERTEX][idx].is_finite() or not surface[Mesh.ARRAY_NORMAL][idx].is_finite():
				model_ok=false
			if abs(surface[Mesh.ARRAY_WEIGHTS][idx*4]+surface[Mesh.ARRAY_WEIGHTS][idx*4+1]-1.)>.001:
				model_ok=false
	print("STUDENT ",model_ok," ",full_body)
	ok=ok and model_ok
	life.name_box.text="테스트"
	life.choose(2)
	life.cycle_style(1)
	life.cycle_style(2)
	life.cycle_style(3)
	life.register_student()
	ok=ok and profile.get("hair")==1 and profile.get("gear")==1
	ok=ok and life.page=="intro" and profile.style==2
	var legacy=snapshot()
	legacy.erase("profile")
	ok=ok and unpack(legacy).profile.student==""
	var bad=snapshot()
	bad.profile.style=4
	ok=ok and unpack(bad).is_empty()
	profile={}
	load_progress()
	ok=ok and profile.student=="테스트" and profile.style==2 and outfit==Vector2i(1,1) and profile.get("plaid")==false
	life.dismiss()
	await get_tree().process_frame
	ok=ok and not get_viewport().disable_3d and life.room.zone=="home"
	var campus_pos=life.old_position
	hero.position=life.room.position+Vector3(-3.15,0,0)
	life.room.move_by(Vector3(-.15,0,0))
	ok=ok and hero.position.x> -3.2
	life.interact()
	ok=ok and life.popup.visible
	life.dismiss()
	hero.position=life.room.position+Vector3(4.35,0,-3.)
	life.interact()
	ok=ok and life.page=="street"
	ok=ok and life.room.nearby()[0]=="home"
	for i in 35: life.room.move_by(Vector3(.1,0,0))
	for i in 135: life.room.move_by(Vector3(0,0,-.1))
	life.interact()
	ok=ok and not life.visible and near()==false
	hero.position=Vector3(0,0,9.3)
	ok=ok and by_gate()
	hero.position=Vector3(0,0,-6)
	var entrance=InputEventKey.new()
	entrance.keycode=KEY_F
	entrance.pressed=true
	get_viewport().push_input(entrance,true)
	ok=ok and life.page=="lobby"
	for i in 55: life.room.move_by(Vector3(0,0,-.1))
	ok=ok and is_equal_approx(hero.position.y-life.room.position.y,1.92)
	life.interact()
	ok=ok and life.page=="hall"
	# Verify descent and both entrances without resetting the game.
	hero.position=life.room.position+Vector3(4.18,0,-3.)
	life.interact()
	for i in 56: life.room.move_by(Vector3(0,0,.1))
	ok=ok and is_equal_approx(hero.position.y,life.room.position.y)
	life.leave()
	hero.position=Vector3(0,0,9.3)
	get_viewport().push_input(entrance,true)
	ok=ok and life.page=="street"
	var street=life.room
	var drag=InputEventMouseMotion.new()
	drag.button_mask=MOUSE_BUTTON_MASK_RIGHT
	drag.relative=Vector2(PI/(.00005*preferences.values.sensitivity),0)
	var reverse=InputEventKey.new()
	reverse.keycode=KEY_Q
	reverse.pressed=true
	var camera_ok=street.relative_motion(Vector3.FORWARD).z>.99
	get_viewport().push_input(drag,true)
	street.follow()
	camera_ok=camera_ok and camera.position.z>hero.position.z
	get_viewport().push_input(reverse,true)
	street.follow()
	camera_ok=camera_ok and camera.position.z<hero.position.z
	for step in 32:
		drag.relative=Vector2(PI/(16*.00005*preferences.values.sensitivity),0)
		get_viewport().push_input(drag,true)
		street.follow()
		var forward=-camera.global_basis.z
		forward.y=0
		camera_ok=camera_ok and forward.normalized().dot(street.relative_motion(Vector3.FORWARD))>.999
	# Orbit next to every facade without hiding a building or entering a wall.
	street.angle=PI/2
	street.follow()
	camera_ok=camera_ok and verify_walls(street,6)
	street.angle=PI
	street.follow()
	camera_ok=camera_ok and street.buildings.all(func(entry): return entry[0].visible)
	print("ORBIT ",camera_ok)
	ok=ok and camera_ok
	for i in 124: life.room.move_by(street.relative_motion(Vector3.FORWARD)*.1)
	for i in 35: life.room.move_by(Vector3(-.1,0,0))
	life.interact()
	ok=ok and life.page=="home"
	life.leave()
	hero.position=Vector3(0,0,-6)
	life.open("hall")
	print("ROUTE ",ok)
	for i in 20: rig.walk(.02,1.,true,i*.02)
	ok=ok and rig.sprint>.99 and rig.stride>.95
	for i in 28: rig.walk(.02,0.,false,i*.02)
	ok=ok and rig.sprint==0. and rig.stride<.005
	campus_pos=life.old_position
	for zone in ["class","hall","lab"]:
		for action in life.room.actions:
			if action[0]==zone:
				hero.position=life.room.position+action[2]
				life.interact()
				break
		await get_tree().process_frame
		ok=ok and life.page==zone
		if life.room.actor:
			print("NPC ",life.room.actor.role," shared mesh ",life.room.actor.get_child(0).mesh==student_mesh)
			ok=ok and life.room.actor.get_child(0).mesh==student_mesh and life.room.actor.scale==Vector3.ONE and life.room.actor.get_child(0).mesh.get_aabb().size.is_equal_approx(full_body.size)
			var start=life.room.actor.position
			life.advance(.04)
			ok=ok and start!=life.room.actor.position
			hero.position=life.room.actor.global_position+Vector3.RIGHT
			life.interact()
			ok=ok and life.popup.visible and life.replies[0].visible
			var greeting=life.dialog.text
			life.answer(0)
			ok=ok and life.dialog.text!=greeting
			life.answer(1)
			ok=ok and life.dialog.text!=greeting
			life.answer(2)
			ok=ok and life.dialog.text==greeting
			life.dismiss()
	# Walk around the right side of the desks, then approach a chair.
	hero.position=life.room.position+Vector3(4.4,0,-2.8)
	for i in 49: life.room.move_by(Vector3(0,0,.1))
	for i in 24: life.room.move_by(Vector3(-.1,0,0))
	for i in 8: life.room.move_by(Vector3(0,0,-.1))
	var pc=life.room.nearby()
	ok=ok and not pc.is_empty() and pc[0]=="pc"
	life.interact()
	for i in 34: life.advance(.05)
	ok=ok and lesson.visible and life.back_to=="lab"
	toggle()
	ok=ok and life.visible and life.page=="lab" and life.room.clear_at(hero.position-life.room.position)
	life.leave()
	ok=ok and hero.position==campus_pos
	print("ROOMS ",ok)
	life.open("home")
	var tab=InputEventKey.new()
	tab.keycode=KEY_TAB
	tab.pressed=true
	get_viewport().push_input(tab,true)
	await get_tree().process_frame
	await get_tree().process_frame
	ok=ok and Engine.max_fps==60 and lesson.visible
	var draft='print("되돌리기")'
	editor.text=draft
	reset_code()
	await get_tree().process_frame
	var undo_ok=editor.text==tasks[0][2] and editor.get_caret_column()==7
	editor.undo()
	await get_tree().process_frame
	undo_ok=undo_ok and editor.text==draft
	print("UNDO ",undo_ok)
	ok=ok and undo_ok
	active_until=0
	await get_tree().process_frame
	await get_tree().process_frame
	ok=ok and lesson.visible and get_viewport().disable_3d and Engine.max_fps==15
	print("IDLE ",Engine.max_fps," 3D off ",get_viewport().disable_3d)
	inactive=true
	await get_tree().process_frame
	await get_tree().process_frame
	ok=ok and Engine.max_fps==5
	inactive=false
	toggle()
	await get_tree().process_frame
	await get_tree().process_frame
	ok=ok and not get_viewport().disable_3d and Engine.max_fps==60
	preferences.change("quality",-2)
	await get_tree().process_frame
	await get_tree().process_frame
	var eco=Engine.max_fps==30 and not sun.shadow_enabled
	for q in [1,2,3,0]:
		preferences.values.quality=q
		preferences.apply_options()
		eco=eco and sun.shadow_enabled==(q!=0) and preferences.values.economy==(q==0)
	preferences.change("quality",2)
	await get_tree().process_frame
	await get_tree().process_frame
	eco=eco and Engine.max_fps==60 and sun.shadow_enabled
	DirAccess.remove_absolute(ProjectSettings.globalize_path(preferences.path))
	print("ECO ",eco)
	ok=ok and eco
	life.open("profile")
	life.choose(1)
	life.leave()
	ok=ok and profile.style==2
	toggle()
	var before_code=editor.text
	editor.text="x = 17\nprint(x)"
	editor.set_caret_line(1)
	editor.set_caret_column(4)
	preferences.open()
	var before_trial=snapshot()
	var before_hash=FileAccess.get_sha256(save_path)
	tryout.start(1)
	var isolated=tryout.active and life.page=="office" and town.data.career.job==1
	town.data.career.passed.append(3)
	town.commit()
	life.leave()
	preferences.open()
	tryout.stop()
	await get_tree().process_frame
	isolated=isolated and not tryout.active and lesson.visible and completed.is_empty() and editor.text=="x = 17\nprint(x)" and editor.get_caret_line()==1 and editor.get_caret_column()==4
	isolated=isolated and before_trial==snapshot() and FileAccess.get_sha256(save_path)==before_hash
	print("STUDENT RETURN ",isolated)
	ok=ok and isolated
	editor.text=before_code
	var practice_ok=await verify_practice()
	ok=ok and practice_ok
	for i in 35:
		go_to(i)
		editor.text=tasks[i][4]
		submit()
		if not completed.has(i): print("FAILED TASK ",i,output.text)
	ok=ok and completed.size()==35 and period==2 and check_transfer() and profile.style==2
	show_roster()
	change_page(1)
	choose_row(0,false)
	editor.text="print(0)"
	submit()
	var failed_record=unpack(JSON.parse_string(JSON.stringify(snapshot())))
	ok=ok and stage==35 and failed_record.missed.has(35) and failed_record.attempts[35]==1
	go_to(0)
	show_roster()
	review_next()
	ok=ok and stage==35 and editor.text=="print(0)"
	show_tip(false)
	ok=ok and output.text.contains(concepts[5])
	show_tip(false)
	ok=ok and output.text==tasks[35][3]
	show_tip(false)
	ok=ok and output.text==tasks[35][7]
	show_tip(true)
	ok=ok and output.text.contains(tasks[35][4]) and output.text.contains(tasks[35][7])
	var learning=true
	for i in tasks.size():
		if i%35<30:
			learning=learning and tasks[i].size()==8 and not tasks[i][7].is_empty()
		else:
			learning=learning and tasks[i].size()==7
	missed[0]=true
	missed[1]=true
	attempts[1]=3
	learning=learning and review_plan().index==1 and review_plan().count==2
	missed.erase(0)
	missed.erase(1)
	attempts[1]=1
	editor.text="x = 1\nprint(missing)"
	submit(false)
	learning=learning and error_row==1 and editor.get_line_background_color(1).a>0 and output.text.contains("대소문자")
	changed()
	learning=learning and error_row==-1 and editor.get_line_background_color(1).a==0
	print("LEARNING ",learning)
	ok=ok and learning
	for i in range(35,tasks.size()):
		go_to(i)
		editor.text=tasks[i][4]
		submit()
		if not completed.has(i): print("FAILED TASK ",i,output.text)
	var transfer_path="user://complete-test.clsave"
	ok=ok and write_record(transfer_path)
	var full=read_record(transfer_path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(transfer_path))
	load_progress()
	ok=ok and stage==174 and attempts.get(35)==2 and completed.size()==175
	show_roster()
	ok=ok and page_index==4 and rows[4][2].text.contains("기말고사")
	change_page(-2)
	ok=ok and rows[2][2].text.contains("중간고사") and rows[4][2].text.contains("기말고사")
	var record_card=academics.summary(completed)
	var academic_ok=record_card.credits==15 and record_card.gpa==4.5 and record_card.level==31 and record_card.day==24
	academic_ok=academic_ok and record_card.stats==[150,25,25] and record_card.terms[2][0]==100
	academics.inspect(8)
	academic_ok=academic_ok and academics.detail.text.contains("합계")
	var partial={}
	for k in 30: partial[k]=true
	partial[34]=true
	academic_ok=academic_ok and academics.summary(partial).credits==0 and academics.summary(partial).day==5
	partial[32]=true
	var first_term=academics.summary(partial)
	academic_ok=academic_ok and first_term.credits==3 and first_term.terms[0][0]==88 and first_term.gpa==3.5
	academic_ok=academic_ok and academics.summary({}).level==1 and academics.summary({}).credits==0
	print("ACADEMICS ",academic_ok)
	ok=ok and academic_ok
	hide_roster()

	ok=ok and full.completed.size()==175 and full.attempts[35]==2 and not full.missed.has(35) and full.stage==174 and points_label.text.contains("3000 XP")
	print("COURSE ",ok," ",points_label.text)
	go_to(34)
	toggle()
	life.open("lab")
	life.story()
	var finale=life.dialog.text.contains("축제 개막") and life.exam_count()==5
	var festival_ok=await verify_festival()
	print("FESTIVAL ",festival_ok)
	ok=ok and festival_ok
	for day in 5:
		stage=30+day
		life.story()
		finale=finale and life.speaker.text.contains(life.EPISODES[day])
		for choice in 3:
			life.answer(choice)
			finale=finale and not life.dialog.text.is_empty()
	life.leave()
	life.open("street")
	var dusk=mats["ffe49a"].emission_enabled and life.room.blockers.size()>10
	life.leave()
	print("STORY ",finale," DUSK ",dusk)
	var town_ok=await verify_town()
	print("TOWN ",town_ok)
	ok=ok and town_ok
	var career_ok=await preload("res://scripts/career_checks.gd").new().run(self)
	ok=ok and career_ok
	var spaces_ok=await verify_spaces()
	print("VENUES ",spaces_ok)
	ok=ok and spaces_ok
	var city_ok=await verify_city()
	print("CITY ",city_ok)
	ok=ok and city_ok
	var friends_ok=await verify_contacts()
	ok=ok and friends_ok
	var extensions_ok=await verify_extensions()
	ok=ok and extensions_ok
	var legacy_style=read_profile({"student":"이전","style":1})
	var dress_ok=legacy_style.get("hair")==0 and legacy_style.get("gear")==0
	for i in 3:
		dress(i,2-i)
		dress_ok=dress_ok and headwear.bone_name=="head" and headwear.get_child_count()>0
	legacy_style.gear=3
	dress_ok=dress_ok and read_profile(legacy_style).is_empty()
	town.look()
	print("STYLE ",dress_ok)
	ok=ok and dress_ok
	var guide_ok=journey.verify()
	print("JOURNEY ",guide_ok)
	ok=ok and guide_ok
	var cache_ok=npc_meshes.size()==2 and plaza_art.batches.is_empty() and plaza_art.get_child_count()>=5
	for q in 4:
		plaza_art.set_quality(q)
		for mat in plaza_art.finishes.values():
			cache_ok=cache_ok and mat.get_shader_parameter("quality")==q and mat.get_shader_parameter("simple")==(q<2)
	plaza_art.set_quality(preferences.values.quality)
	var graphics_ok=await profile_route()
	cache_ok=cache_ok and graphics_ok
	var main_path=ProjectSettings.globalize_path(save_path)
	var saved=save_progress() and save_progress()
	var prior=read_progress(save_path+".previous")
	var recovery=saved and prior!=null and prior.get_value("course","completed")==completed
	if recovery:
		DirAccess.remove_absolute(main_path)
		var expected=completed.duplicate()
		completed={}
		load_progress()
		recovery=completed==expected and save_progress()
	print("RECOVERY ",recovery)
	ok=ok and recovery
	travel(func(): life.open("street"),true)
	while crossing: await get_tree().process_frame
	cache_ok=cache_ok and life.room.zone=="street"
	life.leave()
	expand_code()
	cache_ok=cache_ok and editor.size.x==1156
	expand_code()
	cache_ok=cache_ok and editor.size==Vector2(784,364)
	resize_result()
	cache_ok=cache_ok and output.size.y==185
	resize_result()
	var count_before=0
	for cycle in 3:
		for place in ["street","home","class","lab"]:
			life.open(place)
			await get_tree().process_frame
			await get_tree().process_frame
			if place=="street":
				var objects=life.room.find_children("*","GeometryInstance3D",true,false).size()
				if cycle==0: print("STREET OBJECTS ",objects)
				cache_ok=cache_ok and objects<100
			if place=="home":
				cache_ok=cache_ok and life.room.has_node("OakFloor") and life.room.has_node("WovenRug") and life.room.has_node("StitchedQuilt")
				cache_ok=cache_ok and not life.room.finishes.has(12) and life.room.clear_at(Vector3(-3.11,0,.07))
			if place=="lab":
				cache_ok=cache_ok and life.room.actor.get_child(0).mesh==npc_meshes["yuna"][0]
			life.leave()
		await get_tree().process_frame
		await get_tree().process_frame
		if cycle==0: count_before=get_tree().get_node_count()
		else: cache_ok=cache_ok and count_before==get_tree().get_node_count()
	npc_timeout.start(.025)
	await get_tree().create_timer(.12).timeout
	cache_ok=cache_ok and npc_meshes.is_empty()
	print("CACHE ",cache_ok," nodes ",count_before)
	ok=ok and cache_ok
	ok=ok and finale and dusk
	print("LIFE ",ok," completed=",completed.size())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+".previous"))
	get_tree().quit(0 if ok else 1)

func verify_contacts():
	var social=town.contacts
	var original=town.data
	var pos=hero.position
	town.data=town.model.fresh()
	var book=town.data.contacts
	var cash=town.cash()
	var valid=social.actors.size()==3
	var previous=snapshot()
	previous.town.erase("contacts")
	valid=valid and unpack(previous).town.contacts==town.Contacts.fresh()
	for i in 6:
		if i<3:
			hero.position=social.actors[i].position
			if near(): hero.position.z=-3.75
			valid=valid and contact_id()==i
			social.meet(town,i)
		else:
			if i==3: life.open("city")
			var a=life.room.city.people[i-3]
			hero.position=a.global_position
			life.interact()
		if town.page!=18 or social.selected!=i: return false
		valid=valid and book.bond[i]==1
		social.start(town,i)
		town.field.text="print(999)"
		town.submit()
		while town.worker.is_started(): await get_tree().process_frame
		valid=valid and book.bond[i]==1
		town.give_hint()
		valid=valid and town.feedback.text==town.Contacts.TASKS[i][4]
		town.field.text=town.Contacts.TASKS[i][5]
		town.submit()
		while town.worker.is_started(): await get_tree().process_frame
		valid=valid and book.bond[i]==2
		town.switch_tab(town.back_page())
		social.acknowledge(town,i)
		social.meet(town,i)
		valid=valid and book.bond[i]==3
		town.switch_tab(17)
		town.close()
	life.leave()
	valid=valid and town.cash()==cash
	town.data.done.append(2)
	town.commit()
	load_progress()
	valid=valid and town.data.contacts==book and 2 in town.data.done
	var raw=JSON.parse_string(JSON.stringify(snapshot()))
	valid=valid and unpack(raw).town.contacts==book
	raw.town.contacts.bond[0]=4
	valid=valid and unpack(raw).is_empty()
	town.data=original
	town.commit()
	hero.position=pos
	print("CONTACTS ",valid," bonds=",book.bond)
	return valid

func verify_extensions():
	var valid=true
	var initial=editor.text
	editor.text="a=[1]\nb=a\na.append(2)\nprint(b)"
	coach.open()
	valid=valid and coach.MINI.size()==levels.size() and coach.recommendation>=0
	coach.show_tab(1)
	while coach.worker.is_started(): await get_tree().process_frame
	coach.step(100)
	valid=valid and coach.log_rows.size()==5 and coach.text_box.text.count("list #1")==2 and "[1, 2]" in coach.text_box.text
	coach.show_tab(2)
	for j in 3:
		coach.code.text=coach.PROJECTS[j][4]
		coach.check()
		while coach.worker.is_started(): await get_tree().process_frame
		valid=valid and "3 / 3" in coach.tag.text
		coach.change_project(1)
	coach.focus_unit()
	valid=valid and coach.PROJECTS.size()==173 and coach.levels.size()==175 and coach.current.size()==3
	coach.variant()
	while coach.worker.is_started(): await get_tree().process_frame
	valid=valid and coach.generating=="" and coach.current.size()==3
	coach.code.text=coach.PROJECTS[coach.task][4]
	coach.check()
	while coach.worker.is_started(): await get_tree().process_frame
	valid=valid and coach.task in town.data.training
	var payout=town.cash()
	coach.check()
	while coach.worker.is_started(): await get_tree().process_frame
	valid=valid and town.cash()==payout and town.data.training.size()==4
	var sample_save=snapshot()
	var sample_data=unpack(JSON.parse_string(JSON.stringify(sample_save)))
	valid=valid and sample_data.get("town",{}).get("training",[])==town.data.training
	sample_save.town.training.append(coach.task)
	valid=valid and unpack(sample_save).is_empty()
	coach.close()
	editor.text=initial
	valid=valid and "2행 2" in mismatch("a\nbc","a\nb ")
	print("COACH ",valid)
	save_progress()
	var original=snapshot()
	for mode in 3:
		preferences.open()
		tryout.toggle()
		tryout.start(mode)
		if not tryout.active: return false
		var disk=FileAccess.get_sha256(save_path)
		valid=valid and town.cash()>3000000 and completed.size()==175 and not write_record("user://blocked-test.clsave")
		if mode==0:
			valid=valid and town.page==7 and town.data.career.portfolio.size()==3
			town.close()
			town.data.studio.title="첫 창업"
			life.open("studio")
			valid=valid and life.room.headquarters.floor_id==0
		elif mode==1:
			valid=valid and life.page=="office" and town.data.career.job==1
		else:
			var hq=life.room.headquarters
			valid=valid and hq.floor_id==1 and hq.staff.size()==2
			hq.move_layout()
			hq=life.room.headquarters
			hq.interact("staff0")
			valid=valid and life.popup.visible and town.data.studio.layout==1
			life.dismiss()
			hq.interact("investor")
			hq.accept()
			await get_tree().process_frame
			await get_tree().process_frame
			valid=valid and 17 in town.data.studio.events and life.room.headquarters.scene.visible
			town.data.studio.events.append(10)
			life.open("studio")
			valid=valid and life.room.headquarters.floor_id==2
			town.data.studio.events.append_array([2,3,4,12,13])
			life.open("studio")
			valid=valid and life.room.headquarters.floor_id==3 and life.room.headquarters.staff.size()==3
			life.open("executive")
			valid=valid and life.room.zone=="executive"
			life.open("city")
			hero.position=life.room.position+Vector3(0,0,-20.6)
			life.interact()
			valid=valid and life.page=="studio"
		life.leave()
		editor.text="print(777)"
		town.commit()
		valid=valid and FileAccess.get_sha256(save_path)==disk
		preferences.open()
		tryout.toggle()
		valid=valid and not tryout.active and snapshot()==original and FileAccess.get_sha256(save_path)==disk
		print("TRYOUT ",mode," ",valid)
		await get_tree().process_frame
	print("HQ ",valid)
	return valid

func verify_spaces():
	var saved=town.data.duplicate(true)
	var start=town.cash()
	var valid=true
	life.open("city")
	life.room.city.skip(true)
	var season=life.room.city.season
	for i in 6:
		var x=(9+8*(i%3))*(1 if i<3 else -1)
		hero.position=life.room.position+Vector3(x,0,10.6)
		life.interact()
		if not life.room.venue or life.room.venue.id!=i:
			print("BAD ENTRANCE ",i)
			life.leave()
			return false
		var r=life.room
		valid=valid and r.clear_at(Vector3(0,0,2.64)) and not town.visible
		for action in r.actions:
			valid=valid and r.clear_at(action[2])
		if i<3:
			hero.position=r.position+Vector3(-3.18,0,1.4)
			life.interact()
			valid=valid and life.popup.visible
			life.dismiss()
			hero.position=r.position+Vector3(0,0,-.33)
			life.interact()
			valid=valid and life.offer
			life.interact()
			valid=valid and coach.visible and coach.task==170+i
			coach.code.text="print(-1)"
			coach.check()
			while coach.worker.is_started(): await get_tree().process_frame
			valid=valid and not r.venue.parcel.visible and town.cash()==start+i*12000
			coach.code.text=coach.PROJECTS[170+i][4]
			for attempt in 2:
				coach.check()
				while coach.worker.is_started(): await get_tree().process_frame
				valid=valid and town.cash()==start+12000*(i+1) and r.venue.display.visible
			coach.close()
			valid=valid and not unpack(JSON.parse_string(JSON.stringify(snapshot()))).is_empty()
		else:
			hero.position=r.position+Vector3(0,0,-.38)
			life.interact()
			valid=valid and town.visible and town.store==4
			town.close()
		hero.position=r.position+Vector3(4.48,0,-3.05)
		life.interact()
		await get_tree().process_frame
		if life.page!="city": return false
		valid=valid and is_equal_approx(hero.position.x,float(x)) and life.room.city.season==season
		if i<3:
			life.interact()
			valid=valid and life.room.venue and life.room.venue.parcel.visible and life.room.venue.display.visible
			hero.position=life.room.position+Vector3(4.48,0,-3.05)
			life.interact()
			await get_tree().process_frame
	life.leave()
	town.data=saved
	town.commit()
	return valid

# Same route and number of simulation steps for each preset. No synthetic FPS.
func profile_route():
	var saved=preferences.values.quality
	var valid=true
	for q in 4:
		preferences.values.quality=q
		preferences.apply_options()
		var load_us=0
		var update_us=0
		var objects=0
		for place in ["street","city","venue2","home","lab"]:
			var start=Time.get_ticks_usec()
			life.open(place)
			load_us+=Time.get_ticks_usec()-start
			await get_tree().process_frame
			var r=life.room
			valid=valid and r.detail==q and r.batches.is_empty()
			objects+=r.find_children("*","GeometryInstance3D",true,false).size()
			start=Time.get_ticks_usec()
			for k in 60:
				if r.city: r.city.advance(1./60.)
				if place in ["street","city"]: r.angle=k*TAU/60.
				r.follow()
			update_us+=Time.get_ticks_usec()-start
		print("PROFILE ",q," load_us=",load_us," update_us=",update_us," geometry=",objects," static_bytes=",OS.get_static_memory_usage() if OS.is_debug_build() else "unavailable")
		life.leave()
		await get_tree().process_frame
	preferences.values.quality=saved
	preferences.apply_options()
	return valid

func verify_walls(r,count):
	var saved=hero.position
	var previous=r.angle
	var valid=r.signs.size()==count and r.buildings.size()>=count
	for tag in r.signs:
		var n=tag.global_basis.z
		valid=valid and n.dot(r.position-tag.global_position)>0.
		var pos=tag.global_position+n*.57
		pos.y=r.position.y
		hero.position=pos
		valid=valid and tag.billboard==BaseMaterial3D.BILLBOARD_DISABLED and tag.is_visible_in_tree()
		for k in 8:
			r.angle=k*TAU/8.
			r.follow()
			for b in r.buildings:
				valid=valid and b[0].visible and not b[1].has_point(camera.position-r.position)
	hero.position=saved
	r.angle=previous
	r.follow()
	print("FACADES ",r.zone," ",valid)
	return valid

func verify_city():
	var before=sun.light_color
	var env=camera.environment
	for store_id in 5:
		life.open("shop"+str(store_id))
		hero.position=life.room.position+Vector3(4.43,0,-3.05)
		life.interact()
		if life.page!="street" or life.room.nearby().is_empty() or life.room.nearby()[0]!="store"+str(store_id): return false
		await get_tree().process_frame
	hero.position=life.room.position+Vector3(0,0,7.9)
	life.room.move_by(Vector3(0,0,.3))
	if life.page!="street": return false
	life.interact()
	if life.page!="city": return false
	var r=life.room
	var c=r.city
	await get_tree().process_frame
	var valid=not c.overcast and not c.rain.emitting and verify_walls(r,9) and c.map!=null and c.cars.size()>=2 and c.people.size()>=2
	var start=c.cars[0].position
	var pedestrian=c.people[0].position
	c.advance(.05)
	valid=valid and start!=c.cars[0].position and pedestrian!=c.people[0].position
	for j in range(1,6):
		c.navigate(j,true)
		valid=valid and hero.position-r.position==c.POINTS[j] and r.clear_at(c.POINTS[j])
	c.navigate(1,false)
	valid=valid and c.target==1 and hero.position-r.position==c.POINTS[5]
	for j in 4:
		c.skip(false)
		valid=valid and c.heading.text.contains(c.TIMES[c.slot])
	for j in 4:
		c.skip(true)
		valid=valid and c.heading.text.contains(c.SEASONS[c.season])
		if c.season==3: valid=valid and c.rain.emitting
	for a in r.actions:
		hero.position=r.position+a[2]
		valid=valid and r.clear_at(a[2]) and r.nearby()[0]==a[0]
	valid=valid and r.clear_at(Vector3(-17,0,-12)) and not r.clear_at(Vector3(-18,0,-12))
	valid=valid and not r.clear_at(Vector3(-17,0,-15)) and not r.clear_at(Vector3(9,0,15))
	c.navigate(0,true)
	valid=valid and life.page=="street" and sun.light_color==before
	life.leave()
	await get_tree().process_frame
	return valid and camera.environment==env

func verify_festival():
	var previous_data=festival.data.duplicate(true)
	var baseline=completed.size()
	var legacy=snapshot()
	legacy.erase("festival")
	var valid=unpack(legacy).festival==festival.fresh()
	var bad=snapshot()
	bad.festival.bond[1]=99
	valid=valid and unpack(bad).is_empty()
	life.answer(3)
	life.answer(3)
	valid=valid and festival.data.bond==[0,1]
	festival.open()
	valid=valid and festival.tabs[1].disabled
	festival.field.text="total = 0\nfor n in groups:\n    total += n\nprint(total)"
	festival.submit()
	while festival.worker.is_started(): await get_tree().process_frame
	valid=valid and festival.data.total==12 and festival.marquee.visible and not festival.tabs[1].disabled
	festival.rotate_sample()
	festival.submit()
	while festival.worker.is_started(): await get_tree().process_frame
	valid=valid and festival.data.total==19
	festival.select(1)
	festival.field.text="names = ['봄', '별', '달', '솔']\nprint(names[ticket % 4])"
	festival.submit()
	while festival.worker.is_started(): await get_tree().process_frame
	valid=valid and festival.data.winner=="별" and life.room.festival_sign.text.contains("별")
	festival.rotate_sample()
	festival.submit()
	while festival.worker.is_started(): await get_tree().process_frame
	valid=valid and festival.data.winner=="달" and life.room.festival_sign.text.contains("달")
	festival.field.text="print('달')"
	festival.submit()
	while festival.worker.is_started(): await get_tree().process_frame
	valid=valid and festival.data.winner=="달" and festival.result.text.contains("나머지")
	festival.close()
	life.answer(3)
	life.answer(3)
	for i in 3: festival.talk(0)
	var restored=unpack(JSON.parse_string(JSON.stringify(snapshot())))
	valid=valid and restored.festival.bond==[3,3] and restored.festival.winner=="달" and restored.festival.code[1]=="print('달')"
	valid=valid and completed.size()==baseline
	festival.data=previous_data
	festival.update_world()
	save_progress()
	return valid

func verify_town():
	var original=town.data.duplicate(true)
	var m=town.model
	var valid=not m.grade(self,m.WORK[3],"print(3600)").ok
	var legacy=snapshot()
	legacy.erase("town")
	valid=valid and unpack(legacy).town==m.fresh()
	var blank=m.fresh()
	valid=valid and not m.trade(blank,{},9) and m.balance(blank,{})==20000
	valid=valid and m.lock_reason(2,blank,14)!="" and m.lock_reason(0,blank,15)!="" and m.lock_reason(6,blank,15)!=""
	town.open()
	town.join_club()
	for i in [0,1,3,4,5,6,2]:
		valid=valid and m.lock_reason(i,town.data,15)==""
		town.open_job(i)
		valid=valid and town.work_id==i
		town.field.text=m.examples()[i]
		var old_cash=town.cash()
		for n in (2 if i==3 else 1):
			town.submit()
			while town.worker.is_started(): await get_tree().process_frame
			if i not in town.data.done:
				print("WORK ERROR ",i," ",town.feedback.text)
				return false
			valid=valid and town.cash()==old_cash+m.WORK[i][1]
		if i==2: valid=valid and town.page==4
		town.switch_tab(0)
	for i in 3:
		town.visit(i)
		town.demo_index=0
		town.demo()
		while town.worker.is_started(): await get_tree().process_frame
		valid=valid and town.demo_output.text.ends_with(["4500","23500","['SSD']"][i])
	var earned=town.cash()
	for i in m.GOODS.size():
		town.visit(m.GOODS[i][2])
		town.purchase(i)
		valid=valid and i not in town.data.owned
		town.purchase(i)
		valid=valid and i in town.data.active
	var left=town.cash()
	town.switch_tab(2)
	town.place(1)
	town.place(3)
	town.equip(9)
	town.equip(9)
	valid=valid and town.cash()==left and left>=0 and left<earned and town.hair.visible
	town.switch_tab(3)
	town.switch_tab(4)
	town.close()
	var portable=unpack(JSON.parse_string(JSON.stringify(snapshot())))
	valid=valid and not portable.is_empty() and portable.town==town.data
	var bad=snapshot()
	bad.town.done.append(3)
	valid=valid and unpack(bad).is_empty()
	save_progress()
	town.data=m.fresh()
	load_progress()
	valid=valid and town.data.owned.size()==m.GOODS.size() and town.cash()==left
	life.open("home")
	valid=valid and life.room.zone=="home"
	life.leave()
	life.open("street")
	var prior_cash=town.cash()
	var prior_items=town.data.active.duplicate()
	for i in 5:
		hero.position=life.room.position+Vector3(3.72 if i<3 else -3.72,0,6-(i if i<3 else i-2)*5.4)
		life.interact()
		if life.page!="shop"+str(i): return false
		var store=life.room.workplace
		valid=valid and store.cast.size()==2
		store.goods()
		valid=valid and town.visible and town.store==(i if i<4 else 0) and town.page==1
		town.close()
		if i<3:
			store.action("counter")
			valid=valid and town.work_id==i+3
			town.close()
			for k in 2:
				store.action("receipt")
				while store.worker.is_started(): await get_tree().process_frame
				valid=valid and life.popup.visible and store.screen.text.begins_with("완료")
				life.dismiss()
		else:
			store.action("receipt")
			valid=valid and store.preview==1
		life.open("street")
	life.leave()
	valid=valid and prior_cash==town.cash() and prior_items==town.data.active
	print("SHOPS ",valid)
	town.data=original
	town.commit()
	return valid

func style_editor(field):
	var mono=SystemFont.new()
	mono.font_names=PackedStringArray(["Consolas"])
	mono.fallbacks=[font]
	field.add_theme_font_override("font",mono)
	var surface=StyleBoxFlat.new()
	surface.bg_color=Color("081a2a")
	field.add_theme_color_override("selection_color",Color("28716f"))
	field.add_theme_color_override("line_number_color",Color("83a8b9"))
	field.add_theme_color_override("word_highlighted_color",Color("51cabb35"))
	field.highlight_all_occurrences=true
	surface.border_color=Color("426579")
	surface.set_corner_radius_all(12)
	surface.set_border_width_all(1)
	surface.set_content_margin_all(13)
	field.add_theme_stylebox_override("normal",surface)
	var focus_ring=surface.duplicate()
	focus_ring.draw_center=false
	focus_ring.border_color=Color("59cbb7")
	field.add_theme_stylebox_override("focus",focus_ring)
	field.add_theme_constant_override("line_spacing",6)
	field.caret_multiple=false
	field.caret_move_on_right_click=false
	field.drag_and_drop_selection_enabled=false
	field.caret_blink=true
	field.caret_blink_interval=0.65
	field.add_theme_constant_override("caret_width",3)
	field.add_theme_color_override("caret_color",Color("ffdb7a"))
	field.add_theme_color_override("current_line_color",Color("26546a94"))
	field.highlight_current_line=true
	field.mouse_default_cursor_shape=Control.CURSOR_IBEAM
	field.indent_use_spaces=true
	field.indent_size=4
	field.indent_automatic=true
	field.indent_automatic_prefixes=PackedStringArray([":"])
	field.auto_brace_completion_enabled=true
	field.auto_brace_completion_pairs={"(":")","[":"]","{":"}"}
	field.gutters_draw_line_numbers=true
	field.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	var colors=CodeHighlighter.new()
	for keyword in ["if","else","elif","in","for","True","False","while","break","continue","class","def","return","import","from","as","None","not","and","or","pass"]: colors.add_keyword_color(keyword,Color("e7a4ff"))
	for keyword in ["print","range","len","list","str","int","float","dict","sum","tuple","set","sorted","enumerate"]: colors.add_keyword_color(keyword,Color("7cdfff"))
	for quote in ["'",'"']: colors.add_color_region(quote,quote,Color("a1eac0"))
	colors.add_color_region("#","",Color("91a4b8"),true)
	colors.symbol_color=Color("d7e9ff")
	colors.function_color=Color("83e7fa")
	colors.number_color=Color("ffca83")
	field.syntax_highlighter=colors

var backup_ready=false

func preserve_previous(path):
	var config=ConfigFile.new()
	if config.load(path)!=OK: return false
	var old=config.get_value("course","town",{})
	if old is Dictionary and old.has("career"): return true
	var backup=path.get_base_dir().path_join("before-v0.10.9-"+Time.get_datetime_string_from_system().replace(":","-")+"-"+str(Time.get_ticks_usec())+".cfg")
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(backup))!=OK: return false
	return FileAccess.get_sha256(path)==FileAccess.get_sha256(backup)
