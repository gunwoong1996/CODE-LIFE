extends RefCounted

var news=""

func visit(t):
	if t.worker.is_started(): return
	t.close()
	if t.visible: return
	if t.data.studio.title=="": return
	t.host.life.open("studio")

const S=preload("res://scripts/studio.gd")
var title_box
var note

func found(t):
	if title_box.has_method("apply_ime"): title_box.call("apply_ime")
	var title=title_box.text.strip_edges()
	if title=="":
		note.text="회사 이름을 입력하세요."
		return
	if t.data.studio.title!="" or 2 not in t.data.done or t.cash()<S.CAPITAL: return
	t.data.studio.title=title
	t.commit()
	t.switch_tab(13)

func act(t,i):
	var s=t.data.studio
	if s.title=="" or not S.allowed(s.events,i): return
	if i<9:
		t.pending=22+i
		t.switch_tab(5)
	elif t.cash()>=S.PRICES[i-9]:
		s.events.append(i)
		t.commit()
		t.switch_tab(t.page)

func finish(t,i):
	var s=t.data.studio
	if not S.allowed(s.events,i):
		t.commit()
		t.feedback.text="복습 완료 · 이미 정산한 작업입니다."
		return
	var q=S.quote(s.events,i)
	s.events.append(i)
	news=("제품 출시" if i<6 else "외주 납품")+"  ·  "+S.TASKS[i][0]+"\n순수입  +%d원" % (q[0]-q[1]-q[2])
	t.commit()
	t.feedback.text=("출시" if i<6 else "납품")+" 완료  +%d원  ·  매출 %d원, 급여 %d원, 투자 배분 %d원" % [q[0]-q[1]-q[2],q[0],q[1],q[2]]
	if i==5: t.feedback.text+="\n시장과 엔딩에서 회사의 결말을 확인하세요."

