extends CanvasLayer

const Career=preload("res://scripts/career.gd")
const Studio=preload("res://scripts/studio.gd")
enum Section { MAIN, SCHOOL, CAREER, FREELANCE, BUSINESS, LIFE }
const TABS=["메인 퀘스트","학교","커리어","프리랜서","창업","생활"]
const COLORS=["1a474c","25405e","37375c","214950","4c3949","394865"]
const STEPS=["대학 수업","졸업 작품","첫 직장","실무 경험","회사 설립","제품 출시"]
var g
var shade
var tracker
var room_tracker
var opened=""
var selected_tab=0
var elapsed=0.

# Rebuild the recommendation from the save, including non-linear and older saves.
func task(step,title,detail,button,page,unit=-1,exam=false):
	return {"step":step,"title":title,"detail":detail,"button":button,"page":page,"unit":unit,"exam":exam}

func resolve(done,data,money):
	if 2 not in data.done:
		var record=g.academics.summary(done)
		if record.credits>=15:
			return task(1,"졸업 프로젝트 제출","15학점을 모았어요. 장학생을 선발하는 함수를 작성하고 빈 명단까지 처리하면 졸업해요.","졸업 프로젝트 열기",4)
		for unit in 25:
			var term=int(unit/5.)
			if record.terms[term][1]!="진행 중": continue
			var start=g.first_of(unit)
			var name=g.academics.term_name(term)
			for j in 6:
				if done.has(start+j): continue
				var tip="코드를 작성하고 F5로 실행한 뒤 Ctrl + Enter로 제출하세요." if unit==0 else "실습 6개를 마치면 이 단원의 시험이 열려요."
				return task(0,"%s  ·  %s  %d/6" % [name,g.levels[unit],j+1],"%d일차  ·  %s\n%s\n이번 학기 목표는 중간·기말 통과와 60점 이상이에요." % [unit+1,g.levels[unit],tip],"실습 시작",-1,unit)
			if not done.has(g.exam_of(unit)):
				var exam=g.exam_name(unit)
				return task(0,name+"  ·  "+exam,g.levels[unit]+" 실습을 모두 마쳤어요. 힌트 없이 한 문제를 풀어 보세요.\n이번 학기 점수  %d / 100     ·     누적 학점  %d / 15" % [record.terms[term][0],record.credits],"시험 보기",-1,unit,true)
	var s=data.studio
	if s.title!="":
		var products=Studio.report(s).products
		if products>=6: return task(6,"메인 퀘스트 완료","여섯 제품을 모두 출시했어요. 시장 점유율과 회사의 결말을 확인하세요. 이후에도 외주와 팀 운영을 계속할 수 있어요.","시장과 엔딩 보기",16)
		return task(5,"제품 출시  ·  %d/6" % (products+1),s.title+"의 다음 제품을 개발하세요.\n"+Studio.TASKS[products][0],"제품 개발 열기",13)
	var c=data.career
	if c.job==0:
		if c.offers:
			return task(2,"입사 제안 수락",Career.FIRMS[c.offers[0]][0]+"에서 제안이 왔어요. 채용 공고에서 원하는 회사를 골라 입사하세요.","입사 제안 보기",7)
		for i in c.passed:
			if i<3: return task(2,"기술 면접",Career.FIRMS[i][0]+" 코딩 시험을 통과했어요. 기술 면접을 선택해 두 질문에 답하세요.","면접 보러 가기",7)
		if Career.lock(c,0)!="":
			return task(2,"첫 이력서 만들기","한 줄 자기소개를 저장하고 졸업 프로젝트를 대표작으로 선택하세요. 대표작 1개면 모아랩에 지원할 수 있어요.","이력서 작성",6)
		return task(2,"개발자 채용 시험","채용 공고에서 지원 가능한 기업의 코딩 시험을 선택하세요. 시험 다음은 기술 면접이에요.","채용 공고 보기",7)
	var freelance=c.job==4
	var page=9 if freelance else 8
	for j in 3:
		var id=c.job*3+j
		if id not in c.passed:
			return task(3,("프리랜서 계약" if freelance else "회사 업무")+"  ·  %d/3" % (j+1),Career.TASKS[id][0]+"\n코드를 제출해 보상을 받고 창업 자금을 마련하세요.","계약 열기" if freelance else "업무 시작",page)
	if money<Studio.CAPITAL:
		return task(4,"창업 자금 마련","회사 설립까지 %d원이 더 필요해요. 아직 완료하지 않은 의뢰를 골라 보상을 받으세요." % (Studio.CAPITAL-money),"의뢰 게시판",0)
	return task(4,"내 회사 설립","설립비 50,000원이 준비됐어요. 회사 이름을 정하고 첫 제품을 만들어 보세요. 기존 경력은 유지돼요.","창업 준비",13)

