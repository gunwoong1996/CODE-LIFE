extends Node3D

const S=preload("res://scripts/studio.gd")
const FLOORS=["1인 작업실","소형 사무실","부서 사옥","본사"]
const TINT=["ad6038","187568","345989","443974"]
var r
var g
var t
var s
var floor_id
var staff=[]
var age=0.
var board
var known=[]
var investor
var scene
var news

static func tier(data):
	if 10 in data.events: return 3 if 4 in data.events else 2
	return 1 if 9 in data.events else 0

func build(room):
	r=room
	r.add_child(self)
	g=r.game
	t=g.town
	s=t.data.studio
	known=s.events.duplicate()
	floor_id=tier(s)
	var executive=r.zone=="executive"
	var accent=TINT[floor_id]
	r.piece(0,3.46,-3.78,6.02,.98,.12,accent)
	r.label(s.title+"  /  "+("대표실" if executive else FLOORS[floor_id]),0,3.52,-3.62,.0058)
	r.portal(4.36,"studio" if executive else "city","업무실" if executive else "도심")
	r.casement(-4.12)
	r.piece(0,.015,2.3,4.1,.03,1.72,["387875","a25845","43597b"][s.layout])
	for x in [-1.91,1.91]: r.piece(x,.035,2.3,.045,.015,1.72,"ffce75")
	board=r.label("제품 %d / 6     ·     외주 %d / 3" % [S.report(s).products,S.report(s).contracts],0,2.65,-3.6,.005)
	board.modulate=Color("203d4d")
	if executive:
		r.desk(0,-1.31,true)
		r.bookcase(-4.31)
		for x in [-3.1,3.1]:
			r.piece(x,.34,1.43,1.61,.68,1.07,accent)
			r.piece(x,.97,1.87,1.61,.65,.22,accent)
			r.solid(x,1.43,1.61,1.07)
		return
	if floor_id==3:
		r.item("executive","대표실로",2.76,-2.75)
		r.label("대표실  →",2.66,2.03,-3.6,.005)
	if floor_id==0:
		r.piece(-4.45,.41,.74,2.07,.82,3.12,"e8bd8c")
		r.piece(-4.45,.95,.74,2.07,.28,3.12,"3a8392")
		r.piece(-4.45,1.15,-.32,1.42,.22,.65,"fff1d4","ball")
		r.solid(-4.45,.74,2.07,3.12)
	else:
		r.fern(-5.23,2.47)
		for i in floor_id:
			r.piece(5.28,1.32,i*.92,1,.14,.76,accent)
			r.piece(5.28,.69,i*.92,.65,1.38,.64,"cb995e")
			r.solid(5.28,i*.92,1,.76)
	r.desk(0,-1.54,true)
	for j in 3:
		if 11+j not in known: continue
		var k=(j+s.layout)%3
		var x=[-3.67,3.53,0.][k]
		var z=[-.85,-.85,1.42][k]
		if floor_id==0:
			x=3.53
			z=-.85
		if k==2 and floor_id>0:
			x=-3.65 if s.layout%2==0 else 3.54
			z=1.83
		r.piece(x,.78,z,1.65,.13,.73,accent)
		r.piece(x,1.28,z,.98,.62,.1,"274459")
		r.piece(x,1.28,z+.06,.85,.48,.04,"80d8c6")
		for dx in [-.66,.66]: r.piece(x+dx,.39,z,.11,.77,.59,"694932")
		r.solid(x,z,1.65,.74)
		var destination=Vector3(x,0,z+.68)
		add_actor(j,destination)
		r.item("staff"+str(j),S.STAFF[j]+" 대화",x-sign(x)*.9,z+.73)
		if floor_id>=2:
			r.piece(x,2.58,z,1.87,.46,.06,accent)
			r.label(["개발부","사업부","분석부"][j],x,2.58,z+.05,.004)
	if 1 in known and 17 not in known and 5 not in known:
		add_actor(3,Vector3(-1.98,0,-2.56))
		r.item("investor","투자자 미팅",-1.86,-1.66)

func add_actor(j,p):
	var a=preload("res://scripts/student_rig.gd").new()
	add_child(a)
	a.bind_student(g.rig,"professor" if j==3 else "yuna",g.npc_meshes)
	a.uniform(j%3)
	a.lighting(g.sun)
	a.position=p
	var tag=r.label("투자자" if j==3 else S.STAFF[j].split(" ")[0],0,1.96,0,.0042)
	tag.reparent(a,false)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	staff.append([a,p,j])
	r.solid(p.x,p.z,.45,.45)

func hud(life):
	g.button(life,"제품과 계약",36,145,192,t.open.bind(13))
	g.button(life,"채용과 확장",36,204,192,t.open.bind(15))
	g.button(life,"좌석·러그 변경",36,263,192,move_layout)
	if floor_id==3 and r.zone=="studio": g.button(life,"대표실",36,322,192,life.open.bind("executive"))
	investor=g.panel(life,257,410,766,211)
	g.words(investor,"투자자  /  개발 자금 300,000원을 제안합니다.",29,17,710,21)
	g.words(investor,"계약 이후 모든 신규 매출의 20%를 배분합니다. 철회할 수 없어요.",29,66,709,17)
	g.button(investor,"계약 체결",28,133,337,accept)
	g.button(investor,"보류",390,133,337,investor.hide)
	investor.hide()
	scene=g.panel(life,286,160,708,155)
	news=g.words(scene,"",23,24,662,22)
	news.size.y=100
	news.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	scene.hide()
	if t.studio_ui.news!="":
		news.text=t.studio_ui.news
		t.studio_ui.news=""
		scene.show()
		var anim=scene.create_tween()
		anim.tween_property(scene,"position:y",215.,.36).from(125.)
		anim.tween_interval(3.)
		anim.tween_property(scene,"modulate:a",0.,.56)
		anim.tween_callback(scene.hide)

func move_layout():
	if investor.visible or g.life.popup.visible: return
	s.layout=(s.layout+1)%3
	t.commit()
	g.life.open(r.zone)

func accept():
	if not investor.visible or not S.allowed(s.events,17): return
	investor.hide()
	s.events.append(17)
	t.studio_ui.news="투자 계약 체결\n개발 자금  +300,000원"
	t.commit()

func interact(key):
	if key=="investor": investor.show()
	else:
		var j=int(key.right(1))
		var trained=14+j in known
		var idx=S.report(s).contracts+6 if j==1 else S.report(s).products
		idx=mini(idx,8 if j==1 else 5)
		g.life.show_message(S.STAFF[j],("교육 완료" if trained else "교육 전")+"   ·   담당 매출 +%d원\n" % (80000 if trained else 45000)+(S.REVIEW[idx] if j!=2 else "누적 순이익 %d원   ·   시장 점유율 %d%%" % [S.report(s).profit,S.report(s).market]))

func _process(dt):
	if not is_instance_valid(scene) or g.life.room!=r or t.visible: return
	if known!=s.events:
		g.life.open(r.zone)
		return
	age+=dt
	for row in staff:
		var a=row[0]
		var u=clampf((age-row[2]*.22)/1.7,0.,1.)
		a.position=row[1]+Vector3(-sign(row[1].x)*1.24*(1-u),0,0)
		a.rotation.y=lerp_angle(-sign(row[1].x)*PI*.5,PI,smoothstep(.74,1.,u))
		if g.life.popup.visible or investor.visible: a.chat(age)
		else: a.walk(dt,1. if u<1. else 0.,false,age)
