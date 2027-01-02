extends CanvasLayer

var PROJECTS=[
	["카페 · 무료 쿠폰","잔 수 cups를 5로 나눈 몫과 나머지를 공백으로 구분해 출력하세요.","print(cups)",[["cups = 12","2 2"],["cups = 0","0 0"],["cups = 5","1 0"]],"print(cups//5, cups%5)"],
	["도서관 · 반납 관리","books는 책 이름 목록입니다. 중복을 제거하고 정렬한 목록을 출력하세요.","print(books)",[["books = ['B','A','B']","['A', 'B']"],["books = []","[]"],["books = ['C','C']","['C']"]],"print(sorted(set(books)))"],
	["회사 · 부서별 정산","rows의 (팀, 금액) 쌍 중 team의 합계만 출력하세요.","total = 0\nfor name, amount in rows:\n    pass\nprint(total)",[["rows, team = [('A',4),('B',8),('A',2)], 'A'","6"],["rows, team = [], 'A'","0"],["rows, team = [('B',5)], 'C'","0"]],"print(sum([a for n,a in rows if n==team]))"]]
var g
var body
var page=0
var cursor=0
var log_rows=[]
var source=""
var worker=Thread.new()
var text_box
var code
var tag
var task=0
var drafts={}
var levels=[]
const PRACTICE_START=20
var current=[]
var generating=""
var drill=0

func load_bank():
	if not levels.is_empty(): return
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://course/extension.txt"))
	PROJECTS.append_array(data[0])
	PROJECTS.append_array(data[1])
	PROJECTS.append_array(preload("res://scripts/storefront.gd").TASKS)
	levels=data[2]

func commission(index):
	open()
	if not visible: return
	task=170+index
	show_tab(4)

func difficulty(index):
	load_bank()
	return ["입문","기초","심화"][int(levels[index])]

func focus_unit():
	if worker.is_started(): return
	store_project()
	code=null
	drill=g.unit_for(recommendation) if recommendation>=0 else g.chapter()
	task=PRACTICE_START+drill*6
	show_tab(3)

func feedback():
	for line in code.text.split("\n"):
		if line.length()>79: return "긴 줄을 나눠 계산 과정을 보여 주세요."
		if line.begins_with("\t"): return "들여쓰기는 공백 네 칸으로 통일해 보세요."
		if line.contains("=") and not line.contains(" = ") and not ("==" in line or ">=" in line or "<=" in line or "!=" in line or "+=" in line or "-=" in line or "(" in line):
			return "대입 기호 양쪽에 공백을 넣어 보세요."
	return "이름만 읽어도 값의 의미를 알 수 있는지 확인해 보세요."

func variant():
	if worker.is_started(): return
	var p=PROJECTS[task]
	var key=p[3][0][0].split(" ")[0]
	var nums=[]
	for j in randi_range(3,6): nums.append(randi_range(1,9))
	var inputs={
		"a":str(nums), "t":"tuple("+str(nums)+")", "n":str(randi_range(3,12)),
		"d":"{'A': %d, 'B': %d}" % [nums[0],nums[1]],
		"s":"'"+["Seoul","Busan","Tokyo","Paris","London","Incheon"].pick_random()+str(nums[0])+"'",
		"cups":str(randi_range(14,99)), "books":"['B','K','B','A', '%d']" % nums[0],
		"rows,":"[('A',%d),('B',%d),('A',%d)], 'A'" % [nums[0],nums[1],nums[2]]
	}
	if not inputs.has(key): return
	generating=p[3][0][0].split(" = ")[0]+" = "+inputs[key]
	tag.text="새 입력과 정답을 계산하는 중…"
	start(g.evaluate.bind(generating+"\n"+p[4]))

func use_variant(report):
	var input_line=generating
	generating=""
	code.editable=true
	if report.has("error"):
		tag.text="입력 생성 실패 · 기존 입력을 유지합니다."
		return
	var pool=PROJECTS[task][3].duplicate()
	pool.shuffle()
	current=[[input_line,report.text],pool[0],pool[1]]
	if current[0][1]==current[1][1] and current[1][1]==current[2][1]:
		for row in pool:
			if row[1]!=current[0][1]:
				current[2]=row
				break
	show_prompt()