func current():
	return resolve(g.completed,g.town.data,g.town.cash())

func setup(host):
	g=host
	layer=14
	shade=g.ui(self,ColorRect.new(),0,0,1280,720)
	shade.color=Color("061927bb")
	hide()
	tracker=g.button(g.panel(g.hud,354,80,495,52),"",2,2,491,show_task)
	g.skin.decorate(tracker,"selected")
	g.button(g.hud,"길잡이  J",354,23,156,show_task)
	refresh()

func refresh():
	var caption="추천    ·    "+current().title+"     ›"
	if tracker.text!=caption: tracker.text=caption
	if is_instance_valid(room_tracker): room_tracker.text=caption

func _process(dt):
	elapsed+=dt
	if elapsed<.45: return
	elapsed=0.
	if not visible and (g.hud.visible or is_instance_valid(room_tracker)): refresh()

func attach_home(parent):
	room_tracker=g.button(parent,"",358,26,465,show_task)
	g.skin.decorate(room_tracker,"selected")
	refresh()

func close():
	hide()
	opened=""
	for child in shade.get_children():
		shade.remove_child(child)
		child.queue_free()

func show_task():
	browse(0,0)

func begin_task():
	if g.job.is_started(): return
	var q=current()
	close()
	if q.unit>=0:
		if g.life.room:
			if g.life.popup.visible: g.life.dismiss()
			g.life.study()
		g.enroll(q.unit,q.exam)
	else:
		if g.lesson.visible: g.toggle()
		g.town.open(q.page)

func choose(action):
	close()
	if g.lesson.visible and action!=begin_task: g.toggle()
	action.call()

func visit(place):
	if g.life.room and g.life.room.zone==place: return
	g.travel(g.life.open.bind(place))

func campus_action(action):
	if g.life.room: g.life.leave()
	action.call()

