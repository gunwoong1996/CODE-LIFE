extends Node3D

var hero = Node3D.new()
var body = Node3D.new()
var camera = Camera3D.new()
var limbs = []
var mats = {}
var obstacles = []
var yaw = 0.0
var pitch = 0.115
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
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("77caff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e5ff")
	env.ambient_light_energy = 0.42
	env.fog_enabled=true
	env.fog_density=0.009
	env.fog_light_color=Color("b1e2ff")
	get_viewport().world_3d.environment=env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-49,-34,0)
	sun.light_energy=0.52
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=42
	sun.light_color=Color("fff2d5")
	campus()
	student()
	add_child(camera)
	camera.fov=58
	interface()
	if testing: verify()

func campus():
	meadow()
	block(0,-0.65,0,26,1.25,26,"91c457")
	block(0,-2,0,260,0.1,260,"46add0")
	for i in 46:
		var a=i*2.4
		var x=cos(a)
		var z=sin(a)
		block(x*62,-2,z*62,randf_range(19,37),randf_range(12,42),24,"5688a5","cone")
		block(x*41,-3,z*41,30,randf_range(8,21),23,"559a83","ball")
		if i%3==0:
			for j in 4:
				block(x*48+j*3,13+sin(j)*2,z*48,10,6,8,"fffefa","ball")
	for i in range(-12,13):
		for j in range(-2,3):
			block(j*0.96,0,i,0.947,0.05,0.987,["e5cfab","ead9ba","ddc8a6"].pick_random())
	for side in [-1,1]:
		for i in 6:
			var x=side*randf_range(6,10)
			var z=i*3.9-10
			obstacles.append(Vector3(x,0,z))
			block(x,1.6,z,0.62,3.3,0.62,"825638","pole")
			for j in 7:
				block(x+cos(j)*1.25,randf_range(3.4,4.3),z+sin(j)*1.25,3.3,2.7,3.1,["488649","65a741","83bd43"].pick_random(),"ball")
			block(x,5,z,3.7,3,3.7,"91c84c","ball")
		for i in 12:
			block(side*11,0.52,i*2-11,0.16,1.1,0.16,"805236")
		for y in [0.38,0.85]: block(side*11,y,0,0.12,0.11,24,"ba874e")
		for i in 54:
			var x=side*randf_range(2.55,5.7)
			var z=randf_range(-7,11)
			block(x,0.12,z,0.045,0.28,0.045,"588e39")
			block(x,0.28,z,0.19,0.13,0.19,["fff4bb","ffb969","faf6ff"].pick_random(),"ball")
		for z in [-5,4]:
			block(side*3,1.3,z,0.105,2.6,0.105,"264957","pole")
			block(side*3,2.68,z,0.39,0.58,0.39,"ffe49a")
			block(side*3,3.1,z,0.72,0.4,0.72,"254955","cone")
			obstacles.append(Vector3(side*3,0,z))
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

func student():
	add_child(hero)
	hero.position.z=6
	hero.add_child(body)
	part(body,Vector3(0,0.87,0),Vector3(0.52,0.68,0.36),"19808b","ball")
	part(body,Vector3(0,1.14,0),Vector3(0.54,0.17,0.44),"f7b849","ball")
	part(body,Vector3(0,1.46,0),Vector3(0.64,0.64,0.59),"ffce9e","ball")
	part(body,Vector3(0,1.57,0.066),Vector3(0.72,0.68,0.65),"482c30","ball")
	for i in 9:
		var a=i*TAU/9
		part(body,Vector3(0.26*cos(a),1.58,0.255*sin(a)),Vector3(0.21,0.38+0.14*sin(a),0.23),"583336","ball").rotation.z=0.32
	part(body,Vector3(0,0.91,0.21),Vector3(0.39,0.46,0.2),"985733")
	part(body,Vector3(0,1.04,0.245),Vector3(0.41,0.18,0.18),"da9044")
	part(body,Vector3(0,0.95,0.35),Vector3(0.08,0.09,0.04),"ffda76")
	for s in [-1,1]:
		part(body,Vector3(s*0.12,1.42,-0.274),Vector3(0.055,0.104,0.04),"2f2332","ball")
		for leg in [true,false]:
			var joint=Node3D.new()
			body.add_child(joint)
			limbs.append(joint)
			joint.position=Vector3(s*(0.119 if leg else 0.28),0.63 if leg else 1.08,0)
			part(joint,Vector3(0,-0.24,0),Vector3(0.19,0.56,0.2),"293852" if leg else "217987","ball")
			part(joint,Vector3(0,-0.53,-0.045),Vector3(0.21,0.18,0.32) if leg else Vector3.ONE*0.16,"56383b" if leg else "ffce9e","ball")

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
		pitch=clamp(pitch+event.relative.y*0.004,0.08,0.85)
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
	var walk=sin(tick*(13 if run else 9))*dir.length()
	if dir.length()>0:
		hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-dir.x,-dir.z),min(1,dt*13))
		var p=hero.position+dir*min(dt,0.05)*(6 if run else 3.5)
		for o in obstacles:
			if p.distance_to(o)<0.61: p=o+(p-o).normalized()*0.61
		hero.position=p.clamp(Vector3(-10,0,-6.9),Vector3(10,0,10))
	for i in 4: limbs[i].rotation.x=walk*([1,-1,-1,1][i])*0.55
	body.position.y=0.044*abs(walk)+0.009*sin(tick*3)
	var focus=hero.position+Vector3.UP
	var offset=Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)*zoom
	if focus.z+offset.z < -7.37: offset*=(-7.37-focus.z)/offset.z
	for o in obstacles:
		var t=clamp((o-focus).dot(offset)/offset.length_squared(),0,1)
		if (focus+offset*t-o-Vector3.UP*2).length()<1.85 and t>0.28:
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
	var paint=StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo=true
	blade.material=paint
	batch.mesh=blade
	batch.instance_count=14000
	for i in batch.instance_count:
		var x=randf_range(2.42,12)*(1 if i%2 else -1)
		var pos=Vector3(x,0.048,randf_range(-10,12))
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.FORWARD,randf_range(-0.6,0.6)).scaled(Vector3.ONE*randf_range(0.65,1.35)),pos))
		batch.set_instance_color(i,Color("568e36").lerp(Color("cee65c"),randf()))
	grass.multimesh=batch
