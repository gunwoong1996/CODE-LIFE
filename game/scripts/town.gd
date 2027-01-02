extends CanvasLayer

const Model=preload("res://scripts/town_data.gd")
const Contacts=preload("res://scripts/contacts.gd")
var contacts=Contacts.new()
const Studio=preload("res://scripts/studio.gd")
var studio_ui=preload("res://scripts/studio_ui.gd").new()
const Career=preload("res://scripts/career.gd")
var career_ui=preload("res://scripts/career_ui.gd").new()
var suggestions
var trial=false
var example_button
var fix_button
var result_cells=[]
var explanation=""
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
	host.skin.decorate(host.button(side,"커리어",20,461,101,switch_tab.bind(6)),"primary")
	host.button(side,"창업",127,461,101,switch_tab.bind(13))
	status=host.words(side,"",23,512,204,14)
	status.size.y=64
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
	host.rig.paint.set_shader_parameter("plaid",host.profile.get("plaid",true))
	hair.visible=8 in data.active
	host.dress(0 if hair.visible else host.profile.get("hair",0),0 if hair.visible else host.profile.get("gear",0))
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
		drafts()[local_id()]=field.text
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
		13,14,15,16: studio_ui.render(self,i)
		17,18: contacts.render(self,i)
		_: career_ui.render(self,i)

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
	header("의뢰 게시판","수업 한 문제마다 800원     ·     의뢰 보상은 첫 성공에만 지급     ·     오답 감점 없음")
	host.button(content,"추가 알바 · 기업 과제",431,14,257,extra_jobs)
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

func extra_jobs():
	close()
	host.coach.open()
	host.coach.task=3
	host.coach.show_tab(2)

func join_club():
	data.club=true
	commit()
	switch_tab(0)

var pending=0

func open_job(i):
	if model.lock_reason(i,data,host.academics.summary(host.completed).credits)!="": return
	pending=i
	switch_tab(5)

func local_id():
	if work_id>=31: return work_id-31
	if work_id>=22: return work_id-22
	return work_id-7 if work_id>=7 else work_id

func drafts():
	if work_id>=31: return data.contacts.drafts
	if work_id>=22: return data.studio.drafts
	return data.career.drafts if work_id>=7 else data.drafts

func back_page():
	if work_id>=31: return 18
	if work_id>=22: return 13 if local_id()<6 else 14
	if work_id<7: return 0
	return 7 if local_id()<3 else 8

func task():
	if work_id<7: return Model.WORK[work_id]
	var i=local_id()
	if work_id>=31:
		var pair=Contacts.TASKS[i]
		return [pair[0],0,Contacts.PEOPLE[i][0]+"와 공동 과제",pair[1],pair[2],[],pair[3],pair[6]]
	if work_id>=22:
		var project=Studio.TASKS[i]
		var q=Studio.quote(data.studio.events,i)
		return [project[0],q[0]-q[1]-q[2],"제품 출시" if i<6 else "외주 납품",project[1],project[2],project[3],project[4],"복습 작업은 매출과 급여를 다시 정산하지 않아요."]
	var r=Career.TASKS[i]
	return [r[0],Career.salary(data.career,i)+Career.bonus(i),"채용 시험" if i<3 else "실무 과제",r[1],r[2],r[3],r[4],"이미 완료한 과제입니다. 다시 풀어도 보상이 중복되지 않아요."]

