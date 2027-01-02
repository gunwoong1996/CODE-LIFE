extends RefCounted

const C=preload("res://scripts/career.gd")
var firm=0
var round_no=0
var message=""
var intro_box
var note
var preview_id=0

func render(t,page):
	var c=t.data.career
	var g=t.host
	var grad=2 in t.data.done
	var person=g.profile.student if not g.profile.student.is_empty() else "코드대 학생"
	t.header("커리어   /   "+C.team(c),"%s    ·    %s    ·    누적 직업 소득 %d원" % [person,C.rank_title(c) if c.job in [1,2,3] else ("졸업" if grad else "재학 중"),C.income(c)])
	for j in 4:
		var b=g.button(t.content,["이력서","채용 공고","업무와 급여","프리랜서"][j],32+j*221,126,210,t.switch_tab.bind(6+j))
		g.skin.decorate(b,"selected" if page==6+j else "quiet")
	match page:
		6:
			var report=g.academics.summary(g.completed)
			t.text_at("코드대학교  ·  컴퓨터공학과     %d / 15학점     평점 %.2f     Python %d / 175" % [report.credits,report.gpa,g.completed.size()],34,190,858,18,"8ae3c8")
			intro_box=g.ui(t.content,LineEdit.new(),34,238,685,48,17)
			intro_box.max_length=60
			intro_box.placeholder_text="한 줄 자기소개를 적어 주세요. 60자까지 저장됩니다."
			intro_box.text=c.intro
			intro_box.text_changed.connect(edit_intro.bind(t))
			g.button(t.content,"이력서 저장",739,238,168,save_intro.bind(t))
			t.text_at("대표작 %d / 3     ·     통과한 의뢰를 눌러 선택하거나 해제하세요." % c.portfolio.size(),34,301,860,17)
			for i in 7:
				var selected=i in c.portfolio
				var label=t.model.WORK[i][0] if i!=6 or i in t.data.done else "특별 의뢰"
				var b=g.button(t.content,("✓  " if selected else "")+label,34+(i%2)*442,348+int(i/2.0)*59,430,toggle.bind(t,i))
				b.disabled=i not in t.data.done or (not selected and c.portfolio.size()>=3)
				g.skin.decorate(b,"primary" if selected else "plain")
			g.button(t.content,"대표작 코드 보기",476,525,430,preview.bind(t,0)).disabled=c.portfolio.is_empty()
			note=t.text_at("졸업 후 채용 시험과 프리랜서 계약이 열립니다." if not grad else "지원하려면 자기소개와 대표작을 준비하세요. 기업마다 필요한 작품 수가 달라요.",34,591,869,16,"ffe0a2")
		7:
			for i in 3:
				var f=C.FIRMS[i]
				var y=195+i*122
				var reason=C.lock(c,i)
				var step="코딩 시험" if i not in c.passed else ("기술 면접" if i not in c.offers else "입사하기")
				if i in c.passed: reason=""
				if not grad: reason="졸업 프로젝트를 먼저 완료하세요."
				if c.job==i+1: step="재직 중"
				elif i in c.offers and c.job!=0: step="이직하기"
				t.text_at(f[0]+"    ·    "+f[1]+"    /    "+f[2],34,y,633,20,"8ae3c8")
				t.text_at("월 기본급 %d원    ·    대표작 %d개    ·    %s" % [f[4],mini(i+1,2),C.TASKS[i][0]],34,y+34,654,16)
				t.text_at(reason if reason!="" else ("입사 제안이 도착했어요." if i in c.offers else "지원 가능"),34,y+66,675,15,"ffda87")
				g.button(t.content,step,686,y+19,216,apply_to.bind(t,i)).disabled=reason!="" or c.job==i+1
				g.skin.rule(t.content,34,y+107,870,1)
			t.text_at("이직해도 완료한 업무와 직급, 입사 제안은 유지됩니다.",34,578,864,16)
		8,9:
			var freelance=page==9
			if freelance and c.job!=4:
				t.text_at("재직 중에도 독립할 수 있어요. 이전 회사로 복귀하면 경력이 이어져요.",34,208,868,18)
				g.button(t.content,"프리랜서 전환",34,270,330,contract.bind(t,4)).disabled=not grad
				t.text_at("졸업 후 이용 가능합니다." if not grad else "사진관, 서점, 공방 계약을 순서대로 진행하세요.",34,338,844,17,"ffda87")
				return
			if c.job==0:
				t.text_at("채용 공고에서 입사하거나 프리랜서로 전환하면 업무가 열려요.",34,226,864,18)
				return
			if c.job<4:
				g.button(t.content,"사무실 출근",685,191,218,office.bind(t))
				t.text_at("팀 동료  "+C.FIRMS[c.job-1][3]+"    ·    새 업무 1건 = 한 달 근무",34,199,622,18,"8ae3c8")
			else: t.text_at("독립 계약    ·    첫 납품에만 계약금을 지급합니다.",34,199,855,18,"8ae3c8")
			for j in 3:
				var i=c.job*3+j
				var y=258+j*93
				var done=i in c.passed
				var pay="계약금 %d원" % C.salary(c,i) if c.job==4 else "월급 %d원     성과급 %d원" % [C.salary(c,i),C.bonus(i)]
				t.text_at("%02d    %s" % [j+1,C.TASKS[i][0]],34,y,613,18,"91e1cb" if done else "fff0d9")
				t.text_at(pay+("    ·    지급 완료" if done else ""),34,y+34,640,16)
				g.button(t.content,"다시 열기" if done else "작업 시작",685,y+6,218,start.bind(t,i)).disabled=C.lock(c,i)!=""
			t.text_at("퇴사해도 이전 보상은 유지됩니다. 같은 업무를 다시 풀어도 추가 지급되지 않아요.",34,562,661,15)
			g.button(t.content,"계약 종료" if c.job==4 else "퇴사",715,556,185,contract.bind(t,0))
		10:
			var q=C.QUESTIONS[firm][round_no]
			t.text_at(C.FIRMS[firm][0]+"    /    기술 면접   %d / 2" % (round_no+1),34,200,850,20,"8ae3c8")
			t.paragraph(q[0],34,252,840,73,20)
			for j in 3: g.button(t.content,q[1][j],36,325+j*66,858,answer.bind(t,j))
			t.paragraph(message,36,539,850,95,17)
		11:
			var id=c.portfolio[preview_id]
			t.text_at(t.model.WORK[id][0]+"   ·   현재 저장된 코드",34,198,822,20,"8ae3c8")
			var source=g.ui(t.content,CodeEdit.new(),34,250,870,272,18)
			source.editable=false
			source.text=t.data.drafts[id]
			g.button(t.content,"다음 대표작",34,551,254,preview.bind(t,(preview_id+1)%c.portfolio.size()))
		12:
			t.text_at("진로 변경",34,213,836,21,"ffdb89")
			t.paragraph(message,34,286,836,120,19)
			g.button(t.content,"변경 확정",34,435,328,accept.bind(t))
			g.button(t.content,"취소",390,435,230,t.switch_tab.bind(8))

