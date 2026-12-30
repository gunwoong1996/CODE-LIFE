extends Node3D

var hero = Node3D.new()
var body = Node3D.new()
var camera = Camera3D.new()
var limbs = []
var mats = {}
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
var solved = false
var send_button
var next_button
var targets = ["안녕!", "CODE LIFE", "첫 수업 완료"]
var font = SystemFont.new()
var testing = "--check-campus" in OS.get_cmdline_user_args()

func part(parent, pos, size, color, kind="box"):
	var m = MeshInstance3D.new()
	match kind:
		"ball":
			m.mesh = SphereMesh.new()
			m.mesh.radial_segments = 12
			m.mesh.rings = 7
		"cone","pole":
			m.mesh = CylinderMesh.new()
			m.mesh.height = 1
			m.mesh.radial_segments = 8
			if kind=="cone": m.mesh.top_radius=0
		_: m.mesh = BoxMesh.new()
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

func _ready():
	seed(82)
	font.font_names = PackedStringArray(["Malgun Gothic","맑은 고딕"])
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("2080d9")
	sky.sky_horizon_color=Color("a6e3ff")
	sky.sky_curve=0.23
	env.sky.sky_material=sky
	env.background_color = Color("77caff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e5ff")
	env.ambient_light_energy = 0.47
	env.fog_enabled=true
	env.fog_density=0.009
	env.fog_light_color=Color("b1e2ff")
	get_viewport().world_3d.environment=env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-49,-34,0)
	sun.light_energy=0.29
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=42
	sun.light_color=Color("fff2d5")
	campus()
	student()
	add_child(camera)
	camera.fov=58
	var fill=DirectionalLight3D.new()
	camera.add_child(fill)
	fill.rotation_degrees=Vector3(-18,15,0)
	fill.light_color=Color("ffe9c8")
	fill.light_energy=0.24
	interface()
	if testing: verify()

var leaves=[]
func foliage():
	var batch=MultiMesh.new()
	var leaf=SphereMesh.new()
	leaf.radial_segments=5
	leaf.rings=2
	var paint=StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo=true
	paint.diffuse_mode=BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	leaf.material=paint
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	batch.mesh=leaf
	batch.instance_count=leaves.size()*19
	for i in batch.instance_count:
		var cluster=leaves[i/19]
		var a=randf_range(0,TAU)
		var h=randf_range(-.78,.95)
		var r=1.31*sqrt(1-h*h)
		var pos=cluster.position+Vector3(r*cos(a),h,r*sin(a))
		var basis=Basis(Vector3.FORWARD,randf_range(-.6,.6)).scaled(Vector3(.74,.45,.72))
		batch.set_instance_transform(i,Transform3D(basis,pos))
		var c=Color("225846").lerp(Color("b4d94e"),clamp((pos.y-2.9)/4.4+randf_range(-.19,.19),0,1))
		batch.set_instance_color(i,c)
	var n=MultiMeshInstance3D.new()
	n.multimesh=batch
	add_child(n)

func campus():
	meadow()
	block(0,-0.65,0,26,1.25,26,"91c457")
	block(0,-2,0,260,0.1,260,"46add0")
	for i in 46:
		var a=i*2.4
		var x=cos(a)
		var z=sin(a)
		block(x*63,-6,z*63,randf_range(30,44),randf_range(23,42),29,"668db6","ball")
		block(x*48,-6,z*48,25,randf_range(13,24),25,["578fa0","558f95"].pick_random(),"ball")
		if i%3==0:
			for j in 6:
				block(x*48+j*2.6,11+sin(j)*1.6,z*48,10,5.5,8,"fffefa","ball")
	for i in 100:
		var a=i*2.4
		var h=randf_range(2,6)
		var r=randf_range(31,37)
		block(cos(a)*r,-1,sin(a)*r,4,h*2,4,["368581","50887c","448770"].pick_random(),"ball")
	for i in range(-12,13):
		for j in range(-2,3):
			block(j*0.96,0,i,0.947,0.05,0.987,["c69f7d","ccaa87","bf9873","d3ae8b"].pick_random())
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
			block(x,1.75,i*3-12,1.6,randf_range(4,9),1.6,"347368","ball")
		for i in 12:
			block(side*11,0.52,i*2-11,0.16,1.1,0.16,"805236")
		for y in [0.38,0.85]: block(side*11,y,0,0.12,0.11,24,"ba874e")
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
			block(side*3,2.68,z,0.39,0.58,0.39,"ffe49a")
			block(side*3,3.1,z,0.72,0.4,0.72,"254955","cone")
			obstacles.append(Vector3(side*3,0,z))
	foliage()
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
	label.text="PYTHON  ·  실습실"
	label.font=font
	label.font_size=76
	label.pixel_size=0.006
	label.position=Vector3(0,4,-7.55)
	marker=block(0,2.3,-6.8,0.48,0.48,0.48,"ffca36")
	marker.rotation.z=PI/4
	mats["ffca36"].emission_enabled=true
	mats["ffca36"].emission=Color("ffb400")

