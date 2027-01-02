extends Node3D

const C=preload("res://scripts/career.gd")
const NAMES=["별밤 편의점","노을 카페","파도 전자","라임 피팅룸","나무 가구"]
const COLORS=["22796a","ad553c","316598","95517b","987040"]
const ORDERS=[
	[["price, count = 900, 5","4500"],["price, count = 2100, 4","8400"]],
	[["orders = [(4500,3),(5000,2)]","23500"],["orders = [(3200,2),(4000,1)]","10400"]],
	[["stock = {'SSD':2,'RAM':8}","['SSD']"],["stock = {'USB':1,'팬':0}","['USB', '팬']"]]]
const ROLES=["앱 개발","물류 운영","데이터 전략"]
var r
var g
var t
var id
var kind
var title
var cast=[]
var screen
var cashier
var preview=-1
var previews=[]
var order=0
var task=-1
var reference=""
var worker=Thread.new()
var panel
var caption
var options=[]
var turn=0
var rank=""
var seat
var notice
var elapsed=0.
var previous
var was_open=false

func build(room):
	r=room
	g=r.game
	t=g.town
	r.add_child(self)
	kind=r.zone.left(-1)
	id=int(r.zone.right(1))
	if r.zone=="office":
		kind="office"
		id=t.data.career.job-1
	previous=t.cash()
	if kind=="shop":
		title=NAMES[id]
		shop()
	else:
		title=C.FIRMS[id][0]+" · "+{"foyer":"로비","interview":"면접실","meet":"회의실","office":"업무실"}[kind]
		corporate()

func person(name_tag,x,z,senior,style):
	var a=preload("res://scripts/student_rig.gd").new()
	add_child(a)
	a.bind_student(g.rig,"professor" if senior else "yuna",g.npc_meshes)
	a.uniform(style)
	a.position=Vector3(x,0,z)
	a.rotation.y=PI
	a.lighting(g.sun)
	var tag=r.label(name_tag,x,2.13,z,.0044)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	cast.append(a)
	r.solid(x,z,.46,.46)
	return a

func counter(x,z,width,color):
	r.piece(x,.48,z,width,.96,.87,color)
	r.piece(x,.99,z,width+.1,.09,.98,"f8dcad")
	for j in 12:
		r.piece(x+width*((j+.5)/12.-.5),.37,z+.444,width*.066,.63,.032,"ac704f")
	r.piece(x,.75,z+.44,width,.055,.04,"ffcc7e")
	r.solid(x,z,width,.94)

