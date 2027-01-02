extends RefCounted

# IDs are stable in exported saves. New rows go at the end.
const Contacts=preload("res://scripts/contacts.gd")
const Studio=preload("res://scripts/studio.gd")
const Career=preload("res://scripts/career.gd")
const WORK=[
	["동아리  ·  출석부",15000,"코드씨앗 동아리","names에는 같은 사람이 여러 번 나와요. set으로 중복을 지운 뒤 인원수만 출력하세요.","print(len(names))",["@set"],[["names = ['봄','봄','유나']","2"],["names = []","0"],["names = ['솔','달','별']","3"]],"유나가 네 출석부를 동아리방에 붙였어요. 이제 한 사람이 두 자리를 차지하지 않아요."],
	["동아리  ·  짝 찾기",20000,"코드씨앗 동아리","members명을 두 명씩 짝지었을 때 완성된 쌍의 수와 남는 인원을 한 칸 띄워 출력하세요.","print(members)",[],[["members = 9","4 1"],["members = 12","6 0"],["members = 1","0 1"]],"혼자 남은 한 명에게 유나가 다가왔어요. “나랑 같이 짜자!” 동아리 배지를 받았어요."],
	["졸업  ·  장학생 선발",100000,"한솔 교수의 졸업 심사","students는 이름과 점수의 쌍이에요. 함수에서 반복문과 조건문으로 80점 이상인 이름을 모아 정렬된 목록으로 반환하세요. 빈 명단도 처리하세요.","def select(students):\n    result = []\n    # 이름과 점수를 하나씩 확인하세요\n    return result\n\nprint(select(students))",["FunctionDef","For","If","Return"],[["students = [('유나',87),('별',79),('달',80)]","['달', '유나']"],["students = []","[]"],["students = [('봄',100),('겨울',81),('별',53)]","['겨울', '봄']"]],"한솔 교수  “첫 줄을 쓰던 학생이 이제 다른 학생의 기회를 만들어 주는구나.”"],
	["알바  ·  편의점",30000,"별밤 편의점","단가 price와 수량 count는 자동으로 주어져요. 두 변수를 사용해 총액만 출력하세요.","print(price)",[],[["price, count = 1200, 3","3600"],["price, count = 800, 0","0"],["price, count = 2300, 2","4600"]],"계산대에 네 프로그램이 설치됐어요. 첫 영수증에 점장님의 감사 인사가 찍혀 있어요."],
	["외주  ·  카페 매출",50000,"노을 카페","orders는 (단가, 수량) 목록이에요. for문으로 각 주문의 금액을 더해 하루 매출을 출력하세요.","total = 0\nfor price, count in orders:\n    pass\nprint(total)",["For"],[["orders = [(3000,2),(2000,1)]","8000"],["orders = []","0"],["orders = [(1500,3),(4000,2)]","12500"]],"사장님이 마감 장부를 덮었어요. “이제 해가 지기 전에 가게를 닫을 수 있겠네.”"],
	["외주  ·  재고 경보",65000,"파도 전자","stock은 품목별 수량 사전이에요. items()와 for문을 써서 3개 미만인 품목 이름을 정렬된 목록으로 출력하세요.","low = []\nfor name, qty in stock.items():\n    pass\nprint(sorted(low))",["@items","For"],[["stock = {'키':2,'팬':3,'램':0}","['램', '키']"],["stock = {'선':4}","[]"],["stock = {'펜':1}","['펜']"]],"품절 직전의 부품을 제때 주문했어요. 창고 구석에서 오래된 디스켓 한 장도 발견했어요."],
	["특별  ·  잃어버린 편지",80000,"졸업생의 디스켓","조각 parts가 거꾸로 저장됐어요. 슬라이스로 순서를 뒤집고 join으로 공백 없이 이어서 출력하세요.","print(''.join(parts))",["Slice","@join"],[["parts = ['자','보','또']","또보자"],["parts = ['빛','별']","별빛"],["parts = ['녕','안']","안녕"]],"“또 보자, 별빛 아래에서.” 첫 동아리 회장이 졸업식에 남긴 약속이었어요. 한솔 교수의 책상에 같은 필체의 사진이 놓여 있어요."]
]
const HINTS=["len(set(names))로 서로 다른 이름만 세세요.","//는 몫, %는 나머지예요. print에 두 값을 넘겨요.","for name, score in students: 안에서 기준을 통과한 이름을 append하고 return sorted(result)를 사용해요.","숫자를 직접 대입하지 말고 print(price * count)로 계산하세요.","반복문 안에서 total += price * count로 누적해요.","qty < 3인 경우에만 low.append(name)을 실행하세요.","parts[::-1]은 마지막 조각부터 읽어요."]
const STORES=["별밤 편의점","노을 카페","파도 전자","옷장과 미용실","주거 계약"]
# name, price, store, description
const GOODS=[
	["민트 러그",10000,0,"침대 앞에 펼칠 수 있는 청록색 러그"],
	["별빛 액자",15000,0,"벽에 거는 별 모양 장식. 세 곳에 배치 가능"],
	["카페 머그",8000,1,"자취방 책상 위에 놓는 산호색 머그"],
	["원목 협탁",24000,1,"창가 또는 출입문 옆에 배치할 작은 탁자"],
	["코랄 키보드",20000,2,"키캡 색상이 달라지는 기계식 키보드"],
	["와이드 모니터",42000,2,"자취방 컴퓨터의 화면과 프레임 확장"],
	["미니 PC",36000,2,"책상 옆에 두는 조명 달린 본체"],
	["호박빛 셔츠",18000,3,"학생증 기본 셔츠 대신 입는 황금빛 셔츠"],
	["리본 올림머리",22000,3,"머리 위로 묶은 번과 청록색 리본"],
	["바다 전망 스튜디오",130000,4,"일시불 계약. 푸른 벽과 바다 창, 새 가구 배치. 두 집은 자유롭게 오갈 수 있어요."],
	["벽걸이 시계",12000,0,"자취방 벽에 걸리는 황동 테두리 시계"],
	["노을 조명",16000,1,"자취방 전체에 따뜻한 주황빛을 더합니다."]
]
const RARE=["코드씨앗 배지","졸업 기념패","별빛 디스켓"]
const INITIAL=20000