func rows_for(tab):
	var t=g.town
	var d=t.data
	var c=d.career
	var report=g.academics.summary(g.completed)
	var company=Studio.report(d.studio)
	var credits="%d / 15 학점" % report.credits
	var career="재학 중" if 2 not in d.done else ("취업 준비" if c.job==0 else Career.team(c))
	if tab==Section.MAIN:
		var q=current()
		var benefit=["실습 12 XP  ·  평가 48 XP  ·  첫 통과 800원","졸업 기념패  ·  100,000원  ·  채용과 창업 개방","채용 시험 → 기술 면접 → 입사","첫 완료 시 월급 또는 계약금 지급","설립비 50,000원  ·  제품 개발과 외주 개방","제품 매출  ·  6개 출시 후 결말 확인","회사 운영과 자유 학습을 계속할 수 있어요."][q.step]
		var result=[["지금 할 일","추천",q.detail,benefit,q.button,begin_task,q.title]]
		var actions=[campus_action.bind(g.show_roster),t.open.bind(4),browse.bind(Section.CAREER,0),browse.bind(Section.FREELANCE if c.job==4 else Section.CAREER,0 if c.job==4 else 2),browse.bind(Section.BUSINESS,0),browse.bind(Section.BUSINESS,1)]
		var notes=["5학기 동안 Python을 배워요. 실습 6개 뒤에 단원 시험을 볼 수 있어요. 각 학기 중간·기말을 통과하고 60점 이상을 받으면 3학점을 얻어요.","15학점을 모은 다음 졸업식에서 장학생 선발 프로젝트를 제출하세요.","졸업 작품을 대표작으로 등록하고 한 줄 소개를 작성하세요. 채용 공고에서 시험과 면접을 거쳐 입사할 수 있어요.","입사 후 업무를 순서대로 해결해 월급을 받으세요. 프리랜서 계약으로도 경력을 쌓을 수 있어요.","졸업과 설립비 50,000원이 필요해요. 취업을 거치지 않고 바로 창업해도 돼요.","제품을 차례로 개발하세요. 외주와 팀 운영은 원하는 때에 병행할 수 있어요."]
		var states=[credits,"완료" if 2 in d.done else "프로젝트",career,"계약" if c.job==4 else "업무와 급여","설립 완료" if d.studio.title!="" else "설립 준비","%d / 6" % company.products]
		for i in 6:
			result.append([STEPS[i],states[i],notes[i],["5학기  ·  총 15학점","졸업 기념패와 100,000원","기업별 채용 기회","월급과 성과급 또는 계약금","나만의 회사와 사무실","제품 매출과 시장 점유율"][i],["시간표 열기","졸업식 열기","취업 준비","계약 보기" if c.job==4 else "업무와 급여","창업 준비","제품 개발"][i],actions[i],STEPS[i]])
		return result
	if tab==Section.SCHOOL:
		return [
			["시간표와 성적",credits,"학기를 선택해 실습과 시험을 다시 열 수 있어요.","학점과 성적, 복습할 문법 확인","시간표 열기",campus_action.bind(g.show_roster)],
			["실습","%d / 175" % g.completed.size(),"마지막으로 열어 둔 문제와 작성하던 코드를 이어가세요.","Tab  ·  실습 열기     F4  ·  자유 실습", "실습 이어가기",g.life.study if g.life.room else g.toggle],
			["학생증","외형","이름과 머리, 장식, 셔츠를 바꿔 보세요.","학생 프로필과 외형 저장","학생증 열기",g.life.open.bind("profile")],
			["축제","학교 행사","축제 운영실에서 준비 상황을 확인하세요.","축제 과제와 전광판","축제 운영실",g.festival.open],
			["졸업식",credits,"15학점을 모아 졸업 프로젝트에 도전하세요.","졸업 후 취업과 창업 가능","졸업식 열기",t.open.bind(4)]]
	if tab==Section.LIFE:
		return [
			["의뢰 게시판","%d / 7" % d.done.size(),"알바와 동아리에서 Python을 쓰고 돈을 모으세요.","의뢰별 최초 완료 보상","의뢰 보기",t.open],
			["대학가 상점","쇼핑","소지금으로 생활 용품과 옷을 구입하세요.","가구와 외형 아이템","상점 열기",t.open.bind(1)],
			["자취방","H","침대에서 쉬거나 컴퓨터에서 코딩을 시작하세요.","내 방으로 이동","자취방 가기",visit.bind("home")],
			["내 방과 옷장","꾸미기","구매한 가구를 배치하고 옷을 갈아입을 수 있어요.","보유 아이템과 방 꾸미기","옷장 열기",t.open.bind(2)],
			["사람들","교류","만났던 사람에게 연락하고 함께 코딩하세요.","친밀도와 협업 과제","사람들 보기",t.open.bind(17)],
			["도심","M","가게와 주택, 회사, 호수 공원을 둘러보세요.","도심에서 M을 누르면 빠른 이동 가능","도심 가기",visit.bind("city")],
			["수집 도감","기록","의뢰를 통해 얻은 기념품을 확인하세요.","발견한 특별 아이템","도감 열기",t.open.bind(3)]]
	if tab==Section.CAREER:
		var employed=c.job in [1,2,3]
		var work_page=8 if employed else 7
		return [
			["이력서","대표작 %d / 3" % c.portfolio.size(),"자기소개를 적고 해결한 의뢰 중 대표작을 고르세요.","대표작 1개부터 모아랩 지원 가능","이력서 열기",t.open.bind(6)],
			["채용과 면접","제안 %d개" % c.offers.size(),"졸업 후 지원할 기업을 선택하세요. 코딩 시험과 기술 면접을 통과하면 입사 제안을 받을 수 있어요.","기업별 채용 조건과 월급 확인","채용 공고 보기",t.open.bind(7)],
			["직장 생활",Career.team(c) if employed else "입사 전","사무실에 출근하고 업무를 수행하세요. 새 업무 한 건을 완료하면 한 달이 정산돼요.","월급과 성과급","업무와 급여" if employed else "채용 공고 보기",t.open.bind(work_page)],
			["승진과 급여",Career.rank_title(c) if employed else "입사 전","같은 회사에서 업무를 완료하면 신입부터 주니어, 선임, 팀장까지 성장해요.","이직 후에도 이전 회사의 업무 기록은 유지돼요.","급여 내역" if employed else "채용 공고 보기",t.open.bind(work_page)]]
	if tab==Section.FREELANCE:
		var active=c.job==4
		var income=0
		var paid=0
		var rows=[["독립 계약","활동 중" if active else "전환 안내","졸업하면 취업 없이도 프리랜서가 될 수 있어요. 직장에서 전환하면 현재 고용 계약은 끝나고 이전 경력과 수입은 유지돼요.","사진관 → 서점 → 공방 순서로 납품하세요.","계약 관리" if active else "전환 조건 보기",t.open.bind(9)]]
		for i in range(12,15):
			var fee=Career.salary(c,i)
			var delivered=i in c.passed
			if delivered:
				paid+=1
				income+=fee
			var available=active and Career.lock(c,i)==""
			var status="납품 완료" if delivered else ("진행 가능" if available else ("이전 계약 필요" if active else "전환 필요"))
			rows.append([["사진관","서점","공방"][i-12],status,Career.TASKS[i][1],"첫 납품 계약금   %d원" % fee,("다시 열기" if delivered else "계약 시작") if available else "계약 안내",open_contract.bind(i)])
		rows.append(["납품과 수입","%d / 3" % paid,"지금까지 납품한 계약의 수입을 합산했어요. 완료한 과제를 다시 풀어도 계약금은 한 번만 지급돼요.","누적 계약금   %d원" % income,"계약 내역",t.open.bind(9)])
		return rows
	var founded=d.studio.title!=""
	var action="설립 조건 보기" if not founded else "회사 열기"
	return [
		["회사 설립","운영 중" if founded else "준비","졸업 후 50,000원으로 회사를 설립하세요. 직장이나 프리랜서 활동과 병행할 수 있어요.","기업 가치   %d원" % company.value if founded else "취업 경력 없이도 설립 가능",action,t.open.bind(13)],
		["제품 개발","%d / 6" % company.products,"제품을 순서대로 개발하고 출시하세요.","제품 매출과 기업 가치","제품 개발" if founded else action,t.open.bind(13)],
		["외주 계약","%d / 3" % company.contracts,"회사가 수주하는 외주 과제예요. 개인 프리랜서 계약과 별도로 진행돼요.","납품 수입과 기업 성장","외주 계약" if founded else action,t.open.bind(14 if founded else 13)],
		["사옥과 직원",Studio.OFFICE[company.office] if founded else "설립 전","사무실을 확장하고 직원을 채용하거나 교육하세요.","사옥 확장과 팀 운영","사무실과 팀" if founded else action,t.open.bind(15 if founded else 13)],
		["시장과 엔딩","점유율 %d%%" % company.market if founded else "설립 전","기업 가치와 경쟁 현황을 살펴보고 제품 6개를 출시한 뒤 엔딩을 확인하세요.","시장 점유율과 결말","시장 보기" if founded else action,t.open.bind(16 if founded else 13)]]