func shop():
	var color=COLORS[id]
	r.portal(4.43,"street","대학가로")
	r.piece(0,3.04,-3.74,5.78,1.29,.12,color)
	r.label(title,0,3.13,-3.62,.008)
	r.piece(0,.015,2.34,3.4,.03,1.83,color)
	counter(0,-1.35,4.15,color)
	for j in 4:
		var x=-1.85+j*.28
		r.piece(x,1.16,-1.38,.21,.25,.21,COLORS[(id+j)%5],"pole")
		r.piece(x,1.3,-1.38,.23,.045,.23,"fff1d6","pole")
		r.piece(x,1.16,-1.27,.135,.1,.015,"ffdc91")
	cashier=person(["점장 하나","바리스타 봄","기사 준","디자이너 란","목수 현"][id],-.86,-2.59,true,id%3)
	person("손님",3.52,.15,false,(id+1)%3)
	r.item("customer","손님과 이야기",3.52,1.1)
	r.item("counter","출근 · 과제 열기" if id<3 else "상품 보기",-1.14,-.4)
	r.item("receipt","새 주문 처리" if id<3 else "미리보기 전환",1.08,-.4)
	r.piece(1.08,1.35,-1.28,.12,.66,.18,"213946")
	r.piece(1.08,1.61,-1.28,1.84,.84,.12,"172f43")
	screen=r.label("주문 대기" if id<3 else "미리보기",1.08,1.59,-1.19,.0034)
	screen.modulate=Color("8ff1cf")
	if id==0:
		for x in [-4.76,3.08]:
			for y in [.38,.96,1.54]:
				r.piece(x,y,-2.23,1.86,.12,.78,"fff4ce")
				for j in 5:
					var tone=["c84f3e","ffc04a","57ab91","5a82ba","e7815a"][j]
					r.piece(x-.7+j*.35,y+.27,-2.23,.26,.42,.33,tone,"pole" if y<1 else "box")
					r.piece(x-.7+j*.35,y+.27,-2.06,.22,.1,.02,"fff2d3")
			for s in [-1,1]: r.piece(x+s*.91,1,-2.23,.08,2,.77,color)
			r.solid(x,-2.23,1.9,.78)
	elif id==1:
		r.casement(-4.33)
		for x in [-4.4,-2.8]:
			r.piece(x,.41,1.34,.14,.82,.14,"324453","pole")
			r.piece(x,.84,1.34,1.27,.1,1.27,"b77a4e","pole")
			r.solid(x,1.34,1.27,1.27)
			for z in [.48,2.2]:
				r.piece(x,.28,z,.52,.56,.52,color,"pole")
				r.solid(x,z,.52,.52)
			r.piece(x,1,1.34,.28,.24,.28,"fff0d4","pole")
			r.piece(x,1.13,1.34,.25,.01,.25,"603326","pole")
		r.piece(-1.52,1.35,-1.36,.8,.62,.54,"35465c")
		for x in [-1.72,-1.36]: r.piece(x,1.49,-1.07,.12,.12,.05,"eab15a","ball")
	elif id==2:
		for z in [-2.4,.2,2.2]:
			counter(-4.24,z,2.3,"283d56")
			r.piece(-4.24,1.26,z,.15,.5,.21,"23384a")
			r.piece(-4.24,1.68,z,1.81,1,.14,"25334a")
			r.piece(-4.24,1.68,z+.08,1.69,.88,.03,"61bcca")
			for j in 4: r.piece(-4.55,1.92-j*.15,z+.1,.77-.13*j,.04,.02,"edfcff")
	else:
		if id==3:
			r.casement(-4.3)
			r.piece(-4.2,2.06,.2,2.54,.09,.12,"d8ad62")
			for s in [-1,1]: r.piece(-4.2+s*1.2,1,.2,.095,2,.12,color)
			for j in 4:
				var x=-5.07+j*.57
				var tint=["d18748","4e9191","df7192","5585b7"][j]
				r.piece(x,1.47,.2,.44,.91,.33,tint)
				r.piece(x,1.78,.2,.55,.35,.4,tint)
			r.solid(-4.2,.2,2.6,.56)
		else:
			r.bookcase(-4.32)
			for i in 4:
				var group=Node3D.new()
				add_child(group)
				previews.append(group)
				group.hide()
				group.position=Vector3(-3.82,0,1.1)
				if i==0: g.part(group,Vector3(0,.04,0),Vector3(2.76,.06,2.22),"278b84")
				elif i==1:
					g.part(group,Vector3(0,1.28,0),Vector3(1.45,1.45,.17),"a56834")
					g.part(group,Vector3(0,1.28,.1),Vector3(1.23,1.23,.06),"224862")
					g.part(group,Vector3(0,1.28,.16),Vector3(.5,.5,.05),"ffd788").rotation.z=PI/4
				else:
					g.part(group,Vector3(0,.72,0),Vector3(1.3,.12,1.14),"bf8051")
					for x in [-.52,.52]: g.part(group,Vector3(x,.34,0),Vector3(.14,.68,1.04),"704332")
					if i==2:
						g.part(group,Vector3(0,.96,0),Vector3(.4,.38,.4),"fff1d3","pole")
						g.part(group,Vector3(.21,.96,0),Vector3(.2,.22,.1),"fff1d3","ball")
			r.solid(-3.82,1.1,2.76,2.22)
		cycle()
	if id<3: r.fern(-2.84,-2.86)

