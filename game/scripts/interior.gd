extends Node3D

# Room coordinates are local. Keep the campus outside the indoor camera's far plane.
const Art=preload("res://scripts/neighborhood.gd")
const District=preload("res://scripts/district.gd")
const WOOD="874633"
const HONEY="c98248"
const CREAM="fff1cf"
const INK="233649"
const TEAL="22646a"
const GOLD="ffbf56"
const FLOOR=80.
var game
var festival_sign
var headquarters
var venue
var workplace
var city
var zone
var walls=[]
var actions=[]
var actor
var patrol=0.
var seat=Vector3.ZERO
var elapsed=-1.
var camera_start
var target_start
var facing_start
var walking_time=0.
var saved_far
var saved_env
var angle=0.
var elevation=.49
var blockers=[]
var last_view=[]

# Flush before and after each cutaway so the camera can hide it independently.
func start_group():
	flush_geometry()
	return get_child_count()

func register_group(first,bounds):
	flush_geometry()
	var group=Node3D.new()
	var end=get_child_count()
	add_child(group)
	for child in get_children().slice(first,end):
		child.reparent(group,false)
	blockers.append([group,bounds])

func street_view():
	var center=game.hero.position+Vector3.UP*1.13
	var arm=Vector3(0,sin(elevation),cos(elevation)).rotated(Vector3.UP,angle)
	var eye=center+arm*5.93*distance
	game.camera.position=eye
	game.camera.look_at(center)
	# Only cut away foreground objects between the camera and the player.
	if last_view==[center,eye]: return
	last_view=[center,eye]
	for pair in blockers:
		var from=eye-position
		var to=center-position
		pair[0].visible=not (pair[1].intersects_segment(from,to)!=null or pair[1].intersects_segment(from,to+Vector3.UP*.78)!=null)

func relative_motion(dir):
	return dir.rotated(Vector3.UP,angle) if zone in ["street","city"] else dir

var distance=1.

var batches={}
var finishes={}

func finish(kind):
	var style={"wood":1,"glass":2,"water":3,"reed":4}.get(kind,0)
	if not finishes.has(style):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/neighborhood.gdshader")
		mat.set_shader_parameter("surface_kind",style)
		mat.set_shader_parameter("simple",game.preferences.values.quality<2)
		finishes[style]=mat
	return finishes[style]

func piece(x,y,z,w,h,d,c,kind="box",rotation=Basis.IDENTITY):
	# Window lights use the shared emissive material controlled by the time of day.
	if c=="ffe49a":
		game.part(self,Vector3(x,y,z),Vector3(w,h,d),c,kind)
		return
	if not batches.has(kind): batches[kind]=[]
	var matrix=Transform3D(rotation*Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,z))
	batches[kind].append([matrix,Color(c)])

func flush_geometry():
	for kind in batches:
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_colors=true
		match kind:
			"box","wood","glass","water","reed": batch.mesh=game.cube
			"ball": batch.mesh=game.orb
			_:
				var pole=CylinderMesh.new()
				pole.height=1
				pole.radial_segments=8
				if kind=="cone": pole.top_radius=0
				batch.mesh=pole
		var entries=batches[kind]
		batch.instance_count=entries.size()
		for i in entries.size():
			batch.set_instance_transform(i,entries[i][0])
			batch.set_instance_color(i,entries[i][1])
		var group=MultiMeshInstance3D.new()
		group.multimesh=batch
		group.material_override=finish(kind)
		add_child(group)
	batches.clear()

func solid(x,z,w,d):
	walls.append(Rect2(x-w*.5-.26,z-d*.5-.26,w+.52,d+.52))

func label(text,x,y,z,size=.006):
	var sign=Label3D.new()
	sign.font=game.font
	sign.text=text
	sign.pixel_size=size
	sign.font_size=48
	sign.outline_size=7
	sign.position=Vector3(x,y,z)
	add_child(sign)
	return sign

func item(id,text,x,z):
	actions.append([id,text,Vector3(x,0,z)])