func fresh():
	var drafts=[]
	for row in WORK: drafts.append(row[4])
	return {"contacts":Contacts.fresh(),"studio":Studio.fresh(),"career":Career.fresh(),"club":false,"done":[],"training":[],"owned":[],"active":[],"drafts":drafts,"frame":0,"table":0}

func training_pay(i):
	if i>=170: return 12000
	if i>=20: return 400
	return 12000 if i in [3,4,5,6,19] else 3000

func income(d,completed):
	var r=Studio.report(d.studio)
	var total=r.sales+r.fund+INITIAL+d.get("trial_cash",0)+completed.size()*800+Career.income(d.career)
	for i in d.done: total+=WORK[i][1]
	for i in d.training: total+=training_pay(i)
	return total

func cost(d):
	var r=Studio.report(d.studio)
	var total=r.cost+r.pay+r.share
	for i in d.owned: total+=GOODS[i][1]
	return total

func balance(d,completed):
	return income(d,completed)-cost(d)

func lock_reason(i,d,credits):
	if i in [0,1] and not d.club: return "먼저 코드씨앗에 가입하세요."
	if i==1 and 0 not in d.done: return "동아리 출석부를 먼저 완성하세요."
	if i==2 and credits<15: return "5개 학기에서 15학점을 취득하면 열립니다."
	if i==6 and not (3 in d.done and 4 in d.done and 5 in d.done): return "편의점, 카페, 전자 매장 의뢰를 모두 해결하면 열립니다."
	return ""

func parse(raw,host,completed):
	if not raw is Dictionary or not raw.get("club") is bool: return {}
	var d=fresh()
	d.club=raw.club
	var training=raw.get("training",[])
	if not training is Array: return {}
	for i in training:
		if not host.index_ok(i,172) or int(i) in d.training: return {}
		d.training.append(int(i))
	d.contacts=Contacts.parse(raw.get("contacts",Contacts.fresh()),host)
	if d.contacts.is_empty(): return {}
	if not host.index_ok(raw.get("frame"),2) or not host.index_ok(raw.get("table"),1): return {}
	d.frame=int(raw.frame)
	d.table=int(raw.table)
	if not raw.get("drafts") is Array or raw.drafts.size()!=WORK.size(): return {}
	for i in WORK.size():
		if not raw.drafts[i] is String or raw.drafts[i].length()>4096: return {}
		d.drafts[i]=raw.drafts[i]
	for key in ["done","owned","active"]:
		if not raw.get(key) is Array: return {}
		for n in raw[key]:
			if not host.index_ok(n,WORK.size()-1 if key=="done" else GOODS.size()-1): return {}
			if int(n) in d[key] or (key=="active" and int(n) not in d.owned): return {}
			d[key].append(int(n))
	var credits=host.academics.summary(completed).credits
	for i in d.done:
		if lock_reason(i,d,credits)!="": return {}
	d.career=Career.parse(raw.get("career",Career.fresh()),host,d.done)
	if d.career.is_empty(): return {}
	d.studio=Studio.parse(raw.get("studio",Studio.fresh()),host,2 in d.done,income(d,completed))
	if d.studio.is_empty() or balance(d,completed)<0: return {}
	return d

func trade(d,completed,i):
	if i not in d.owned:
		if balance(d,completed)<GOODS[i][1]: return false
		d.owned.append(i)
	if i in d.active: d.active.erase(i)
	else: d.active.append(i)
	return true

# The trial and full submission use exactly the same inputs and output comparison.
func grade(host,row,code,trial=false):
	var report={"rows":[],"matches":0,"error":"","syntax":true}
	for sample in row[6]:
		var answer=host.evaluate(sample[0]+"\n"+code)
		if answer.has("error"):
			report.error=answer.error
			report.rows.append(["실행 오류",false])
			break
		var matches=answer.text.strip_edges()==sample[1]
		report.rows.append([answer.text.left(256) if answer.text!="" else "(출력 없음)",matches])
		if matches: report.matches+=1
		for tag in row[5]:
			if tag not in answer.tags: report.syntax=false
		if trial: break
	report.ok=report.error=="" and report.matches==row[6].size() and report.syntax and not trial
	return report

func examples():
	return [
		"print(len(set(names)))",
		"print(members // 2, members % 2)",
		"def select(students):\n    out = []\n    for name, score in students:\n        if score >= 80: out.append(name)\n    return sorted(out)\nprint(select(students))",
		"print(price * count)",
		"total = 0\nfor p,n in orders: total += p*n\nprint(total)",
		"low = []\nfor k,v in stock.items():\n    if v < 3: low.append(k)\nprint(sorted(low))",
		"print(''.join(parts[::-1]))"]
