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
var send_button
var next_button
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

var tasks=[]
var levels=["출력","변수","계산","조건","반복"]
var completed={}
var drafts={}
var previous
var title
var tip
var python_path=""
var save_path="user://progress.cfg"
var program=""
var save_delay=Timer.new()
var save_note
const HASH="76f238f606250c87c6beac75dccd35ee99070a13490555936abb6cb64ecce3d0"

func prepare():
	if testing: save_path="user://sandbox-test.cfg"
	for row in FileAccess.get_file_as_string("res://lessons.txt").split("\n",false):
		if not row.begins_with("#"):
			tasks.append(row.strip_edges().replace("\\n","\n").split("|"))
	program="import base64;exec(base64.b64decode('"+Marshalls.utf8_to_base64(FileAccess.get_file_as_string("res://runner.py"))+"'))"
	if FileAccess.get_sha256("res://python.bin")!=HASH: return
	var archive=ZIPReader.new()
	if archive.open("res://python.bin")!=OK: return
	var folder=ProjectSettings.globalize_path("user://python-3.13.12/")
	DirAccess.make_dir_recursive_absolute(folder)
	for path in archive.get_files():
		if not path in ["python.exe","python313.dll","python313.zip","python313._pth","vcruntime140.dll","vcruntime140_1.dll","LICENSE.txt","_socket.pyd","select.pyd","_hashlib.pyd","binascii.pyd","unicodedata.pyd"]: continue
		var dest=folder+path
		var data=archive.read_file(path)
		if FileAccess.file_exists(dest) and FileAccess.get_file_as_bytes(dest)==data: continue
		var stream=FileAccess.open(dest,FileAccess.WRITE)
		if not stream: return
		stream.store_buffer(data)
		stream.close()
	archive.close()
	python_path=folder+"python.exe"

func load_progress():
	var config=ConfigFile.new()
	if config.load(save_path)==OK:
		stage=clampi(config.get_value("course","stage",0),0,29)
		completed=config.get_value("course","completed",{})
		drafts=config.get_value("course","drafts",{})

func save_progress():
	save_delay.stop()
	drafts[stage]=editor.text
	var config=ConfigFile.new()
	config.set_value("course","stage",stage)
	config.set_value("course","completed",completed)
	config.set_value("course","drafts",drafts)
	save_note.text="자동 저장됨" if config.save(save_path)==OK else "저장 실패"

func interface():
	add_child(save_delay)
	save_delay.one_shot=true
	save_delay.wait_time=0.35
	save_delay.timeout.connect(save_progress)
	prepare()
	if not testing: load_progress()
	hud=CanvasLayer.new()
	add_child(hud)
	var card=panel(hud,26,26,338,100)
	words(card,"CODE LIFE    /    PYTHON",20,10,300,16).modulate=Color("ffda87")
	goal=words(card,"",20,48,310,21)
	button(hud,"Tab    이어서 실습",1030,28,220,toggle)
	prompt=words(panel(hud,330,634,620,56),"",0,10,620,17)
	prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	lesson=CanvasLayer.new()
	add_child(lesson)
	var bg=panel(lesson,32,26,1216,668)
	bg.get_theme_stylebox("panel").bg_color=Color("102232fa")
	title=words(bg,"",30,18,800,21)
	title.modulate=Color("ffda87")
	save_note=words(bg,"",870,18,150,15)
	button(bg,"Esc   광장",1034,12,150,toggle)
	hint=words(bg,"",30,84,342,23)
	guide=words(bg,"",30,137,338,18)
	guide.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	guide.size.y=134
	var target=panel(bg,28,277,342,150)
	words(target,"목표 출력",17,8,270,16).modulate=Color("75e7c8")
	tip=words(target,"",17,47,300,19)
	button(bg,"힌트",28,444,152,func(): show_tip(false))
	button(bg,"풀이 보기",191,444,178,func(): show_tip(true))
	previous=button(bg,"← 이전",28,594,132,func(): move(-1))
	next_button=button(bg,"다음 문제  →",174,594,195,func(): move(1))
	words(bg,"main.py     /     Python 3.13     ·     기초 문법 실습",403,76,720,16)
	editor=ui(bg,CodeEdit.new(),400,117,784,286,23)
	var mono=SystemFont.new()
	mono.font_names=PackedStringArray(["Consolas"])
	mono.fallbacks=[font]
	editor.add_theme_font_override("font",mono)
	editor.add_theme_constant_override("line_spacing",6)
	editor.indent_use_spaces=true
	editor.indent_size=4
	editor.indent_automatic=true
	editor.indent_automatic_prefixes=PackedStringArray([":"])
	editor.auto_brace_completion_enabled=true
	editor.auto_brace_completion_pairs={"(":")",'"':'"',"'":"'"}
	editor.gutters_draw_line_numbers=true
	editor.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	var colors=CodeHighlighter.new()
	for keyword in ["if","else","in","for","True","False"]: colors.add_keyword_color(keyword,Color("e7a4ff"))
	for keyword in ["print","range"]: colors.add_keyword_color(keyword,Color("7cdfff"))
	for quote in ["'",'"']: colors.add_color_region(quote,quote,Color("a1eac0"))
	colors.add_color_region("#","",Color("91a4b8"),true)
	colors.symbol_color=Color("d7e9ff")
	colors.function_color=Color("83e7fa")
	colors.number_color=Color("ffca83")
	editor.syntax_highlighter=colors
	editor.text_changed.connect(changed)
	words(bg,"실행 결과   /   도움말",401,412,390,16).modulate=Color("75e7c8")
	output=ui(bg,RichTextLabel.new(),402,452,772,132)
	output.add_theme_font_override("normal_font",font)
	output.add_theme_font_size_override("normal_font_size",18)
	output.selection_enabled=true
	button(bg,"코드 초기화",400,594,160,func(): drafts.erase(stage); question(); save_progress())
	button(bg,"실행",760,594,132,func(): submit(false))
	send_button=button(bg,"제출    Ctrl + Enter",906,594,278,submit)
	question()
	lesson.hide()

