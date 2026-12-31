extends CanvasLayer

const Model=preload("res://scripts/town_data.gd")
const NAV=["의뢰 게시판","대학가 상점","내 방과 옷장","수집 도감","졸업식"]
var model=Model.new()
var data=model.fresh()
var host
var wallet
var status
var nav=[]
var content
var worker=Thread.new()
var field
var feedback
var submit_button
var work_id=-1
var store=0
var page=0
var hair
var confirm=-1
var demo_job=-1
var demo_output
var demo_button
var demo_index=0

func setup(game):
	host=game
	layer=9
	hide()
	var shade=ColorRect.new()
	add_child(shade)
	shade.color=Color("071621")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var side=host.panel(self,36,36,248,648)
	host.words(side,"코드대   /   생활",22,20,206,23).modulate=Color("ffdb91")
	wallet=host.words(side,"",22,74,206,22)
	wallet.modulate=Color("83e8ca")
	host.skin.rule(side,22,128,204,1)
	for i in NAV.size(): nav.append(host.button(side,NAV[i],20,156+i*62,208,switch_tab.bind(i)))
	status=host.words(side,"",23,476,204,15)
	status.size.y=87
	host.button(side,"닫기   Esc",20,578,208,close)
	hair=BoneAttachment3D.new()
	host.rig.add_child(hair)
	hair.bone_name="head"
	host.part(hair,Vector3(0,.155,.105),Vector3(.176,.168,.174),"f4c366","ball")
	for side_x in [-1,1]:
		host.part(hair,Vector3(side_x*.054,.127,.178),Vector3(.117,.063,.048),"168b86","ball").rotation.z=side_x*.35
	hair.hide()

func cash():
	return model.balance(data,host.completed)

func look():
	hair.visible=8 in data.active
	host.rig.uniform(3 if 7 in data.active else host.profile.style)

func open(start=0,shop_id=0):
	if host.job.is_started(): return
	show()
	store=shop_id
	switch_tab(start)

func sync():
	wallet.text="%d 원" % cash()
	status.text="수입  %d 원\n지출  %d 원\n의뢰  %d / 7" % [model.income(data,host.completed),model.cost(data),data.done.size()]

func commit():
	look()
	sync()
	if not host.save_progress(): status.text="저장 실패\n저장 공간을 확인하세요."

func switch_tab(i):
	if worker.is_started(): return
	if work_id>=0 and is_instance_valid(field):
		if field.has_ime_text(): field.apply_ime()
		if field.text.length()>4096:
			feedback.text="4,096자 이하로 줄인 뒤 이동하세요."
			return
		data.drafts[work_id]=field.text
		commit()
	work_id=-1
	confirm=-1
	page=i
	demo_job=-1
	if is_instance_valid(content):
		remove_child(content)
		content.queue_free()
	content=host.panel(self,304,36,940,648)
	for k in nav.size(): host.skin.decorate(nav[k],"selected" if k==i else "quiet")
	sync()
	match i:
		0: jobs()
		1: shops()
		2: closet()
		3: collection()
		4: ceremony()
		5: editor_view()

func text_at(msg,x,y,w,sz=17,tint="e7f2f4"):
	var n=host.words(content,msg,x,y,w,sz)
	n.modulate=Color(tint)
	return n

func paragraph(msg,x,y,w,h,sz=17):
	var n=text_at(msg,x,y,w,sz)
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.size.y=h
	n.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	return n

func header(msg,sub):
	text_at(msg,32,20,845,24,"ffe0a2")
	text_at(sub,32,63,875,16,"a8d2db")
	host.skin.rule(content,32,108,876,1)

func jobs():
	header("의뢰 게시판","수업 한 문제마다 500원     ·     의뢰 보상은 첫 성공에만 지급     ·     오답 감점 없음")
	var join_btn=host.button(content,"가입 완료" if data.club else "코드씨앗 가입",710,14,196,join_club)
	join_btn.disabled=data.club
	var credits=host.academics.summary(host.completed).credits
	for i in Model.WORK.size():
		var row=Model.WORK[i]
		var lock=model.lock_reason(i,data,credits)
		var y=125+i*73
		var done=i in data.done
		text_at(row[0] if i!=6 or lock=="" else "특별  ·  ???",32,y,460,18,"8ae3c8" if done else "fff5de")
		text_at(row[2] if lock=="" else lock,32,y+29,652,14,"a6c6d3")
		text_at("지급 완료" if done else "+ %d원" % row[1],540,y,156,17)
		var b=host.button(content,"다시 보기" if done else ("도전하기" if lock=="" else "잠김"),715,y+4,188,open_job.bind(i))
		b.disabled=lock!=""
		if not done and not b.disabled: host.skin.decorate(b,"primary")

func join_club():
	data.club=true
	commit()
	switch_tab(0)

var pending=0

func open_job(i):
	if model.lock_reason(i,data,host.academics.summary(host.completed).credits)!="": return
	pending=i
	switch_tab(5)