func portal(x,id,text):
	piece(x,1.45,-3.82,1.96,2.9,.25,WOOD)
	piece(x,1.33,-3.65,1.65,2.65,.14,TEAL)
	piece(x,1.91,-3.56,1.31,.79,.05,"81bbc2")
	for dx in [-.43,0,.43]: piece(x+dx,1.91,-3.51,.046,.8,.05,CREAM)
	piece(x+.55,1.04,-3.49,.18,.18,.19,GOLD,"ball")
	piece(x,.018,-3.07,1.96,.03,1.02,"c06443")
	label(text,x,3.22,-3.56)
	item(id,text,x,-3.05)

func casement(x):
	piece(x,2.27,-3.8,2.62,2.82,.18,WOOD)
	piece(x,2.27,-3.68,2.39,2.59,.08,["90daeb","67bdea","e68f74"][game.period],"glass")
	piece(x+.6,2.92-game.period*.28,-3.6,.54,.54,.04,"fff4bf","ball")
	for i in 6:
		piece(x-.94+i*.38,1.47,-3.58,.57,.76+.48*sin(i),.06,"57968b","ball")
	for j in 7:
		var roof=1.55+.59*abs(cos(j*1.76))
		var center=x-.96+j*.32
		piece(center,(roof+1.)*.5,-3.56,.31,roof-1.,.018,"427387")
		for k in 3:
			piece(center,roof-.12-k*.17,-3.54,.16,.076,.012,"ffe29f" if game.period==2 else "b7ded7")
	for dx in [-1.18,0,1.18]: piece(x+dx,2.27,-3.5,.09,2.62,.1,CREAM)
	for y in [1,2.22,3.54]: piece(x,y,-3.5,2.48,.09,.1,CREAM)
	piece(x,.94,-3.5,2.84,.14,.49,HONEY)
	for side in [-1,1]:
		for i in 3:
			piece(x+side*(1.18+i*.127),2.16,-3.39,.18,2.99,.21,["327b80","439093","286c77"][i],"pole")

func fern(x,z):
	piece(x,.29,z,.63,.58,.63,"bc6444","pole")
	piece(x,.56,z,.7,.12,.7,HONEY,"pole")
	for i in 9:
		var a=i*2.4
		var tilt=Basis(Quaternion(Vector3.UP,Vector3(cos(a),1.2,sin(a)).normalized()))
		piece(x+.28*cos(a),.95+.17*cos(i),z+.28*sin(a),.29,1.05,.24,["387860","78af57","519341"][i%3],"ball",tilt)
	solid(x,z,.65,.65)

func bookcase(x):
	piece(x,1.4,-3.55,2,2.8,.56,WOOD)
	for j in 4:
		piece(x,.13+j*.65,-3.21,2.06,.09,.28,HONEY)
		for i in 10:
			var h=.34+.18*abs(sin(i*4+j))
			piece(x-.82+i*.18,.18+j*.65+h*.5,-3.22,.15,h,.24,[TEAL,GOLD,"b34f46",CREAM,"457989"][(i+j*3)%5])
	solid(x,-3.49,2,.9)

func desk(x,z,pc):
	piece(x,.81,z,2.12,.13,1.04,HONEY,"wood")
	piece(x,.79,z+.52,2.09,.042,.025,CREAM)
	for i in 4:
		piece(x+.78,.91+i*.052,z-.16,.38,.048,.44,["255961","fff0ce","b74736","ffbe61"][i])
	piece(x,.72,z,2.04,.08,.96,WOOD)
	for s in [-1,1]:
		piece(x+s*.9,.36,z,.13,.72,.88,TEAL)
		piece(x+s*.32,.22,z+1.02,.08,.44,.51,WOOD)
	piece(x,.46,z+1.02,.76,.12,.65,"328485")
	if not pc: piece(x,.76,z+1.32,.78,.65,.09,WOOD)
	solid(x,z,2.12,1.04)
	solid(x,z+1.02,.76,.7)
	if not pc:
		piece(x,.91,z,.72,.08,.48,CREAM)
		piece(x,.96,z,.025,.025,.48,WOOD)
		return
	piece(x,1.09,z-.22,.15,.43,.14,INK)
	var gear=game.town.data.active if zone=="home" else []
	var wide=.46 if 5 in gear else 0.
	piece(x,1.47,z-.22,1.51+wide,.88,.1,INK)
	piece(x,1.47,z-.153,1.4+wide,.77,.035,"123445")
	label(">>> Python",x,1.64,z-.12,.0039)
	for i in 3: piece(x-.16+i*.05,1.46-.098*i,z-.12,.82-i*.13,.033,.018,["71dcc6",GOLD,CREAM][i])
	piece(x,.91,z+.27,.86,.057,.28,INK)
	for i in 11: piece(x-.36+i*.072,.944,z+.27,.055,.015,.2,"ff806e" if 4 in gear else "779396")
	piece(x+.6,.92,z+.29,.12,.083,.2,CREAM,"ball")
	if 2 in gear:
		piece(x-.81,1.,z+.24,.18,.24,.18,"ef765e","pole")
		piece(x-.70,1.,z+.24,.08,.1,.04,"ef765e")
	if 6 in gear:
		piece(x+1.34,.48,z,.46,.96,.83,INK)
		for j in 3: piece(x+1.34,.21+j*.26,z+.43,.21,.21,.04,"76dfcd","ball")
		solid(x+1.34,z,.46,.83)
	item("pc","업무 열기" if zone=="office" else "컴퓨터에 앉기",x,z+1.65)
	label("업무  ◆" if zone=="office" else "실습  ◆",x,2.24,z,.0048)