func open_contract(i):
	var t=g.town
	t.open(9)
	if t.visible and t.data.career.job==4 and Career.lock(t.data.career,i)=="": t.career_ui.start(t,i)

func browse(tab,index):
	close()
	opened="guide"
	selected_tab=tab
	var card=g.panel(shade,76,54,1128,612)
	g.words(card,"코드 라이프   /   길잡이",32,16,480,22).modulate=Color("ffda8a")
	g.button(card,"닫기    Esc",948,12,148,close)
	for i in TABS.size():
		var b=g.button(card,TABS[i],30+180*i,73,168,browse.bind(i,0))
		g.skin.decorate(b,"selected" if tab==i else "quiet")
	g.skin.rule(card,30,136,1068,1)
	var rows=rows_for(tab)
	for i in rows.size():
		var row=rows[i]
		var b=g.button(card,row[0],30,157+i*59,300,browse.bind(tab,i))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.text="   "+row[0]
		g.skin.decorate(b,"selected" if index==i else "quiet")
		var state=g.words(b,row[1],154,7,133,14)
		state.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		state.modulate=Color("ffda8a" if index==i else "97c5cf")
	var item=rows[index]
	var scene=g.ui(card,Control.new(),354,156,742,128)
	scene.mouse_filter=Control.MOUSE_FILTER_IGNORE
	scene.draw.connect(draw_scene.bind(scene,tab,index))
	g.words(card,"추천 경로   /   자유롭게 선택할 수 있어요" if tab==Section.MAIN else TABS[tab]+"   /   자유 활동",378,174,586,16).modulate=Color("8dedcd")
	g.words(card,item[6] if item.size()>6 else item[0],378,223,680,25).modulate=Color("fff1c8")
	var body=g.words(card,item[2],370,302,704,19)
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.size.y=111
	g.skin.rule(card,356,425,734,1)
	g.words(card,"보상과 안내",370,439,700,16).modulate=Color("ffda8a")
	g.words(card,item[3],370,474,715,18)
	g.words(card,"소지금   %d원" % g.town.cash(),370,536,362,17).modulate=Color("91e2c8")
	g.skin.decorate(g.button(card,item[4]+"    →",787,528,302,choose.bind(item[5])),"primary")
	show()

