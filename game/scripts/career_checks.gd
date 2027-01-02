extends RefCounted

const C=preload("res://scripts/career.gd")

func studio_check(t):
	var answers=[
		"print(won-1000 if won>=10000 else won)",
		"print(sum(expenses.get(category, [])))",
		"def stock(changes):\n    n=0\n    for d in changes: n=max(0,n+d)\n    return n\nprint(stock(changes))",
		"class Order:\n    def total(self): return self.price*self.qty\no=Order()\no.price=price\no.qty=qty\nprint(o.total())",
		"a=sorted(set(sales))\nprint(a[-2] if len(a)>1 else 0)",
		"d={}\nfor k,v in rows: d[k]=d.get(k,0)+v\nprint(sorted([k for k in d if d[k]>=limit]))",
		"print(sum([max(0,d-7)*100 for d in days]))",
		"seat=0\nfor a in range(1,n+1):\n    if a not in taken:\n        seat=a\n        break\nprint(seat)",
		"print([i for i in range(len(plan)) if plan[i]!=sent[i]])"
	]
	var ui=t.studio_ui
	var starting=t.cash()
	var career=t.data.career.duplicate(true)
	var legacy=t.host.snapshot()
	legacy.town.erase("studio")
	var ok=t.host.unpack(legacy).town.studio==t.Studio.fresh()
	t.open(13)
	ui.title_box.text="테스트 회사"
	ui.found(t)
	var s=t.data.studio
	ok=ok and t.cash()==starting-50000
	var solo={"title":"solo","events":[0,1,2,3,4,5]}
	ok=ok and t.Studio.ending(solo)==1
	solo.events=[11,14,0,1,2,3,4,5]
	ok=ok and t.Studio.ending(solo)==3
	ui.act(t,17)
	ui.act(t,10)
	ok=ok and s.events.is_empty()
	for i in 9:
		if i==2:
			t.switch_tab(15)
			for action in [9,10,11,12,13,14,15,16,17]: ui.act(t,action)
		t.switch_tab(13 if i<6 else 14)
		ui.act(t,i)
		if i==0:
			t.field.text="print(0)"
			t.submit()
			await wait_job(t)
			ok=ok and s.events.is_empty() and t.cash()==starting-50000
		if i==2:
			t.give_hint()
			ok=ok and "소라" in t.feedback.text
		t.field.text=answers[i]
		t.submit()
		await wait_job(t)
		if i not in s.events:
			print("STUDIO FAIL ",i," ",t.feedback.text)
			t.close()
			return false
		t.switch_tab(t.back_page())
	var cash=t.cash()
	ui.review(t,8)
	t.submit()
	await wait_job(t)
	t.switch_tab(16)
	var r=t.Studio.report(s)
	ok=ok and t.cash()==cash and t.Studio.ending(s)==2 and r.pay==315000 and r.cost==650000 and r.fund==300000 and r.share==int((r.sales-330000)/5.0)
	t.close()
	t.host.load_progress()
	ok=ok and t.data.studio==s and t.cash()==cash and t.data.career==career
	var raw=JSON.parse_string(JSON.stringify(t.host.snapshot()))
	ok=ok and t.host.unpack(raw).town.studio==s
	raw.town.studio.events.append(1)
	ok=ok and t.host.unpack(raw).is_empty()
	print("STUDIO ",ok," products=",r.products," contracts=",r.contracts," profit=",r.profit)
	return ok

func wait_job(t):
	while t.worker.is_started(): await t.get_tree().process_frame

func solve(t,i):
	t.field.text=C.TASKS[i][6]
	t.submit()
	await wait_job(t)
	if i not in t.data.career.passed:
		print("CAREER FAIL ",i," ",t.feedback.text)
		return false
	t.switch_tab(t.back_page())
	return true

