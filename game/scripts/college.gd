extends CanvasLayer

var host
var page=""
var name_box
var selected=0
var options=[]
var dialog
var portrait
var speaker
var room
var popup
var prompt
var back_to=""
var back_pos
var back_view
var campus_view
var notice
var old_angle=0.
var old_position=Vector3.ZERO
var replies=[]
const EPISODES=["첫 인사","이름표","간식 예산","비 오는 날","마지막 리허설"]
const BRIEF=[
	"축제 날 길을 잃은 신입생에게 가장 먼저 무슨 말을 건넬까? 유나와 정문 전광판의 첫 문장을 정해 보렴.",
	"어제 정한 인사말, 학과마다 다시 작성할 필요는 없겠지? 학과 이름만 바꿀 수 있게 만들어 보자.",
	"축제 준비팀이 간식비를 물어왔어. 한 봉지 가격과 인원수를 알면 필요한 예산이 나오겠지?",
	"행사 당일 비가 올 수도 있대. 날씨에 따라 광장과 공학관 중 한 곳을 안내해 주자.",
	"오늘은 최종 리허설이야. 신입생이 늦게 와도 안내를 볼 수 있게 문장을 여러 번 보여 주면 어떨까?"
]
const WORKSHOP=[
	"안내 문구를 소리 내 읽어 보렴. 글자 한 칸 때문에 ‘입구’와 ‘출구’가 붙어 읽히는 실수를 잡을 수 있어.",
	"담당자가 바뀌어도 한 군데만 고치면 되도록 이름은 변수에 담자. 안내문이 길수록 효과가 커진단다.",
	"주문한 빵의 수와 실제 받은 수를 따로 적어 두자. 두 수의 차를 구하면 빠진 수량이 보여.",
	"날씨가 바뀌는 순간에도 안내는 하나만 보여야 해. 비가 올 때와 그쳤을 때를 각각 시험해 보렴.",
	"한 번만 읽을 사람을 위해 마지막 안내 뒤에도 첫 문장이 제대로 이어지는지 확인해 보자."
]
const LETTERS=[
	"내가 첫날 정문에서 한참 헤맸거든. 첫 줄에 ‘잘 찾아왔어!’라고 쓰면 어때?",
	"미술학과 친구도 우리 전광판을 쓰고 싶대! 학과 이름을 담아 둘 변수 이름을 같이 정해 줄래?",
	"준비팀은 여덟 명인데 빵은 일곱 개야. 아, 또 나를 빼고 셌네. 간식비 계산부터 다시 해 볼까?",
	"빗방울이 떨어져! 광장 무대가 공학관으로 옮겨지면 정문에서 바로 알려 주자.",
	"처음 정문에서 만나던 날 기억나? 내일은 우리가 새로 온 친구들한테 길을 알려 주는 거야."
]
const NOTES=[
	"좋아. 난 그 아래에 ‘공학관은 광장 건너편’이라고 쓸게. 이제 나처럼 헤매진 않겠지?",
	"department라고 적어 두니까 다른 친구도 바로 알아보네. 내 이름도 담당자 칸에 넣어 줘!",
	"빵 한 개가 1,200원이니까 여덟 개면 9,600원! 남는 돈으로 안내판에 붙일 별 스티커를 사자.",
	"비가 그쳤을 때도 시험해 보자. 그때는 다시 광장이라고 나와야 하니까.",
	"전광판이 한 바퀴 돌 때마다 첫 줄에서 내가 웃게 돼. ‘잘 찾아왔어!’ 그 말, 나한테도 꼭 필요했거든."
]
const DONE=[
	"첫 줄에 불이 들어왔어. 정문 앞에서 누군가 손을 흔들었어!",
	"이제 다른 학과에서도 이름표만 바꿔서 쓸 수 있어.",
	"간식 예산표를 붙였어. 이번엔 준비팀 모두가 빵을 받았대.",
	"비가 오자 안내 장소가 바뀌었어. 우산을 쓴 친구들이 바로 공학관으로 향했어.",
	"마지막 안내 문장이 끝나고 다시 첫 인사가 나타났어."
]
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
		room.hide()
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
		host.town.look()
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
		back_view=Vector3(room.angle,room.elevation,room.distance)
		back_pos=host.hero.position if room.elapsed<0 else room.seat+Vector3(0,0,1.)
	leave()
	host.toggle()

var street_return={}
var offer=false
var dialog_action

func return_to_door(origin):
	var door=origin.replace("shop","store")
	for action in room.actions:
		if action[0]!=door: continue
		var p=action[2]
		var outward=Vector3(-sign(p.x),0,0) if page=="street" else Vector3(0,0,-sign(p.z))
		host.hero.position=room.position+p+outward*.23
		host.hero.rotation.y=atan2(-outward.x,-outward.z)
		return

