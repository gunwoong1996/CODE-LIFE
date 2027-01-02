extends RefCounted

const IVORY="fff0c9"
const INK="203d50"
const JADE="276968"
const BRASS="edb760"
const CLAY="ae533c"
const LEAF=["377959","679e50","92bd56"]

static func blooms(r,x,y,z,span,count,seed):
	for i in count:
		var a=i*2.4+seed
		var dx=x+span*(float(i)/count-.5)
		var dz=z+.13*sin(a)
		var h=.21+.094*cos(a)
		r.piece(dx,y+h*.44,dz,.23,h,.24,LEAF[i%3],"ball")
		if i%2==0:
			for k in 5:
				var b=k*TAU/5.
				r.piece(dx+.056*cos(b),y+h,dz+.056*sin(b),.09,.065,.089,[IVORY,"ff9681","ffaed3"][i%3],"ball")
			r.piece(dx,y+h+.022,dz,.075,.066,.076,BRASS,"ball")

static func street(r):
	var low=r.game.preferences.values.quality<2
	for side in [-1,1]:
		for i in 34:
			var z=-8.1+i*.51
			r.piece(side*2.83,.01,z,.22,.026,.48,["c37650","a65847","db9260"][i%3])
			for j in 3:
				r.piece(side*(2.31-j*.84),.003,z,.802,.011,.485,["ddb488","e6c197","eecfa5"][(j+i)%3])
		for z in [-6.8,-1.93,3.28]:
			var x=3.37*side
			r.piece(x,.085,z,.86,.15,.83,"ad7148","pole")
			r.piece(x,.164,z,.75,.031,.74,"664535","pole")
			blooms(r,x,.175,z+.12,.72,6 if low else 12,side)
			for h in [1.82,2.23]:
				r.piece(x,h,z,.24,.071,.23,BRASS,"pole")
		for i in 3:
			var z=6.-5.4*i
			r.piece(side*3.98,.028,z,1.19,.028,1.38,[JADE,CLAY,INK][i])
			for dx in [-.51,.51]: r.piece(side*3.98,.046,z+dx,1.03,.018,.04,BRASS)
	for z in [-4.75,.64,6.03]:
		for i in 19:
			var x=(i-9)*.43
			var y=4.12+.032*x*x
			if i<18: r.piece(x+.21,y,z,.46,.032,.036,INK,"box",Basis(Vector3.BACK,.064*x))
			if i%2: continue
			r.piece(x,y-.1,z,.036,.21,.036,INK)
			r.piece(x,y-.26,z,.18,.24,.18,"fff1ad","ball")
			r.piece(x,y-.16,z,.17,.065,.17,BRASS,"pole")