func editor_view():
	work_id=pending
	var row=Model.WORK[work_id]
	header(row[0],row[2]+"    /    "+("완료한 의뢰" if work_id in data.done else "보상 %d원" % row[1]))
	host.button(content,"목록으로",730,26,174,switch_tab.bind(0))
	paragraph(row[3],32,133,290,166,18)
	text_at("예시 입력",32,308,274,16,"8ae3c8")
	paragraph(row[6][0][0],32,350,278,88,16)
	text_at("기대 출력",32,442,274,16,"8ae3c8")
	paragraph(row[6][0][1],32,482,276,66)
	host.button(content,"힌트",32,561,248,give_hint)
	field=host.ui(content,CodeEdit.new(),340,132,566,294,19)
	field.gutters_draw_line_numbers=true
	field.indent_use_spaces=true
	field.indent_size=4
	field.indent_automatic=true
	field.text=data.drafts[work_id]
	field.text_changed.connect(save_draft)
	feedback=host.ui(content,RichTextLabel.new(),340,443,565,106)
	feedback.add_theme_font_override("normal_font",host.font)
	feedback.add_theme_font_size_override("normal_font_size",16)
	feedback.text=row[7] if work_id in data.done else "입력 변수는 자동으로 주어져요. 예시 외 두 가지 입력도 검사합니다."
	submit_button=host.button(content,"제출하기     Ctrl + Enter",340,561,566,submit)
	host.skin.decorate(submit_button,"primary")
	field.grab_focus()

func save_draft():
	if work_id<0: return
	if field.text.length()>4096:
		feedback.text="4,096자까지 저장할 수 있습니다."
		return
	data.drafts[work_id]=field.text
	host.save_delay.start()

func give_hint():
	feedback.text=Model.HINTS[work_id]

func submit():
	if work_id<0 or worker.is_started(): return
	if field.has_ime_text(): field.apply_ime()
	save_draft()
	if field.text.length()>4096: return
	if worker.start(model.grade.bind(host,work_id,field.text))!=OK:
		feedback.text="검사를 시작할 수 없습니다."
		return
	field.editable=false
	submit_button.disabled=true
	feedback.text="세 가지 입력 검사 중…"

func _process(_dt):
	if not worker.is_started() or worker.is_alive(): return
	var msg=worker.wait_to_finish()
	if demo_job>=0:
		demo_button.disabled=false
		demo_output.text=str(msg)
		demo_job=-1
		return
	field.editable=true
	submit_button.disabled=false
	if msg!="":
		feedback.text=str(msg)
		return
	var first=work_id not in data.done
	if first: data.done.append(work_id)
	commit()
	feedback.text=("완료   +%d원\n" % Model.WORK[work_id][1] if first else "복습 완료\n")+Model.WORK[work_id][7]
	if work_id==2: switch_tab(4)

func shops():
	header("대학가 상점","구매한 물건은 즉시 적용됩니다. 내 방과 옷장에서 언제든 해제할 수 있어요.")
	for i in Model.STORES.size():
		var b=host.button(content,Model.STORES[i],30+i*177,128,168,visit.bind(i))
		b.add_theme_font_size_override("font_size",16)
		host.skin.decorate(b,"selected" if store==i else "quiet")
	var line="필요한 물건을 골라 보세요."
	if store<3: line=Model.WORK[store+3][7] if store+3 in data.done else "게시판에 이 가게의 코딩 의뢰가 있어요."
	text_at(line,34,203,864,16,"91e2c8")
	var y=260
	for i in Model.GOODS.size():
		var item=Model.GOODS[i]
		if item[2]!=store: continue
		host.skin.rule(content,34,y-8,860,1)
		text_at(item[0]+"    ·    %d원" % item[1],36,y+5,568,19,"ffe0a2")
		paragraph(item[3],36,y+42,611,45,16)
		var label="계약하기" if i==9 else "구매하기"
		if confirm==i: label="결제 확인"
		if cash()<item[1]: label="잔액 부족"
		if i in data.owned: label="보유 중"
		var b=host.button(content,label,680,y+18,214,purchase.bind(i))
		b.disabled=i in data.owned or cash()<item[1]
		if confirm==i: host.skin.decorate(b,"primary")
		y+=90
	if store<3 and store+3 in data.done:
		demo_output=paragraph("현재 초안으로 가게의 새 주문을 계산해 보세요.",34,545,552,93,16)
		demo_button=host.button(content,"내 코드로 실행",680,551,214,demo)
		host.skin.decorate(demo_button,"primary")

func demo():
	if worker.is_started(): return
	var inputs=[
		["price, count = 900, 5","price, count = 2100, 4"],
		["orders = [(4500,3),(5000,2)]","orders = [(3200,2),(4000,1)]"],
		["stock = {'SSD':2,'RAM':8}","stock = {'USB':1,'팬':0}"]]
	var sample=inputs[store][demo_index]
	demo_job=store+3
	if worker.start(run_demo.bind(sample,data.drafts[demo_job]))!=OK:
		demo_job=-1
		demo_output.text="실행을 시작하지 못했어요."
		return
	demo_output.text="계산 중…"
	demo_button.disabled=true
	demo_index=1-demo_index

