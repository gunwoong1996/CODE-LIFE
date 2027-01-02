extends RefCounted

const FIRMS=[
	["모아랩","스타트업","서비스 개발","지민",180000,"새 가입자가 처음 보는 화면을 만들어요. 빈 목록부터 확인해 봐요."],
	["다온물류","중소기업","업무 자동화","현우",250000,"송장과 재고를 다루는 팀이에요. 수량이 0인 날도 놓치지 마세요."],
	["해솔데이터","대기업","데이터 분석","서진",340000,"데이터에서 의미를 찾는 팀이에요. 동점과 중복을 구분하는 게 중요해요."]
]
const QUESTIONS=[
	[["목록에서 중복된 아이디를 없앨 때 알맞은 자료형은?",["list","set","str"],1,"집합은 같은 값을 한 번만 보관해요."],
	["함수 결과를 다른 식에서 쓰려면 어떻게 할까요?",["return으로 돌려준다","화면에 print한다","주석으로 남긴다"],0,"호출한 곳으로 값을 돌려줘야 해요."]],
	[["딕셔너리 d에 상품 키 k가 없으면 0을 쓰려면?",["d[k]","d.keys(k)","d.get(k, 0)"],2,"get의 두 번째 인수는 키가 없을 때 쓸 기본값이에요."],
	["상자 하나에 6개씩 넣고 남은 수량을 구하는 식은?",["n // 6","n % 6","n / 6"],1,"나머지 연산을 고르세요."]],
	[["빈 목록의 평균을 계산할 때 먼저 할 일은?",["길이가 0인지 확인","합계를 길이로 나누기","첫 항목 읽기"],0,"빈 목록의 길이로 나누면 오류가 납니다."],
	["원본을 바꾸지 않고 점수 목록을 정렬하려면?",["scores.sort()","scores.reverse()","sorted(scores)"],2,"새 목록을 반환하는 함수를 골라 보세요."]]
]
# title, instructions, starter, tags, three cases, hint, reference for headless checks
const TASKS=[
	["신규 회원","ids에서 중복을 제외한 아이디 개수를 출력하세요. 집합을 사용하세요.","print(len(ids))",["@set","@len"],[["ids = [3, 3, 9]","2"],["ids = []","0"],["ids = [4, 1, 1, 2]","3"]],"set으로 묶은 뒤 개수를 세세요.","print(len(set(ids)))"],
	["배송 상자","n개 상품을 size개씩 담을 때 필요한 최소 상자 수를 정수로 출력하세요. 나머지 상품도 담아야 해요.","print(n // size)",["FloorDiv"],[["n, size = 13, 6","3"],["n, size = 0, 5","0"],["n, size = 12, 6","2"]],"나누기 전에 size - 1을 더하세요.","print((n + size - 1) // size)"],
	["우수 고객","points는 고객별 점수 사전입니다. 80점 이상인 이름을 오름차순 목록으로 출력하세요.","out = []\nfor name, score in points.items():\n    pass\nprint(out)",["@items","For","If","@sorted"],[["points = {'준':88, '봄':80, '달':79}","['봄', '준']"],["points = {}","[]"],["points = {'A':0, 'B':90}","['B']"]],"조건을 통과한 이름을 append한 뒤 sorted에 넣으세요.","out=[]\nfor k,v in points.items():\n    if v>=80: out.append(k)\nprint(sorted(out))"],
	["버그 수정 · 할인","price원에서 정수 할인율 rate만큼 뺀 최종 금액을 출력하세요. 현재는 할인액만 나와요.","print(price * rate // 100)",["Sub","FloorDiv"],[["price, rate = 2000, 15","1700"],["price, rate = 500, 0","500"],["price, rate = 120, 100","0"]],"원가에서 할인액을 빼세요.","print(price - price * rate // 100)"],
	["알림 문구","names를 쉼표와 공백으로 연결해 출력하세요. 빈 목록은 '없음'을 출력하세요.","print(names)",["@join"],[["names = ['유나','봄']","유나, 봄"],["names = []","없음"],["names = ['달']","달"]],"빈 목록은 조건식에서 거짓이에요.","print(', '.join(names) if names else '없음')"],
	["방문 통계","visits에 등장한 각 페이지의 방문 수를 사전에 누적한 뒤, page의 수를 출력하세요. 없으면 0입니다.","counts = {}\nfor p in visits:\n    pass\nprint(counts)",["For","@get"],[["visits, page = ['a','b','a'], 'a'","2"],["visits, page = [], 'b'","0"],["visits, page = ['x'], 'y'","0"]],"get(p, 0)에 1을 더해 저장하세요.","d={}\nfor p in visits: d[p]=d.get(p,0)+1\nprint(d.get(page,0))"],
	["버그 수정 · 재주문","재고 stock이 limit 이하일 때 True를 출력하세요. 경계값에서 오류가 납니다.","print(stock < limit)",["LtE"],[["stock, limit = 3, 3","True"],["stock, limit = 0, 5","True"],["stock, limit = 10, 2","False"]],"같은 경우도 참이어야 해요.","print(stock <= limit)"],
	["송장 정리","codes 각 항목의 양끝 공백을 제거하고 대문자로 바꾼 목록을 원래 순서대로 출력하세요.","print(codes)",["@strip","@upper"],[["codes = [' a1 ', ' b2']","['A1', 'B2']"],["codes = []","[]"],["codes = [' c d ']","['C D']"]],"문자열마다 strip과 upper를 차례로 적용하세요.","print([c.strip().upper() for c in codes])"],
	["재고 병합","pairs의 (품목, 수량)을 품목별로 합산하고 sorted로 정렬된 (품목, 합계) 목록을 출력하세요.","stock = {}\nprint(stock)",["For","@sorted","@items"],[["pairs = [('b',3),('a',2),('b',1)]","[('a', 2), ('b', 4)]"],["pairs = []","[]"],["pairs = [('x',4),('x',-1)]","[('x', 3)]"]],"사전의 items()를 정렬하세요.","s={}\nfor k,v in pairs: s[k]=s.get(k,0)+v\nprint(sorted(s.items()))"],
	["버그 수정 · 평균","values 평균을 소수점 한 자리로 반올림하세요. 비어 있으면 정수 0을 출력하세요.","print(sum(values) / len(values))",["@round","@sum","@len"],[["values = [1, 2, 4]","2.3"],["values = []","0"],["values = [3]","3.0"]],"나누기 전에 빈 목록인지 확인하세요.","print(round(sum(values)/len(values),1) if values else 0)"],
	["상위 두 점수","scores에서 중복 점수를 없애고 내림차순으로 최대 두 개를 목록으로 출력하세요.","print(sorted(scores)[:2])",["@sorted","@set","Slice"],[["scores = [2,9,9,8]","[9, 8]"],["scores = []","[]"],["scores = [4,4]","[4]"]],"sorted에 reverse=True를 전달하세요.","print(sorted(set(scores),reverse=True)[:2])"],
	["고객 유지율","두 목록 old, new에 모두 있는 고유 고객 수를 old의 고유 고객 수로 나눈 백분율을 정수로 반올림하세요. 기존 고객이 없으면 0입니다.","before = set(old)\nprint(len(before))",["@set","@intersection","@round"],[["old, new = [1,2,3], [2,3,4]","67"],["old, new = [], [3]","0"],["old, new = [1,1,2], [2]","50"]],"intersection으로 교집합을 구하고 100을 곱하세요.","a=set(old)\nprint(round(len(a.intersection(new))*100/len(a)) if a else 0)"],
	["사진관 · 파일명","num을 앞에 0을 채운 세 자리로 만들어 IMG_번호.png 형식으로 출력하세요.","print(num)",["JoinedStr"],[["num = 7","IMG_007.png"],["num = 35","IMG_035.png"],["num = 100","IMG_100.png"]],"f 문자열에 {num:03d}를 넣어 보세요.","print(f'IMG_{num:03d}.png')"],
	["서점 · 품절 목록","books 사전에서 수량이 0인 제목만 모아 오름차순 목록으로 출력하세요.","print(books)",["@items","@sorted"],[["books = {'Z':0,'B':2,'A':0}","['A', 'Z']"],["books = {}","[]"],["books = {'A':1}","[]"]],"items로 제목과 수량을 꺼내세요.","print(sorted([k for k,v in books.items() if v==0]))"],
	["공방 · 견적서","함수로 각 (단가, 수량)의 금액을 더하고 고정 배송비 fee를 한 번 더한 값을 반환해 출력하세요.","def quote(rows, fee):\n    return fee\nprint(quote(rows, fee))",["FunctionDef","Return","Mult","@quote"],[["rows, fee = [(5,2),(3,3)], 4","23"],["rows, fee = [], 0","0"],["rows, fee = [(6,3)], 2","20"]],"배송비를 초기 합계로 두고 주문별 금액을 더하세요.","def quote(rows, fee):\n    for p,n in rows: fee+=p*n\n    return fee\nprint(quote(rows,fee))"]
]