func editor_view():
	work_id=pending
	var row=task()
	var done=data.contacts.bond[local_id()]>=2 if work_id>=31 else local_id() in (data.studio.events if work_id>=22 else data.career.passed if work_id>=7 else data.done)
	var reward="친밀도 +1" if work_id>=31 else "통과 후 기술 면접" if work_id>=7 and work_id<22 and local_id()<3 else "보상 %d원" % row[1]
	header(row[0],row[2]+"    /    "+("완료" if done else reward))
	host.button(content,"목록으로",730,26,174,switch_tab.bind(back_page()))
	paragraph(row[3],32,124,286,147,17)
	text_at("입력은 게임이 넣어 줘요",32,273,287,17,"8ae3c8")
	var guide="표의 각 줄마다 게임이 값을 넣고 코드를 새로 실행해요. 값은 다시 쓰지 말고 변수 이름을 사용하세요."
	if work_id==3: guide="처음엔 1,200원짜리 3개, 다음엔 800원짜리 0개예요. 게임이 값을 바꾸니 price와 count로 계산하세요."
	paragraph(guide,32,310,287,78,16)
	var reviewer=14 if local_id()<6 else 15
	var review=work_id>=22 and work_id<31 and reviewer in data.studio.events
	host.button(content,"팀 리뷰" if review else "힌트",32,563,111,give_hint)
	fix_button=host.button(content,"입력값 제거",150,563,165,remove_inputs)
	field=host.ui(content,CodeEdit.new(),340,124,568,259,host.editor.get_theme_font_size("font_size"))
	host.style_editor(field)
	field.indent_automatic=host.editor.indent_automatic
	field.auto_brace_completion_enabled=host.editor.auto_brace_completion_enabled
	field.caret_blink=host.editor.caret_blink
	field.text=drafts()[local_id()]
	field.clear_undo_history()
	suggestions=preload("res://scripts/suggestions.gd").new()
	content.add_child(suggestions)
	suggestions.setup(field,host.font)
	for key in row[6][0][0].get_slice("=",0).split(","):
		suggestions.supplied_names.append(key.strip_edges())
	suggestions.enabled=host.suggestions.enabled
	field.text_changed.connect(save_draft)
	result_cells.clear()
	var xs=[35,143,535,714]
	var widths=[98,382,169,189]
	host.skin.rule(content,34,441,871,1)
	for j in 4:
		text_at(["결과","게임이 넣는 값","기대 출력","내 출력"][j],xs[j],440,widths[j],15,"99bfd0")
	for i in row[6].size():
		var cells=[]
		for j in 4:
			var cell=text_at("",xs[j],470+i*27,widths[j],15)
			cell.size.y=25
			cell.clip_text=true
			cell.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			cell.mouse_filter=Control.MOUSE_FILTER_PASS
			cells.append(cell)
		result_cells.append(cells)
	reset_results()
	feedback=host.ui(content,RichTextLabel.new(),34,391,871,49)
	feedback.add_theme_font_override("normal_font",host.font)
	feedback.add_theme_font_size_override("normal_font_size",16)
	feedback.selection_enabled=true
	explanation=row[7] if done else "예시 실행은 첫 번째 입력만 확인해요. 제출하면 세 줄을 모두 채점해요."
	feedback.text=explanation
	example_button=host.button(content,"예시 실행   F5",340,563,183,submit.bind(true))
	submit_button=host.button(content,"제출하기     Ctrl + Enter",535,563,371,submit)
	host.skin.decorate(submit_button,"primary")
	update_warning()
	focus_editor.call_deferred(field)

func focus_editor(target):
	if is_instance_valid(target) and target==field and target.is_inside_tree() and target.is_visible_in_tree():
		target.grab_focus()

func reset_results():
	var samples=task()[6]
	for i in result_cells.size():
		var cells=result_cells[i]
		for j in 4:
			var caption=["예시" if i==0 else "대기",samples[i][0],samples[i][1],"—"][j]
			cells[j].text=caption
			cells[j].tooltip_text=caption
			cells[j].modulate=Color("d4e8ed" if i==0 else "97b6c5")

func display_results(report):
	reset_results()
	for i in report.rows.size():
		var cells=result_cells[i]
		var correct=report.rows[i][1]
		var value=report.rows[i][0]
		cells[0].text="일치" if correct else ("오류" if report.error!="" and i==report.rows.size()-1 else "다름")
		cells[0].tooltip_text=cells[0].text
		cells[3].text=value.replace("\n"," ↵ ")
		cells[3].tooltip_text=value
		cells[0].modulate=Color("8ae3c8" if correct else "ffac99")
		cells[3].modulate=cells[0].modulate

