extends RefCounted

# All academic data is derived from the original 35-slot blocks.
const TRACKS=["코딩 실력","창의력","집중력"]
const LIMITS=[[6,36,96],[1,6,16],[1,6,16]]
const GOALS=["실습 통과","평가 통과","하루 실습 6개 완주"]
const QUESTS=[
	[["명찰","print로 이름과 동아리를 두 줄로 출력해 봐요."],["암호","문자열을 뒤집고 첫 세 글자만 출력해 봐요."],["도우미","두 점수를 받아 높은 점수를 돌려주는 함수를 만드세요."]],
	[["간판","세 번의 print로 나만의 카페 간판을 그려 보세요."],["별명","이름의 첫 글자와 마지막 글자로 별명을 지어 봐요."],["카운트","while로 발사 직전 숫자를 거꾸로 세고 출발을 외쳐요."]],
	[["정렬","공백과 별표를 조합해 세 줄짜리 계단을 출력하세요."],["대칭","단어를 뒤집어도 같은지 비교해 True나 False를 출력하세요."],["합계","while로 1부터 10까지 짝수만 더해 30을 만들어 봐요."]]
]
var calendar
var report
var score
var xp_bar
var xp_label
var stats=[]
var nodes=[]
var detail
var selected=-1

func term_name(term):
	return "%d학년 %d학기" % [1+int(term/2.0),1+term%2]

func summary(done):
	var terms=[]
	var stats_total=[0,0,0]
	var day=0
	var credits=0
	var points=0.0
	for t in 5:
		var practice=0
		var exams=0
		var mid=done.has(t*35+32)
		var final_pass=done.has(t*35+34)
		for d in 5:
			var count=0
			for j in 6:
				if done.has(t*35+d*6+j): count+=1
			practice+=count
			if count==6:
				stats_total[2]+=1
				if day==t*5+d: day+=1
			if done.has(t*35+30+d): exams+=1
		stats_total[0]+=practice
		stats_total[1]+=exams
		var value=practice*2+exams*4+(8 if mid else 0)+(12 if final_pass else 0)
		var grade="진행 중"
		if mid and final_pass and value>=60:
			var band=mini(8,int((value-60)/5.0))
			grade=["D","D+","C","C+","B","B+","A","A+","A+"][band]
			points+=minf(4.5,1.0+band*0.5)
			credits+=3
		terms.append([value,grade,mid,final_pass])
	var xp=stats_total[0]*10+stats_total[1]*40
	return {"day":mini(day,24),"stats":stats_total,"terms":terms,"xp":xp,"level":1+int(xp/100.0),
		"credits":credits,"gpa":points*3/credits if credits else 0.0}

func build(host):
	var card=host.panel(host.transcript,954,64,300,584)
	calendar=host.words(card,"",18,16,266,18)
	calendar.modulate=Color("ffe1a3")
	report=host.words(card,"",18,53,266,16)
	score=host.words(card,"",18,86,266,15)
	score.modulate=Color("85dece")
	host.skin.rule(card,18,132,264,1)
	xp_label=host.words(card,"",18,143,264,16)
	xp_bar=host.skin.bar(card,18,180,264,6)
	xp_bar.max_value=100
	host.words(card,"스킬 트리   ·   선택 도전",18,198,264,18).modulate=Color("ffe1a3")
	for i in 3:
		var y=236+i*76
		stats.append(host.words(card,"",18,y,266,15))
		for j in 3:
			var b=host.button(card,"",18+90*j,y+32,84,inspect.bind(i*3+j))
			b.add_theme_font_size_override("font_size",14)
			b.size.y=36
			nodes.append(b)
	detail=host.words(card,"",18,473,264,15)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.size.y=100
	detail.vertical_alignment=VERTICAL_ALIGNMENT_TOP

func inspect(index):
	selected=index
	var i=int(index/3.0)
	var j=index%3
	if nodes[index].disabled: return
	detail.text="자유 실습실 F4   ·   "+QUESTS[i][j][0]+"\n"+QUESTS[i][j][1]
	for k in nodes.size():
		nodes[k].modulate=Color("ffdb89") if k==index else Color.WHITE

func refresh(data,page):
	var t=int(data.day/5.0)
	calendar.text="%s   ·   %d월 %d일" % [term_name(t),3 if t%2==0 else 9,1+data.day%5]
	var row=data.terms[page]
	report.text="선택 학기   %d점  %s   ·   %d학점" % [row[0],row[1],0 if row[1]=="진행 중" else 3]
	score.text="누적   %d학점   ·   평점 %s / 4.5" % [data.credits,"%.2f" % data.gpa if data.credits else "—"]
	xp_label.text="Lv. %d    ·    %s" % [data.level,"최고 레벨" if data.xp==2500 else "다음 레벨까지 %d XP" % (100-data.xp%100)]
	xp_bar.value=100 if data.xp==2500 else data.xp%100
	for i in 3:
		stats[i].text="%s  %d   ·   %s" % [TRACKS[i],data.stats[i],GOALS[i]]
		for j in 3:
			var b=nodes[i*3+j]
			b.disabled=data.stats[i]<LIMITS[i][j]
			b.text="%d 필요" % LIMITS[i][j] if b.disabled else QUESTS[i][j][0]
			b.modulate=Color.WHITE
	if selected>=0 and not nodes[selected].disabled: inspect(selected)
	else:
		selected=-1
		detail.text="열린 스킬을 눌러 도전을 확인하세요.\n학기별 중간·기말 통과와 60점 이상이면 3학점을 받아요. 재도전은 감점이 없어요."