static func fresh():
	var drafts=[]
	for row in TASKS: drafts.append(row[2])
	return {"deals":[0,0,0],"job":0,"intro":"","portfolio":[],"passed":[],"offers":[],"drafts":drafts}

static func wage(i):
	if i<3: return 0
	if i>=12: return [95000,145000,210000][i-12]
	return FIRMS[int(i/3.0)-1][4]+(i%3)*30000

static func bonus(i):
	return [0,20000,70000][i%3] if i>=3 and i<12 else 0

static func salary(c,i):
	if i<3 or i>=12 or i%3==0: return wage(i)
	var deal=c.deals[int(i/3.0)-1]
	var extra=20000 if deal==1 else (30000 if deal==2 and i%3==1 else 0)
	return wage(i)+extra

static func income(c):
	var sum_paid=0
	for i in c.passed: sum_paid+=salary(c,i)+bonus(i)
	return sum_paid

static func team(c):
	return FIRMS[c.job-1][0] if c.job in [1,2,3] else ("프리랜서" if c.job==4 else "진로 탐색")

static func rank_title(c):
	if c.job not in [1,2,3]: return team(c)
	var count=0
	for i in 3:
		if c.job*3+i in c.passed: count+=1
	return ["신입","주니어","선임","팀장"][count]

static func lock(c,i):
	if i<3:
		if c.intro.strip_edges().is_empty(): return "자기소개를 작성하세요."
		if c.portfolio.size()<mini(i+1,2): return "대표작 %d개가 필요해요." % mini(i+1,2)
		return ""
	if c.job!=int(i/3.0): return "해당 진로를 먼저 선택하세요."
	if i%3!=0 and i-1 not in c.passed: return "앞 업무를 완료하세요."
	return ""