func open(place):
	var origin=page
	if origin=="city" and (place.begins_with("venue") or place.begins_with("foyer") or place=="studio"):
		street_return={"clear":room.city.clear_arrival,"clock":room.city.clock,"season":room.city.season,"target":room.city.target,"angle":room.angle,"distance":room.distance,"elevation":room.elevation}
	offer=false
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
	if place=="street" and (origin.begins_with("shop") or origin=="home"):
		return_to_door(origin)
	elif place=="city" and (origin.begins_with("venue") or origin.begins_with("foyer") or origin=="studio"):
		return_to_door(origin)
		if street_return:
			room.angle=street_return.angle
			room.distance=street_return.distance
			room.elevation=street_return.elevation
			room.city.clear_arrival=street_return["clear"]
			room.city.clock=street_return.clock
			room.city.season=street_return.season
			room.city.slot=-1
			room.city.target=street_return.target
			room.city.advance(0.)
	elif origin=="hall" and place=="lobby":
		host.hero.position=room.position+Vector3(0,1.92,-2.81)
		host.hero.rotation.y=PI
	elif origin=="city" and place=="street":
		host.hero.position=room.position+Vector3(0,0,6.84)
	elif origin=="street" and place=="city":
		host.hero.position=room.position+Vector3(0,0,16)
	elif origin=="" and place=="street":
		room.angle=PI
		host.hero.position=room.position+Vector3(0,0,-6.37)
		host.hero.rotation.y=PI
	room.follow()
	var names={"city":"도심","office":"회사 사무실","street":"대학가 거리","lobby":"공학관 1층 로비","home":"자취방","hall":"공학관 2층 복도","class":"강의실","lab":"컴퓨터 실습실"}
	if room.headquarters: names[room.zone]="대표실" if place=="executive" else "나의 회사"
	if room.venue: names[room.zone]=room.venue.NAMES[room.venue.id]
	if room.workplace: names[room.zone]=room.workplace.title
	if room.zone=="home" and 9 in host.town.data.active: names.home="바다 전망 스튜디오"
	var tag=host.panel(self,26,24,342,101)
	host.skin.bar(tag,18,84,305).value=host.passed(host.chapter())
	var clock_label=host.words(tag,names[room.zone]+"    /    "+["아침","오후","저녁"][host.period],18,8,306,20)
	clock_label.modulate=Color("ffdf94")
	host.words(tag,"%d일차   ·   %s   /   실습 %d of 6" % [host.chapter()+1,host.levels[host.chapter()],host.passed(host.chapter())],18,43,302,16)
	if page.begins_with("shop") or page=="home": host.button(self,"대학가로   Esc",1052,26,200,host.travel.bind(open.bind("street")))
	elif room.venue or page.begins_with("foyer") or page=="studio": host.button(self,"도심으로   Esc",1052,26,200,host.travel.bind(open.bind("city")))
	else: host.button(self,"광장으로   Esc",1052,26,200,host.travel.bind(leave))
	prompt=host.button(self,"WASD 이동     ·     Tab 실습",381,639,518,interact)
	if room.city: room.city.hud(self,clock_label)
	if place=="street": host.local_map(self,94)
	replies.clear()
	popup=host.panel(self,112,411,1056,263)
	popup.get_theme_stylebox("panel").bg_color=Color("0d2233fa")
	portrait=host.skin.badge(popup,"letter",53,37,1.33)
	host.skin.rule(popup,32,69,990,1)
	speaker=host.words(popup,"",92,19,745,20)
	speaker.modulate=Color("ffce7c")
	dialog=host.words(popup,"",33,78,985,20)
	dialog.size.y=91
	dialog.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	dialog.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	dialog_action=host.button(popup,"닫기    F",865,12,160,interact)
	replies.append(host.button(popup,"축제 준비    1",32,184,218,answer.bind(0)))
	replies.append(host.button(popup,"수업 이야기    2",261,184,225,answer.bind(1)))
	replies.append(host.button(popup,"다시 듣기    3",497,184,218,answer.bind(2)))
	replies.append(host.button(popup,"개인 이야기    4",726,184,296,answer.bind(3)))
	if room.headquarters: room.headquarters.hud(self)
	if place in ["home","intro"]: host.journey.attach_home(self)
	if place=="home": host.button(self,"창업 · 회사",839,26,195,host.town.open.bind(13))
	if room.workplace: room.workplace.hud(self)
	if place=="street": host.button(self,"도심 이동",850,26,188,host.travel.bind(open.bind("city")))
	if place=="office": host.button(self,"업무와 급여",850,26,188,host.town.open.bind(8))
	if place=="lab": host.button(self,"축제 운영실",850,26,188,host.festival.open)
	popup.hide()
	if place=="intro":
		show_message("입학 첫날   ·   새로 온 메시지","%s 학생, 입학을 축하해요! 지도 교수 한솔입니다. 위쪽 추천 목표를 누르면 첫 실습으로 바로 갈 수 있어요. 자유롭게 둘러보려면 오른쪽 문에서 F를 눌러 대학가로 나가세요." % host.profile.student)