func board(t):
	var ok=true
	t.open_job(3)
	var editor=t.field
	var tree=t.get_tree()
	await tree.process_frame
	var starting=t.cash()
	ok=ok and not editor.caret_multiple and editor.get_theme_font("font").font_names==t.host.editor.get_theme_font("font").font_names
	editor.text=""
	for letter in "pri":
		var typed=InputEventKey.new()
		typed.pressed=true
		typed.unicode=letter.unicode_at(0)
		typed.keycode=letter.to_upper().unicode_at(0)
		t.get_viewport().push_input(typed,true)
		await tree.process_frame
	await tree.process_frame
	await tree.process_frame
	ok=ok and t.suggestions.visible
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_TAB
	t.get_viewport().push_input(key,true)
	ok=ok and editor.text=="print()" and editor.get_caret_column()==6
	editor.text="price = 800\ncount = 0\n\nprint(price*count)"
	ok=ok and t.input_lines()==[0,1]
	editor.text="price, tax = 800, 3\nprint(price*count)"
	ok=ok and t.input_lines().is_empty()
	editor.text="price,count = 1200,3\n\nprint(price*count)"
	await tree.process_frame
	var fixed=editor.text
	ok=ok and "price" in t.suggestions.supplied_names and "count" in t.suggestions.supplied_names
	t.submit()
	await wait_job(t)
	ok=ok and t.cash()==starting and t.feedback.text.contains("1 / 3") and not t.fix_button.disabled
	ok=ok and t.input_lines()==[0] and t.feedback.text.contains("덮어써요")
	for i in 3:
		var cells=t.result_cells[i]
		ok=ok and cells[0].text==("일치" if i==0 else "다름") and cells[2].text==["3600","0","4600"][i] and cells[3].text=="3600"
	print("MULTI INPUT ",ok)
	t.remove_inputs()
	ok=ok and editor.text.strip_edges()=="print(price*count)"
	editor.undo()
	ok=ok and editor.text==fixed
	t.remove_inputs()
	t.submit(true)
	await wait_job(t)
	ok=ok and t.result_cells[0][3].text=="3600" and t.result_cells[1][3].text=="—" and t.cash()==starting
	t.submit()
	await wait_job(t)
	for cells in t.result_cells: ok=ok and cells[0].text=="일치" and cells[2].text==cells[3].text
	ok=ok and t.cash()==starting+30000 and 3 in t.data.done
	t.switch_tab(0)
	var alternate=[
		"unique=set(names)\ncount=0\nfor name in unique: count+=1\nprint(count)",
		"print(int(members/2), members - int(members/2)*2)",
		"def choose(rows):\n    a=[]\n    for name,n in rows:\n        if n>=80: a.append(name)\n    a.sort()\n    return a\nprint(choose(students))",
		"print(sum([price]*count))",
		"amount=0\nfor p,n in orders: amount+=sum([p]*n)\nprint(amount)",
		"a=[]\nfor k,v in stock.items():\n    if v<3: a.append(k)\na.sort()\nprint(a)",
		"word=''.join(parts)\nprint(word[::-1])"]
	for i in alternate.size():
		var result=t.model.grade(t.host,t.model.WORK[i],alternate[i])
		if not result.ok:
			print("ALTERNATE FAIL ",i," ",result)
			ok=false
	print("BOARD ",ok)
	return ok

