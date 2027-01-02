extends Node3D

const STOPS=["대학가","주택가","상점 거리","업무 지구","호수 공원","중앙 광장"]
const POINTS=[Vector3(0,0,18),Vector3(-20,0,8),Vector3(17,0,8),Vector3(18,0,-8),Vector3(-18,0,-8),Vector3(0,0,-7)]
const SEASONS=["봄","여름","가을","겨울"]
const TIMES=["아침","낮","저녁","밤"]
const LEAVES=["f6a7ac","559557","e98642","e4f1fa"]
var room
var cars=[]
var distances=[]
var people=[]
var lamps=[]
var leaves=[]
var heading
var map_elapsed=0.
var rain
var clock=0.
var slot=-1
var season=0
var overcast=false
var clear_arrival=true
var target=0
var map
var menu
var route
var sky
var original
var low=false

func build(r):
	room=r
	r.add_child(self)
	var g=r.game
	low=g.preferences.values.economy
	season=int(g.chapter()/6.0)%4
	clock=g.period*90.
	original=[g.sun.rotation_degrees,g.sun.light_color,g.sun.light_energy]
	var env=g.get_viewport().world_3d.environment.duplicate()
	env.sky=env.sky.duplicate()
	sky=env.sky.sky_material.duplicate()
	env.sky.sky_material=sky
	g.camera.environment=env
	g.camera.far=105.
	preload("res://scripts/hills.gd").build(r,56.,15.)
	r.piece(0,-.15,0,82,.24,59,"87aa77")
	r.piece(0,-.07,0,62,.1,44,"ad7962","brick")
	r.piece(0,-.025,0,74,.042,7,"42576a")
	for i in range(-15,16): r.piece(i*2,0,0,1,.01,.09,"f8db89")
	for s in [-1,1]:
		for j in 31:
			r.piece(j*2-30,.002,s*4.17,1.97,.042,1.06,"e9d4b3" if j%2 else "f4e3c5")
			r.piece(j*2-30,.002,s*3.18,1.94,.016,.054,"fff0ce")
		r.piece(0,0,s*3.57,62,.075,.16,"fff1cf")
		r.piece(0,.002,s*13,7,.015,18,"bb8968","brick")
		for i in 7: r.piece(s*6,.01,i-3,2.8,.01,.48,"fff1cf")
		for j in 6:
			var x=(j*5+3)*s
			for z in [-5,5]:
				r.piece(x,1.56,z,.09,3.12,.09,"254252","pole")
				r.piece(x,3.35,z,.42,.52,.42,"ffda8e","lantern")
				r.piece(x,3.75,z,.69,.35,.69,"234a55","cone")
				r.solid(x,z,.18,.18)
				if j==1 or j==4:
					var lamp=OmniLight3D.new()
					add_child(lamp)
					lamp.position=Vector3(x,3.1,z)
					lamp.omni_range=6
					lamp.light_color=Color("ffc478")
					lamps.append(lamp)
	for j in 3:
		building(-9-j*8,15,3+j,0,["솔빛 주택","단풍 아파트","해솔 아파트"][j])
		building(9+j*8,15,2,1,["서점","꽃집","빵집"][j])
		building(9+j*8,-15,5+j*2,2,r.game.town.Career.FIRMS[j][0])
	park()
	preload("res://scripts/outdoors.gd").landscape(r,low)
	var studio=g.town.data.studio
	if studio.title!="":
		var tier=preload("res://scripts/headquarters.gd").tier(studio)
		var h=3.6+tier*2.5
		var start=r.start_group()
		r.piece(0,h*.5,-24,7,h,4,"376575")
		for level in tier+1:
			for j in 5: r.piece(-2.5+j*1.25,1.55+level*2.5,-21.94,.92,1.36,.11,"ffdc86")
		r.piece(0,h+.55,-23,7.28,1.14,2.38,"174357")
		r.label(studio.title,0,h+.55,-21.72,.006)
		r.label(studio.title+"  ·  출근",0,2.05,-21.6,.005)
		r.item("studio","우리 회사로",0,-20.6)
		r.register_group(start,AABB(Vector3(-3.7,0,-26),Vector3(7.4,h+1.2,4.5)),true)
	r.item("street","대학가로 돌아가기",0,19)
	preload("res://scripts/outdoors.gd").waypoint(r,19,1,"대학가")
	for j in (2 if low else 4): vehicle(j)
	for j in (3 if low else 6):
		var a=preload("res://scripts/student_rig.gd").new()
		add_child(a)
		a.bind_student(g.rig,"professor" if j%2 else "yuna",g.npc_meshes)
		if j<3:
			g.town.Contacts.dress(g,a,j+3)
			a.position=Vector3(g.town.Contacts.CENTERS[j+3][g.period],0,g.town.Contacts.LANES[j+3])
		people.append(a)
	g.npc_timeout.start()
	precipitation()
	advance(0.)