func build(owner_game,place):
	game=owner_game
	zone=place
	position.y=FLOOR
	saved_far=game.camera.far
	saved_env=game.camera.environment
	game.camera.far=25
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("1b3444")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffe5cd" if game.period==2 else "fff3db")
	env.ambient_light_energy=.49 if game.period==2 else .62
	game.camera.environment=env
	game.hero.position=position+Vector3(0,0,2.64)
	game.hero.rotation.y=0.
	if zone=="city":
		city=preload("res://scripts/city.gd").new()
		game.hero.position=position+Vector3(0,0,16)
		city.build(self)
		flush_geometry()
		follow()
		return
	if zone=="street":
		District.street(self)
		Art.street(self)
		item("city","도심으로 이동",0,7.9)
		label("도심   /   공원 · 주택 · 기업",0,2.3,9.4,.007).billboard=BaseMaterial3D.BILLBOARD_ENABLED
		flush_geometry()
		game.hero.position=position+Vector3(-2.38,0,6)
		follow()
		return
	var warm=OmniLight3D.new()
	add_child(warm)
	warm.position=Vector3(0,3.5,-1)
	warm.light_color=Color("ffdaab")
	warm.light_energy=.61 if game.period==2 else .34
	warm.omni_range=7.
	for x in [-3,0,3]:
		piece(x,3.96,-1,1.76,.095,.49,INK)
		piece(x,3.89,-1,1.66,.056,.4,"ffefbf")
	piece(0,-.18,0,12.4,.29,8.35,WOOD)
	for j in 16:
		piece(0,-.035,j*.5-3.75,12,.07,.492,["cc915f","d59961","e3ad74"][j%3],"wood")
	var decor=game.town.data.active if zone=="home" else []
	if 11 in decor:
		warm.light_color=Color("ff9b54")
		warm.light_energy=.97
	var sea=9 in decor
	piece(0,2.29,-4,12.4,4.6,.21,("87bccc" if sea else "f3d7a1") if zone=="home" else "adcfbd")
	for x in [-6,6]:
		piece(x,1.93,0,.19,3.86,8,"e1bd88")
		for z in [-3.85,.1,3.85]: piece(x,1.97,z,.28,3.94,.24,WOOD)
		for y in [.21,3.8]: piece(x,y,0,.24,.23,8.1,WOOD)
	for y in [.21,3.88,4.46]: piece(0,y,-3.85,12.1,.18,.21,WOOD)
	var light=OmniLight3D.new()
	add_child(light)
	light.position=Vector3(-2,3.2,-1)
	light.light_color=Color("ffc07c")
	light.light_energy=.52
	light.omni_range=7.
	if zone.begins_with("shop") or zone.begins_with("foyer") or zone.begins_with("interview") or zone.begins_with("meet") or zone=="office":
		workplace=preload("res://scripts/workplace.gd").new()
		workplace.build(self)
	if workplace or zone in ["studio","executive"]:
		var shop=zone.begins_with("shop")
		var accent=["287d78","bb654f","49688a","865688","af753a"][int(zone.right(1))] if shop else "255961"
		for s in [-1,1]:
			for j in 9:
				piece(s*5.84,2.02,-3.36+j*.84,.075,3.39,.79,accent if j%3==0 else "f2dfbb")
			for y in [.52,3.48]: piece(s*5.76,y,0,.13,.068,7.67,"ffbe61")
	if zone.begins_with("venue"):
		venue=preload("res://scripts/storefront.gd").new()
		venue.build(self,int(zone.right(1)))
	elif zone in ["studio","executive"]:
		headquarters=preload("res://scripts/headquarters.gd").new()
		headquarters.build(self)
	elif zone=="home":
		if 10 in decor:
			piece(-1.4,3.06,-3.69,.93,.93,.13,"c88c41","ball")
			piece(-1.4,3.06,-3.61,.79,.79,.06,CREAM,"ball")
			piece(-1.4,3.19,-3.56,.045,.29,.03,INK)
			piece(-1.27,3.06,-3.56,.27,.046,.03,INK)
		if sea:
			piece(-4.1,2.34,-3.78,3.23,2.32,.12,CREAM)
			piece(-4.1,2.34,-3.69,3.04,2.12,.06,"9de2f5")
			piece(-4.75,2.77,-3.64,.53,.53,.035,"ffdb89","ball")
			for j in 5:
				piece(-4.1,1.4+j*.19,-3.62,3.04,.20,.04,["157b94","238ea6","329eb4","42b2c0","65c4ca"][j])
				piece(-5.15+fmod(j*.85,2.25),1.4+j*.19,-3.59,.43,.025,.02,CREAM)
			piece(-4.1,2.34,-3.55,.07,2.19,.08,CREAM)
		else: casement(-4.1)
		bookcase(1.3 if sea else 1.63)
		if 1 in decor:
			var fx=[-1.85,-.26,2.68][game.town.data.frame]
			piece(fx,3.28,-3.74,.92,.84,.08,WOOD)
			piece(fx,3.28,-3.68,.81,.72,.04,INK)
			for j in 4: piece(fx,3.28,-3.64,.055,.55,.03,GOLD,"box",Basis(Vector3.BACK,j*PI/4))
		if 3 in decor:
			var tx=-2.94 if game.town.data.table==0 else 5.1
			var tz=-2.96 if tx<0 else -.7
			piece(tx,.66,tz,.77,.12,.7,HONEY)
			for dx in [-.28,.28]: piece(tx+dx,.3,tz,.09,.6,.55,WOOD)
			piece(tx,.86,tz,.29,.32,.29,GOLD,"ball")
			solid(tx,tz,.77,.7)
		if 2 in game.town.data.done: label("코드대학교    /    졸업 기념패",1.44,3.06,-3.16,.0036)
		portal(4.35,"street","대학가 거리")
		desk(-1.15,-2.6,true)
		piece(-4.48,.32,-.7,2.05,.64,3.52,WOOD)
		piece(-4.48,.68,-.7,2,.28,3.48,CREAM)
		piece(-4.48,.87,-1.89,1.63,.36,.83,"fffcef","ball")
		piece(-4.48,.82,-.13,2.04,.22,2.31,"428e96")
		for z in [.56,.71]: piece(-4.48,.94,z,2.04,.02,.068,GOLD)
		solid(-4.48,-.7,2.05,3.52)
		item("bed","침대에서 쉬기",-3.11,.07)
		piece(1,.015,1.37,4.46,.025,2.77,"a04b3d")
		piece(1,.033,1.37,4.2,.018,2.52,"f3ca85")
		piece(1,.046,1.37,4,.016,2.32,"278b84" if 0 in decor else "bb6046")
		fern(4.63,2.21) if sea else fern(5.17,1.38)
	elif zone=="lobby":
		District.lobby(self)
	elif zone=="office":
		var career=game.town.data.career
		var company=game.town.Career.FIRMS[career.job-1]
		var paint=["177a72","9c5539","314e89"][career.job-1]
		portal(4.42,"plaza","퇴근")
		casement(-4.1)
		piece(.1,4.05,-3.73,5.38,.65,.17,paint)
		for i in 7:
			var h=.2+.1*((i*3+career.job)%6)
			piece(1.36+i*.35,1.5+h*.5,-3.6,.29,h,.055,"7ed5c1" if i<6 else GOLD)
		label(company[0]+"    /    "+company[2],.1,4.05,-3.55,.006)
		label("PROJECT",2.5,3.1,-3.55,.0046)
		for x in [-3.6,3.6]:
			desk(x,-.28,true)
		for x in [-5.1,5.1]: fern(x,2.73)
		visitor(false)
		actor.uniform(career.job-1)
	elif workplace: pass
	elif zone=="hall":
		portal(-4.18,"class","강의실")
		portal(0,"lab","컴퓨터 실습실")
		portal(4.18,"lobby","1층 계단")
		for x in [-2.14,2.14]: fern(x,-3)
		piece(0,.012,.22,11.7,.024,2.36,TEAL)
		for z in [-.82,1.26]: piece(0,.03,z,11.7,.02,.055,GOLD)
		for x in [-4.6,4.6]:
			piece(x,.43,2.85,2,.17,.69,WOOD)
			for dx in [-.78,.78]: piece(x+dx,.2,2.85,.15,.4,.55,HONEY)
			solid(x,2.85,2,.69)
	else:
		portal(4.42,"hall","복도")
		casement(-4.22)
		piece(-.25,2.28,-3.68,4.89,2.29,.2,WOOD)
		piece(-.25,2.28,-3.54,4.65,2.07,.11,"205454")
		label("Python    /    "+game.levels[game.chapter()],-.25,2.55,-3.45,.008)
		label("print('Hello, campus!')",-.25,1.95,-3.45,.0058)
		if zone=="lab":
			piece(-.25,3.96,-3.56,4.79,.81,.15,INK)
			var stars=""
			for index in 5:
				var lit=game.completed.has(30+index)
				stars+="★  " if lit else "☆  "
			var board=label("축제 전광판    "+stars,-.25,3.97,-3.44,.0058)
			board.modulate=Color("ffdc88")
			festival_sign=label(game.festival.board(),-.25,3.04,-3.43,.0046)
			festival_sign.modulate=Color("93ffdc")
			if 2 in game.town.data.done: label("졸업 축하   "+game.profile.student,-.25,1.52,-3.43,.004)
		for x in [-3.86,-.95,1.96]: desk(x,-.54,zone=="lab")
		visitor(zone=="class")
	Art.finish_room(self)
	flush_geometry()
	follow()