func cycle():
	preview=(preview+1)%(2 if id==3 else 4)
	var goods=7+preview if id==3 else preview
	if id==3:
		g.hero.rotation.y=PI
		t.look()
		if preview==0: g.rig.uniform(3)
		else: t.hair.show()
	else:
		for j in previews.size(): previews[j].visible=j==preview
	screen.text=t.model.GOODS[goods][0]

func corporate():
	var color=COLORS[id]
	var c=t.data.career
	if kind=="office":
		r.portal(0,"meet"+str(id),"회의실")
		person("팀장",-2.24,-2.8,true,0)
		r.item("raise","보상 협상",-2.24,-1.75)
		seat=r.label("",0,2.59,1,.004)
		seat.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		refresh_seat()
		if id==0:
			r.piece(0,.015,1.9,4,.03,1.8,"368476")
			for i in 3: r.piece(-4.9+i*.7,.33,-2.42,.62,.66,.62,"d89548","ball")
		if id==1:
			for i in 3:
				r.piece(-4.82+i*.69,.47,-2.8,.66,.94,.73,"c68c4a")
				r.piece(-4.82+i*.69,.47,-2.42,.23,.23,.03,"f6e5bf")
		if id==2:
			for x in [-5.5,5.5]: r.piece(x,1.93,-2.8,.39,3.86,.39,"f3e1c2","pole")
		return
	r.piece(0,3.36,-3.75,5.51,.84,.1,color)
	r.label(title,0,3.36,-3.64,.006)
	if kind=="foyer":
		r.portal(-4.28,"interview"+str(id),"면접실")
		r.portal(4.28,"city","도심으로")
		counter(0,-1.21,4.32,color)
		person("채용 담당",0,-2.55,false,id)
		r.item("apply","지원 · 면접 안내",0,-.18)
		r.item("enter","사원증으로 출근",3.38,1.6)
		r.label("출근",3.38,1.76,1.02,.0046)
		for s in [-1,1]:
			r.piece(3.38+s*.69,.55,1.02,.21,1.1,.5,color)
			r.solid(3.38+s*.69,1.02,.21,.5)
		if id==2:
			for x in [-5.32,5.32]:
				r.piece(x,2,1.1,.64,4,.64,"fff0d5","pole")
				r.solid(x,1.1,.64,.64)
		elif id==1: r.bookcase(-4.91)
		else: r.fern(-3.45,.1)
	else:
		r.portal(4.35,"office" if kind=="meet" else "foyer"+str(id),"업무실" if kind=="meet" else "로비")
		r.casement(-4.28)
		counter(0,-.8,4.72,color)
		person("대표" if kind=="meet" else "면접관",0,-2.28,true,0)
		for x in [-1.5,1.5]:
			r.piece(x,1.05,-.8,.62,.03,.42,"fff1da")
			r.piece(x,1.29,-1,.67,.48,.04,"283c51")
		if kind=="meet":
			person(C.FIRMS[id][3],-1.68,-2.28,false,id)
			r.item("brief","프로젝트 회의",0,.26)
			r.item("review","동료 코드 리뷰",-1.86,.26)
			r.item("pair","함께 코딩",1.86,.26)
		else: r.item("apply","면접 시작",0,.26)

func refresh_seat():
	var c=t.data.career
	rank=C.rank_title(c)
	seat.position.x=3.6 if c.job*3+1 in c.passed else -3.6
	seat.text="내 자리  ·  "+rank