func resume():
	var place=back_to
	back_to=""
	open(place)
	host.hero.position=back_pos
	room.angle=back_view.x
	room.elevation=back_view.y
	room.distance=back_view.z
	room.follow()

func show_message(title,text):
	dialog_action.text="의뢰 열기   F" if offer else "닫기    F"
	portrait.kind="letter"
	portrait.queue_redraw()
	for reply in replies:
		reply.visible=false
		host.skin.decorate(reply,"plain")
	popup.position.y=491
	popup.size.y=183
	speaker.text=title
	dialog.text=text
	prompt.hide()
	popup.show()

func story():
	var unit=host.chapter()
	var professor=page=="class"
	var who="한솔 교수" if professor else "동기 유나"
	if unit>=5:
		var note="이번 평가는 힌트 없이 도전해 보자!" if host.is_exam() else host.concepts[unit]
		show_message(who+"    /    "+host.levels[unit],note)
		portrait.kind="professor" if professor else "yuna"
		portrait.queue_redraw()
		show_choices()
		return
	var title="%s    /    축제 전광판 %d화   ·   %s" % [who,unit+1,EPISODES[unit]]
	var greeting=(BRIEF if professor else LETTERS)[unit]
	if host.completed.has(30+unit):
		greeting=DONE[unit]
		if exam_count()==5:
			greeting="축제 개막    ·    "+("다섯 수업에서 배운 걸 모두 썼구나. 저기 첫 인사를 보고 웃는 학생이 보이니?" if professor else "전광판에 우리 이름이 떴어! "+(host.profile.student if host.profile.student else "너")+" 덕분에 첫날의 내가 환영받은 기분이야.")
	elif host.passed(unit)==6:
		greeting="연습이 끝났어. 시간표에서 단원 시험에 도전해 봐. 통과하면 전광판에 별이 하나 켜져!"
	elif host.period==1:
		greeting="벌써 오후네. "+greeting
	show_message(title,greeting)
	portrait.kind="professor" if professor else "yuna"
	portrait.queue_redraw()
	show_choices()

func show_choices():
	popup.position.y=411
	popup.size.y=263
	for reply in replies: reply.show()
	replies[3].text="개인 이야기   %d/3    4" % host.festival.data.bond[0 if page=="class" else 1]

func exam_count():
	var count=0
	for i in 5:
		if host.completed.has(30+i): count+=1
	return count

func answer(index):
	for i in replies.size(): host.skin.decorate(replies[i],"selected" if index==i else "plain")
	var unit=host.chapter()
	if index==3:
		var person=0 if page=="class" else 1
		dialog.text=host.festival.talk(person)
		speaker.text=("한솔 교수" if person==0 else "동기 유나")+"    /    개인 이야기   ·   친밀도 %d/3" % host.festival.data.bond[person]
		replies[3].text="개인 이야기   %d/3    4" % host.festival.data.bond[person]
	elif index==2:
		story()
	elif unit>=5:
		dialog.text=host.festival.board()+"   ·   광장이나 실습실에서 축제 운영실을 열어 봐." if index==0 else host.concepts[unit]
	elif index==0:
		var line=WORKSHOP[unit] if page=="class" else NOTES[unit]
		if page=="class": line+="  "+("시험 통과를 축하해!" if host.completed.has(30+unit) else "전광판은 실습실 앞쪽에서 확인할 수 있어.")
		dialog.text="전광판 별   %d / 5\n%s" % [exam_count(),line]
	else:
		dialog.text=(TIPS if page=="class" else CHATS)[unit]

func dismiss():
	offer=false
	dialog_action.text="닫기    F"
	popup.hide()
	prompt.show()

