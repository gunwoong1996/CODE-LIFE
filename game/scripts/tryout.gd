extends CanvasLayer

var g
var original={}
var picker
var veil
var badge
var button
var active=false
const FIELDS=["stage","scratch","scratch_pos","profile","completed","attempts","missed","positions","drafts","playground","page_index","yaw","pitch","zoom"]

func setup(host,base):
	g=host
	layer=12
	button=g.button(base,"테스트 모드",594,18,211,toggle)
	badge=g.words(self,"테스트 모드  ·  임시 진행  /  설정에서 종료",21,679,570,16)
	badge.modulate=Color("ffce76")
	badge.hide()
	veil=g.ui(self,ColorRect.new(),0,0,1280,720)
	veil.color=Color("061420cc")
	picker=g.panel(veil,262,128,756,458)
	g.words(picker,"테스트 모드   /   시작 지점 선택",36,22,684,24)
	g.words(picker,"기존 진도는 그대로 두고 체험합니다. 종료 시 체험 기록은 사라집니다.",36,78,686,17)
	for i in 3:
		g.button(picker,["졸업생","직장인","창업자"][i],36,138+72*i,188,start.bind(i))
		g.words(picker,["15학점과 대표작 3개 · 채용 시험부터 시작","모아랩 신입 · 출근, 업무, 승진과 이직","제품 2개 출시 · 직원, 투자와 사옥 확장"][i],248,144+72*i,483,17)
	g.button(picker,"취소",36,370,684,veil.hide)
	veil.hide()

func toggle():
	if active: stop()
	else: veil.show()

func start(mode):
	if active or g.job.is_started() or g.town.worker.is_started() or g.life.visible:
		veil.hide()
		g.preferences.status.text="현재 실행을 마친 뒤 다시 시도하세요."
		return
	g.commit_input()
	if not g.save_progress():
		veil.hide()
		g.preferences.status.text="기존 진도 저장 실패 · 진입 보류"
		return
	for key in FIELDS: original[key]=g.get(key)
	original.coach=[g.coach.drafts,g.coach.task,g.coach.guided,g.coach.drill]
	g.coach.drafts={}
	g.coach.task=0
	g.coach.code=null
	g.coach.page=0
	original.news=g.town.studio_ui.news
	g.town.studio_ui.news=""
	original.town=g.town.data
	original.festival=g.festival.data
	original.back=[g.life.back_to,g.life.back_view,g.life.back_pos]
	original.hero=g.hero.transform
	original.welcome=g.welcome.visible
	original.lesson=g.lesson.visible
	original.camera=g.camera.transform
	original.fov=g.camera.fov
	active=true
	veil.hide()
	g.preferences.hide()
	g.preferences.status.text=""
	badge.show()
	button.text="테스트 종료 · 복귀"
	g.life.back_to=""
	g.playground=false
	g.stage=0
	g.scratch=g.SAMPLE
	g.scratch_pos=Vector2i.ZERO
	g.profile={"student":"체험생","style":1}
	for key in ["completed","attempts","missed","positions","drafts"]: g.set(key,{})
	for i in g.tasks.size():
		g.completed[i]=true
		g.attempts[i]=1
	g.town.data=g.town.model.fresh()
	var d=g.town.data
	d.trial_cash=3000000
	d.club=true
	d.done=[0,1,2,3,4,5,6]
	d.drafts=g.town.model.examples()
	d.career.intro="파이썬으로 문제를 해결합니다."
	d.career.portfolio=[3,4,5]
	if mode==1:
		d.career.job=1
		d.career.offers=[0,1,2]
		d.career.passed=[0,1,2]
	if mode==2:
		d.studio.title="코드 스튜디오"
		d.studio.events=[0,1,9,11]
		d.studio.drafts[0]="print(won-1000 if won>=10000 else won)"
		d.studio.drafts[1]="print(sum(expenses.get(category, [])))"
	g.festival.data=g.festival.fresh()
	g.festival.update_world()
	g.lesson.hide()
	g.welcome.hide()
	g.hud.show()
	g.camera.fov=58
	g.question()
	g.save_note.text="테스트 · 저장 안 함"
	if mode==0: g.town.open(7)
	elif mode==1: g.life.open("office")
	else: g.life.open("studio")

func stop():
	if not active: return
	if g.job.is_started() or g.town.worker.is_started():
		g.preferences.status.text="실행이 끝난 뒤 다시 종료하세요."
		return
	if g.town.visible: g.town.close()
	if g.life.visible: g.life.leave()
	g.save_delay.stop()
	g.preferences.hide()
	g.preferences.status.text=""
	badge.hide()
	button.text="테스트 모드"
	for key in FIELDS: g.set(key,original[key])
	g.coach.drafts=original.coach[0]
	g.coach.code=null
	g.coach.page=0
	g.coach.task=original.coach[1]
	g.coach.guided=original.coach[2]
	g.coach.drill=original.coach[3]
	g.town.studio_ui.news=original.news
	g.town.data=original.town
	g.festival.data=original.festival
	g.festival.update_world()
	g.life.back_to=original.back[0]
	g.life.back_view=original.back[1]
	g.life.back_pos=original.back[2]
	g.hero.transform=original.hero
	g.camera.transform=original.camera
	g.camera.fov=original.fov
	g.lesson.visible=original.lesson
	g.welcome.visible=original.welcome
	g.hud.visible=not original.lesson and not original.welcome
	g.question()
	g.save_delay.stop()
	g.save_note.text="기존 진도 복귀"
	g.town.look()
	original.clear()
	active=false
