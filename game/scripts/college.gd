extends CanvasLayer

var host
var page=""
var name_box
var selected=0
var options=[]
var dialog
var speaker
var room
var popup
var prompt
var back_to=""
var back_pos
var campus_view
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
	if room:
		room.restore()
		room.queue_free()
		room=null
		host.hero.position=old_position
		host.hero.rotation.y=old_angle
		host.rig.sit(0.)
		host.camera.global_transform=campus_view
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
	if room:
		back_to=room.zone
		back_pos=host.hero.position if room.elapsed<0 else room.seat+Vector3(0,0,1.)
	leave()
	host.toggle()

func open(place):
	var origin=page
	if visible: leave()
	page=place
	host.hud.hide()
	show()
	if page=="profile":
		student_card()
		return
	old_position=host.hero.position
	old_angle=host.hero.rotation.y
	campus_view=host.camera.global_transform
	room=preload("res://scripts/interior.gd").new()
	host.add_child(room)
	room.build(host,"home" if page=="intro" else page)
	if origin=="hall" and place=="lobby":
		host.hero.position=room.position+Vector3(0,1.92,-2.81)
		host.hero.rotation.y=PI
	elif origin=="" and place=="street":
		host.hero.position=room.position+Vector3(0,0,-6.37)
		host.hero.rotation.y=PI
	room.follow()
	var names={"street":"대학가 거리","lobby":"공학관 1층 로비","home":"자취방","hall":"공학관 2층 복도","class":"강의실","lab":"컴퓨터 실습실"}
	var tag=host.panel(self,26,24,342,88)
	host.words(tag,names[room.zone]+"    /    "+["아침","오후","저녁"][host.period],18,8,306,20).modulate=Color("ffdf94")
	host.words(tag,"%d일차   ·   %s   /   실습 %d of 6" % [host.chapter()+1,host.levels[host.chapter()],host.passed(host.chapter())],18,43,302,16)
	host.button(self,"광장으로   Esc",1052,26,200,leave)
	prompt=host.button(self,"WASD 이동     ·     Tab 실습",381,639,518,interact)
	popup=host.panel(self,112,491,1056,183)
	speaker=host.words(popup,"",32,16,745,20)
	speaker.modulate=Color("ffce7c")
	dialog=host.words(popup,"",32,66,985,21)
	dialog.size.y=94
	dialog.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	host.button(popup,"닫기    F",865,12,160,dismiss)
	popup.hide()
	if place=="intro":
		show_message("입학 첫날   ·   새로 온 메시지","%s 학생, 입학을 축하해요! 지도 교수 한솔입니다. 오른쪽 문에서 F를 눌러 나와 대학가를 따라 정문으로 오세요. 집 컴퓨터에서도 바로 실습할 수 있어요." % host.profile.student)

func resume():
	var place=back_to
	back_to=""
	open(place)
	host.hero.position=back_pos
	room.follow()

func show_message(title,text):
	speaker.text=title
	dialog.text=text
	prompt.hide()
	popup.show()

func dismiss():
	popup.hide()
	prompt.show()

func interact():
	if not room or room.elapsed>=0: return
	if popup.visible:
		dismiss()
		return
	var action=room.nearby()
	if action.is_empty(): return
	match action[0]:
		"gate","plaza":
			leave()
			host.hero.position=Vector3(0,0,7.1 if action[0]=="gate" else -5.23)
			host.yaw=0.
			host.hero.rotation.y=0. if action[0]=="gate" else PI
		"info":
			show_message("공학관    /    층별 안내","중앙 계단을 올라가세요. 2층 왼쪽은 강의실, 가운데는 컴퓨터 실습실입니다.")
		"bed":
			show_message("침대   ·   잠깐 쉬기","잠깐 눈을 붙였다. 오늘은 ‘%s’까지 해 볼까?\n실습을 세 개 마치면 오후, 시험을 통과하면 저녁이 된다." % host.tasks[host.stage][0])
		"talk":
			if page=="class": show_message("한솔 교수",TIPS[host.chapter()])
			else: show_message("동기 유나",CHATS[host.chapter()])
		"pc":
			prompt.hide()
			room.sit(action)
		_: open(action[0])

func handle(event):
	if room and room.elapsed<0 and not popup.visible:
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			room.angle=clamp(room.angle-event.relative.x*.00005*host.preferences.values.sensitivity,-.54,.54)
		if event is InputEventMouseButton and event.pressed:
			if event.button_index==MOUSE_BUTTON_WHEEL_UP: room.distance=max(.69,room.distance-.06)
			if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: room.distance=min(1.15,room.distance+.06)
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_TAB:
		study()
	elif event.keycode==KEY_ESCAPE:
		if room and popup.visible: dismiss()
		else: leave()
	elif room and event.keycode==KEY_F: interact()
	else: return
	host.get_viewport().set_input_as_handled()

func advance(dt):
	if not room or popup.visible: return
	if room.elapsed>=0:
		if room.zoom_in(dt): study()
		return
	room.advance(dt)
	var action=room.nearby()
	prompt.text="F    "+action[1] if not action.is_empty() else "WASD 이동   ·   우클릭 시점   ·   F 대화/사용   ·   Tab 실습"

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