static func facade(r,x,front,z,h,kind):
	var small=kind==1
	var id=int((abs(x)-9)/8.)
	var tone=[JADE,CLAY,"355a81"][id]
	if small: tone=["2a536f","368161","ba5739"][id]
	for side in [-1,1]:
		var bx=x+side*3.33
		r.piece(bx,h*.5,z+front*.1,.25,h,.35,IVORY)
		for j in (5 if small else 3):
			r.piece(bx,.34+j*.52,z+front*.19,.37,.45,.33,"d89764")
		r.piece(x+side*.68,1.22,z+front*.34,.065,2.17,.09,BRASS)
		r.piece(x+side*.16,1.03,z+front*.39,.045,.4,.088,BRASS)
		r.piece(x+side*.35,1.57,z+front*.313,.58,.98,.025,"336373","glass")
		for dx in [-.12,0,.12]:
			r.piece(x+side*1.08+dx,1.81,z+front*.29,.028,.41,.24,INK)
		r.piece(x+side*1.08,1.81,z+front*.25,.24,.33,.24,"ffd490")
		r.piece(x+side*1.08,2.05,z+front*.25,.45,.21,.42,tone,"cone")
	r.piece(x,.042,z+front*.52,1.95,.065,.85,tone)
	for y in [h-.13,h+.38]:
		r.piece(x,y,z,7.43,.11,.62,IVORY)
	if small:
		# Each shop has its own icon above the awning, visible from the street.
		var sign_z=z+front*.4
		r.piece(x,4.51,sign_z,1.48,1.48,.17,tone,"ball")
		if id==0:
			for side in [-1,1]:
				r.piece(x+side*.22,4.51,sign_z+front*.112,.42,.64,.065,IVORY,"box",Basis(Vector3.BACK,side*.2))
		elif id==1:
			for k in 6:
				r.piece(x+.33*cos(k*TAU/6),4.51+.33*sin(k*TAU/6),sign_z+front*.112,.44,.44,.065,"ffcec3","ball")
			r.piece(x,4.51,sign_z+front*.164,.36,.36,.062,BRASS,"ball")
		else:
			r.piece(x,4.51,sign_z+front*.112,1.12,.64,.08,BRASS,"ball")
			for dx in [-.24,0,.24]:
				r.piece(x+dx,4.53,sign_z+front*.176,.087,.29,.038,IVORY,"box",Basis(Vector3.BACK,.47))
		for j in 14:
			r.piece(x+j*.5-3.25,2.38,z+front*1.44,.497,.28,.13,tone if j%2 else IVORY)
			r.piece(x+j*.5-3.25,2.26,z+front*1.44,.49,.21,.138,tone if j%2 else IVORY,"ball")
		for dx in [-2.21,2.21]:
			r.piece(x+dx,.47,z+front*.37,1.8,.32,.53,"995936")
			blooms(r,x+dx,.63,z+front*.4,1.63,12,id)
		for side in [-1,1]:
			r.piece(x+side*1.88,h+.92,z-front*1.56,4.22,.16,3.87,tone,"box",Basis(Vector3.BACK,-side*.43))
		r.piece(x,h+1.77,z-front*1.56,.23,.18,4.,BRASS)
	elif kind==2:
		for dx in [-3.15,-1.12,1.12,3.15]:
			r.piece(x+dx,h*.5,z+front*.4,.13,h,.27,tone)
		for j in 5: r.piece(x-2.8+j*1.4,2.84,z+front*.68,1.37,.14,1.4,INK if j%2 else tone)
	else:
		for j in 6: r.piece(x-2.75+j*1.1,h+.53,z,.09,.84,.09,tone)
		r.piece(x,h+.96,z,6.53,.09,.09,tone)

static func park(r):
	var low=r.game.preferences.values.quality<2
	for side in [-1,1]:
		for i in 34:
			var x=-23.37+i*.387
			var z=-15.+side*(3.+.092*sin(i*2.4))
			r.piece(x,.093,z,.51,.16+.13*abs(sin(i)),.39,["98ac95","b7bc9f","c2ceac"][i%3],"ball")
		for j in 6:
			blooms(r,-26.+j*3.56,.05,-15+side*5.88,2.62,7 if low else 16,j)
		for j in (75 if low else 360):
			var x=-28.+fposmod(j*9.77,22.)
			var z=-15+side*(3.32+fposmod(j*2.47,1.43))
			r.piece(x,.125,z,.086,.16+.16*abs(cos(j)),.049,LEAF[j%3],"reed",Basis(Vector3.BACK,.29*sin(j)))
	for x in [-25,-9]:
		for z in [-19,-11]:
			for dx in [-.84,.84]:
				r.piece(x+dx,.41,z,.14,.82,.14,"7f4c36","pole")
				r.piece(x+dx,.84,z,.19,.09,.19,BRASS,"pole")
			r.piece(x,.66,z,1.71,.098,.1,"a46242")
	for j in 11:
		r.piece(-17,.087,-13.16+j*.24,1.86,.04,.226,"bd7846","wood")
	for side in [-1,1]:
		for z in [-13.2,-12.1,-11.]:
			r.piece(-17+side*.86,.48,z,.14,.95,.14,"7d513d","pole")
			r.piece(-17+side*.86,.96,z,.18,.065,.18,BRASS,"pole")
		r.piece(-17+side*.86,.77,-12.09,.074,.074,2.24,"81503b")