func run_demo(sample,code):
	var output=host.evaluate(sample+"\n"+code)
	return sample+"\n"+str(output.get("error",output.get("text",""))).left(70)

func visit(i):
	store=i
	switch_tab(1)

func purchase(i):
	if i in data.owned or cash()<Model.GOODS[i][1]: return
	if confirm!=i:
		confirm=i
		remove_child(content)
		content.queue_free()
		content=host.panel(self,304,36,940,648)
		shops()
		return
	equip(i)

func equip(i):
	if model.trade(data,host.completed,i):
		commit()
		switch_tab(page)

func closet():
	header("내 방과 옷장","현재 집    "+("바다 전망 스튜디오" if 9 in data.active else "캠퍼스 자취방")+"    ·    광장에서 H로 집에 들어가세요.")
	for i in Model.GOODS.size():
		var x=32+int(i/5.0)*449
		var y=134+(i%5)*98
		var on=i in data.active
		text_at(Model.GOODS[i][0],x,y,280,18,"8ae3c8" if on else "dae7ee")
		var b=host.button(content,("해제" if on else "적용") if i in data.owned else "상점",x+291,y,122,equip.bind(i) if i in data.owned else visit.bind(Model.GOODS[i][2]))
		if i==9 and i in data.owned: b.text="복귀" if on else "이사"
		if on and i in [1,3]:
			var spots=["왼쪽","가운데","오른쪽"] if i==1 else ["창가","출입문 옆"]
			var move=host.button(content,"배치 변경   ·   "+spots[data.frame if i==1 else data.table],x,y+37,263,place.bind(i))
			move.size.y=37
			move.add_theme_font_size_override("font_size",15)
		else:
			text_at(("사용 중" if on else "보관 중") if i in data.owned else "미보유",x,y+35,255,15,"99b6c6")
		host.skin.rule(content,x,y+85,414,1)

func place(i):
	if i==1: data.frame=(data.frame+1)%3
	else: data.table=1-data.table
	commit()
	switch_tab(2)

func collection():
	var count=0
	for k in [1,2,6]:
		if k in data.done: count+=1
	header("수집 도감    %d / 13" % (data.owned.size()+count),"첫 지원금 20,000원    ·    수업 장려금 %d원    ·    의뢰 수입 %d원" % [host.completed.size()*500,model.income(data,{})-Model.INITIAL])
	for i in 3:
		var k=[1,2,6][i]
		var found=k in data.done
		text_at(("★   "+Model.RARE[i]) if found else "☆   미발견",35,134+i*95,280,19,"ffe0a2")
		paragraph(Model.WORK[k][7] if found else ["동아리 두 번째 과제를 완료하세요.","졸업 프로젝트를 완료하세요.","가게 의뢰 세 개를 끝내고 특별 의뢰를 찾아보세요."][i],320,137+i*95,566,80,16)
	host.skin.rule(content,34,412,870,1)
	for i in 10:
		text_at(("✓   " if i in data.owned else "○   ")+Model.GOODS[i][0],36+int(i/5.0)*447,433+i%5*37,425,16,"8ae3c8" if i in data.owned else "94adbc")

func ceremony():
	var report=host.academics.summary(host.completed)
	var graduated=2 in data.done
	header("코드대학교   /   졸업식","컴퓨터공학과     ·     %d / 15학점     ·     평점 %.2f / 4.5" % [report.credits,report.gpa])
	var card=host.panel(content,83,145,774,360)
	card.get_theme_stylebox("panel").border_color=Color("edce85")
	var heading=host.words(card,"졸  업  증  서" if graduated else "졸업 프로젝트",40,41,694,31)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	heading.modulate=Color("ffe2ab")
	var name_text=host.profile.student if host.profile.student!="" else "코드대 학생"
	var msg=host.words(card,name_text+"   ·   장학생 선발 프로그램",40,119,694,21)
	msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var note=host.words(card,Model.WORK[2][7]+"\n\n유나  “우리 첫 수업 기억나? 오늘은 네 이름이 전광판에 떴어!”" if graduated else "다섯 학기의 중간·기말을 통과하고 학기마다 60점 이상을 받으세요.\n15학점을 모으면 마지막 Python 프로젝트가 열립니다.",24,195,726,17)
	note.size.y=132
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if graduated:
		card.modulate.a=0
		card.create_tween().tween_property(card,"modulate:a",1.0,.65)
		text_at("졸업 기념패를 도감에 등록했어요. 졸업 후에도 캠퍼스에서 계속 활동할 수 있어요.",84,519,789,16,"8ae3c8")
	var b=host.button(content,"졸업작 다시 보기" if graduated else "프로젝트 시작",314,568,312,open_job.bind(2))
	b.disabled=report.credits<15

func handle(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			if work_id>=0: switch_tab(0)
			else: close()
		elif event.ctrl_pressed and event.keycode in [KEY_ENTER,KEY_KP_ENTER]: submit()
		else: return
		host.get_viewport().set_input_as_handled()

func close():
	if worker.is_started(): return
	if work_id>=0:
		switch_tab(0)
		if work_id>=0: return
	hide()

func _exit_tree():
	if worker.is_started(): worker.wait_to_finish()