func run(host):
	var t=host.town
	var previous=t.data.duplicate(true)
	t.data=t.model.fresh()
	t.open()
	var ok=await board(t)
	var c=t.data.career
	var ui=t.career_ui
	t.switch_tab(6)
	ui.contract(t,4)
	ok=ok and t.page==6
	t.data.done.append(2)
	t.data.done.append(4)
	ui.intro_box.text="파이썬 개발자"
	ui.save_intro(t)
	for i in [2,3,4]: ui.toggle(t,i)
	ui.preview(t,0)
	ok=ok and t.page==11 and c.portfolio==[2,3,4] and c.intro=="파이썬 개발자"
	t.switch_tab(7)
	var starting=t.cash()
	var expected=0
	for f in 3:
		ui.apply_to(t,f)
		if t.work_id!=7+f: return false
		t.field.text="print(0)"
		t.submit()
		await wait_job(t)
		ok=ok and f not in c.passed
		if not await solve(t,f): return false
		if f==0:
			ui.apply_to(t,f)
			ui.answer(t,(C.QUESTIONS[f][0][2]+1)%3)
			ok=ok and ui.round_no==0 and f not in c.offers
			for j in 2: ui.answer(t,C.QUESTIONS[f][j][2])
		else:
			t.close()
			host.life.open("city")
			host.hero.position=host.life.room.position+Vector3(9+f*8,0,-10.6)
			host.life.interact()
			if host.life.page!="foyer"+str(f): return false
			host.life.room.workplace.action("apply")
			if host.life.page!="interview"+str(f): return false
			var interview=host.life.room.workplace
			interview.action("apply")
			interview.choose((C.QUESTIONS[f][0][2]+1)%3)
			ok=ok and interview.turn==0 and f not in c.offers
			for j in 2: interview.choose(C.QUESTIONS[f][j][2])
		ok=ok and t.page==12 and f in c.offers
		ui.accept(t)
		ok=ok and c.job==f+1 and C.rank_title(c)=="신입"
		ui.office(t)
		var life=host.life
		ok=ok and life.page=="office" and life.room.actor!=null
		host.hero.position=life.room.actor.global_position+Vector3.RIGHT
		life.interact()
		ok=ok and life.popup.visible and life.speaker.text.contains(C.FIRMS[f][3])
		life.dismiss()
		for action in life.room.actions:
			if action[0]=="pc":
				host.hero.position=life.room.position+action[2]
				life.interact()
				break
		ok=ok and t.visible and t.page==8
		for i in range(3+3*f,6+3*f):
			ui.start(t,i)
			if not await solve(t,i): return false
			expected+=C.wage(i)+C.bonus(i)
			if f==1 and i%3>0: expected+=20000
			if f==2 and i%3==1: expected+=30000
			ok=ok and t.cash()==starting+expected
			if i%3==0:
				t.close()
				var room_ui=life.room.workplace
				room_ui.action("raise")
				room_ui.choose([2,0,1][f])
				ok=ok and c.deals[f]==f
				life.open("meet"+str(f))
				var meeting=life.room.workplace
				meeting.action("brief")
				ok=ok and life.popup.visible
				life.dismiss()
				meeting.action("review")
				while meeting.worker.is_started(): await host.get_tree().process_frame
				ok=ok and life.popup.visible and t.cash()==starting+expected
				life.dismiss()
				meeting.action("pair")
				ok=ok and t.work_id==7+i+1
				t.close()
				life.open("office")
				t.open(8)
		ok=ok and C.rank_title(c)=="팀장"
		t.close()
		life.leave()
		t.open(7)
	ui.contract(t,4)
	ui.accept(t)
	for i in range(12,15):
		ui.start(t,i)
		if not await solve(t,i): return false
		expected+=C.wage(i)
	ui.start(t,12)
	if not await solve(t,12): return false
	ok=ok and t.cash()==starting+expected and c.passed.size()==15
	ui.contract(t,0)
	ui.accept(t)
	ok=ok and c.job==0
	ui.contract(t,1)
	ui.accept(t)
	ok=ok and c.job==1 and C.rank_title(c)=="팀장"
	t.close()
	t.commit()
	host.load_progress()
	ok=ok and t.data.career==c and t.cash()==starting+expected
	var raw=host.snapshot()
	var record=host.unpack(JSON.parse_string(JSON.stringify(raw)))
	ok=ok and not record.is_empty() and record.town.career==c
	var old=raw.duplicate(true)
	old.town.career.erase("deals")
	ok=ok and host.unpack(old).town.career.deals==[0,0,0]
	old.town.career.deals=[0,3,0]
	ok=ok and host.unpack(old).is_empty()
	print("WORKPLACE ",ok," deals=",c.deals)
	raw.town.career.passed.append(3)
	ok=ok and host.unpack(raw).is_empty()
	raw.town.erase("career")
	ok=ok and host.unpack(raw).town.career==C.fresh()
	ok=await studio_check(t) and ok
	t.data=previous
	t.commit()
	print("CAREER ",ok," income=",expected)
	return ok