func building(x,z,floors,kind,caption):
	var r=room
	var start=r.start_group()
	var front=-sign(z)
	var h=floors*2.9
	var trim=["ae503d","217665","305872"][kind]
	if kind==1: trim=["2a536f","368161","ba5739"][int((x-9)/8.)]
	var face=z+front*3.04
	r.piece(x,h*.5,z,7,h,6,["f3c899","ffdfa4","aac8d1"][kind])
	r.piece(x,h+.16,z,7.45,.32,6.36,trim)
	r.piece(x+1,h+.7,z,3,1.1,2.8,"e8dfc9")
	for i in floors:
		for col in [-2.28,0,2.28]:
			var y=i*2.9+1.49
			r.piece(x+col,y,face,1.84,1.98,.12,"fff2cc")
			r.piece(x+col,y,face+front*.08,1.66,1.78,.1,"ffdb90" if (i+int(col))%3==1 else "376378","glass")
			r.piece(x+col,y,face+front*.15,.075,1.8,.08,trim)
		r.piece(x,2.81+i*2.9,face,7.14,.17,.65,trim)
		if kind==0 and i>0:
			var bx=x+2.28*(1 if (i+int(x))%2==0 else -1)
			r.piece(bx,i*2.9+.37,face+front*.47,1.65,.39,.49,"c87452")
			for j in 5:
				r.piece(bx+j*.32-.64,i*2.9+.68,face+front*.44,.41,.31,.4,["327667","71a357","ff996e"][j%3],"ball")
			r.piece(x,i*2.9+.76,face+front*.5,6.7,.14,.11,trim)
			for k in range(-6,7): r.piece(x+k*.55,i*2.9+.38,face+front*.5,.055,.76,.08,trim)
	if kind==1:
		for i in 14: r.piece(x+i*.5-3.25,2.68,face+front*.67,.5,.15,1.68,trim if i%2 else "fff7dd","box",Basis(Vector3.RIGHT,front*.24))
	r.Art.facade(r,x,front,face,h,kind)
	preload("res://scripts/outdoors.gd").crown(r,x,z,h,kind)
	r.piece(x,1.12,face+front*.2,1.56,2.24,.2,"204454")
	r.piece(x,3.42,face+front*.31,5.3,.95,.26,trim)
	r.facade_sign((caption+"  ✓" if kind==1 and 170+int((x-9)/8.) in r.game.town.data.training else caption),x,3.42,face+front*.57,Vector3(0,0,front),4.94)
	r.register_group(start,AABB(Vector3(x-3.58,0,z-3.49),Vector3(7.16,h+4.3,6.98)),true)
	r.solid(x,z,7.1,6.65)
	if kind==2: r.item("foyer"+str(int((x-9)/8.0)),caption+" 로비",x,z+4.4)
	if kind==0: r.item("venue"+str(3+int((-x-9)/8.)),caption+" 둘러보기",x,z-4.4)
	if kind==1: r.item("venue"+str(int((x-9)/8.)),caption+" 입장",x,z-4.4)