# Only leading integer assignments to supplied variables are eligible for explicit removal.
func input_lines():
	var names=task()[6][0][0].get_slice("=",0).replace(" ","").split(",")
	var lines=[]
	for i in field.get_line_count():
		var line=field.get_line(i).strip_edges()
		if line=="" or line.begins_with("#"): continue
		if "=" not in line: break
		var lhs=line.get_slice("=",0).strip_edges()
		var rhs=line.substr(line.find("=")+1).strip_edges()
		if lhs.begins_with("(") and lhs.ends_with(")"): lhs=lhs.substr(1,lhs.length()-2)
		if rhs.begins_with("(") and rhs.ends_with(")"): rhs=rhs.substr(1,rhs.length()-2)
		var keys=lhs.split(",")
		var values=rhs.split(",")
		if keys.size()!=values.size(): break
		var safe=true
		for j in keys.size():
			if keys[j].strip_edges() not in names or not values[j].strip_edges().is_valid_int():
				safe=false
				break
		if not safe: break
		lines.append(i)
	return lines

func warning():
	var lines=input_lines()
	if lines.is_empty(): return ""
	var nums=[]
	for i in lines: nums.append(str(i+1))
	return "%s행이 게임 입력을 덮어써요. ‘입력값 제거’를 누르면 계산식은 남아요. (Ctrl+Z로 복원)" % ", ".join(nums)

func update_warning():
	var msg=warning()
	fix_button.disabled=msg.is_empty()
	feedback.text=explanation if msg.is_empty() else msg
	feedback.modulate=Color.WHITE if msg.is_empty() else Color("ffce8a")

func remove_inputs():
	if worker.is_started(): return
	var lines=input_lines()
	lines.reverse()
	field.begin_complex_operation()
	for i in lines:
		if i+1<field.get_line_count(): field.remove_text(i,0,i+1,0)
		else: field.set_line(i,"")
	field.end_complex_operation()
	feedback.text="고정 대입문을 지웠어요. 예시 실행으로 확인하세요."
	field.grab_focus()

func save_draft():
	if work_id<0: return
	reset_results()
	update_warning()
	if field.text.length()>4096:
		feedback.text="4,096자까지 저장할 수 있습니다."
		return
	drafts()[local_id()]=field.text
	host.save_delay.start()

func give_hint():
	feedback.text=Contacts.TASKS[local_id()][4] if work_id>=31 else Studio.TASKS[local_id()][5] if work_id>=22 else Career.TASKS[local_id()][5] if work_id>=7 else Model.HINTS[work_id]

	if work_id>=22 and work_id<31 and (14 if local_id()<6 else 15) in data.studio.events:
		feedback.text+="\n"+("소라" if local_id()<6 else "민준")+"  ·  "+Studio.REVIEW[local_id()]