var head
var eyes
var phase=0.0
var stride=0.0
var outline=ShaderMaterial.new()

func model(path):
	var root=load(path).instantiate()
	add_child(root)
	for node in root.find_children("*","MeshInstance3D",true,false):
		for i in node.mesh.get_surface_count():
			var mat=node.mesh.surface_get_material(i)
			mat.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
			mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
			if path.ends_with("student.glb") and mat.albedo_color.g < 0.7: mat.next_pass=outline
	return root

func student():
	outline.shader=Shader.new()
	outline.shader.code="""shader_type spatial;
render_mode cull_front,unshaded;
void vertex(){VERTEX+=NORMAL*0.0028;}
void fragment(){ALBEDO=vec3(0.038,0.021,0.033);}"""
	model("res://academy.glb")
	var rig=model("res://student.glb")
	add_child(hero)
	hero.position.z=6
	hero.position.x=-1.65
	hero.add_child(body)
	rig.find_child("CL_torso",true,false).reparent(body,false)
	head=rig.find_child("CL_head",true,false)
	eyes=rig.find_child("CL_eyes",true,false)
	head.reparent(body,false)
	eyes.reparent(head,false)
	head.position.y=1.53
	for s in [-1,1]:
		for leg in [true,false]:
			var upper=rig.find_child("CL_thigh" if leg else "CL_arm",true,false).duplicate()
			var lower=rig.find_child("CL_shin" if leg else "CL_forearm",true,false).duplicate()
			body.add_child(upper)
			upper.add_child(lower)
			upper.position=Vector3(s*(0.108 if leg else 0.242),0.815 if leg else 1.232,0)
			lower.position.y=-0.404 if leg else -0.30
			limbs.append([upper,lower])
	rig.queue_free()

func animate(dt,moving,run):
	stride=move_toward(stride,moving,dt*7)
	phase+=dt*(13.2 if run else 9.4)*stride
	var wave=sin(phase)*stride
	for i in 4:
		var sign_side=-1 if i<2 else 1
		var step=wave*sign_side
		var leg=i%2==0
		var bend=max(0.0,sign_side*cos(phase))*stride
		var first=limbs[i][0]
		var second=limbs[i][1]
		if leg:
			first.rotation.x=step*(0.81 if run else 0.52)+bend*0.31
			second.rotation.x=-bend*(1.35 if run else 0.79)
		else:
			first.rotation.z=sign_side*0.096
			first.rotation.x=-step*0.59-0.18*stride
			second.rotation.x=0.13+stride*(0.91 if run else 0.38)
	body.position.y=0.009+0.043*abs(wave)+0.006*sin(tick*3)
	body.rotation.x=-stride*(0.12 if run else 0.035)
	body.rotation.y=wave*0.075
	head.rotation.y=0.13*sin(tick*1.45)*(1-stride)
	head.rotation.x=0.043*sin(tick*2)
	eyes.visible=fmod(tick,3.71)>0.12

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if lesson.visible:
			if event.keycode==KEY_ESCAPE and not editor.has_ime_text(): toggle()
			elif event.ctrl_pressed and event.keycode==KEY_ENTER:
				get_viewport().set_input_as_handled()
				submit()
		elif event.keycode==KEY_TAB or (event.keycode==KEY_F and near()):
			get_viewport().set_input_as_handled()
			toggle()
	if lesson.visible: return
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		yaw-=event.relative.x*0.005
		pitch=clamp(pitch+event.relative.y*0.004,-0.05,0.85)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==4: zoom=max(2.6,zoom-0.5)
		if event.button_index==5: zoom=min(8,zoom+0.5)

func near():
	return hero.position.distance_to(Vector3(0,0,-7))<2.9

func _process(dt):
	if lesson.visible: return
	tick+=dt
	marker.position.y=2.3+0.13*sin(tick*3)
	marker.rotate_y(dt)
	var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,yaw)
	var run=Input.is_key_pressed(KEY_SHIFT)
	animate(dt,dir.length(),run)
	if dir.length()>0:
		hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-dir.x,-dir.z),min(1,dt*13))
		var p=hero.position+dir*min(dt,0.05)*(6 if run else 3.5)
		for o in obstacles:
			if p.distance_to(o)<0.61: p=o+(p-o).normalized()*0.61
		hero.position=p.clamp(Vector3(-10,0,-6.9),Vector3(10,0,10))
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
	prompt.text="F   실습실 입장" if near() else "WASD   이동     Shift   달리기     우클릭 드래그   시점     휠   확대"

