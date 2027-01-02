extends RefCounted

const NAVY="214755"
const PINE="317669"
const TILE="b45940"
const GOLD="edb762"
const CREAM="fff0cf"
const TWILIGHT="476578"
const Art=preload("res://scripts/neighborhood.gd")

# Build individual mouldings on an arc. The front plane is XY, ground plane XZ.
static func ring(r,center,radius,band,depth,count,color,upright=false):
	for i in count:
		var a=TAU*i/count
		var radial=Vector3(sin(a),cos(a),0) if upright else Vector3(sin(a),0,cos(a))
		var p=center+radius*radial
		var basis=Basis(Vector3.FORWARD,a) if upright else Basis(Vector3.UP,a)
		r.piece(p.x,p.y,p.z,(radius+band*.5)*2*tan(PI/count),band if upright else depth,depth if upright else band,color,"metal",basis)

static func waypoint(r,z,direction,title):
	var center=Vector3(0,.093,z)
	ring(r,center,1.04,.059,.018,36,"71e3d0")
	ring(r,center,.93,.022,.015,36,CREAM)
	for side in [-1,1]:
		for step in 2:
			r.piece(side*.19,.098,z+direction*(.39-step*.38),.53,.021,.104,"9af4dc","lantern",Basis(Vector3.UP,direction*side*.61))
	if title!="":
		var sign=Label3D.new()
		sign.font=r.game.font
		sign.text=title+"   ·   F"
		sign.font_size=44
		sign.pixel_size=.006
		sign.outline_size=9
		sign.modulate=Color("bcfff0")
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.position=Vector3(0,2.32,z+direction*.81)
		r.add_child(sign)