func show_prompt():
	var p=PROJECTS[task]
	var title=p[0] if page!=3 else g.levels[drill]+" · "+p[0]
	var count=20 if page==2 else 6
	var index=task if page==2 else (task-PRACTICE_START)%6
	tag.text="%s    ·    %d / %d    %s" % [title,index+1,count,"✓ 통과" if task in g.town.data.training else ""]
	if page==4: tag.text=title+("   ·   완료한 의뢰" if task in g.town.data.training else "   ·   보상 12,000원")
	text_box.text=p[1]+"\n\n자동 입력 · 직접 쓰지 마세요\n"+current[0][0]+"\n기대 출력   "+current[0][1]+"\n\n세 입력으로 검사합니다. 첫 통과 보상은 저장되며 초안은 이번 실행 동안 유지됩니다."
var guided=false
var recommendation=-1
const MINI=[
	"print('A', 'B')  →  A B  ·  쉼표 사이에는 공백이 들어가요.",
	"x = 2 다음에 x = x + 3을 실행하면 x는 5로 바뀌어요.",
	"7 // 3은 몫 2, 7 % 3은 나머지 1이에요.",
	"x >= 3은 3도 포함해요. x > 3과 비교해 보세요.",
	"range(2, 5)는 2, 3, 4까지만 반복해요.",
	"'code'[1:3]은 'od'예요. 끝 위치는 제외해요.",
	"' Hi '.strip().lower()는 양끝을 정리한 뒤 'hi'가 돼요.",
	"길이가 3이면 마지막 위치는 2 또는 -1이에요.",
	"b = a는 같은 목록을 가리켜요. b = a[:]는 복사해요.",
	"누적 합계는 for문 전에 한 번만 0으로 두세요.",
	"a, b = b, a는 두 값을 한 번에 맞바꿔요.",
	"len(set([2, 2, 4]))는 서로 다른 값의 수 2예요.",
	"빈 사전에서 get('수량', 0)은 오류 없이 0을 줘요.",
	"items()의 각 쌍은 키가 먼저, 값이 두 번째예요.",
	"'-'.join(['a','b'])는 'a-b'가 돼요.",
	"while n > 0에서는 n이 실제로 줄어드는지 살펴보세요.",
	"함수 정의는 준비 단계예요. 이름 뒤에 괄호를 붙여 호출해요.",
	"return 다음 줄은 실행되지 않아요. 반복 안에서 위치를 확인하세요.",
	"f'{3:02d}'는 두 자리 숫자 '03'을 만들어요.",
	"[x*x for x in [2,3]]은 [4,9]예요.",
	"sorted는 원본을 유지하고 새 목록을 만들어요.",
	"zip은 가장 짧은 목록이 끝나면 멈춰요.",
	"math.sqrt(16)은 정수 4와 출력 모양이 다른 4.0이에요.",
	"두 객체가 서로 다른 값을 가지려면 self에 저장하세요.",
	"객체 두 개를 만든 뒤 하나만 수정해 다른 쪽도 바뀌는지 확인하세요."
]
var previous
var following
var close_button

func setup(host):
	g=host
	layer=7
	var bg=g.ui(self,ColorRect.new(),0,0,1280,720)
	bg.color=Color("04101eee")
	var sheet=g.panel(bg,55,34,1170,652)
	for j in 3: g.button(sheet,["학습 분석","한 줄 실행","응용 프로젝트"][j],28+j*222,20,208,show_tab.bind(j))
	g.button(sheet,"취약 단원 훈련",694,20,219,focus_unit)
	close_button=g.button(sheet,"돌아가기   Esc",936,20,206,close)
	body=g.panel(sheet,25,89,1120,537)
	hide()

func open():
	if g.job.is_started(): return
	g.commit_input()
	g.suggestions.hide()
	g.editor.release_focus()
	source=g.editor.text
	log_rows=[]
	cursor=0
	show()
	show_tab(0)

func close():
	if worker.is_started(): return
	store_project()
	hide()
	if g.lesson.visible: g.editor.grab_focus()


func store_project():
	if page>=2 and is_instance_valid(code):
		if code.has_ime_text(): code.apply_ime()
		drafts[task]=code.text

func prose(x,y,w,h):
	var n=g.ui(body,RichTextLabel.new(),x,y,w,h)
	n.add_theme_font_override("normal_font",g.font)
	n.add_theme_font_size_override("normal_font_size",17)
	n.selection_enabled=true
	return n