func visitor(professor):
	actor=preload("res://scripts/student_rig.gd").new()
	add_child(actor)
	var role="professor" if professor else "yuna"
	actor.bind_student(game.rig,role,game.npc_meshes)
	game.npc_timeout.start()
	actor.uniform(2 if professor else 1)
	actor.lighting(game.sun)
	actor.position=Vector3(-.6,0,-2.1)
	var accessory=BoneAttachment3D.new()
	actor.add_child(accessory)
	accessory.bone_name="head"
	accessory.scale=Vector3.ONE*.53
	if professor:
		for side in [-1,1]:
			var glasses=TorusMesh.new()
			glasses.inner_radius=.056
			glasses.outer_radius=.064
			glasses.rings=22
			glasses.ring_segments=5
			var frame=game.part(accessory,Vector3(side*.08,-.024,-.222),Vector3.ONE,INK)
			frame.mesh=glasses
			frame.rotation.x=PI/2
		game.part(accessory,Vector3(0,-.02,-.222),Vector3(.052,.009,.009),GOLD)
	else:
		for side in [-1,1]:
			game.part(accessory,Vector3(.19+side*.054,.18,-.162),Vector3(.13,.098,.072),"ffe4a0","ball").rotation.z=.38*side
		game.part(accessory,Vector3(.19,.18,-.19),Vector3.ONE*.07,"be4658","ball")
	var actor_name="한솔 교수" if professor else "유나"
	if zone=="office": actor_name=game.town.Career.FIRMS[game.town.data.career.job-1][3]+" 선배"
	var tag=label(actor_name,0,2.22,0,.005)
	tag.reparent(actor,false)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED

