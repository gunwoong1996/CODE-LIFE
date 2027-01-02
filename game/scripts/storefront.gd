extends Node3D

const NAMES=["책갈피 서점","봄결 꽃집","해뜰 빵집","솔빛 주택","단풍 아파트","해솔 아파트"]
const KEEPERS=["서점지기 윤","플로리스트 봄","제빵사 준"]
const ACCENTS=["27566a","307765","af523a","548273","ae5439","306384"]
const STOCK=["신간 추천","오늘의 꽃다발","오븐에서 막 나온 빵"]
const NOTES=["예약 도서를 찾기 쉽게 도서 코드를 정리해 주세요.","한 다발에 세 송이씩 담아요. 몇 다발을 만들 수 있을까요?","남은 빵은 이웃과 나눠요. 종류별로 남은 수량을 합쳐 주세요."]
const TASKS=[
	["서점 · 예약 서가","a는 예약 도서 코드 목록이에요. 중복을 빼고 작은 순서로 정렬한 목록을 출력하세요.","print(a)",[["a = [8, 3, 8, 1]","[1, 3, 8]"],["a = []","[]"],["a = [5, 5]","[5]"]],"print(sorted(set(a)))"],
	["꽃집 · 작은 꽃다발","입고량 a를 모두 합쳐 한 다발에 3송이씩 묶어요. 완성한 다발 수와 남은 송이 수를 공백으로 나눠 출력하세요.","total = sum(a)\nprint(total)",[["a = [4, 6, 1]","3 2"],["a = [0]","0 0"],["a = [3, 6]","3 0"]],"print(sum(a)//3, sum(a)%3)"],
	["빵집 · 마감 기부","a는 종류별로 구운 개수예요. 각 종류에서 최대 2개씩 팔았어요. 남은 빵의 총 개수를 출력하세요.","left = 0\nfor qty in a:\n    pass\nprint(left)",[["a = [1, 2, 5]","3"],["a = [0, 1]","0"],["a = [5, 6]","7"]],"print(sum([max(0,x-2) for x in a]))"]
]
const FIRST=170
var r
var id
var keeper
var receipt
var parcel
var display
var elapsed=0.

func build(room,index):
	r=room
	id=index
	r.add_child(self)
	var tone=ACCENTS[id]
	r.portal(4.48,"city","상점 거리" if id<3 else "주택가")
	if id<3: r.casement(-4.16)
	r.piece(0,.018,1.94,4.78,.032,2.61,tone)
	for side in [-1,1]:
		for dy in [.0,.1]:
			r.piece(0,.038,1.94+side*(1.14-dy),4.53,.009,.034,"ffdc95")
	if id>=3:
		residence(tone)
		return
	r.piece(.1,2.98,-3.69,4.91,1.03,.22,tone)
	for y in [2.54,3.42]: r.piece(.1,y,-3.54,4.76,.046,.046,"ffd982")
	r.label(NAMES[id],.1,3.,-3.52,.009)
	r.piece(0,.5,-1.42,4.14,1.,.91,tone)
	r.piece(0,1.04,-1.42,4.34,.11,1.04,"f5c281")
	for j in 17:
		r.piece(-2+j*.25,.49,-.954,.045,.9,.046,"cf9361")
	r.solid(0,-1.42,4.14,.92)
	r.item("commission","점원에게 의뢰 받기",0,-.33)
	r.item("browse",STOCK[id]+" 살펴보기",-2.97,1.4)
	r.piece(1.5,1.34,-1.35,.63,.5,.12,"254254")
	receipt=r.label("",1.5,1.36,-1.26,.003)
	keeper=preload("res://scripts/student_rig.gd").new()
	add_child(keeper)
	keeper.bind_student(r.game.rig,"yuna",r.game.npc_meshes)
	keeper.uniform([2,0,1][id])
	keeper.lighting(r.game.sun)
	keeper.position=Vector3(0,0,-2.32)
	keeper.rotation.y=PI
	r.solid(0,-2.32,.5,.5)
	r.label(KEEPERS[id],0,1.98,-2.32,.0048).billboard=BaseMaterial3D.BILLBOARD_ENABLED
	for side in [-1,1]:
		var x=side*4.36
		r.solid(x,.68,1.79,2.38)
		if id==0:
			r.piece(x,1.25,.38,2.,2.5,.37,"794433")
			for level in 4:
				var y=.22+.56*level
				r.piece(x,y,.78,2.1,.086,.76,"d9a161")
				for j in 11:
					var h=.28+.045*((j+level)%5)
					var bx=x-.86+j*.17
					r.piece(bx,y+.052+h*.5,.85,.15,h,.45,["265465","bf6352","ecbc68","4b8874","8876a1"][(j+level)%5])
					r.piece(bx,y+.14,1.08,.13,.036,.015,"ffe3b1")
		elif id==1:
			for row in 3:
				var y=.84-.26*row
				r.piece(x,y*.5,row*.68,1.96,y,.67,"b37b51")
				for col in 3: bouquet(x-.62+col*.62,y,row*.68,col+row)
		else:
			for level in 3:
				var y=.54+level*.52
				r.piece(x,y,.67,2.,.11,1.8,"945635")
				for j in 3:
					for k in 3: loaf(x-.61+j*.61,y+.17,.09+k*.56,level)
			for dx in [-.93,.93]: r.piece(x+dx,.84,.05,.09,1.7,.09,tone)
	if id==1: bouquet(-1.47,1.1,-1.28,1)
	elif id==2: loaf(-1.38,1.21,-1.37,0)
	else:
		for j in 4: r.piece(-1.46,1.15+j*.1,-1.4,.63,.093,.44,ACCENTS[j],"box",Basis(Vector3.UP,j*.12))
	parcel=Node3D.new()
	add_child(parcel)
	parcel.position=Vector3(.8,1.1,-1.25)
	r.game.part(parcel,Vector3(0,.14,0),Vector3(.53,.28,.43),"e3b682")
	r.game.part(parcel,Vector3(0,.30,0),Vector3(.57,.08,.47),tone)
	r.game.part(parcel,Vector3(0,.17,0),Vector3(.09,.36,.48),"fff1d2")
	for side in [-1,1]:
		r.game.part(parcel,Vector3(side*.083,.39,0),Vector3(.23,.11,.14),"e6654a","ball").rotation.z=side*.48
	display=r.label("의뢰 완료   ✓",0,2.22,-3.48,.0048)
	display.modulate=Color("ffda82")
	update_sign()