static func plaza(r):
	waypoint(r,9.28,1,"대학가")
	waypoint(r,-6.27,-1,"공학관")
	var center=Vector3(0,.044,1.8)
	r.piece(0,.041,1.8,3.76,.01,3.76,NAVY,"pole")
	ring(r,center,1.89,.22,.018,48,CREAM)
	ring(r,center,1.72,.046,.022,48,GOLD)
	ring(r,center,1.29,.03,.021,40,GOLD)
	for j in 32:
		var a=TAU*j/32
		var p=center+Vector3(sin(a),0,cos(a))*1.51
		r.piece(p.x,.051,p.z,.047,.012,.21 if j%4==0 else .083,CREAM,"metal",Basis(Vector3.UP,a))
	for side in [-1,1]:
		for j in [-1,1]:
			r.piece(side*.66,.05,1.8+j*.27,.72,.017,.115,CREAM,"stone",Basis(Vector3.UP,-side*j*.88))
	r.piece(0,.052,1.8,.13,.018,1.36,GOLD,"metal",Basis(Vector3.UP,.32))
	# Enamel clock bezel and the cornice above the entrance.
	for i in 3:
		ring(r,Vector3(0,6.68,-7.73+i*.034),1.27-i*.103,.104,.124,40,[NAVY,GOLD,PINE][i],true)
	r.piece(0,6.68,-7.58,.155,.155,.129,GOLD,"ball")
	for x in [-1.83,1.83]:
		r.piece(x,5.94,-7.89,.26,4.58,.24,TILE,"brick")
		for y in [4.59,7.95,8.17]: r.piece(x,y,-7.74,.48,.137,.39,CREAM,"stone")
	for y in [4.61,5.06,8.08]:
		r.piece(0,y,-7.74,4.16,.13,.38,CREAM,"stone")
	for k in 17:
		r.piece(-1.92+k*.24,4.89,-7.73,.13,.21,.27,GOLD,"metal")
	for s in [-1,1]:
		for x in [3,5,7]:
			var bx=x*s
			r.piece(bx,.29,-8.37,1.94,.57,.22,TILE,"brick")
			for y in [1.55,4.]:
				for dx in [-.39,.39]:
					r.piece(bx+dx,y,-8.181,.033,1.65,.047,CREAM,"stone")
				for j in 4:
					r.piece(bx-.53+j*.35,y-.59,-8.04,.108,.15,.12,GOLD,"metal")
			r.piece(bx,3.26,-7.79,1.75,.246,.46,"925035","wood")
			Art.blooms(r,bx,3.37,-7.75,1.67,13,int(x))
			for k in 7:
				r.piece(bx-.8+k*.27,3.33,-7.44,.028,.48,.035,NAVY,"metal")
			r.piece(bx,3.56,-7.44,1.84,.04,.063,NAVY,"metal")
		for i in 7:
			r.piece(s*5.33,5.61+i*.235,-7.93-i*.445,6.48,.084,.516,["b15437","bf613c"][i%2],"stone",Basis(Vector3.RIGHT,.49))
		for i in 17:
			r.piece(s*(2.18+i*.395),5.43,-7.95,.16,.242,.42,"eeb573","wood")
		# Banners, wrought brackets and near-ground light pools along the walk.
		for z in [-5.,4.]:
			var bx=3.*s
			r.piece(bx+s*.52,2.26,z,1.27,.065,.077,NAVY,"metal")
			r.piece(bx+s*.7,1.66,z,.71,1.12,.045,PINE if z<0 else TILE,"banner")
			r.piece(bx+s*.7,1.68,z+.061,.274,.274,.042,GOLD,"metal",Basis(Vector3.BACK,PI/4))
			r.contact(r,bx,.025,z,.83,.7)
		for z in [-2.4,6.1]: r.contact(r,s*4.22,.025,z,1.42,3.17)
		for k in 24:
			var z=-6.68+k*.71
			r.piece(s*2.36,.035,z,.126,.062,.68,CREAM,"stone")
			r.piece(s*2.22,.033,z,.044,.038,.695,GOLD,"metal")
		for z in [-1.,4.6]:
			for i in 6:
				r.piece(10.65+i*.77,3.28,z,.69,.29,.15,CREAM if i%2 else PINE,"banner")
		r.piece(2.52*s,1.54,10.168,.52,2.18,.076,TILE,"brick")
		r.piece(2.52*s,1.62,10.114,.29,.29,.056,GOLD,"metal",Basis(Vector3.BACK,PI/4))
	for j in 25:
		var x=10.1+j*.201
		r.piece(x,3.51+.1*sin(j*.67),-1.25,.39,.22,.46,["337856","67a848","a2bc59"][j%3],"leaf")
		if j%4==0:
			for k in 5:
				r.piece(x+.09*sin(k),3.44-k*.111,-1.29,.16,.19,.21,"68a75a","leaf")
	r.flush_geometry()

