extends RefCounted

# Stable IDs are shared by the map, contact list and partnership drafts.
const PEOPLE=[
	["가람","전산과 학생","꼼꼼한","d45252","네가 계산을 맡으면 내가 경계값을 확인할게.","강의 준비","과제 정리","귀가 준비"],
	["다솜","동아리 회장","활발한","278071","명단을 모아 왔어. 두 번 신청한 친구가 있대!","신입 모집","출석 확인","동아리 정리"],
	["윤재","통계학 교수","차분한","614989","자료가 비었을 때도 답을 낼 수 있을까요?","연구 준비","면담","자료 검토"],
	["서진우","공원 관리인","다정한","398853","산책로를 한 바퀴 돌았어요. 물 줄 나무를 찾아볼까요?","수목 점검","화단 정리","순찰","야간 점검"],
	["하린","물류 개발자","실용적인","a85c29","배송 기록을 읽는 부분은 준비했어요. 수량을 확인해 줘요.","출근","배송 점검","퇴근","야간 배차"],
	["도현","서점 직원","호기심 많은","366797","제목을 검색할 때 대소문자를 꼭 맞춰야 할까요?","개점 준비","도서 정리","재고 조사","마감"]]
const TASKS=[
	["실습실 좌석","가람이 한 줄에 4명씩 배치했어요. n명이 앉을 최소 줄 수를 정수로 출력하세요.","size = 4\nprint(n // size)",[["n = 5","2"],["n = 0","0"],["n = 8","2"]],"나머지가 있는 줄도 한 줄이에요.","size=4\nprint((n+size-1)//size)","0명과 정확히 4명인 경우까지 확인했어."],
	["중복 신청","다솜이 신청 목록을 집합으로 바꿨어요. 중복 신청 횟수를 출력하세요.","unique = set(ids)\nprint(len(unique))",[["ids = [1,2,2,2]","2"],["ids = []","0"],["ids = [4,5]","0"]],"전체 건수에서 고유 인원수를 빼세요.","unique=set(ids)\nprint(len(ids)-len(unique))","세 번 신청한 사람은 중복 두 건으로 처리했어."],
	["측정 기록","교수님이 합계를 구했어요. 정수 평균을 내림해 출력하세요. 빈 목록은 0입니다.","total = sum(values)\nprint(total)",[["values = [5,8]","6"],["values = []","0"],["values = [9]","9"]],"빈 목록을 먼저 검사한 뒤 //를 사용하세요.","total=sum(values)\nprint(total//len(values) if values else 0)","표본이 없을 때 나눗셈을 피한 점이 좋네요."],
	["나무 돌보기","진우가 수분 기준을 정했어요. moisture에서 기준 미만인 나무의 수를 출력하세요.","limit = 30\ncount = 0\nfor value in moisture:\n    pass\nprint(count)",[["moisture = [12,30,29]","2"],["moisture = []","0"],["moisture = [30,31]","0"]],"기준과 같은 30은 세지 않아요.","limit=30\nprint(len([x for x in moisture if x<limit]))","이제 30인 나무에는 물을 더 주지 않아도 되겠어요."],
	["배송 대조","하린이 (주문, 배송) 수량을 묶었어요. 부족분만 합산해 출력하세요. 초과분은 제외해요.","missing = 0\nfor ordered, sent in rows:\n    pass\nprint(missing)",[["rows = [(5,3),(1,4)]","2"],["rows = []","0"],["rows = [(4,2),(3,2)]","3"]],"부족분은 max(0, ordered - sent)예요.","print(sum([max(0,a-b) for a,b in rows]))","초과 배송이 다른 주문의 부족분을 가리지 않네요."],
	["서점 검색","도현이 검색어를 소문자로 바꿨어요. 대소문자 구분 없이 검색어가 포함된 제목 수를 출력하세요.","key = query.lower()\nprint(len(titles))",[["titles, query = ['Code','Life'], 'CO'","1"],["titles, query = [], 'a'","0"],["titles, query = ['Ab','a'], 'A'","2"]],"각 제목도 lower()로 바꾸고 in으로 찾아요.","key=query.lower()\nprint(len([x for x in titles if key in x.lower()]))","이제 대문자와 소문자를 섞어서 검색해도 돼요."]]