func submit(example=false):
	if work_id<0 or worker.is_started(): return
	if field.has_ime_text(): field.apply_ime()
	save_draft()
	if field.text.length()>4096: return
	suggestions.hide()
	trial=example
	var job=model.grade.bind(host,task(),field.text,trial)
	if worker.start(job)!=OK:
		feedback.text="검사를 시작할 수 없습니다."
		return
	field.editable=false
	submit_button.disabled=true
	example_button.disabled=true
	feedback.text="예시 실행 중…" if trial else "세 가지 입력 검사 중…"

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
	example_button.disabled=false
	if not msg is Dictionary:
		feedback.text="채점을 완료하지 못했어요. 다시 제출하세요."
		return
	display_results(msg)
	feedback.modulate=Color.WHITE
	feedback.scroll_to_line(0)
	if msg.error!="":
		feedback.text="자동 입력 한 줄을 포함한 오류입니다.\n"+msg.error
		return
	if trial:
		feedback.text=("예시 일치" if msg.matches==1 else "예시 불일치")+"   ·   제출해야 나머지 두 입력도 검사해요.\n"+warning()
		return
	if not msg.ok:
		var advice=warning()
		if msg.matches==3: advice="출력은 모두 맞아요. 요청한 문법을 확인하세요. "+(Contacts.TASKS[local_id()][4] if work_id>=31 else Studio.TASKS[local_id()][5] if work_id>=22 else Career.TASKS[local_id()][5] if work_id>=7 else Model.HINTS[work_id])
		elif advice=="": advice="‘다름’으로 표시된 줄의 입력과 두 출력을 비교하세요."
		feedback.text="%d / 3 일치    ·    %s" % [msg.matches,advice]
		return
	fix_button.disabled=input_lines().is_empty()
	if work_id>=31:
		contacts.finish(self,local_id())
		return
	if work_id>=22:
		studio_ui.finish(self,local_id())
		return
	if work_id>=7:
		career_ui.finish(self,local_id())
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
		if cash()<item[1]: label="%d원 부족" % (item[1]-cash())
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
		var x=32+int(i/6.0)*449
		var y=129+(i%6)*84
		var on=i in data.active
		text_at(("✓  " if on else "")+Model.GOODS[i][0],x,y,280,18,"8ae3c8" if on else "dae7ee")
		var b=host.button(content,("해제" if on else "적용") if i in data.owned else "상점",x+291,y,122,equip.bind(i) if i in data.owned else visit.bind(Model.GOODS[i][2]))
		if on: host.skin.decorate(b,"selected")
		if i==9 and i in data.owned: b.text="복귀" if on else "이사"
		if on and i in [1,3]:
			var spots=["왼쪽","가운데","오른쪽"] if i==1 else ["창가","출입문 옆"]
			var move=host.button(content,"배치 변경   ·   "+spots[data.frame if i==1 else data.table],x,y+37,263,place.bind(i))
			move.size.y=37
			move.add_theme_font_size_override("font_size",15)
		else:
			text_at(("사용 중" if on else "보관 중") if i in data.owned else "미보유",x,y+35,255,15,"99b6c6")
		host.skin.rule(content,x,y+79,414,1)

func place(i):
	if i==1: data.frame=(data.frame+1)%3
	else: data.table=1-data.table
	commit()
	switch_tab(2)

func collection():
	var count=0
	for k in [1,2,6]:
		if k in data.done: count+=1
	header("수집 도감    %d / 15" % (data.owned.size()+count),"첫 지원금 20,000원    ·    수업 장려금 %d원    ·    의뢰·회사 수입 %d원" % [host.completed.size()*800,model.income(data,{})-Model.INITIAL-Career.income(data.career)])
	for i in 3:
		var k=[1,2,6][i]
		var found=k in data.done
		text_at(("★   "+Model.RARE[i]) if found else "☆   미발견",35,134+i*95,280,19,"ffe0a2")
		paragraph(Model.WORK[k][7] if found else ["동아리 두 번째 과제를 완료하세요.","졸업 프로젝트를 완료하세요.","가게 의뢰 세 개를 끝내고 특별 의뢰를 찾아보세요."][i],320,137+i*95,566,80,16)
	host.skin.rule(content,34,412,870,1)
	for i in Model.GOODS.size():
		text_at(("✓   " if i in data.owned else "○   ")+Model.GOODS[i][0],36+int(i/6.0)*447,423+i%6*32,425,16,"8ae3c8" if i in data.owned else "94adbc")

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
	if work_id>=0:
		if suggestions.handle(event):
			host.get_viewport().set_input_as_handled()
			return
		if field.has_ime_text():
			if event is InputEventMouseButton and event.pressed: field.apply_ime()
			elif event is InputEventKey and event.keycode==KEY_ESCAPE: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			if work_id>=0: switch_tab(back_page())
			else: close()
		elif work_id>=0 and event.keycode==KEY_F5: submit(true)
		elif work_id>=0 and event.ctrl_pressed and event.keycode in [KEY_ENTER,KEY_KP_ENTER]: submit()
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
