extends CanvasLayer

const START=["total = 0\nfor n in groups:\n    # 팀별 인원을 더해 보세요\n    pass\nprint(total)", "names = ['봄', '별', '달', '솔']\n# ticket을 4로 나눈 나머지를 사용하세요\nprint(names[0])"]
const NAMES=["봄","별","달","솔"]
const STORIES=[
	["첫 강의 때 칠판 가득 코드를 썼는데 아무도 질문을 안 하더구나. 그날부터 틀린 코드도 같이 보여 주기로 했지. 오늘은 인원 집계부터 같이 해 볼까?",
	"작년엔 내가 입장권을 손으로 세다가 한 팀을 빼먹었어. 올해는 네 집계 덕분에 마지막 팀까지 자리가 있구나.",
	"처음 강단에 섰을 땐 실수를 들킬까 걱정했단다. 이제는 네가 만든 추첨기를 다음 수업에서 소개하고 싶어. 네가 첫 발표를 맡아 줄래?"],
	["사실 나, 입학식 날 혼자 밥 먹기 싫어서 축제 준비팀에 지원했어. 오늘 오는 사람들한테는 빈자리를 먼저 알려 주고 싶어.",
	"입장객 수가 뜨자마자 혼자 온 친구가 옆자리를 물어봤어. 같이 앉자고 했지. 첫날의 나한테 해 주고 싶던 말이었거든.",
	"오늘 마지막 경품은 사진 한 장이야. 당첨자도, 우리도 같이 찍자! 다음 축제 때는 이 사진을 첫 화면에 띄우고 싶어."]
]
var host
var data=fresh()
var field
var info
var result
var sign_text
var run_button
var tabs=[]
var current=0
var worker=Thread.new()
var scenario=[]
var mode=0
var hint
var sample_button
var progress
var tip_open=false
var lights=[]
var marquee

func fresh():
	return {"code":START.duplicate(),"bond":[0,0],"total":0,"winner":""}

func parse(value):
	if not value is Dictionary: return {}
	for key in ["code","bond"]:
		if not value.get(key) is Array or value[key].size()!=2: return {}
	for i in 2:
		if not value.code[i] is String or value.code[i].length()>4096: return {}
		if not host.index_ok(value.bond[i],3): return {}
	if not host.index_ok(value.get("total"),999) or not value.get("winner") is String: return {}
	if value.winner!="" and (value.winner not in NAMES or value.total==0): return {}
	return {"code":value.code.duplicate(),"bond":[int(value.bond[0]),int(value.bond[1])],"total":int(value.total),"winner":value.winner}

func chapter():
	return 2 if data.winner!="" else (1 if data.total else 0)

func talk(person):
	var episode=mini(data.bond[person],chapter())
	data.bond[person]=maxi(data.bond[person],episode+1)
	var note=STORIES[person][episode]
	if episode==1: note+="  오늘 입장객은 %d명이야." % data.total
	if episode==2: note+="  이번 당첨자는 %s!" % data.winner
	if not host.save_progress(): note+="  저장 실패"
	return note

func board():
	if data.winner!="": return "축제  ·  %d명   /   당첨  %s" % [data.total,data.winner]
	if data.total: return "축제  ·  입장 %d명   /   추첨 대기" % data.total
	return "축제 준비   /   입장 집계 대기"

func setup(game):
	host=game
	marquee=Node3D.new()
	host.add_child(marquee)
	for i in 17:
		var x=(i-8)*0.54
		var y=3.6+x*x*0.044
		var cable=host.part(marquee,Vector3(x,y,-4.5),Vector3(.57,.025,.025),"423445","box")
		cable.rotation.z=atan(x*.088)
		var bulb=host.part(marquee,Vector3(x,y-.16,-4.5),Vector3(.18,.28,.18),["ffe49a","f8a593","76dfcd"][i%3],"box")
		lights.append(bulb)
	marquee.hide()
	layer=8
	hide()
	var shade=ColorRect.new()
	add_child(shade)
	shade.color=Color("071624")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root=host.panel(self,40,32,1200,656)
	host.words(root,"한빛제    /    축제 운영실",32,22,450,26).modulate=Color("ffda87")
	progress=host.words(root,"",490,24,475,17)
	host.button(root,"닫기   Esc",1010,17,158,close)
	host.skin.rule(root,32,80,1136,1)
	tabs.append(host.button(root,"01   입장 집계",32,102,168,select.bind(0)))
	tabs.append(host.button(root,"02   경품 추첨",210,102,168,select.bind(1)))
	info=host.words(root,"",34,168,340,18)
	info.size.y=186
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	host.button(root,"힌트",32,368,122,reveal)
	sample_button=host.button(root,"입력 바꾸기",164,368,214,rotate_sample)
	hint=host.words(root,"",34,433,340,16)
	hint.size.y=90
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.modulate=Color("b3d6df")
	var sign_panel=host.panel(root,32,532,346,94)
	sign_panel.get_theme_stylebox("panel").bg_color=Color("063931")
	host.words(sign_panel,"실습실 전광판",16,6,312,15).modulate=Color("8feacc")
	sign_text=host.words(sign_panel,"",16,43,316,18)
	sign_text.modulate=Color("ffe09e")
	host.words(root,"festival.py    ·    Python",414,109,380,18)
	run_button=host.button(root,"검증 후 게시   Ctrl + Enter",846,102,322,submit)
	host.skin.decorate(run_button,"primary")
	field=host.ui(root,CodeEdit.new(),414,168,754,298,21)
	field.gutters_draw_line_numbers=true
	field.indent_use_spaces=true
	field.indent_size=4
	field.indent_automatic=true
	field.text_changed.connect(edited)
	result=host.ui(root,RichTextLabel.new(),416,486,748,145)
	result.add_theme_font_override("normal_font",host.font)
	result.add_theme_font_size_override("normal_font_size",18)