func render(t,page):
	var s=t.data.studio
	var e=s.events
	var g=t.host
	if s.title=="":
		t.header("첫 회사 설립","졸업 후 시작할 수 있어요. 현재 직장과 경력, 이전 수입은 유지됩니다.")
		t.text_at("대표가 되어 직접 만든 Python 제품을 판매해 보세요.",36,170,850,22,"8ae3c8")
		t.paragraph("공유석에서 혼자 시작해도 모든 제품을 출시할 수 있어요. 첫 출시나 납품에 성공할 때만 직원 급여와 매출을 함께 정산합니다. 회사와 개인은 지갑을 함께 씁니다.",36,230,840,115,18)
		title_box=g.ui(t.content,LineEdit.new(),36,366,550,48,18)
		title_box.max_length=16
		title_box.placeholder_text="회사 이름 · 최대 16자"
		var reason="설립 후 이름은 고정됩니다."
		if 2 not in t.data.done: reason="졸업 프로젝트를 완료하세요."
		elif t.cash()<S.CAPITAL: reason="설립비 50,000원이 필요해요. 커리어 업무로 자금을 모으세요."
		g.button(t.content,"50,000원으로 설립",605,366,293,found.bind(t)).disabled=2 not in t.data.done or t.cash()<S.CAPITAL
		note=t.text_at(reason,36,443,866,17,"ffda87")
		return
	var r=S.report(s)
	t.header(s.title+"   /   대표실","%s     ·     제품 %d / 6     ·     납품 %d / 3     ·     기업 가치 %d원" % [S.OFFICE[r.office],r.products,r.contracts,r.value])
	g.skin.bar(t.content,34,107,864,5).value=6.*(r.products+r.contracts)/9.
	g.button(t.content,"사무실 방문",710,15,193,visit.bind(t))
	for j in 4:
		var b=g.button(t.content,["제품 개발","외주 계약","사무실과 팀","시장과 엔딩"][j],32+j*221,126,210,t.switch_tab.bind(13+j))
		g.skin.decorate(b,"selected" if page==13+j else "quiet")
	if page<=14:
		t.text_at("첫 성공 시 받을 순수입입니다. 급여와 투자 배분은 자동으로 계산해요.",34,187,870,16,"8ae3c8")
		for j in (6 if page==13 else 3):
			var i=j if page==13 else j+6
			var y=226+j*66
			var q=S.quote(e,i)
			t.text_at("%02d    %s" % [j+1,S.TASKS[i][0]],34,y+7,310,18)
			t.text_at(("출시 완료" if i<6 else "납품 완료") if i in e else "+%d원" % (q[0]-q[1]-q[2]),368,y+7,224,17,"ffda87")
			var unlocked=S.allowed(e,i)
			var b=g.button(t.content,"코드 복습" if i in e else ("작업 시작" if unlocked else "이전 작업 필요"),649,y,250,review.bind(t,i) if i in e else act.bind(t,i))
			b.disabled=i not in e and not unlocked
		if page==14: t.paragraph("고객 계약은 제품 개발과 별도로 진행해요. 요구사항에 맞는 코드를 작성하고 세 가지 입력을 통과하면 자동으로 납품합니다.",34,457,825,109,17)
	elif page==15:
		t.text_at("사무실 확장으로 채용 자리가 늘어납니다. 채용 후 첫 성공 건마다 1인당 급여 15,000원",34,190,874,16)
		if r.office<2:
			var cost=S.PRICES[r.office]
			g.button(t.content,"%s 구매   ·   %d원" % [S.OFFICE[r.office+1],cost],34,240,425,act.bind(t,9+r.office)).disabled=t.cash()<cost
		else: t.text_at("전용 사옥 입주 완료",34,246,500,18,"8ae3c8")
		t.text_at("교육비 60,000원  ·  담당 매출 +45,000 → +80,000원",34,312,865,17,"ffda87")
		for j in 3:
			var y=365+83*j
			t.text_at(S.STAFF[j],34,y+5,265,19)
			t.text_at(["제품만","외주만","모든 작업"][j],322,y+6,176,17,"8ae3c8")
			var hired=11+j in e
			var label="교육 완료" if 14+j in e else ("교육하기" if hired else ("채용" if j<=r.office else S.OFFICE[j]+" 필요"))
			g.button(t.content,label,586,y,310,act.bind(t,(14 if hired else 11)+j)).disabled=j>r.office or 14+j in e or (hired and t.cash()<60000)
	else:
		t.text_at("시장 점유율   %d%%     /     경쟁사 새봄소프트   %d%%" % [r.market,100-r.market],34,190,850,20,"8ae3c8")
		g.skin.rule(t.content,34,236,850,6)
		if r.market>0: g.skin.rule(t.content,34,236,int(8.5*r.market),6,"83ffcb")
		t.text_at("매출 %d원    급여 %d원    투자 배분 %d원    설립·확장·교육 %d원" % [r.sales,r.pay,r.share,r.cost],34,261,876,16)
		t.text_at("누적 순이익 %d원    ·    투자금 %d원    ·    경쟁사 가치 %d원" % [r.profit,r.fund,r.rival],34,301,880,17,"ffda87")
		t.text_at("제품 2~5개 출시 시 선택 가능 · 이후 매출 20% 영구 배분",34,368,538,16)
		g.button(t.content,"투자 유치 완료" if 17 in e else "투자 300,000원 받기",588,360,310,act.bind(t,17)).disabled=not S.allowed(e,17)
		var ending="제품 6개를 출시하면 결말이 열립니다. 이후에도 외주와 복습을 계속할 수 있어요."
		var outcome=S.ending(s)
		if outcome>0:
			ending="독립 개발자  ·  작은 팀이 지켜 온 여섯 도구가 캠퍼스의 일상이 됐어요."
			if outcome==2: ending="투자와 성장  ·  파트너와 함께 만든 정산 도구가 전국 지점에 도입됐어요."
			elif outcome==3: ending="시장 선두  ·  새봄소프트가 다음 프로젝트의 공동 개발을 제안했어요."
		t.paragraph(ending,34,468,858,120,20).modulate=Color("8ae3c8")

func review(t,i):
	if i in t.data.studio.events:
		t.pending=22+i
		t.switch_tab(5)