func park():
	var r=room
	r.piece(-17,.01,-15,24,.04,12,"86b379")
	r.piece(-17,.04,-15,13,.05,6,"529eb3","water")
	r.Art.park(r)
	for j in (12 if low else 42):
		var x=-23.+fposmod(j*3.71,12.)
		var z=-15.+sin(j*2.6)*2.8
		r.piece(x,.07,z,.19+.68*abs(sin(j)),.009,.044,"a2e3d4")
		for s in [-1,1]:
			r.piece(x,.11,-15+s*(3.25+abs(sin(j*1.7))),.087,.25,.09,"619249","box",Basis(Vector3.BACK,s*.41))
		if j%4==0:
			r.piece(x,.086,z,.47,.039,.41,"49946b","ball")
			r.piece(x,.144,z,.18,.15,.16,"ffe3ce","ball")
	# Leave the centre of the pier walkable while keeping the water blocked.
	r.solid(-17,-15.7,13,4.6)
	for side in [-1,1]:
		r.solid(-17+side*3.69,-12.7,5.62,1.4)
		r.solid(-17+side*.86,-12.1,.14,2.3)
	for i in 9:
		r.piece(-22+i*1.2,.076,-15+sin(i*2.7)*2,.88,.01,.08,"c4eff0")
	for z in [-10,-20]: r.piece(-17,.05,z,24,.06,1.4,"f1d59e")
	for x in [-26,-8]: r.piece(x,.051,-15,1.4,.06,10,"f1d59e")
	for x in [-28,-24,-20,-14,-10,-6]:
		for z in [-11.6,-18.5]:
			r.piece(x,1.55,z,.31,3.1,.31,"795244","pole")
			r.solid(x,z,.42,.42)
			for j in 5:
				var a=j*TAU/5+x
				var tilt=Basis(Quaternion(Vector3.UP,Vector3(cos(a),1.4,sin(a)).normalized()))
				r.piece(x+.41*cos(a),2.62,z+.41*sin(a),.17,1.61,.17,"815539","pole",tilt)
				r.piece(x+.22*cos(a),.15,z+.22*sin(a),.17,.63,.18,"795244","pole",tilt)
			for j in 3:
				leaves.append(r.game.part(self,Vector3(x+.68*cos(j*2.1),3.38+.48*j,z+.52*sin(j*2.1)),Vector3(2.5,2.18,2.55),LEAVES[season],"ball"))
	for x in [-22,-12]:
		r.piece(x,.48,-9,3,.16,.61,"a66039")
		r.piece(x,.87,-8.7,3,.62,.15,"be7850")
		for j in [-1,1]: r.piece(x+j,.23,-9,.15,.46,.5,"283d4c")
		r.solid(x,-9,3,.66)
	for i in 3: r.piece(0,.16+i*.45,-14,5-i*1.6,.36,5-i*1.6,"e2be8f","pole")
	r.piece(0,2.12,-14,1.3,1.3,1.3,"218777","box",Basis(Vector3.RIGHT,.78)*Basis(Vector3.FORWARD,.78))
	r.solid(0,-14,5,5)
	r.label("코드 광장",0,3.6,-14,.009).billboard=BaseMaterial3D.BILLBOARD_ENABLED

func vehicle(i):
	var v=Node3D.new()
	add_child(v)
	cars.append(v)
	distances.append(int(i/2.0)*36.)
	var g=room.game
	var tone=["d95842","f6b93c","35847a","f1e4c8"][i]
	g.part(v,Vector3(0,.61,0),Vector3(3.56,.67,1.59),tone)
	g.part(v,Vector3(-.16,1.1,0),Vector3(2.14,.6,1.44),"23435a")
	g.part(v,Vector3(-.16,1.44,0),Vector3(2.26,.12,1.5),tone)
	for s in [-1,1]:
		g.part(v,Vector3(1.79,.7,.54*s),Vector3(.06,.22,.36),"ffe49a")
		for x in [-1.12,1.12]:
			g.part(v,Vector3(x,.34,.8*s),Vector3(.65,.19,.65),"283041","pole").rotation.x=PI*.5

func precipitation():
	rain=CPUParticles3D.new()
	add_child(rain)
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emitting=false
	rain.emission_box_extents=Vector3(9,1,9)
	rain.lifetime=3.
	rain.amount=130 if low else 540
	rain.mesh=BoxMesh.new()
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("c5e3f8")
	rain.mesh.material=mat

