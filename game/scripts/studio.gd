extends RefCounted

const TASKS=[
	["할인 계산기","금액 won이 10000 이상이면 1000을 뺀 금액을, 아니면 원래 금액을 출력하세요.","print(won)",[],[["won = 10000","9000"],["won = 500","500"],["won = 24000","23000"]],"10000도 할인 대상이에요. if와 else를 써 보세요."],
	["가계부","expenses는 항목별 지출 목록을 담은 사전입니다. category의 지출 합계를 출력하세요. 없는 항목은 0입니다.","print(expenses)",[],[["expenses, category = {'food':[2,5]}, 'food'","7"],["expenses, category = {}, 'bus'","0"],["expenses, category = {'bus':[4,-1]}, 'bus'","3"]],"get으로 빈 목록을 기본값으로 두고 sum을 적용하세요."],
	["재고 관리","함수 안에서 반복문으로 변동량을 차례로 반영하세요. 매번 재고가 음수라면 0으로 고칩니다. 최종 재고를 반환해 출력하세요.","def stock(changes):\n    n = 0\n    return n\nprint(stock(changes))",["FunctionDef","For","Return"],[["changes = [3,-5,4]","4"],["changes = []","0"],["changes = [5,-1]","4"]],"각 단계에서 max(0, n + delta)를 저장하세요."],
	["주문 시스템","Order 클래스를 만들고 객체에 단가와 수량을 저장하세요. total 메서드로 두 값의 곱을 반환해 출력하세요.","class Order:\n    def total(self):\n        return 0\norder = Order()\norder.price = price\norder.qty = qty\nprint(order.total())",["ClassDef","@total","Return"],[["price, qty = 13, 2","26"],["price, qty = 99, 0","0"],["price, qty = 8, 5","40"]],"메서드 안에서는 self.price와 self.qty로 접근해요."],
	["판매 분석","sales에서 중복을 제외하고 두 번째로 큰 값을 출력하세요. 서로 다른 값이 둘 미만이면 0입니다.","print(sales)",[],[["sales = [9,9,2,5]","5"],["sales = [4,4]","0"],["sales = [8,3,6]","6"]],"sorted(set(sales))의 길이를 확인하고 뒤에서 두 번째 값을 꺼내세요."],
	["정산 자동화","rows는 (부서, 비용) 쌍입니다. 부서별 합계가 limit 이상인 부서 이름을 오름차순 목록으로 출력하세요.","totals = {}\nfor name, cost in rows:\n    pass\nprint(totals)",[],[["rows, limit = [('B',3),('A',5),('B',2)], 5","['A', 'B']"],["rows, limit = [], 1","[]"],["rows, limit = [('X',1),('Y',4)], 2","['Y']"]],"get으로 부서별 금액을 누적한 뒤 조건에 맞는 이름을 정렬하세요."],
	["도서관 · 연체료","각 대출 기간에서 무료 7일을 뺀 초과 일수에 하루 100원을 부과합니다. 전체 연체료를 출력하세요.","print(days)",[],[["days = [9,6,8]","300"],["days = [7]","0"],["days = [12,10]","800"]],"각 항목의 초과 일수는 max(0, d - 7)이에요."],
	["공연장 · 좌석","1번부터 n번까지 중 예약된 taken을 제외한 가장 작은 빈 좌석 번호를 출력하세요. 만석이면 0입니다.","print(taken)",[],[["n, taken = 4, [3,1]","2"],["n, taken = 2, [1,2]","0"],["n, taken = 5, []","1"]],"1부터 순서대로 검사하고 빈 번호에서 break 하세요."],
	["물류센터 · 검수","두 목록 plan과 sent는 길이가 같습니다. 수량이 다른 위치를 0부터 세어 오름차순 목록으로 출력하세요.","print(sent)",[],[["plan, sent = [2,4,1], [2,3,2]","[1, 2]"],["plan, sent = [], []","[]"],["plan, sent = [1,5], [0,5]","[0]"]],"range(len(plan))으로 두 목록의 같은 위치를 비교하세요."]
]
const REVIEW=[
	"경계값 10000에서도 할인이 적용되는지 확인해요.",
	"빈 사전일 때도 지출 합계는 숫자 0이어야 해요.",
	"마지막에 한 번만 보정하면 중간에 품절된 경우가 달라져요.",
	"주문 객체를 두 개 만들었을 때 서로의 수량에 영향을 주지 않아야 해요.",
	"최고 매출이 두 번 나와도 순위는 하나만 차지해요.",
	"한 건씩 비교하면 작은 비용이 여러 번 쌓인 부서를 놓쳐요.",
	"무료 일수가 남아도 다른 책의 연체료를 깎으면 안 돼요.",
	"맨 마지막 좌석도 검색 대상이에요. range의 끝을 확인해요.",
	"같은 상품 수량이 반복돼도 위치별로 따로 비교해요."
]
const STAFF=["소라 · 제품 개발","민준 · 외주 납품","다은 · 판매 분석"]
const OFFICE=["공유석","팀 사무실","전용 사옥"]
const PRICES=[120000,300000,0,0,0,60000,60000,60000,0]
const CAPITAL=50000