func draw_scene(view,tab,index):
	view.draw_rect(Rect2(0,0,742,128),Color(COLORS[tab]))
	view.draw_circle(Vector2(659,48),29,Color("f2c277"))
	for j in 11:
		var x=442+j*27
		var h=23+absi((j*37+index*13)%54)
		view.draw_rect(Rect2(x,128-h,26,h),Color("162c43"))
		for k in range(1,int(h/12.)):
			view.draw_rect(Rect2(x+6,129-k*12,5,5),Color("ecb96a" if (j+k)%3 else "39677b"))
			view.draw_rect(Rect2(x+15,129-k*12,5,5),Color("58828e"))
	view.draw_line(Vector2(0,127),Vector2(742,127),Color("dab578"),2.)

func verify():
	var data=g.town.model.fresh()
	var done={}
	for u in 25:
		for j in 6:
			var q=resolve(done,data,0)
			if q.unit!=u or q.exam: return false
			done[g.first_of(u)+j]=true
		if not resolve(done,data,0).exam: return false
		done[g.exam_of(u)]=true
	if resolve(done,data,0).page!=4: return false
	data.done.append(2)
	var c=data.career
	if resolve(done,data,0).page!=6: return false
	c.intro="Python"
	c.portfolio=[2]
	if resolve(done,data,0).page!=7: return false
	c.passed=[0]
	if resolve(done,data,0).title!="기술 면접": return false
	c.offers=[0]
	if resolve(done,data,0).title!="입사 제안 수락": return false
	c.job=1
	if resolve(done,data,0).page!=8: return false
	c.passed=[0,3,4,5]
	if resolve(done,data,0).page!=0 or resolve(done,data,50000).page!=13: return false
	data.studio.title="테스트"
	data.studio.events=[0,1,2,3,4,5]
	if resolve(done,data,0).page!=16: return false
	for tab in TABS.size():
		var entries=rows_for(tab)
		if entries.size()!=[7,5,4,5,5,7][tab]: return false
		for i in entries.size():
			if not entries[i][5].is_valid(): return false
			browse(tab,i)
			if selected_tab!=tab: return false
	print("GUIDE TABS ",TABS.size())
	show_task()
	close()
	return not visible and shade.get_child_count()==0