static func retail(r):
	var index=r.workplace.id
	if index==0:
		for x in [-4.76,3.08]:
			r.piece(x,2.28,-2.25,2.11,.19,.94,JADE)
			for y in [.38,.96,1.54]:
				for j in 5: r.piece(x-.7+j*.35,y,-1.83,.21,.085,.025,"ffdb77")
	elif index==1:
		for x in [-4.4,-2.8]:
			r.piece(x,.904,1.34,.48,.025,.48,IVORY,"pole")
			r.piece(x+.16,1.,1.34,.17,.15,.076,IVORY,"ball")
			for j in 3:
				r.piece(x-.32+.09*j,.906,1.53,.16,.039,.14,"ebac57","ball")
	elif index==2:
		for j in 5:
			r.piece(-4.3+j*.14,2.75,-3.61,.093,.16+j*.13,.06,["7bdacb","acd9df",IVORY,BRASS,CLAY][j])
	elif index==3:
		for j in 4:
			var x=-5.07+j*.57
			r.piece(x,2.01,.2,.05,.18,.05,INK,"pole")
			r.piece(x,1.73,.407,.035,.32,.026,IVORY)
			for s in [-1,1]:
				r.piece(x+s*.059,1.83,.414,.072,.164,.029,IVORY,"box",Basis(Vector3.BACK,-s*.38))
	else:
		for j in 6:
			r.piece(-5.45+j*.44,.042,2.34,.39,.062,.47,[IVORY,JADE,CLAY,BRASS,INK,"9386b2"][j])

static func business(r):
	var w=r.workplace
	if w.kind=="foyer":
		for j in 3:
			var x=-1.71+j*.37
			r.piece(x,1.08,-1.13,.34,.082,.44,w.COLORS[j])
			r.piece(x,1.13,-1.13,.29,.018,.39,IVORY)
		for s in [-1,1]:
			r.piece(3.38+s*.69,1.13,1.02,.22,.067,.53,INK)
			r.piece(3.38+s*.69,1.17,1.12,.14,.019,.14,"62f4b7")
	elif w.kind=="meet" or w.kind=="interview":
		for x in [-1.5,1.5]:
			for j in 3: r.piece(x-.05,1.06,-.83+.064*j,.34,.009,.018,INK)
			r.piece(x+.41,1.17,-.76,.204,.255,.204,"a3dfdb","pole")
			r.piece(x+.41,1.31,-.76,.184,.036,.184,IVORY,"pole")
		for j in 3:
			r.piece(-1.4+j*1.4,2.28,-3.65,1.21,.76,.065,IVORY)
			for bar in 5:
				var h=.13+.39*abs(sin(bar*2.3+j+w.id))
				r.piece(-1.78+j*1.4+bar*.19,2.+h*.5,-3.6,.13,h,.032,w.COLORS[(j+w.id)%3])
	else:
		for s in [-1,1]:
			r.piece(s*3.61,.893,-.28,1.12,.026,.64,w.COLORS[w.id])
			for j in 4:
				r.piece(s*3.61-.45+j*.29,.915,.037,.16,.016,.041,BRASS)