static func fresh():
	var drafts=[]
	for row in TASKS: drafts.append(row[2])
	return {"layout":0,"title":"","events":[],"drafts":drafts}

# 0–8 deliveries, 9–10 offices, 11–13 hires, 14–16 training, 17 funding.
static func allowed(events,i):
	if i in events: return false
	if i<9: return i in [0,6] or i-1 in events
	if i<=10: return i==9 or 9 in events
	if i<=13: return i==11 or (i==12 and 9 in events) or (i==13 and 10 in events)
	if i<=16: return i-3 in events
	return i==17 and 1 in events and 5 not in events

static func quote(events,i):
	var gross=150000+i*30000 if i<6 else 200000+(i-6)*75000
	var salary=0
	for j in 3:
		if 11+j not in events: continue
		salary+=15000
		if j==2 or (j==0 and i<6) or (j==1 and i>=6):
			gross+=80000 if 14+j in events else 45000
	return [gross,salary,int(gross/5.0) if 17 in events else 0]

static func report(s):
	var r={"sales":0,"pay":0,"share":0,"cost":0,"fund":0,"products":0,"contracts":0,"office":0}
	var past=[]
	for i in s.events:
		if i<9:
			var q=quote(past,i)
			r.sales+=q[0]
			r.pay+=q[1]
			r.share+=q[2]
			if i<6: r.products+=1
			else: r.contracts+=1
		else:
			r.cost+=PRICES[i-9]
			if i<=10: r.office+=1
			if i==17: r.fund=300000
		past.append(i)
	if s.title!="": r.cost+=CAPITAL
	r.profit=r.sales-r.pay-r.share-r.cost
	r.value=maxi(0,r.profit+200000*r.products+110000*r.contracts+100000*r.office)
	r.rival=400000+160000*r.products+50000*r.contracts
	r.market=int(100.0*r.value/(r.value+r.rival))
	return r

static func ending(s):
	if 5 not in s.events: return 0
	var launch={"events":s.events.slice(0,s.events.find(5)+1),"title":s.title}
	if 17 in launch.events: return 2
	return 3 if report(launch).market>=65 else 1

static func parse(raw,host,graduated,available):
	if not raw is Dictionary or not raw.get("title") is String or not raw.get("events") is Array or not raw.get("drafts") is Array: return {}
	var s=fresh()
	if not host.index_ok(raw.get("layout",0),2): return {}
	s.layout=int(raw.get("layout",0))
	s.title=raw.title
	if s.title.length()>16 or s.title!=s.title.strip_edges() or "\n" in s.title or "\r" in s.title: return {}
	if raw.drafts.size()!=TASKS.size() or raw.events.size()>18: return {}
	for i in TASKS.size():
		if not raw.drafts[i] is String or raw.drafts[i].length()>4096: return {}
		s.drafts[i]=raw.drafts[i]
	if s.title=="":
		if not raw.events.is_empty(): return {}
		return s
	if not graduated or available<CAPITAL: return {}
	for n in raw.events:
		if not host.index_ok(n,17) or not allowed(s.events,int(n)): return {}
		s.events.append(int(n))
		var r=report(s)
		if available+r.profit+r.fund<0: return {}
	return s