func climate():
	var g=room.game
	var env=g.camera.environment
	var night=slot==3
	overcast=not clear_arrival and (season==3 or (slot+season)%3==1)
	sky.set_shader_parameter("night",float(night))
	sky.set_shader_parameter("storm",float(overcast))
	sky.set_shader_parameter("dusk",float(slot==2))
	g.sun.rotation_degrees=Vector3([-28,-62,-14,-38][slot],-48+slot*38,0)
	g.sun.light_color=Color(["ffe4bc","fff6e1","ffaf79","91aeef"][slot])
	g.sun.light_energy=(.11 if night else .32)*(.7 if overcast else 1.)
	env.ambient_light_color=Color("8497cc" if night else "d5e4ff")
	env.ambient_light_energy=.22 if night else .46
	env.fog_light_color=g.sun.light_color
	env.fog_density=.017 if overcast else .007
	room.light_cycle(slot,overcast)
	for lamp in lamps: lamp.light_energy=1.7 if slot>=2 and not low else 0.
	for a in people: a.lighting(g.sun)
	g.rig.lighting(g.sun)
	rain.emitting=overcast
	rain.gravity=Vector3(.8,-2.6,0) if season==3 else Vector3(2,-18,0)
	rain.mesh.size=Vector3.ONE*.06 if season==3 else Vector3(.018,.29,.018)
	for leaf in leaves: leaf.material_override=g.mats[LEAVES[season]]
	if heading: heading.text=SEASONS[season]+"   /   "+TIMES[slot]+"   ·   "+(("눈" if season==3 else "비") if overcast else "맑음")

func advance(dt):
	clock+=dt
	if int(clock/90.)%4!=slot:
		if slot>=0: clear_arrival=false
		if slot==3: season=(season+1)%4
		slot=int(clock/90.)%4
		climate()
	var p=room.game.hero.position-room.position
	rain.position=p+Vector3(0,8,0)
	for i in cars.size():
		var v=cars[i]
		var s=1 if i%2 else -1
		var x=s*(distances[i]-36.)
		var front=(p.x-x)*s
		var stop=front>0 and front<4.2 and abs(p.z-s*1.62)<1.9
		if cars.size()>2:
			var gap=fposmod(distances[(i+2)%4]-distances[i],72.)
			if gap<5.: stop=true
		if not stop: distances[i]=fposmod(distances[i]+minf(.28,dt*5.7),72.)
		v.position=Vector3(s*(distances[i]-36.),0,s*1.62)
		v.rotation.y=0. if s==1 else PI

	for i in people.size():
		var a=people[i]
		if i<3:
			room.game.town.Contacts.patrol(a,i+3,slot,clock,dt,p,low)
			continue
		var u=clock*.085+i*1.3
		a.position=Vector3(26*sin(u),0,([8.2,-8.1,9.35][i-3]))
		a.rotation.y=-sign(cos(u))*PI*.5
		if a.position.distance_squared_to(p)<(144 if low else 484): a.walk(dt,abs(cos(u)),false,clock)
	map_elapsed+=dt
	if map and (dt==0. or map_elapsed>=(.12 if low else .06)):
		map_elapsed=0.
		map.queue_redraw()
		var d=POINTS[target]-p
		var dir=d.rotated(Vector3.UP,-room.angle)
		var arrows=["↑","↗","→","↘","↓","↙","←","↖"]
		route.text=STOPS[target]+"   "+("도착" if d.length()<2 else "%s  %dm" % [arrows[posmod(roundi(atan2(dir.x,-dir.z)*4/PI),8)],roundi(d.length())])

func hud(layer,title):
	heading=title
	climate()
	var g=room.game
	var card=g.panel(layer,1032,94,222,218)
	map=g.ui(card,Control.new(),9,8,204,140)
	map.draw.connect(draw_map)
	route=g.words(card,"",17,151,195,16)
	g.words(card,"M   지도와 빠른 이동",17,180,195,15).modulate=Color("91e2c8")
	menu=g.panel(layer,318,82,644,542)
	g.words(menu,"도시 안내    /    M 닫기",32,17,570,23)
	g.words(menu,"길 안내를 고르면 미니맵에 방향과 거리가 표시됩니다.",32,62,580,16)
	for i in 6:
		var y=108+i*59
		g.words(menu,STOPS[i],36,y+7,166,18)
		g.button(menu,"길 안내",221,y,178,navigate.bind(i,false))
		g.button(menu,"빠른 이동",411,y,201,navigate.bind(i,true))
	g.button(menu,"시간 넘기기",32,470,279,skip.bind(false))
	g.button(menu,"계절 넘기기",326,470,286,skip.bind(true))
	menu.hide()
	advance(0.)