func update_sign():
	var done=FIRST+id in r.game.town.data.training
	display.visible=done
	parcel.visible=done
	receipt.text="완료" if done else "접수"
	for action in r.actions:
		if action[0]=="commission": action[1]=KEEPERS[id]+(" · 의뢰 복습" if done else " · 의뢰 받기")

func _process(dt):
	if not keeper or not is_visible_in_tree() or r.game.coach.visible: return
	elapsed+=dt
	var delta_pos=r.game.hero.global_position-keeper.global_position
	if delta_pos.length()<3.5:
		keeper.rotation.y=lerp_angle(keeper.rotation.y,atan2(-delta_pos.x,-delta_pos.z),minf(1.,dt*5))
		keeper.chat(elapsed)
	else: keeper.walk(dt,0.,false,elapsed)

func bouquet(x,y,z,index):
	r.piece(x,y+.18,z,.43,.36,.43,"f6e0bd","pole")
	for j in 6:
		var dx=cos(j*2.4)*.18
		var dz=sin(j*2.4)*.17
		var h=.59+.064*(j%3)
		r.piece(x+dx,y+.43,z+dz,.029,.45,.029,"35664a")
		for k in 5:
			r.piece(x+dx+.066*cos(k*TAU/5),y+h,z+dz+.066*sin(k*TAU/5),.1,.107,.105,["ff927e","fff0bc","cc9de9","f4b351"][index%4],"ball")
		r.piece(x+dx,y+h+.035,z+dz,.09,.087,.09,"ffbb46","ball")

func loaf(x,y,z,kind):
	r.piece(x,y,z,.53,.26,.36,["dc8635","b76731","efae54"][kind],"ball")
	for dx in [-.12,0,.12]:
		r.piece(x+dx,y+.113,z,.037,.033,.17,"ffda90","box",Basis(Vector3.UP,.43))

func residence(tone):
	r.label(NAMES[id],.1,3.36,-3.58,.008)
	r.piece(.1,2.12,-3.66,3.48,1.78,.15,"875232")
	r.piece(.1,2.12,-3.54,3.31,1.62,.08,["8ac7c4","ecbc85","81aec9"][id-3])
	for j in 5:
		r.piece(-1.05+j*.57,1.81,-3.45,.92,.46+abs(sin(j+id))*.66,.075,tone,"ball")
	r.piece(.94,2.54,-3.43,.5,.5,.059,"fff3bd","ball")
	var side=1 if id==4 else -1
	var x=side*3.72
	r.piece(x,.38,-.14,2.99,.72,1.21,tone)
	r.piece(x,.94,-.67,3.03,.96,.32,tone)
	for dx in [-.92,0,.92]:
		r.piece(x+dx,.74,-.05,.89,.23,.88,"ffd296","ball")
		r.piece(x+dx,1.04,-.44,.92,.72,.37,"ffe9cc","ball")
	r.solid(x,-.14,3.,1.37)
	r.bookcase(-4.35)
	r.fern(-side*4.68,1.23)
	r.piece(0,.46,-1.44,2.74,.12,1.22,"ab6d47")
	for dx in [-1,1]: r.piece(dx,.23,-1.44,.13,.46,1.03,tone)
	r.piece(0,.54,-1.44,.78,.04,.53,"fff2cc")
	r.solid(0,-1.44,2.74,1.22)
	r.item("homes","주거 계약 안내서 보기",0,-.38)
	r.label("주거 계약 안내",0,.95,-1.4,.0045)
