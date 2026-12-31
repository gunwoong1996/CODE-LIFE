extends CanvasLayer

var host
var page=""
var name_box
var selected=0
var options=[]
var dialog
var speaker
var notice
var old_angle=0.
var old_position=Vector3.ZERO
const TIPS=[
	"print() 안에 따옴표로 감싼 문장을 넣어 보렴.",
	"변수는 이름표란다. 왼쪽에 이름, 오른쪽에 값을 써 봐.",
	"곱셈은 * 기호를 써. 괄호 안의 식이 먼저 계산된단다.",
	"if 조건 뒤에는 콜론을 붙이고 다음 줄을 들여 써 보렴.",
	"range(3)은 0, 1, 2를 차례대로 건네준단다."
]
const CHATS=[
	"나도 처음엔 따옴표를 빼먹었어. 같이 첫 인사부터 해 볼까?",
	"난 내 이름을 변수에 담아 봤어. 값을 바꾸면 인사말도 바뀌더라!",
	"매점에서 빵 세 개 살 때 얼마인지 코드로 계산해 봤어.",
	"오늘은 비가 오면 우산을 챙기는 프로그램을 만들고 싶어.",
	"벌써 마지막 수업이야. 반복문으로 우리 반 전원에게 인사를 보내자!"
]

func setup(game):
	host=game
	layer=5
	hide()

func leave():
	if page=="profile":
		host.hero.rotation.y=old_angle
		host.hero.position=old_position
		host.rig.uniform(host.profile.style)
	if is_instance_valid(name_box): name_box.release_focus()
	name_box=null
	for child in get_children():
		remove_child(child)
		child.queue_free()
	options.clear()
	page=""
	hide()
	host.hud.show()

func study():
	leave()
	host.toggle()

func open(place):
	if visible: leave()
	page=place
	host.hud.hide()
	show()
	if page=="profile":
		student_card()
		return
	var art=preload("res://scripts/interior.gd").new()
	art.lab=page=="lab"
	art.period=host.period
	add_child(art)
	var monitor=Button.new()
	monitor.flat=true
	monitor.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	monitor.tooltip_text="컴퓨터로 실습 시작 (Tab)"
	monitor.pressed.connect(study)
	host.ui(self,monitor,466,158,342,217)
	var tag=host.panel(self,54,40,402,94)
	var location="파이썬 실습실" if art.lab else "나의 자취방"
	host.words(tag,"%s    /    %d일차    ·    %s" % [location,host.chapter()+1,["아침","오후","저녁"][host.period]],22,10,365,20).modulate=Color("ffe1a3")
	host.words(tag,"%s    ·    %s    /    실습 %d of 6" % [host.profile.student if host.profile.student else "신입생",host.levels[host.chapter()],host.passed(host.chapter())],22,48,365,16)
	host.button(self,"광장으로   Esc",1032,44,190,leave)
	var box=host.panel(self,64,470,1152,214)
	speaker=host.words(box,"",32,16,1000,20)
	speaker.modulate=Color("ffce7c")
	dialog=host.words(box,"",32,57,1084,21)
	dialog.size.y=76
	dialog.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	host.button(box,"교수님께 질문",32,141,213,talk.bind(0))
	host.button(box,"동기와 이야기",259,141,216,talk.bind(1))
	host.button(box,"자취방으로" if art.lab else "실습실로",490,141,220,open.bind("home" if art.lab else "lab"))
	host.button(box,"컴퓨터로 실습 시작     Tab",727,141,390,study)
	if place=="intro":
		speaker.text="입학 첫날   ·   새로 온 메시지"
		dialog.text="%s 학생, 입학을 축하해요! 저는 지도 교수 한솔입니다. 실습실 컴퓨터에 첫 과제를 올려 뒀어요. 막히면 언제든 질문해요." % host.profile.student
	elif art.lab: talk(0)
	else:
		speaker.text="책상 위의 학습 노트"
		dialog.text=["오늘의 과제는 ‘%s’. 수업 전에 동기 유나에게 연락해 볼까?" % host.tasks[host.stage][0],"실습을 세 개 이상 풀었다. 여섯 개를 끝내면 시간표에서 시험을 볼 수 있다.","시험을 통과했다! 오늘 쓴 코드를 복습하거나 시간표에서 다른 수업을 골라 보자."][host.period]

func talk(who):
	speaker.text="한솔 교수   ·   오늘의 조언" if who==0 else "동기 유나   ·   학과 채팅"
	dialog.text=(TIPS if who==0 else CHATS)[host.chapter()]

func student_card():
	old_angle=host.hero.rotation.y
	old_position=host.hero.position
	host.hero.position=Vector3(-1.65,0,6)
	host.rig.stride=0.
	host.animate(0.,0.,false)
	host.hero.rotation.y=PI+.10
	host.preview_camera()
	var card=host.panel(self,70,95,538,532)
	host.words(card,"CODE LIFE     /     학생증",39,30,456,24).modulate=Color("ffdc92")
	host.words(card,"컴퓨터공학과    ·    1학기",40,79,448,18)
	name_box=host.ui(card,LineEdit.new(),40,142,456,58,22)
	name_box.max_length=12
	name_box.placeholder_text="학생 이름 또는 별명 (최대 12자)"
	name_box.text=host.profile.student
	name_box.grab_focus()
	host.words(card,"교복 색상",40,224,428,18)
	for i in 3:
		options.append(host.button(card,["바다","단풍","제비꽃"][i],40+i*156,270,144,choose.bind(i)))
	choose(host.profile.style)
	notice=host.words(card,"학생 정보는 저장 파일에 함께 기록돼요.",40,342,460,17)
	host.button(card,"광장으로   Esc",40,420,190,leave)
	host.button(card,"입학하기" if host.profile.student.is_empty() else "학생증 저장",244,420,252,register_student)

func choose(index):
	selected=index
	host.rig.uniform(index)
	for i in 3:
		options[i].text=("✓  " if selected==i else "")+["바다","단풍","제비꽃"][i]

func register_student():
	var student=name_box.text.strip_edges()
	if student.is_empty():
		notice.text="이름이나 별명을 한 글자 이상 적어 주세요."
		return
	var old=host.profile
	host.profile={"student":student,"style":selected}
	if not host.save_progress():
		host.profile=old
		notice.text="저장할 수 없어요. 저장 공간을 확인하세요."
		return
	leave()
	if old.student.is_empty(): open("intro")