func follow():
	var p=game.hero.position
	var focus=position+Vector3(p.x*.78,.97,p.z*.76-.42)
	if zone in ["street","city"]:
		street_view()
		return
	elif zone=="lobby":
		focus.y=p.y+.94
	var safe_angle=clamp(angle,(-5.55-focus.x)/6.7,(5.55-focus.x)/6.7)
	var offset=Vector3(0,4.43,5.73)
	game.camera.position=focus+offset.rotated(Vector3.UP,safe_angle)*distance
	game.camera.look_at(focus)

func restore():
	if city: city.restore()
	if workplace: game.town.look()
	game.camera.far=saved_far
	game.camera.environment=saved_env

func nearby():
	var p=game.hero.position-position
	if city:
		var person=game.town.Contacts.nearest(city.people,p)
		if person>=0: return ["contact"+str(person+3),game.town.Contacts.PEOPLE[person+3][0]+"와 대화"]
	if zone=="office":
		for a in actions:
			if a[0] in ["raise","meet0","meet1","meet2"] and p.distance_to(a[2])<1.: return a
	if actor and p.distance_to(actor.position)<1.95:
		if zone=="office": return ["talk","팀 동료와 대화"]
		return ["talk","한솔 교수와 대화" if zone=="class" else "유나와 대화"]
	var best=[]
	var distance=1.54
	for action in actions:
		var gap=p.distance_to(action[2])
		if zone=="lobby" and action[0]=="hall" and p.y<1.84: continue
		if action[0]=="pc" and (abs(p.x-action[2].x)>1.05 or p.z<action[2].z-.04): continue
		if gap<distance:
			best=action
			distance=gap
	return best