static func finish_room(r):
	if r.workplace:
		if r.workplace.kind=="shop": retail(r)
		else: business(r)
	var home=r.zone=="home" or (r.venue and r.venue.id>=3)
	var campus=r.zone in ["lobby","class","lab","hall"]
	var shop=r.zone.begins_with("shop") or (r.venue and r.venue.id<3)
	var tone=JADE if campus else (CLAY if home else INK)
	if r.venue: tone=r.venue.ACCENTS[r.venue.id]
	if r.zone.begins_with("shop"): tone=r.workplace.COLORS[r.workplace.id]
	for s in [-1,1]:
		for col in 4:
			var z=-2.87+col*1.91
			r.piece(s*5.73,1.06,z,.085,1.51,1.81,tone)
			r.piece(s*5.67,1.05,z,.047,1.29,1.61,"885136" if home else "3c6672")
			for edge in [-1,1]:
				r.piece(s*5.63,1.06,z+edge*.74,.055,1.21,.047,BRASS)
			r.piece(s*5.72,2.76,z,.12,1.35,1.68,"814833" if home else INK)
			r.piece(s*5.63,2.76,z,.084,1.2,1.52,["9ccfd4","65a7c3","e69778"][r.game.period],"glass")
			for dx in [-.74,0,.74]:
				r.piece(s*5.56,2.76,z+dx,.07,1.25,.058,IVORY)
			r.piece(s*5.55,2.91,z,.065,.05,1.52,IVORY)
			r.piece(s*5.53,2.09,z,.29,.095,1.91,"d09b62")
			if col%2==0:
				for j in 4:
					r.piece(s*5.47,2.18,z-.5+j*.31,.21,.19,.24,LEAF[j%3],"ball")
		for y in [.29,1.87,3.57]:
			r.piece(s*5.61,y,0,.14,.083,7.91,BRASS if y<3 else IVORY)
		r.piece(s*5.72,3.76,0,.29,.31,8.04,tone)
	for x in [-4.98,-2.51,2.51,4.98]:
		r.piece(x,4.27,-3.76,.12,.35,.35,tone)
	r.piece(0,4.38,-3.76,11.72,.12,.18,"edbb74")
	for s in [-1,1]:
		var x=s*3.78
		if home or shop:
			r.piece(x,3.73,.22,.056,.75,.056,INK,"pole")
			r.piece(x,3.39,.22,.71,.43,.71,tone,"cone")
			r.piece(x,3.16,.22,.73,.06,.73,BRASS,"pole")
			r.piece(x,3.12,.22,.44,.22,.44,"fff3c2","ball")
		else:
			for j in 7: r.piece(x+j*.164-.49,3.83,-3.69,.125,.51,.13,IVORY if j%2 else tone)
	if r.zone=="home":
		for j in 7:
			r.piece(-4.48,.948,-1.47+j*.23,1.94,.026,.049,IVORY)
		for j in 9:
			for s in [-1,1]:
				r.piece(-.62+j*.41,.061,1.37+s*.92,.14,.019,.14,BRASS,"box",Basis(Vector3.UP,PI/4))
	elif r.zone=="hall":
		for x in [-2.15,2.15]:
			r.piece(x,2.41,-3.68,1.42,1.72,.088,tone)
			r.piece(x,2.41,-3.62,1.21,1.49,.038,IVORY)
			for j in 3:
				r.piece(x-.33+j*.31,2.21,-3.57,.22,.35+.26*j,.034,[CLAY,JADE,BRASS][j])
	elif r.zone=="lobby":
		for j in 11:
			r.piece(2.87+j*.25,.55,-.29,.044,.94,.046,BRASS)
		for y in [.2,2.81,3.48]:
			for s in [-1,1]: r.piece(s*1.54,y,-3.66,.51,.16,.51,BRASS,"pole")
	elif r.zone in ["lab","class"]:
		r.piece(-.27,1.14,-3.44,4.82,.09,.27,"bb794a")
		for i in 4: r.piece(-1.92+.36*i,1.22,-3.38,.26,.052,.052,[IVORY,"ffafad","99d9da",BRASS][i])
	elif r.headquarters or (r.workplace and not shop):
		for s in [-1,1]:
			for j in 10:
				r.piece(s*(2.6+j*.32),.018,3.16,.15,.024,.15,"c99961","box",Basis(Vector3.UP,.785))
		if r.headquarters:
			for i in 6:
				var lit=i in r.game.town.data.studio.events
				r.piece(-1.6+i*.64,4.1,-3.63,.33,.33,.1,BRASS if lit else "527483","box",Basis(Vector3.FORWARD,.785))
	if r.game.preferences.values.quality>=2:
		var fill=OmniLight3D.new()
		r.add_child(fill)
		fill.position=Vector3(-4.48,2.86,.16)
		fill.light_color=Color("ffbf83" if home or r.game.period==2 else "a2d7f1")
		fill.omni_range=5.6
		fill.light_energy=.53