func edit_intro(value,t):
	t.data.career.intro=value
	t.host.save_delay.start()

func save_intro(t):
	if intro_box.has_method("apply_ime"): intro_box.call("apply_ime")
	t.data.career.intro=intro_box.text
	t.commit()
	note.text="자기소개를 입력하세요." if intro_box.text.strip_edges()=="" else t.host.save_note.text

func toggle(t,i):
	var list=t.data.career.portfolio
	if i in list: list.erase(i)
	elif i in t.data.done and list.size()<3: list.append(i)
	t.commit()
	t.switch_tab(6)

func preview(t,i):
	if i>=t.data.career.portfolio.size(): return
	preview_id=i
	t.switch_tab(11)

func apply_to(t,i):
	if 2 not in t.data.done: return
	var c=t.data.career
	if i in c.offers: contract(t,i+1)
	elif i in c.passed:
		firm=i
		round_no=0
		message="두 질문에 답하면 입사 제안을 받을 수 있어요."
		t.switch_tab(10)
	else: start(t,i)

func start(t,i):
	if 2 not in t.data.done or C.lock(t.data.career,i)!="": return
	t.pending=7+i
	t.switch_tab(5)

func answer(t,j):
	var c=t.data.career
	var q=C.QUESTIONS[firm][round_no]
	if firm not in c.passed: return
	if j!=q[2]:
		message=q[3]+" 다시 골라 보세요."
		t.switch_tab(10)
	elif round_no==0:
		round_no=1
		message="좋아요! "+q[3]
		t.switch_tab(10)
	else:
		if firm not in c.offers: c.offers.append(firm)
		t.commit()
		contract(t,firm+1)

var destination=0

func contract(t,id):
	if 2 not in t.data.done or (id in [1,2,3] and id-1 not in t.data.career.offers): return
	destination=id
	var next_job=["진로 탐색","모아랩","다온물류","해솔데이터","프리랜서"][id]
	message=C.team(t.data.career)+"  →  "+next_job+"\n현재 계약을 끝내고 새 진로로 전환할까요? 기존 수입과 직급은 유지됩니다."
	if id in [1,2,3]: message="입사 제안   ·   "+C.FIRMS[id-1][2]+"\n"+message
	t.switch_tab(12)

func accept(t):
	if t.page!=12: return
	if t.host.life.page=="office" or t.host.life.page.begins_with("meet"): t.host.life.leave()
	t.data.career.job=destination
	t.commit()
	t.switch_tab(7 if destination==0 else 8)

func office(t):
	if t.data.career.job not in [1,2,3]: return
	t.close()
	if t.host.life.page!="office": t.host.life.open("office")

func finish(t,i):
	var c=t.data.career
	var first=i not in c.passed
	if first: c.passed.append(i)
	t.commit()
	if i<3:
		t.feedback.text="채용 시험 통과! 목록에서 기술 면접을 선택하세요."
	elif not first: t.feedback.text="이미 보상을 받은 업무입니다. 수정한 코드를 저장했어요."
	elif c.job==4: t.feedback.text="납품 완료   ·   계약금 +%d원" % C.salary(c,i)
	else:
		t.feedback.text="업무 완료   ·   월급 %d원 + 성과급 %d원\n%s 승진!   다음 업무는 목록에서 선택하세요." % [C.salary(c,i),C.bonus(i),C.rank_title(c)]