func show_tab(i):
	if worker.is_started(): return
	load_bank()
	store_project()
	for node in body.get_children():
		body.remove_child(node)
		node.queue_free()
	code=null
	page=i
	if i==2 and task>=PRACTICE_START: task=0
	if i==0:
		analysis_view()
		return
	code=g.ui(body,CodeEdit.new(),24,70,572,357,17)
	g.style_editor(code)
	text_box=prose(618,77,474,349)
	tag=g.words(body,"",26,13,1060,18)
	tag.modulate=Color("8de4ce")
	if i==1:
		code.editable=false
		code.text=source
		previous=g.button(body,"← 이전",24,457,180,step.bind(-1))
		following=g.button(body,"다음 →",218,457,180,step.bind(1))
		g.words(body,"실행 직전 상태  ·  같은 #번호는 같은 자료  ·  최대 100단계",428,464,662,16)
		if log_rows.is_empty():
			tag.text="현재 코드 실행 중…"
			start(g.evaluate.bind(source,true))
		else: step(0)
	else:
		var p=PROJECTS[task]
		code.text=drafts.get(task,p[2])
		current=p[3].slice(0,3)
		show_prompt()
		if i==3:
			var pick=g.ui(body,OptionButton.new(),746,8,339,48,17)
			for title in g.levels: pick.add_item(title)
			pick.selected=drill
			pick.item_selected.connect(func(unit): change_project(PRACTICE_START+unit*6-task))
		elif i==2:
			var pick=g.ui(body,OptionButton.new(),746,8,339,48,17)
			for row in PROJECTS.slice(0,PRACTICE_START): pick.add_item(row[0])
			pick.selected=task
			pick.item_selected.connect(func(idx): change_project(idx-task))
		if i==4:
			g.button(body,"매장으로 돌아가기",24,457,380,close)
		else:
			g.button(body,"이전 과제",24,457,184,change_project.bind(-1))
			g.button(body,"다음 과제",222,457,184,change_project.bind(1))
		g.button(body,"세 입력 검사",420,457,209,check)
		g.button(body,"풀이 보기",646,457,182,solution)
		g.button(body,"입력 변형",842,457,245,variant)

func start(callable):
	if worker.start(callable)!=OK:
		generating=""
		tag.text="실행을 시작하지 못했어요."
		return
	close_button.disabled=true
	code.editable=false

func change_project(delta):
	if worker.is_started(): return
	store_project()
	code=null
	if page==2: task=posmod(task+delta,PRACTICE_START)
	else:
		task=PRACTICE_START+posmod(task-PRACTICE_START+delta,150)
		drill=int((task-PRACTICE_START)/6.)
	show_tab(page)

func solution():
	if not worker.is_started(): text_box.text=PROJECTS[task][1]+"\n\n"+PROJECTS[task][4]

func check():
	if worker.is_started(): return
	store_project()
	tag.text="검사 중…"
	start(g.town.model.grade.bind(g,[null,null,null,null,null,[],current],code.text))

func step(delta):
	if log_rows.is_empty(): return
	cursor=clampi(cursor+delta,0,log_rows.size()-1)
	var row=log_rows[cursor]
	for n in code.get_line_count(): code.set_line_background_color(n,Color.TRANSPARENT)
	var line=clampi(int(row[0])-1,0,code.get_line_count()-1)
	code.set_line_background_color(line,Color("236864"))
	code.set_caret_line(line)
	code.center_viewport_to_caret()
	tag.text="%d / %d    ·    %s    ·    %d행 %s" % [cursor+1,log_rows.size(),row[1],line+1,"종료 후" if row[2]=="return" else "실행 전"]
	previous.disabled=cursor==0
	following.disabled=cursor==log_rows.size()-1
	var changes=[]
	for item in row[3]:
		var same=cursor>0 and item in log_rows[cursor-1][3]
		changes.append(("     " if same else "＋  ")+item)
	text_box.text="현재 범위 변수  ·  최대 8개  ·  ＋ 새 값\n\n"+("아직 변수가 없어요." if changes.is_empty() else "\n".join(changes))+"\n\n최근 출력\n"+row[4]