func hud(life):
	notice=g.words(life,"",380,32,643,19)
	notice.modulate=Color("ffdc8d")
	if kind=="shop":
		g.button(life,"상품 보기",38,148,189,goods)
		g.button(life,"출근 · 코딩" if id<3 else "미리보기 전환",38,208,189,action.bind("counter" if id<3 else "receipt"))
		if id<3: g.button(life,"새 주문 처리",38,268,189,action.bind("receipt"))
	elif kind=="office":
		g.button(life,"회의실",38,148,189,life.open.bind("meet"+str(id)))
		g.button(life,"보상 협상",38,208,189,action.bind("raise"))
	elif kind=="foyer" or kind=="interview":
		g.button(life,"지원 · 면접",38,148,189,action.bind("apply"))
		g.button(life,"이력서",38,208,189,t.open.bind(6))
	else:
		g.button(life,"회의 시작",38,148,189,action.bind("brief"))
		g.button(life,"코드 리뷰",38,208,189,action.bind("review"))
	panel=g.panel(life,164,402,952,219)
	caption=g.words(panel,"",25,13,900,18)
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.size.y=92
	for i in 3:
		var b=g.button(panel,"",24+i*303,124,294,choose.bind(i))
		b.add_theme_font_size_override("font_size",15)
		options.append(b)
	panel.hide()
	if kind=="shop" and id>=3: cycle_info()

func goods():
	if worker.is_started() or g.life.popup.visible: return
	t.open(1,id if id<4 else t.model.GOODS[preview][2])

func cycle_info():
	notice.text="미리보기  ·  "+screen.text+"   /   구매 전에는 저장되지 않아요."

func next_id():
	for j in 3:
		var i=(id+1)*3+j
		if i not in t.data.career.passed: return i
	return (id+1)*3+2

func action(key):
	if worker.is_started() or panel.visible or g.life.popup.visible or t.visible: return
	var life=g.life
	var c=t.data.career
	match key:
		"counter":
			if id>=3: goods()
			else:
				t.open()
				t.open_job(3+id)
		"receipt":
			if id>=3:
				cycle()
				cycle_info()
			elif id+3 not in t.data.done:
				life.show_message(title,"출근해서 코드를 먼저 완성하세요. 세 가지 검사를 통과하면 손님의 새 주문이 열려요.")
			else: run_order()
		"customer":
			life.show_message("손님",["가격이 달라도 수량을 곱해 주세요.","주문 전체를 한 번에 결제하고 싶어요.","재고가 3개 미만인 부품을 찾고 있어요.","옷을 입어 보고 고를 수 있나요?","협탁을 놓으면 방이 어떻게 달라질까요?"][id])
		"apply":
			if 2 not in t.data.done: life.show_message(title,"졸업 프로젝트를 마친 뒤 지원할 수 있어요.")
			elif c.job==id+1: g.travel(life.open.bind("office"))
			elif id in c.offers:
				t.open(7)
				t.career_ui.apply_to(t,id)
			elif id not in c.passed:
				var reason=C.lock(c,id)
				if reason!="": life.show_message(title,reason)
				else:
					t.open(7)
					t.career_ui.apply_to(t,id)
			elif kind=="foyer": g.travel(life.open.bind("interview"+str(id)))
			else:
				turn=0
				question("")
		"enter":
			if c.job==id+1: g.travel(life.open.bind("office"))
			else: life.show_message(title,"입사 후 사원증을 사용할 수 있어요.")
		"brief": life.show_message(ROLES[id]+" 회의",C.FIRMS[id][5]+"\n오늘의 안건  ·  "+C.TASKS[next_id()][1])
		"pair":
			t.open(8)
			t.career_ui.start(t,next_id())
			t.feedback.text=C.FIRMS[id][3]+"  ·  "+C.TASKS[next_id()][5]
		"review":
			task=next_id()
			var row=C.TASKS[task]
			if worker.start(t.model.grade.bind(g,[null,null,null,null,null,row[3],row[4]],c.drafts[task]))!=OK: notice.text="리뷰를 시작할 수 없어요."
			else: notice.text="동료가 현재 초안을 검사하고 있어요…"
		"raise":
			var base=(id+1)*3
			if c.deals[id]!=0: life.show_message("팀장","협상 완료  ·  "+["","다음 두 업무에 각각 20,000원 추가","두 번째 업무에 30,000원 추가"][c.deals[id]])
			elif base not in c.passed or base+1 in c.passed: life.show_message("팀장","첫 업무로 주니어가 된 뒤, 두 번째 업무를 제출하기 전에 협상할 수 있어요.")
			else:
				caption.text="팀장  ·  연봉 협상\n남은 두 달의 추가 보상을 선택하세요. 확정 후 변경할 수 없어요."
				for j in 3: options[j].text=["매월 +20,000원","다음 달만 +30,000원","나중에"][j]
				panel.show()