static func parse(raw,host,done):
	if not raw is Dictionary or not host.index_ok(raw.get("job"),4): return {}
	if not raw.get("intro") is String or raw.intro.length()>60 or "\n" in raw.intro or "\r" in raw.intro: return {}
	if not raw.get("drafts") is Array or raw.drafts.size()!=TASKS.size(): return {}
	var c=fresh()
	c.job=int(raw.job)
	c.intro=raw.intro
	for i in TASKS.size():
		if not raw.drafts[i] is String or raw.drafts[i].length()>4096: return {}
		c.drafts[i]=raw.drafts[i]
	for key in ["portfolio","passed","offers"]:
		if not raw.get(key) is Array: return {}
		for v in raw[key]:
			if not host.index_ok(v,{"portfolio":6,"passed":14,"offers":2}[key]) or int(v) in c[key]: return {}
			c[key].append(int(v))
	if c.portfolio.size()>3: return {}
	for id in c.portfolio:
		if id not in done: return {}
	if 2 not in done and (c.job!=0 or not c.passed.is_empty()): return {}
	for i in c.offers:
		if i not in c.passed: return {}
	if c.job in [1,2,3] and c.job-1 not in c.offers: return {}
	for i in c.passed:
		if i<3: continue
		if i<12 and int(i/3.0)-1 not in c.offers: return {}
		if i%3!=0 and i-1 not in c.passed: return {}
	var deals=raw.get("deals",[0,0,0])
	if not deals is Array or deals.size()!=3: return {}
	for f in 3:
		if not host.index_ok(deals[f],2): return {}
		if deals[f]!=0 and (f+1)*3 not in c.passed: return {}
		c.deals[f]=int(deals[f])
	return c