func _process(_dt):
	if not worker.is_started() or worker.is_alive(): return
	var report=worker.wait_to_finish()
	close_button.disabled=false
	if generating!="":
		use_variant(report)
		return
	if page==1:
		log_rows=report.get("steps",[])
		if log_rows.is_empty():
			tag.text="실행 과정을 만들 수 없어요."
			text_box.text=report.get("error","입력한 코드를 확인해 주세요.")
		else: step(0)
	else:
		code.editable=true
		var bonus=0
		if report.ok and task not in g.town.data.training:
			g.town.data.training.append(task)
			bonus=g.town.model.training_pay(task)
			if not g.save_progress():
				g.town.data.training.erase(task)
				bonus=-1
			g.town.sync()
			if page==4 and g.life.room and g.life.room.venue: g.life.room.venue.update_sign()
		tag.text=PROJECTS[task][0]+"   ·   %d / 3 일치" % report.matches
		if bonus>0: tag.text+="   +%d원" % bonus
		elif bonus<0: tag.text+="   저장 실패 · 재시도해 주세요"
		text_box.text=PROJECTS[task][1]+"\n\n"+report.error
		for j in report.rows.size():
			var sample=current[j]
			text_box.text+="\n"+sample[0]+"\n기대 "+sample[1]+"   /   내 출력 "+report.rows[j][0]+"\n"

		text_box.text+="\n읽기 쉬운 코드   ·   "+feedback()

func analysis_view():
	var plan=g.review_plan()
	var ranks=[]
	for unit in g.levels.size():
		var count=0
		var wrong=0
		var pending=0
		for idx in g.attempts:
			if g.unit_for(idx)!=unit: continue
			count+=g.attempts[idx]
			wrong+=maxi(0,g.attempts[idx]-(1 if idx in g.completed else 0))
			if idx in g.missed: pending+=1
		if count: ranks.append([unit,wrong,count,pending])
	ranks.sort_custom(func(a,b): return a[3]>b[3] if a[3]!=b[3] else a[1]>b[1])
	var summary=prose(32,35,498,385)
	summary.text="복습 우선순위    /    미해결 → 재시도 순\n\n"
	for row in ranks.slice(0,8):
		summary.text+="%s   ·   %d회 제출   ·   미해결 %d   ·   추가 시도 %d\n\n" % [g.levels[row[0]],row[2],row[3],row[1]]
	if ranks.is_empty(): summary.text+="문제를 제출하면 단원별 기록이 여기에 쌓입니다."
	var info=prose(562,35,516,386)
	var unit=g.chapter()
	recommendation=-1
	if not plan.is_empty(): recommendation=plan.index
	else:
		for idx in g.attempts:
			if idx in g.completed and g.attempts[idx]>1 and (recommendation<0 or g.attempts[idx]>g.attempts[recommendation]): recommendation=idx
		if recommendation<0:
			for day in g.levels.size():
				for j in 6:
					var idx=g.first_of(day)+j
					if idx not in g.completed:
						recommendation=idx
						break
				if recommendation>=0: break
	info.text="오늘의 개념   /   "+g.levels[unit]+"\n\n"+g.concepts[unit]+"\n"+MINI[unit]+"\n\n"
	if not plan.is_empty():
		info.text+="추천 복습   ·   "+g.tasks[plan.index][0]+"\n같은 단원에 오답이 %d개 남았어요." % plan.count
	elif recommendation>=0: info.text+=("재시도 복습" if recommendation in g.completed else "다음 실습")+"   ·   "+g.tasks[recommendation][0]
	else: info.text+="미해결 오답이 없어요. 응용 프로젝트에서 배운 내용을 활용해 보세요."
	info.text+="\n\n도움 모드는 실습 시작 시 개념을 보여주고 두 번 틀리면 접근 방법을 함께 안내해요. 시험의 채점 기준은 같습니다."
	g.button(body,"추천 문제 풀기",28,455,271,review).disabled=recommendation<0
	g.button(body,"도움 모드   "+("켜짐" if guided else "꺼짐"),565,455,271,toggle_help)

func review():
	close()
	if recommendation>=0: g.go_to(recommendation)

func toggle_help():
	guided=not guided
	show_tab(0)
	if guided and not g.playground and not g.is_exam(): g.output.text=g.concepts[g.chapter()]

func _exit_tree():
	if worker.is_started(): worker.wait_to_finish()