const LANES=[-1.61,1.61,-.12,-6.3,-7.6,6.9]
const CENTERS=[[-3.,1.,6.],[6.,-2.,2.],[-3.35,5.,-.5],[-19.,-15.,-23.,-11.],[9.,19.,24.,13.],[18.,10.,23.,15.]]
var actors=[]
var selected=-1
var time=0.

static func fresh():
	var drafts=[]
	for row in TASKS: drafts.append(row[2])
	return {"drafts":drafts,"bond":[0,0,0,0,0,0]}

static func parse(source,host):
	if not source is Dictionary or not source.get("drafts") is Array or not source.get("bond") is Array: return {}
	if source.drafts.size()!=6 or source.bond.size()!=6: return {}
	var data=fresh()
	for i in 6:
		if not host.index_ok(source.bond[i],3) or not source.drafts[i] is String or source.drafts[i].length()>4096: return {}
		data.bond[i]=int(source.bond[i])
		data.drafts[i]=source.drafts[i]
	return data

static func dress(g,a,i):
	var mesh=a.get_child(0)
	for j in 2:
		var mat=mesh.mesh.surface_get_material(j).duplicate()
		mesh.set_surface_override_material(j,mat)
		if j==0: a.paint=mat
	a.uniform(i%3)
	a.scale=Vector3.ONE*[.94,.97,1.08,1.02,.99,1.04][i]
	var mount=BoneAttachment3D.new()
	a.add_child(mount)
	mount.bone_name="head"
	var color=PEOPLE[i][3]
	if i in [0,2]:
		for side in [-1,1]:
			g.part(mount,Vector3(side*.052,-.025,-.129),Vector3(.086,.055,.014),color,"box")
		g.part(mount,Vector3(0,-.025,-.13),Vector3(.039,.011,.012),color)
	elif i in [1,5]:
		for side in [-1,1]:
			g.part(mount,Vector3(side*.13,.036,.018),Vector3(.056,.134,.119),color,"ball")
	else:
		g.part(mount,Vector3(0,.126,.006),Vector3(.32,.127,.33),color,"ball")
		g.part(mount,Vector3(0,.088,-.105),Vector3(.34,.017,.31),color,"pole")
	var tag=Label3D.new()
	a.add_child(tag)
	tag.font=g.font
	tag.font_size=41
	tag.pixel_size=.005
	tag.position.y=2.04
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.text=PEOPLE[i][0]
	tag.modulate=Color("fff0c4")
	tag.visibility_range_end=14.
	a.set_meta("badge",tag)

func setup(g):
	for i in 3:
		var a=preload("res://scripts/student_rig.gd").new()
		g.add_child(a)
		a.bind_student(null,"professor" if i==2 else "yuna",g.npc_meshes)
		dress(g,a,i)
		a.lighting(g.sun)
		a.position=Vector3(LANES[i],0,CENTERS[i][g.period])
		actors.append(a)
	g.npc_timeout.start()

func advance(g,dt):
	time+=dt
	for i in actors.size():
		var a=actors[i]
		if a.get_meta("slot",-1)!=g.period:
			a.lighting(g.sun)
			a.set_meta("slot",g.period)
		patrol(a,i,g.period,time,dt,g.hero.position,g.preferences.values.economy)

static func patrol(a,i,slot,clock,dt,hero,eco):
	var city=i>=3
	var span=2.65 if city else 1.28
	var dest=CENTERS[i][slot]+span*sin(clock*.65+i*2.1)
	if i==2: dest=maxf(-3.8,dest)
	var goal=Vector3(dest,0,LANES[i]) if city else Vector3(LANES[i],0,dest)
	var gap=hero.distance_to(a.position)
	var near=gap<1.65
	var old=a.position
	if not near: a.position=a.position.move_toward(goal,dt*1.65)
	var tag=a.get_meta("badge")
	var caption=PEOPLE[i][0]+("  ·  "+PEOPLE[i][5+slot] if gap<5. else "")
	if tag.text!=caption: tag.text=caption
	if gap>(12 if eco else 22): return
	var aim=hero-old if near else goal-old
	if aim.length_squared()>.0001: a.rotation.y=lerp_angle(a.rotation.y,atan2(-aim.x,-aim.z),minf(1.,dt*7.))
	if near: a.chat(clock+i)
	else: a.walk(dt,minf(1.,old.distance_to(a.position)/maxf(.001,dt)),false,clock+i)