func toggle():
	lesson.visible=not lesson.visible
	hud.visible=not lesson.visible
	if lesson.visible: editor.grab_focus.call_deferred()
	else: save_progress()

func show_tip(solution):
	output.text=("풀이 예시\n"+tasks[stage][4]) if solution else ("힌트   ·   "+tasks[stage][3])
	editor.grab_focus()

func changed():
	output.text=""
	save_note.text="저장 중…"
	save_delay.start()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(editor):
		save_progress()

func move(delta):
	if delta>0 and not completed.has(stage): return
	if stage+delta<0 or stage+delta>=tasks.size(): return
	save_progress()
	stage+=delta
	question()
	save_progress()

func update_progress():
	goal.text="학습 진도    ·    %d / 30" % completed.size()
	title.text="CODE LIFE     /     %s     ·     %02d / 30       %s" % [levels[stage/6],stage+1,"✓ 완료" if completed.has(stage) else ""]
	previous.disabled=stage==0
	next_button.disabled=not completed.has(stage) or stage==29

func question():
	var task=tasks[stage]
	hint.text=task[0]
	guide.text=task[1]
	tip.text=task[5]
	editor.text=drafts.get(stage,task[2])
	editor.clear_undo_history()
	var last=editor.get_line_count()-1
	var line=editor.get_line(last)
	var col=line.length()
	for pair in ['""',"''","()"," )"]:
		if line.contains(pair): col=line.rfind(pair)+1; break
	editor.set_caret_line(last)
	editor.set_caret_column(col)
	if lesson.visible: editor.grab_focus.call_deferred()
	output.text="코드를 직접 써 보세요. 막히면 힌트를 열어 보세요."
	update_progress()

func evaluate(source):
	if python_path.is_empty(): return {"error":"내장 Python을 준비하지 못했어요. 저장 공간을 확인하세요."}
	if source.strip_edges().is_empty(): return {"error":"먼저 코드를 입력하세요."}
	if source.length()>1200: return {"error":"1200자까지 입력할 수 있어요."}
	var lines=[]
	var status=OS.execute(python_path,["-I","-S","-c",program,Marshalls.utf8_to_base64(source)],lines)
	if status==0 and lines.size():
		var parsed=JSON.parse_string(lines[0])
		if parsed is Dictionary: return parsed
	return {"error":"내장 Python 실행 실패. 게임을 다시 열어 주세요."}

func submit(grade=true):
	if editor.has_ime_text(): editor.apply_ime()
	editor.grab_focus()
	var result=evaluate(editor.text)
	if result.has("error"):
		output.text=result.error
		return
	output.text=result.text if result.text!="" else "출력이 없어요. print를 사용해 보세요."
	if not grade: return
	if result.text!=tasks[stage][5]:
		output.text="내 출력\n"+result.text+"\n왼쪽 목표와 글자, 공백, 줄바꿈을 비교하세요."
		return
	for tag in tasks[stage][6].split(" ",false):
		if tag not in result.tags:
			output.text="출력은 맞았어요! 이번엔 문제에서 요청한 방법을 써 보세요.\n"+tasks[stage][3]
			return
	completed[stage]=true
	save_progress()
	update_progress()
	output.text=result.text+"\n정답!  "+("30문제를 모두 풀었어요." if stage==29 else "다음 문제를 선택하세요.")

func verify():
	await get_tree().create_timer(0.35).timeout
	toggle()
	await get_tree().create_timer(0.15).timeout
	var ok=tasks.size()==30 and editor.has_focus() and editor.get_caret_column()==7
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
			get_viewport().get_texture().get_image().save_png(".tools/lesson20.png")
		move(1)
	completed.clear()
	drafts.clear()
	stage=0
	load_progress()
	ok=ok and completed.size()==30 and stage==29 and drafts.get(21)==tasks[21][4]
	print("CHECK ",ok," completed=",completed.size())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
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
