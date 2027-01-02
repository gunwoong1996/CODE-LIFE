extends RefCounted

const CREAM="fff0ce"
const COAL="25394a"
const PINE="255961"
const BRASS="ffbe61"
const ROSE="b74736"

static func street(r):
	r.game.camera.environment=null
	r.game.camera.far=76.
	preload("res://scripts/hills.gd").build(r,23.,10.)
	r.piece(0,-.14,13,27,.17,4,"579eac","water")
	for i in 13:
		r.piece(i*1.5-9,.54,9.86,.12,1.1,.15,COAL)
	for y in [.34,.98]: r.piece(0,y,9.86,19,.11,.13,PINE)
	for i in 9:
		var x=i*2.15-8.6
		r.piece(x,.72,15,.94,4.3+cos(i*1.65),1.14,"387964","ball")
	for i in 2:
		r.piece(-6+12*i,3.1,17,2.7,6.4,2.7,CREAM,"pole")
		r.piece(-6+12*i,7.48,17,3.73,3,3.73,ROSE,"cone")
	r.piece(0,-.32,0,32,.5,32,"82ab64")
	r.piece(0,-.056,0,10,.1,20,"d9bc91")
	for i in 22:
		r.piece(0,-.027,i-11.5,5.8,.05,.975,["ccab85","dbbc92","d2b38f"][i%3])
	for s in [-1,1]:
		for j in 20:
			r.piece(s*3.86,.004,j-9.5,1.51,.014,.976,["e5caa1","efd9b7"][j%2])
			r.piece(s*3.21,.016,j-9.5,.08,.018,.76,BRASS)
		r.piece(s*3,.035,0,.18,.074,23,CREAM)
		for i in 3:
			var first=r.start_group()
			var z=6-i*5.4
			var facade=["e9ae7a","ffdf9c","acd2c1"][(i+(1 if s>0 else 0))%3]
			var trim=[PINE,ROSE,"497490"][i]
			r.piece(s*6.98,2.52,z,4.6,5.1,5.25,facade)
			r.piece(s*6.98,5.15,z,5.2,.28,5.44,CREAM)
			r.piece(s*6.98,5.47,z,5.32,.32,5.52,trim)
			for side in [-1,1]:
				r.piece(s*6.98+side*1.27,6.24,z,3.12,.19,5.5,trim,"box",Basis(Vector3.BACK,-side*.49))
			r.piece(s*6.98,6.99,z,.26,.24,5.57,BRASS)
			r.piece(s*7.91,6.89,z-.92,.53,2.11,.57,ROSE)
			r.piece(s*7.91,7.91,z-.92,.69,.17,.73,CREAM)
			for j in [-1,1]:
				for y in [1.46,3.86]:
					r.piece(s*4.67,y,z+1.44*j,.14,1.65,1.44,CREAM)
					r.piece(s*4.55,y,z+1.44*j,.1,1.43,1.24,"ffe49a" if r.game.period==2 else "39768a")
					r.piece(s*4.47,y,z+1.44*j,.08,1.46,.075,CREAM)
					r.piece(s*4.47,y+.21,z+1.44*j,.08,.072,1.25,CREAM)
				r.piece(s*4.31,3.06,z+j*1.44,.4,.23,1.54,ROSE)
				for k in 5:
					r.piece(s*4.28,3.24,z+j*1.44+(k-2)*.28,.33,.26,.37,"5d9947","ball")
					r.piece(s*4.13,3.34,z+j*1.44+(k-2)*.28,.16,.18,.18,["ff9883","fff2a3","fda1ba"][k%3],"ball")
			r.piece(s*4.61,1.15,z,.21,2.3,1.19,trim)
			r.piece(s*4.45,1.08,z+.32,.13,.13,.13,BRASS,"ball")
			r.piece(s*4.3,1.96,z-.76,.29,.43,.28,"ffe49a")
			r.piece(s*4.3,2.22,z-.76,.38,.21,.39,COAL,"cone")
			if r.game.period==2 and i==1:
				var glow=OmniLight3D.new()
				r.add_child(glow)
				glow.position=Vector3(s*3.8,1.96,z-.76)
				glow.omni_range=4.
				glow.light_energy=.76
				glow.light_color=Color("ffbd71")
			for edge in [-1,1]:
				for level in 9:
					r.piece(s*4.63,.27+.53*level,z+edge*2.43,.18,.48,.29 if level%2 else .47,CREAM)
				r.piece(s*4.28,3.56,z+edge*.58,.86,.065,.065,BRASS)
			r.piece(s*3.96,3.34,z,.14,.48,1.54,trim)
			r.piece(s*3.87,3.13,z,.07,.056,1.55,BRASS)
			preload("res://scripts/outdoors.gd").shopfront(r,s,z,i)
			r.register_group(first,AABB(Vector3(3.31 if s>0 else -9.9,0,z-2.75),Vector3(6.59,8.1,5.5)))
			var shade_start=r.start_group()
			for j in 11:
				r.piece(s*4.12,2.68,z+(j-5)*.42,1.39,.12,.419,trim if j%2==0 else CREAM,"box",Basis(Vector3.BACK,s*.29))
			r.register_group(shade_start,AABB(Vector3(3.32 if s>0 else -4.85,2.35,z-2.4),Vector3(1.53,.73,4.8)))
			if s==1:
				var shop=r.game.town.model.STORES[i]
				r.item("store"+str(i),shop+" 방문",3.72,z)
				r.label(shop+("   ✓" if i+3 in r.game.town.data.done else ""),3.56,3.08,z,.0052).billboard=BaseMaterial3D.BILLBOARD_ENABLED
			if s==-1 and i>0:
				var shop_name=["","라임 피팅룸","나무 가구"][i]
				r.item("store"+str(i+2),shop_name+" 입장",-3.72,z)
				r.label(shop_name,-3.56,3.08,z,.0052).billboard=BaseMaterial3D.BILLBOARD_ENABLED
			if s==-1 and i==0:
				r.item("home","자취방으로",-3.72,z)
				r.label("바다 전망 스튜디오" if 9 in r.game.town.data.active else "나의 자취방",-3.52,3.08,z,.0055).billboard=BaseMaterial3D.BILLBOARD_ENABLED
				r.piece(-3.83,.021,z,1.31,.042,1.78,ROSE)

		for z in [-6.8,-1.93,3.28]:
			var tree_start=r.start_group()
			var x=3.37*s
			r.piece(x,1.34,z,.19,2.68,.19,"804e38","pole")
			r.solid(x,z,.36,.36)
			for j in 4:
				r.piece(x+.58*cos(j*1.7),2.85+j*.24,z+.49*sin(j*1.7),1.74,1.48,1.81,["387951","529657","7fb850","b6d761"][j],"ball")
			for k in 7:
				var a=TAU*k/7
				r.piece(x+.99*cos(a),3.25+.52*sin(3*a),z+.99*sin(a),.89,.64,.85,["81bd60","a8ce68","f2ac9b"][k%3],"ball")
			r.register_group(tree_start,AABB(Vector3(x-1.34,1.85,z-1.34),Vector3(2.68,2.82,2.68)))
		var column_start=r.start_group()
		r.piece(s*2.51,1.85,-8.64,.76,3.7,.78,CREAM)
		r.piece(s*2.51,3.68,-8.64,1.14,.27,1.12,PINE)
		r.piece(s*2.51,4.08,-8.64,.61,.61,.61,BRASS,"ball")
		r.piece(s*5.89,.74,-8.64,6.2,1.48,.44,"cf9361")
		r.piece(s*5.89,1.54,-8.64,6.3,.17,.6,CREAM)
		r.register_group(column_start,AABB(Vector3(1.85 if s>0 else -9.2,0,-9.24),Vector3(7.35,4.48,1.21)))
		for i in 5:
			r.piece(s*(2+i*1.7),1,-12,.94,5+sin(i),1.6,"347760","ball")
	var arch_start=r.start_group()
	r.piece(0,3.33,-8.69,4.8,.73,.39,PINE)
	r.piece(0,3.76,-8.69,5.56,.13,.62,BRASS)
	r.label("코드대학교    ·    정문",0,3.33,-8.45,.007)
	r.register_group(arch_start,AABB(Vector3(-2.84,2.8,-9.2),Vector3(5.68,1.18,1.12)))
	r.item("gate","정문으로 들어가기",0,-7.5)