func ui(parent,node,x,y,w,h,sz=18):
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	node.add_theme_font_override("font",font)
	node.add_theme_font_size_override("font_size",sz)
	return node

func panel(parent,x,y,w,h):
	var n=ui(parent,Panel.new(),x,y,w,h)
	var style=StyleBoxFlat.new()
	style.bg_color=Color("112738ef")
	style.set_corner_radius_all(14)
	style.set_border_width_all(1)
	style.border_color=Color("cab582")
	n.add_theme_stylebox_override("panel",style)
	return n

func words(parent,msg,x,y,w,sz=18):
	var n=ui(parent,Label.new(),x,y,w,34,sz)
	n.text=msg
	return n

func button(parent,msg,x,y,w,action):
	var n=ui(parent,Button.new(),x,y,w,48)
	n.text=msg
	n.focus_mode=Control.FOCUS_NONE
	for state in ["normal","hover","pressed"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("146863" if state=="normal" else "238c7c")
		style.set_corner_radius_all(9)
		n.add_theme_stylebox_override(state,style)
	n.pressed.connect(action)
	return n

func interface():
	hud=CanvasLayer.new()
	add_child(hud)
	var card=panel(hud,26,26,338,100)
	words(card,"CODE LIFE    /    DAY 01",20,10,300,16).modulate=Color("ffda87")
	goal=words(card,"첫 수업    ·    실습실로 가기",20,48,310,21)
	button(hud,"Tab    바로 실습하기",1030,28,220,toggle)
	prompt=words(panel(hud,330,634,620,56),"",0,10,620,17)
	prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	lesson=CanvasLayer.new()
	add_child(lesson)
	var bg=panel(lesson,56,50,1168,620)
	words(bg,"CODE LIFE     /     PYTHON  01",36,26,520,22).modulate=Color("ffda87")
	button(bg,"Esc    광장으로",952,22,182,toggle)
	hint=words(bg,"",36,121,365,21)
	guide=words(bg,"",36,239,355,18)
	words(bg,"main.py     ·     따옴표 사이에 입력하세요",410,78,680,16)
	editor=ui(bg,CodeEdit.new(),407,114,724,244,27)
	var mono=SystemFont.new()
	mono.font_names=PackedStringArray(["Consolas"])
	mono.fallbacks=[font]
	editor.add_theme_font_override("font",mono)
	editor.add_theme_constant_override("line_spacing",12)
	editor.add_theme_constant_override("caret_width",3)
	editor.auto_brace_completion_enabled=false
	editor.text_changed.connect(refresh_answer)
	editor.gutters_draw_line_numbers=true
	editor.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	words(bg,"실행 결과",410,369,380,17).modulate=Color("7bf0ca")
	output=words(bg,"",410,414,708,19)
	output.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	output.size.y=105
	output.clip_text=true
	button(bg,"처음부터",36,536,155,reset)
	button(bg,"실행",731,536,132,func(): submit(false))
	send_button=button(bg,"제출    Ctrl + Enter",880,536,251,submit)
	next_button=button(bg,"다음 문제   →",880,536,251,advance)
	reset()
	lesson.hide()

func toggle():
	lesson.visible=not lesson.visible
	hud.visible=not lesson.visible
	if lesson.visible: editor.grab_focus.call_deferred()

func refresh_answer():
	solved=false
	send_button.show()
	next_button.hide()
	output.text=""

func advance():
	if solved and stage<targets.size()-1:
		stage+=1
		next_question()

func reset():
	stage=0
	goal.text="첫 수업    ·    실습실로 가기"
	next_question()

func next_question():
	refresh_answer()
	hint.text="0%d / 03    출력할 내용\n\n%s" % [stage+1,targets[stage]]
	guide.text='print는 따옴표 안의 글자를 보여 줘요.\n\n이번 문제의 코드\nprint("%s")\n\n오른쪽 따옴표 사이에 입력한 뒤\n제출을 눌러 보세요.' % targets[stage]
	editor.text='print("")'
	editor.clear_undo_history()
	editor.set_caret_column(7)
	editor.grab_focus.call_deferred()
	output.text="코드를 입력하고 실행해 보세요."

func submit(grade=true):
	if editor.has_ime_text(): editor.apply_ime()
	editor.grab_focus()
	if solved: return
	var result=evaluate(editor.text)
	if result is String:
		output.text=result
		return
	var actual=result[0]
	if not grade:
		output.text=actual+"\n실행 완료 · 제출하면 채점해요."
		return
	if actual!=targets[stage]:
		output.text="출력할 내용    "+JSON.stringify(targets[stage])+"\n내가 출력한 내용    "+JSON.stringify(actual)+"\n따옴표 안의 글자를 왼쪽 코드와 똑같이 바꿔 보세요."
		return
	solved=true
	send_button.hide()
	next_button.visible=stage<targets.size()-1
	output.text=actual+"\n정답!  다음 문제로 넘어가세요."
	if not next_button.visible:
		goal.text="✓   첫 수업 완료    ·    3 / 3"
		output.text=actual+"\n정답!  세 문제를 모두 풀었어요. Esc로 돌아가세요."

func evaluate(source):
	if source.length()>160: return "160자 이내로 작성해 주세요."
	var code="""import ast, sys, json, urllib.parse
try:
    stmt, = ast.parse(urllib.parse.unquote(sys.argv[1]).strip()).body
    s = stmt.value if isinstance(stmt,ast.Expr) else None
    def literal(x):
        if isinstance(x,ast.Constant) and type(x.value)==str: return x.value
        if isinstance(x,ast.BinOp) and isinstance(x.op,ast.Add): return literal(x.left)+literal(x.right)
        raise ValueError()
    if not (isinstance(s,ast.Call) and isinstance(s.func,ast.Name) and s.func.id=='print' and not s.keywords):
        raise ValueError()
    print(json.dumps([' '.join(map(literal,s.args))]))
except (ValueError,SyntaxError):
    print('[]')"""
	var lines=[]
	var status=OS.execute("python.exe",["-I","-S","-c",code,source.uri_encode()],lines)
	if status!=0 or lines.is_empty(): return "Python 3 실행 경로를 확인해 주세요."
	var parsed=JSON.parse_string(lines[0])
	if parsed is Array and parsed.size()==1: return parsed
	return "이번 실습은 print 한 줄과 문자열만 지원해요.\n괄호와 따옴표를 확인해 주세요."

func verify():
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png(".tools/campus.png")
	yaw=PI
	zoom=3.95
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png(".tools/front.png")
	yaw=0
	zoom=5.5
	await get_tree().create_timer(0.1).timeout
	toggle()
	await get_tree().create_timer(0.2).timeout
	get_viewport().get_texture().get_image().save_png(".tools/test.png")
	var ok=editor.has_focus() and editor.get_caret_column()==7
	editor.insert_text_at_caret("반가워")
	await get_tree().process_frame
	submit()
	ok=ok and not solved and "반가워" in output.text and "안녕!" in output.text
	next_question()
	ok=ok and 'print("안녕!")' in guide.text
	editor.insert_text_at_caret("안녕!")
	await get_tree().process_frame
	submit()
	submit()
	ok=ok and solved and stage==0 and next_button.visible
	advance()
	editor.text="print('CODE')"
	submit()
	ok=ok and not solved and "출력할 내용" in output.text and 'print("CODE LIFE")' in guide.text
	editor.text="print('CODE', 'LIFE')"
	submit()
	ok=ok and solved
	advance()
	editor.text="print('첫 수업 ' + '완료')"
	submit()
	ok=ok and solved and stage==2 and evaluate("print(1+2)") is String and 'print("첫 수업 완료")' in guide.text
	print("CHECK ",ok)
	toggle()
	var start=hero.position
	var press=InputEventKey.new()
	press.keycode=KEY_W
	press.pressed=true
	Input.parse_input_event(press)
	await get_tree().create_timer(0.38).timeout
	press.pressed=false
	Input.parse_input_event(press)
	ok=ok and hero.position.z<start.z and stride>0
	print("WALK ",ok)
	get_tree().quit(0 if ok else 1)



func meadow():
	var grass=MultiMeshInstance3D.new()
	add_child(grass)
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	var blade=CylinderMesh.new()
	blade.radial_segments=3
	blade.top_radius=0
	blade.bottom_radius=0.046
	blade.height=0.23
	var paint=ShaderMaterial.new()
	paint.shader=Shader.new()
	paint.shader.code="""shader_type spatial;
render_mode cull_disabled;
void vertex(){
	float tip=smoothstep(-.08,.12,VERTEX.y);
	VERTEX.x+=tip*(.052*sin(TIME*2.2+MODEL_MATRIX[3].x*1.5+MODEL_MATRIX[3].z)+.035);
	COLOR.rgb*=mix(.6,1.28,tip);
}
void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=1.;}"""
	blade.material=paint
	batch.mesh=blade
	batch.instance_count=14000
	for i in batch.instance_count:
		var x=randf_range(2.42,12)*(1 if i%2 else -1)
		var pos=Vector3(x,0.048,randf_range(-10,12))
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.FORWARD,randf_range(-0.6,0.6)).scaled(Vector3.ONE*randf_range(0.65,1.35)),pos))
		batch.set_instance_color(i,Color("568e36").lerp(Color("cee65c"),randf()))
	grass.multimesh=batch