static func nearest(list,p):
	var best=-1
	var gap=1.75
	for i in mini(3,list.size()):
		var d=p.distance_to(list[i].position)
		if d<gap:
			best=i
			gap=d
	return best

func meet(t,i):
	selected=i
	if t.data.contacts.bond[i]==0:
		t.data.contacts.bond[i]=1
		t.commit()
	t.open(18)

func render(t,page):
	var g=t.host
	var bond=t.data.contacts.bond
	if page==17:
		t.header("사람들   /   "+("졸업 후" if 2 in t.data.done else "재학 중"),"가까이에서 F로 인사하세요. 한 번 만난 사람과는 여기서 다시 협업할 수 있어요.")
		for i in 6:
			var y=127+72*i
			var p=PEOPLE[i]
			t.text_at(p[0]+"   ·   "+p[1],34,y,330,18,"94e4cd")
			t.text_at(("광장" if i<3 else "도심 공원" if i==3 else "업무 지구" if i==4 else "상점 거리")+"   /   "+p[2],34,y+28,337,15)
			t.text_at(relation(i,bond[i])+"   %d / 3" % bond[i],399,y+10,265,17,"ffce86")
			g.button(t.content,"연락하기" if bond[i]>0 else "첫 만남 전",689,y+4,212,meet.bind(t,i)).disabled=bond[i]==0
		t.text_at("한솔 교수  %d / 3      유나  %d / 3     ·     강의실과 실습실에서 만날 수 있어요." % [g.festival.data.bond[0],g.festival.data.bond[1]],34,573,860,16)
		return
	var i=selected
	var p=PEOPLE[i]
	var task=TASKS[i]
	t.header(p[0]+"    /    "+p[1],p[2]+" 성격    ·    "+relation(i,bond[i])+"    ·    친밀도 %d / 3" % bond[i])
	t.paragraph(p[4] if bond[i]==1 else task[6],36,151,857,95,21).modulate=Color("9fe2d2")
	t.text_at("공동 과제    /    "+task[0],36,257,812,22,"ffdc88")
	t.paragraph(task[1],36,314,837,110,18)
	t.text_at(["","동료의 초안을 완성하면 친밀도가 올라요.","검토 의견을 확인해 관계를 이어가세요.","졸업 후에도 연락과 복습이 가능해요."][bond[i]],36,435,845,16)
	g.button(t.content,"연락처",36,526,193,t.switch_tab.bind(17))
	if bond[i]==2: g.button(t.content,"검토 의견 확인",249,526,258,acknowledge.bind(t,i))
	g.button(t.content,"함께 코딩" if bond[i]==1 else "코드 복습",534,526,365,start.bind(t,i))

func relation(i,n):
	if n<2: return ["초면","아는 사이"][n]
	if i==2: return "멘토" if n==3 else "지도 교수"
	return ("친구" if i<2 else "동료") if n==3 else "협업 파트너"

func acknowledge(t,i):
	if t.data.contacts.bond[i]!=2: return
	t.data.contacts.bond[i]=3
	t.commit()
	t.switch_tab(18)

func start(t,i):
	if t.data.contacts.bond[i]<1: return
	selected=i
	t.pending=31+i
	t.switch_tab(5)

func finish(t,i):
	var bonds=t.data.contacts.bond
	var first=bonds[i]==1
	if first: bonds[i]=2
	t.commit()
	t.feedback.text=("친밀도 +1   ·   " if first else "복습 완료   ·   ")+PEOPLE[i][0]+"   “"+TASKS[i][6]+"”"