func edited():
	if field.text.length()<=4096:
		data.code[current]=field.text
		host.save_delay.start()
		result.text="세 가지 입력으로 검사해요. 통과하면 실습실 전광판에 게시돼요."
	else: result.text="4,096자를 넘으면 저장하거나 실행할 수 없어요."

func open():
	if host.job.is_started(): return
	show()
	select(1 if data.total else 0)

func update_world():
	marquee.visible=data.total>0
	for i in lights.size(): lights[i].visible=chapter()==2 or i%2==0
	if is_instance_valid(host.life.room) and is_instance_valid(host.life.room.festival_sign):
		host.life.room.festival_sign.text=board()

func select(index):
	if worker.is_started() or (index==1 and not data.total): return
	if visible and field.has_ime_text(): field.apply_ime()
	current=index
	field.text=data.code[index]
	field.clear_undo_history()
	tip_open=false
	mode=0
	refresh()
	result.text="코드를 완성하고 검증 후 게시를 누르세요. 수업 진도와 XP에는 영향이 없어요."
	field.grab_focus()

func refresh():
	sign_text.text=board()
	progress.text="한솔 교수  %d/3     유나  %d/3     프로젝트  %d/2" % [data.bond[0],data.bond[1],chapter()]
	tabs[1].disabled=not data.total
	for i in 2: host.skin.decorate(tabs[i],"selected" if current==i else "plain")
	var groups=[[3,5,4],[7,4,8],[6,9,7]][mode]
	var ticket=[5,10,15][mode]
	if current==0:
		scenario=[["groups = "+str(groups),str(groups[0]+groups[1]+groups[2])],["groups = [2, 0, 4]","6"],["groups = [9, 2]","11"]]
		info.text="유나의 부탁\n\n팀별 인원 groups가 주어져요. for문으로 모두 더한 뒤 합계만 출력하세요.\n\n오늘의 입력    "+str(groups)
		hint.text="total += n 을 반복문 안에 넣고, 반복문 밖에서 합계를 출력해요." if tip_open else "집계를 마치면 경품 추첨이 열려요."
	else:
		scenario=[["ticket = "+str(ticket),NAMES[ticket%4]],["ticket = 8","봄"],["ticket = 1","별"] if mode==2 else ["ticket = 19","솔"]]
		info.text="한솔 교수의 부탁\n\n추첨 번호 ticket을 4로 나눈 나머지를 names의 위치로 사용해 당첨자 이름만 출력하세요.\n\n오늘의 번호    %d" % ticket
		hint.text="나머지 연산자는 %예요. names[ticket % 4]가 선택된 이름이에요." if tip_open else "번호를 바꿔 다시 게시하면 당첨자가 달라져요."
	sample_button.text="입력 바꾸기   %d/3" % (mode+1)

func rotate_sample():
	if worker.is_started(): return
	mode=(mode+1)%3
	refresh()
	result.text="새 입력으로 검증하면 전광판이 갱신돼요."

func reveal():
	tip_open=not tip_open
	refresh()

func submit():
	if worker.is_started(): return
	if field.has_ime_text(): field.apply_ime()
	if field.text.length()>4096: return
	data.code[current]=field.text
	if worker.start(check.bind(current,field.text,scenario.duplicate(true)))!=OK:
		result.text="검사를 시작하지 못했어요."
		return
	field.editable=false
	run_button.disabled=true
	result.text="세 가지 입력으로 검사 중…"

func check(index,code,cases):
	var published=""
	for sample in cases:
		var answer=host.evaluate(sample[0]+"\n"+code)
		if answer.has("error"): return "입력 한 줄을 앞에 붙여 실행했어요. 오류 행에서 1을 빼세요.\n"+answer.error
		for tag in (["For"] if index==0 else ["Mod","Subscript"]):
			if tag not in answer.tags: return "for 반복문을 사용하세요." if index==0 else "나머지 연산과 목록 인덱싱을 사용하세요."
		if answer.text!=sample[1]: return "%s\n기대 출력    %s\n내 출력    %s" % [sample[0],sample[1],answer.text.left(120)]
		if published=="": published=answer.text
	return {"published":published}

func _process(_dt):
	if not worker.is_started() or worker.is_alive(): return
	var error=worker.wait_to_finish()
	field.editable=true
	run_button.disabled=false
	if not error is Dictionary:
		result.text=str(error)
		return
	if current==0: data.total=int(error.published)
	else: data.winner=error.published
	update_world()
	refresh()
	result.text="게시 완료!   "+board()+"\n"+("이제 경품 추첨을 열어 보세요." if current==0 else "축제 피날레! 강의실과 실습실에서 두 사람의 뒷이야기를 들어 보세요.")
	if not host.save_progress(): result.text+="\n저장 실패"
	sign_text.modulate=Color.WHITE
	create_tween().tween_property(sign_text,"modulate",Color("ffe09e"),0.7)

func handle(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE: close()
		elif event.ctrl_pressed and event.keycode in [KEY_ENTER,KEY_KP_ENTER]: submit()
		else: return
		host.get_viewport().set_input_as_handled()

func close():
	if worker.is_started(): return
	if field.has_ime_text(): field.apply_ime()
	if field.text.length()<=4096: data.code[current]=field.text
	host.save_progress()
	field.release_focus()
	hide()

func _exit_tree():
	if worker.is_started(): worker.wait_to_finish()