static func lobby(r):
	r.portal(-4.12,"plaza","광장으로")
	r.casement(4.15)
	r.piece(0,.012,2.51,3.12,.023,2.67,PINE)
	for s in [-1,1]:
		r.piece(s*1.41,.029,2.52,.066,.017,2.63,BRASS)
		r.piece(s*1.54,1.8,-3.66,.32,3.62,.34,CREAM,"pole")
		r.solid(1.51*s,-.92,.16,5.48)
		for i in 13:
			var z=1.65-i*.35
			r.piece(1.5*s,.51+.16*i,z,.084,1.01,.084,PINE,"pole")
		r.piece(s*1.5,1.98,-.45,.13,.13,4.77,BRASS,"box",Basis(Vector3.RIGHT,.429))
	for i in 12:
		var h=.16*(i+1)
		r.piece(0,h*.5,1.475-i*.35,2.96,h,.35,"b86e46")
		r.piece(0,h+.004,1.475-i*.35,2.98,.019,.35,CREAM)
		r.piece(0,h+.019,1.475-i*.35,1.66,.018,.35,PINE)
	r.piece(0,.96,-3.22,2.99,1.92,1.36,CREAM)
	r.piece(0,3,-3.74,2.68,.69,.16,PINE)
	r.label("2F     강의실  ·  실습실",0,3,-3.62,.0045)
	r.item("hall","2층 복도로",0,-2.93)
	r.actions[-1][2].y=1.92
	r.piece(4.12,.55,-.9,2.91,1.1,1.17,PINE)
	r.piece(4.12,1.13,-.9,3.08,.12,1.3,"bd8457")
	r.solid(4.12,-.9,3.08,1.3)
	r.label("안 내",4.12,.63,-.285,.005)
	r.item("info","층별 안내",4.12,.24)
	r.fern(-4.48,.52)
	r.fern(5.06,1.12)