func interact():
	if not room or room.elapsed>=0: return
	if room.headquarters and room.headquarters.investor.visible: return
	if room.workplace and room.workplace.panel.visible: return
	if popup.visible:
		var accepted=offer
		dismiss()
		if accepted: host.coach.commission(room.venue.id)
		return
	var action=room.nearby()
	if action.is_empty(): return
	match action[0]:
		"contact3","contact4","contact5": host.town.contacts.meet(host.town,int(action[0].right(1)))
		"staff0","staff1","staff2","investor": room.headquarters.interact(action[0])
		"jobs": host.town.open(7)
		"commission":
			var shop=room.venue
			offer=true
			show_message(shop.KEEPERS[shop.id],shop.NOTES[shop.id]+"\nF   "+("의뢰 복습" if shop.FIRST+shop.id in host.town.data.training else "의뢰 시작   ·   12,000원")+"      Esc   나중에")
		"browse":
			var shop=room.venue
			show_message(shop.STOCK[shop.id],["예약 도서는 중복 없이 코드 순으로 정리해요.","꽃 세 송이가 한 다발이에요. 남는 꽃은 다음 주문에 써요.","한 종류당 두 개까지 팔고 나머지는 기부해요."][shop.id])
		"homes": host.town.open(1,4)
		"store0","store1","store2","store3","store4":
			host.travel(open.bind("shop"+action[0].right(1)))
		"counter","receipt","customer","apply","enter","brief","review","pair","raise":
			room.workplace.action(action[0])
		"gate","plaza":
			host.travel(func():
				leave()
				host.hero.position=Vector3(0,0,7.1 if action[0]=="gate" else -5.23)
				host.yaw=0.
				host.hero.rotation.y=0. if action[0]=="gate" else PI)
		"info":
			show_message("공학관    /    층별 안내","중앙 계단을 올라가세요. 2층 왼쪽은 강의실, 가운데는 컴퓨터 실습실입니다.")
		"bed":
			show_message("침대   ·   잠깐 쉬기","잠깐 눈을 붙였다. 오늘은 ‘%s’까지 해 볼까?\n실습을 세 개 마치면 오후, 시험을 통과하면 저녁이 된다." % host.tasks[host.stage][0])
		"talk":
			if room.zone=="office":
				var career=host.town.data.career
				var company=host.town.Career.FIRMS[career.job-1]
				var next="모든 프로젝트를 마쳤어요. 팀장 승진을 축하해요!"
				for j in 3:
					var i=career.job*3+j
					if i not in career.passed:
						next=host.town.Career.TASKS[i][0]+"   ·   "+host.town.Career.TASKS[i][5]
						break
				show_message(company[3]+" 선배   /   "+company[0],company[5]+"\n"+next)
			else: story()
		"pc":
			if room.zone=="office":
				host.town.open(8)
				return
			prompt.hide()
			room.sit(action)
		_: host.travel(open.bind(action[0]))

func handle(event):
	if room and room.headquarters and room.headquarters.investor.visible:
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE: room.headquarters.investor.hide()
		return
	if room and room.workplace and room.workplace.panel.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_ESCAPE: room.workplace.panel.hide()
			elif event.keycode in [KEY_1,KEY_2,KEY_3]: room.workplace.choose(event.keycode-KEY_1)
			host.get_viewport().set_input_as_handled()
		return
	if room and room.city:
		if event is InputEventKey and event.pressed and not event.echo and (event.keycode==KEY_M or (event.keycode==KEY_ESCAPE and room.city.menu.visible)):
			room.city.menu.visible=not room.city.menu.visible
			host.get_viewport().set_input_as_handled()
			return
		if room.city.menu.visible: return
	if room and room.elapsed<0 and not popup.visible:
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			var turn=event.relative*.00005*host.preferences.values.sensitivity
			if room.zone in ["street","city"]:
				room.angle=wrapf(room.angle-turn.x,-PI,PI)
				room.elevation=clampf(room.elevation+turn.y,.13,.94)
			else:
				room.angle=clampf(room.angle-turn.x,-.54,.54)
		if event is InputEventMouseButton and event.pressed:
			if event.button_index==MOUSE_BUTTON_WHEEL_UP: room.distance=max(.69,room.distance-.06)
			if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: room.distance=min(1.15,room.distance+.06)
	if not event is InputEventKey or not event.pressed or event.echo: return
	if room and popup.visible and replies[0].visible and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
		answer(event.keycode-KEY_1)
	elif event.keycode==KEY_J and room and page in ["home","intro"] and not popup.visible:
		host.journey.show_task()
	elif event.keycode==KEY_TAB:
		study()
	elif event.keycode==KEY_ESCAPE:
		if room and popup.visible: dismiss()
		elif room and (page.begins_with("shop") or page=="home"): host.travel(open.bind("street"))
		elif room and (room.venue or page.begins_with("foyer") or page=="studio"): host.travel(open.bind("city"))
		elif room: host.travel(leave)
		else: leave()
	elif room and room.zone in ["street","city"] and event.keycode==KEY_Q:
		room.angle=wrapf(room.angle+PI,-PI,PI)
	elif room and event.keycode==KEY_F: interact()
	else: return
	host.get_viewport().set_input_as_handled()