func question(msg):
	var q=C.QUESTIONS[id][turn]
	caption.text="면접관  ·  %d / 2    %s\n%s" % [turn+1,msg,q[0]]
	for j in 3: options[j].text=q[1][j]
	panel.show()

func choose(j):
	if not panel.visible: return
	var c=t.data.career
	if kind=="office":
		panel.hide()
		if j<2 and c.deals[id]==0 and c.job==id+1:
			c.deals[id]=j+1
			t.commit()
			notice.text="협상 완료  ·  "+options[j].text
		return
	var q=C.QUESTIONS[id][turn]
	if j!=q[2]:
		question(q[3])
		return
	if turn==0:
		turn=1
		question("좋아요!")
	else:
		panel.hide()
		if id not in c.offers: c.offers.append(id)
		t.commit()
		t.open(7)
		t.career_ui.contract(t,id+1)

func run_order():
	var sample=ORDERS[id][order]
	task=-1
	reference=sample[1]
	if worker.start(g.evaluate.bind(sample[0]+"\n"+t.data.drafts[3+id]))!=OK:
		notice.text="주문 처리 실패"
		return
	notice.text=sample[0]
	screen.text="처리 중…"
	order=1-order

func _process(dt):
	if not is_instance_valid(notice) or g.life.room!=r: return
	if t.visible:
		was_open=true
		return
	if was_open:
		was_open=false
		var amount=t.cash()-previous
		previous=t.cash()
		if amount>0:
			notice.text="입금  +%d원" % amount
			if kind=="shop" and id<3 and id+3 in t.data.done: screen.text="근무 완료"
			notice.scale=Vector2.ONE*1.18
		if kind=="office" and rank!=C.rank_title(t.data.career):
			refresh_seat()
			notice.text+="   ·   "+rank+" 승진!"
			g.hero.position=r.position+Vector3(seat.position.x,0,1.52)
		if kind=="shop" and id==3:
			preview=posmod(preview-1,2)
			cycle()
			cycle_info()
	notice.scale=notice.scale.lerp(Vector2.ONE,minf(dt*5,1.))
	elapsed+=dt
	for a in cast:
		if panel.visible or g.life.popup.visible: a.chat(elapsed)
		else: a.walk(dt,0.,false,elapsed+a.position.x)
	if worker.is_started() and not worker.is_alive():
		var result=worker.wait_to_finish()
		if task>=0:
			g.life.show_message(C.FIRMS[id][3]+"의 리뷰",("%d / 3 일치  ·  " % result.matches)+(result.error if result.error!="" else "제출 준비 완료" if result.ok else C.TASKS[task][5]))
			notice.text=""
		else:
			var answer=str(result.get("text","")).strip_edges()
			var ok=answer==reference and not result.has("error")
			screen.text=("완료  "+answer) if ok else "재검사 필요"
			g.life.show_message("손님 주문  ·  "+title,notice.text+"\n"+("처리 결과  "+answer if ok else "현재 초안을 확인하세요.  "+str(result.get("error",answer)).left(80)+"   /   기대값 "+reference))

func _exit_tree():
	if worker.is_started(): worker.wait_to_finish()