static func shopfront(r,s,z,index):
	var num=index+(3 if s<0 else 0)
	var tone=["156d68","a64e3a","375877","586d7b","89475e","946039"][num]
	# Set the upper windows into a masonry surround. All pieces follow the cutaway.
	for end in [-1,1]:
		r.piece(s*4.64,2.46,z+end*2.24,.132,4.91,.35,"ba7154","brick")
		r.piece(s*4.56,.31,z+end*1.52,.17,.59,1.62,tone,"box")
		for j in 6:
			r.piece(s*4.41,3.62+j*.154,z+end*1.44,.19,.066,1.22,CREAM if j%3 else GOLD,"box",Basis(Vector3.FORWARD,s*.29))
		r.piece(s*4.34,2.74,z+end*2.03,.6,.11,.1,NAVY,"box")
	for k in 15:
		r.piece(s*4.52,4.97,z-2.45+k*.35,.43,.24,.146,"875634","box")
	r.piece(s*4.41,4.79,z,.23,.084,5.28,tone)
	r.piece(s*4.52,1.35,z,.14,1.98,1.11,tone)
	r.piece(s*4.43,1.78,z,.07,.83,.89,"537f87","box")
	r.piece(s*4.37,1.79,z,.04,.86,.067,CREAM)
	r.piece(s*4.37,1.73,z,.04,.056,.93,CREAM)
	for j in 7:
		r.piece(s*4.43,.61,z-.44+j*.148,.08,.79,.118,"9c5e3d","box")
	r.piece(s*4.33,1.01,z+.33,.106,.36,.066,GOLD,"box")
	# Projecting double-sided guild sign with six different silhouettes.
	r.piece(s*4.12,3.96,z-2.14,1.33,.084,.098,NAVY,"box")
	for dx in [-.21,.21]:
		r.piece(s*(3.81+dx),3.79,z-2.14,.042,.36,.042,GOLD,"box")
	r.piece(s*3.81,3.31,z-2.14,.86,.86,.19,tone,"ball")
	for face in [-1,1]:
		var x=s*3.81
		var f=z-2.14+face*.11
		match num:
			0:
				for k in 3: r.piece(x-.17+k*.17,3.27,f,.104,.27+k*.064,.032,CREAM)
			1:
				r.piece(x,3.3,f,.4,.27,.044,CREAM)
				r.piece(x+.21,3.33,f,.18,.18,.036,GOLD,"ball")
				r.piece(x,3.12,f,.51,.042,.038,CREAM)
			2:
				r.piece(x,3.35,f,.52,.34,.045,CREAM)
				r.piece(x,3.12,f,.28,.079,.035,GOLD)
			3:
				r.piece(x,3.23,f,.34,.23,.063,CREAM)
				r.piece(x,3.42,f,.29,.29,.055,GOLD,"box",Basis(Vector3.BACK,.785))
			4:
				for d in [-1,1]: r.piece(x+d*.12,3.34,f,.31,.067,.049,CREAM,"box",Basis(Vector3.BACK,-d*.6))
				r.piece(x,3.22,f,.52,.057,.042,CREAM)
			5:
				r.piece(x,3.28,f,.51,.083,.033,CREAM)
				for d in [-1,1]: r.piece(x+d*.19,3.19,f,.062,.19,.044,GOLD)

static func crown(r,x,z,h,kind):
	var n=int((abs(x)-9)/8.)
	var accent=[PINE,TILE,NAVY][n]
	if kind==2:
		for s in [-1,1]:
			r.piece(x+s*3.47,h*.5,z,.18,h,5.8,"58768a","slate")
			for k in 4:
				r.piece(x+s*(3.42-k*.14),h*.5,z+3.15,.082,h+.7,.36,accent if k%2 else CREAM,"metal")
		match n:
			0:
				for k in 3: r.piece(x,h+.39+k*.62,z,6.8-k*1.61,.64,5.8-k*.94,PINE,"glass")
			1:
				for s in [-1,1]:
					r.piece(x+s*1.62,h+.98,z,3.55,.28,6.37,TILE,"metal",Basis(Vector3.BACK,s*.34))
					for k in 6:
						r.piece(x+s*3.65,k*3.48+1.81,z,.14,6.47,.21,GOLD,"metal",Basis(Vector3.RIGHT,.99 if k%2 else -.99))
			2:
				r.piece(x,h+.8,z,3.87,1.68,3.76,NAVY,"glass")
				for k in 3:
					r.piece(x,h+1.74+k*.19,z,4.15,.083,4.18,GOLD,"lantern")
				r.piece(x,h+3.,z,.1,2.1,.1,NAVY,"metal")
				r.piece(x,h+4.1,z,.22,.23,.22,"ff8863","lantern")
	elif kind==0:
		for s in [-1,1]:
			r.piece(x+s*1.79,h+.84,z,3.97,.19,6.38,accent,"brick",Basis(Vector3.BACK,-s*.38))
		r.piece(x,h+1.61,z,.29,.24,6.46,CREAM)
		r.piece(x+2,h+1.29,z+1,.61,1.58,.62,TILE,"brick")
	else:
		for j in 17:
			r.piece(x-3.2+j*.4,h+.42,z-3.04,.33,.84,.39,accent if j%4 else GOLD,"wood")
		for side in [-1,1]:
			r.piece(x+side*3.24,1.39,z-3.12,.24,2.71,.45,TILE,"brick")