func clear_at(p):
	if city:
		for npc in city.people:
			if p.distance_squared_to(npc.position)<.27 and p.distance_squared_to(npc.position)<(game.hero.position-position).distance_squared_to(npc.position): return false
	for rect in walls:
		if rect.has_point(Vector2(p.x,p.z)): return false
	return not actor or actor.position.distance_to(p)>.62

func move_by(delta):
	var p=game.hero.position-position
	for step in [Vector3(delta.x,0,0),Vector3(0,0,delta.z)]:
		var next=(p+step).clamp(Vector3(-5.53,0,-3.27),Vector3(5.53,0,3.48))
		if zone=="street": next=(p+step).clamp(Vector3(-4,0,-7.79),Vector3(4,0,8.08))
		if city:
			next=(p+step).clamp(Vector3(-30,0,-21),Vector3(30,0,21))
			next.y=.107 if abs(next.x+17.)<.93 and next.z>=-13.28 and next.z<=-10.64 else 0.
		if zone=="lobby" and abs(next.x)<1.5: next.y=clamp((1.65-next.z)/.35,0.,12.)*.16
		if clear_at(next): p=next
	game.hero.position=position+p

func advance(dt):
	walking_time+=dt
	if city: city.advance(dt)
	var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	dir=relative_motion(dir)
	var run=Input.is_key_pressed(KEY_SHIFT)
	if dir.length()>0:
		game.hero.rotation.y=lerp_angle(game.hero.rotation.y,atan2(-dir.x,-dir.z),min(1.,dt*14.))
		move_by(dir*min(dt,.05)*lerpf(3.05,5.1,game.rig.sprint))
	game.animate(dt,dir.length(),run)
	if actor:
		var close=actor.position.distance_to(game.hero.position-position)<1.95
		if not close:
			patrol+=dt*.58
			actor.position.x=-.6+2.14*sin(patrol)
		var look=game.hero.position-actor.global_position if close else Vector3(sign(cos(patrol)),0,0)
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-look.x,-look.z),min(1.,dt*7.))
		actor.walk(dt,0. if close else abs(cos(patrol)),false,walking_time)
	follow()

func sit(action):
	seat=position+action[2]-Vector3(0,0,.63)
	camera_start=game.camera.position
	target_start=game.hero.position
	facing_start=game.hero.rotation.y
	elapsed=0.

func zoom_in(dt):
	elapsed+=dt
	var t=smoothstep(.23,.87,elapsed)
	game.hero.position=target_start.lerp(seat,smoothstep(0.,.81,elapsed))
	game.hero.rotation.y=lerp_angle(facing_start,0.,smoothstep(0.,.39,elapsed))
	game.rig.sit(t)
	if t>.86: game.rig.typing(elapsed)
	var f=smoothstep(.56,1.58,elapsed)
	var screen=seat+Vector3(0,1.47,-1.17)
	game.camera.position=camera_start.lerp(screen+Vector3(.03,.015,.78),f)+Vector3(1.34*sin(f*PI),.56*sin(f*PI),0)
	game.camera.look_at((seat+Vector3.UP).lerp(screen,f))
	return f>=1.