func skip(next_season):
	clear_arrival=false
	if next_season:
		season=(season+1)%4
		climate()
	else:
		clock=(floor(clock/90.)+1)*90.
	advance(0.)

func navigate(i,instant):
	if instant: room.game.travel(arrive.bind(i,instant))
	else: arrive(i,instant)

func arrive(i,instant):
	menu.hide()
	target=i
	if instant:
		if i==0:
			room.game.life.open("street")
			return
		room.game.hero.position=room.position+POINTS[i]
		room.angle=PI if i in [1,2] else 0.
		room.game.hero.rotation.y=room.angle
		room.follow()
	advance(0.)

func dot(p):
	return Vector2(102,70)+Vector2(p.x,p.z)*3.

func draw_map():
	map.draw_rect(Rect2(0,0,204,140),Color("163c46"))
	for i in range(1,5):
		map.draw_rect(Rect2(dot(POINTS[i])+Vector2(-34,-12 if i<=2 else -29),Vector2(68,40)),Color(["","aa785e","cc9451","41748a","4b956e"][i]))
	map.draw_rect(Rect2(32,16,39,18),Color("509fbc"))
	for side in [-1,1]:
		for j in 4:
			var x=102+side*(20+j*21)
			for y in [40,101]:
				map.draw_rect(Rect2(x-7,y,14,11),Color("17364285"))
	for i in 3:
		for side in [-1,1]:
			var door=dot(Vector3(side*(9+8*i),0,10.6))
			map.draw_rect(Rect2(door-Vector2(2,2),Vector2(5,5)),Color("ffde93"))
			if side==1:
				var color=Color("79ffbd" if 170+i in room.game.town.data.training else "fff2ce")
				map.draw_string(room.game.font,door+Vector2(-6,19),["책","꽃","빵"][i],HORIZONTAL_ALIGNMENT_LEFT,19,12,color)
	map.draw_line(Vector2(0,70),Vector2(204,70),Color("7898a6"),16.)
	map.draw_line(Vector2(102,8),Vector2(102,135),Color("c5b393"),10.)
	for i in 10:
		map.draw_line(Vector2(i*21,70),Vector2(i*21+9,70),Color("fff3b9"),1.)
	for i in 3:
		map.draw_circle(dot(people[i].position),3.,Color("79ffbd"))
	for i in 6:
		var at=dot(POINTS[i])+Vector2(-14,-9 if i!=5 else -12)
		map.draw_string(room.game.font,at,["정문","주택","상점","회사","공원","광장"][i],HORIZONTAL_ALIGNMENT_LEFT,45,13,Color.WHITE)
	map.draw_string(room.game.font,Vector2(186,16),"N",HORIZONTAL_ALIGNMENT_LEFT,16,13,Color("ffdf80"))
	var p=dot(room.game.hero.position-room.position)
	map.draw_dashed_line(p,dot(POINTS[target]),Color("ffdf80"),2.,4.)
	for i in 6: map.draw_circle(dot(POINTS[i]),5. if i==target else 3.,Color("ffd452" if i==target else "c5e2e3"))
	map.draw_arc(dot(POINTS[target]),8.,0.,TAU,24,Color("ffe5a4"),2.,true)
	map.draw_circle(p,7.,Color("12384a"))
	map.draw_circle(p,5.,Color.WHITE)
	var forward=Vector2.UP.rotated(-room.game.hero.rotation.y)
	map.draw_colored_polygon(PackedVector2Array([p+forward*13,p+forward.orthogonal()*5,p-forward.orthogonal()*5]),Color.WHITE)

func restore():
	var g=room.game
	g.sun.rotation_degrees=original[0]
	g.sun.light_color=original[1]
	g.sun.light_energy=original[2]
	g.rig.lighting(g.sun)