func advance(dt):
	if not room: return
	if popup.visible:
		host.rig.chat(host.tick)
		if room.actor: room.actor.chat(host.tick+.75)
		return
	if room.headquarters and room.headquarters.investor.visible: return
	if room.workplace and room.workplace.panel.visible: return
	if room.city and room.city.menu.visible: return
	if room.elapsed>=0:
		if room.zoom_in(dt): study()
		return
	room.advance(dt)
	var action=room.nearby()
	var guide="WASD 이동   ·   우클릭 시점   ·   F 대화/사용   ·   Tab 실습"
	if room.zone in ["street","city"]: guide="우클릭 드래그 360°   ·   Q 뒤돌아보기   ·   F 출입"
	if room.city: guide="M 지도와 빠른 이동   ·   Q 뒤돌기   ·   F 방문"
	prompt.text="F    "+action[1] if not action.is_empty() else guide

var plaid=true
var shirt_button
var hair_choice=0
var gear_choice=0
var hair_button
var gear_button

func cycle_style(which):
	if which==3: plaid=not plaid
	shirt_button.text="무늬   "+("체크" if plaid else "단색")+"   ›"
	host.rig.paint.set_shader_parameter("plaid",plaid)
	if which==1: hair_choice=(hair_choice+1)%3
	if which==2: gear_choice=(gear_choice+1)%3
	hair_button.text="머리   "+["기본","올림머리","양갈래"][hair_choice]+"   ›"
	gear_button.text="장식   "+["없음","헤드폰","캡 모자"][gear_choice]+"   ›"
	host.dress(hair_choice,gear_choice)

func student_card():
	old_angle=host.hero.rotation.y
	old_position=host.hero.position
	host.hero.position=Vector3(-1.65,0,6)
	host.rig.stride=0.
	host.animate(0.,0.,false)
	host.hero.rotation.y=PI+.10
	host.preview_camera()
	var card=host.panel(self,70,95,538,532)
	host.skin.badge(card,"card",55,46,1.4)
	host.words(card,"CODE LIFE     /     학생증",88,30,400,24).modulate=Color("ffdc92")
	host.words(card,"컴퓨터공학과    ·    "+host.academics.term_name(int(host.academics.summary(host.completed).day/5.0)),40,79,448,18)
	name_box=host.ui(card,LineEdit.new(),40,142,456,58,22)
	name_box.max_length=12
	name_box.placeholder_text="학생 이름 또는 별명 (최대 12자)"
	name_box.text=host.profile.student
	name_box.grab_focus()
	host.town.hair.hide()
	host.words(card,"셔츠 색상",40,224,428,18)
	for i in 3:
		options.append(host.button(card,["바다","단풍","제비꽃"][i],40+i*156,270,144,choose.bind(i)))
	choose(host.profile.style)
	notice=host.words(card,"학생 정보는 저장 파일에 함께 기록돼요.",40,392,460,17)
	plaid=host.profile.get("plaid",true)
	shirt_button=host.button(card,"",274,211,222,cycle_style.bind(3))
	hair_choice=host.profile.get("hair",0)
	gear_choice=host.profile.get("gear",0)
	hair_button=host.button(card,"",40,331,221,cycle_style.bind(1))
	gear_button=host.button(card,"",274,331,222,cycle_style.bind(2))
	cycle_style(0)
	host.button(card,"광장으로   Esc",40,448,190,leave)
	host.skin.decorate(host.button(card,"입학하기" if host.profile.student.is_empty() else "학생증 저장",244,448,252,register_student),"primary")

func choose(index):
	selected=index
	host.rig.uniform(index)
	for i in 3:
		host.skin.decorate(options[i],"selected" if selected==i else "plain")
		options[i].text=("✓  " if selected==i else "")+["바다","단풍","제비꽃"][i]

func register_student():
	if name_box.has_ime_text(): name_box.apply_ime()
	var student=name_box.text.strip_edges()
	if student.is_empty():
		notice.text="이름이나 별명을 한 글자 이상 적어 주세요."
		return
	var old=host.profile
	host.profile={"student":student,"style":selected,"plaid":plaid,"hair":hair_choice,"gear":gear_choice}
	if not host.save_progress():
		host.profile=old
		notice.text="저장할 수 없어요. 저장 공간을 확인하세요."
		return
	leave()
	if old.student.is_empty(): open("intro")