static func landscape(r,low):
	# Leave gaps towards the hills and keep the skyline outside the playable streets.
	for s in [-1,1]:
		for i in range(-6,7):
			var h=5.2+11.*abs(sin(i*4.13+s))
			var x=i*6.41
			var z=s*(32.+3.*cos(i*2.7))
			if abs(i)>1:
				r.piece(x,h*.5,z,5.45,h,4.97,["87a7ad","c8ae94","7994a7"][abs(i)%3],"slate")
				r.piece(x,h+.52,z,3.36,1.18,3.49,TWILIGHT)
			if abs(i)<5 and i!=0:
				r.piece(40*s,h*.4,i*6.,5.32,h*.8,4.88,"86a0aa","slate")
		for i in range(-29,30):
			r.piece(i,.03,s*4.42,.98,.021,.19,"e4af52","stone")
			if not low:
				for j in 3: r.piece(i-.3+j*.3,.044,s*4.42,.064,.016,.156,CREAM)
		for x in [-24,-12,12,24]:
			r.piece(x,.009,s*2.64,.73,.018,.73,TWILIGHT,"pole")
			for j in 5: r.piece(x,.022,s*2.64+(j-2)*.092,.42,.012,.032,NAVY)
	# Vary the contour along the two banks, preserving the clear pier.
	for s in [-1,1]:
		for i in (28 if low else 55):
			var x=-23.44+fposmod(i*4.27,12.95)
			if s>0 and abs(x+17)<1.21: continue
			var z=-15+s*(2.91+.28*sin(i*2.33))
			var size=.38+.34*abs(cos(i))
			r.piece(x,.07,z,size,.17+size*.29,size*.82,["818678","aaa48a","919687"][i%3],"ball")
			r.piece(x,.22,z+s*.44,.65,.46,.63,"5b9348","leaf")
			for j in (2 if low else 5):
				r.piece(x+.23*cos(j*3.),.29,z+s*.74+.19*sin(j),.055,.46,.047,"8ba941","reed",Basis(Vector3.BACK,.42*cos(j)))
				if j%2: r.piece(x+.23*cos(j*3.),.5,z+s*.74+.19*sin(j),.14,.15,.14,[GOLD,CREAM,"f79490"][i%3],"leaf")
		for i in 4:
			var x=-17+s*11.42
			var h=2.75+.72*cos(i)
			var z=-18.5+i*2.41
			r.solid(x,z,.24,.24)
			r.piece(x,h*.34,z,.24,h*.67,.24,"775239","wood")
			for j in 4:
				var w=2.13-j*.37
				r.piece(x,h*(.53+j*.17),z,w,h*.56,w,["245848","32745b","46895c","77a557"][j],"cone")

static func canal(r):
	# Stone abutments and repeated arches beyond the south railing.
	for i in 5:
		var x=(i-2)*4.42
		for j in 15:
			var a=PI*(j+.5)/15
			r.piece(x+2.17*cos(a),-.42+1.79*sin(a),14.76,.49,.39,1.19,CREAM,"stone",Basis(Vector3.BACK,a-PI*.5))
		r.piece(x+2.19,.3,14.76,.53,2.6,1.28,TILE,"brick")
	r.piece(0,1.65,14.76,22.3,.27,1.42,"b77751","brick")
	for i in 45: r.piece(i*.5-11,2.,14.16,.088,.72,.097,NAVY,"metal")
	r.piece(0,2.38,14.16,22.2,.084,.13,NAVY,"metal")
	for side in [-1,1]:
		for j in 5:
			var x=side*(10.42+j*.89)
			r.piece(x,2.21,4.36-j*3.28,2.88,5.7+j*.56,3.19,["cf906e","e5bd88","9fb9b2"][j%3],"slate")
