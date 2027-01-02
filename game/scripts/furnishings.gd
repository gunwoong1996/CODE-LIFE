extends RefCounted

const INK="213d4e"
const OAK="a46543"
const HONEY="e9ad5a"
const PAPER="fff2d5"
const TEAL="297368"
const CORAL="c65b46"

static func decorate(r):
	var q=r.game.preferences.values.quality
	if r.zone=="home" or (r.venue and r.venue.id>=3):
		living(r,q)
	elif r.zone in ["lobby","hall","class","lab"]:
		school(r,q)
	elif r.venue or (r.workplace and r.workplace.kind=="shop"):
		retail(r,q)
	elif r.headquarters or r.workplace:
		company(r,q)

static func living(r,q):
	var home=r.zone=="home"
	var style=0 if home else r.venue.id-2
	var tone=[TEAL,"486e92",CORAL,"87679d"][style]
	# Layer the view behind the existing mullions, with fabric at the edges.
	for side in [-1,1]:
		for bay in 4:
			var z=-2.87+bay*1.91
			for j in (3+q):
				var h=.19+.32*abs(sin(bay*5+style+j))
				var dz=z-.61+j*1.22/(2+q)
				r.piece(side*5.576,2.16+h*.5,dz,.013,h,.24,"597987" if r.game.period<2 else "505473")
				if q>0: r.piece(side*5.561,2.26,dz,.014,.06,.087,"ffdb92","lantern")
			for edge in [-1,1]:
				for fold in 3:
					r.piece(side*(5.44+.037*(fold%2)),2.75,z+edge*(.74-fold*.074),.058,1.5,.084,tone if fold!=1 else PAPER,"cloth")
	if home:
		for i in 3:
			var z=-1.86+i*1.16
			r.piece(-3.44,.35,z,.06,.45,1.05,"c08451","wood")
			r.piece(-3.39,.4,z,.055,.057,.32,HONEY,"metal")
		for side in [-1,1]:
			r.piece(-4.48+side*.86,.95,-.14,.05,.03,2.23,PAPER,"cloth")
		r.piece(-4.48,.82,-2.45,2.07,1.27,.11,OAK,"wood")
		for j in 9: r.piece(-5.36+j*.22,1.16,-2.38,.18,.49,.06,"d4995f","wood")
	else:
		# Tray, tea set and folded throws sit on existing furniture.
		r.piece(.87,.554,-1.46,.77,.061,.68,tone,"wood")
		for k in [-1,1]:
			r.piece(.87+k*.177,.685,-1.44,.22,.22,.22,PAPER,"pole")
			r.piece(.87+k*.177,.798,-1.44,.183,.01,.183,"74452e","pole")
		var x=3.72 if style==2 else -3.72
		for side in [-1,1]:
			r.piece(x+side*1.31,.79,-.12,.32,.51,1.14,tone,"cloth")
			r.piece(x+side*.94,1.01,-.14,.56,.49,.24,HONEY,"ball")
		for j in 5: r.piece(x-.35+j*.17,.875,.09,.13,.064,.76,tone if j%2 else PAPER,"cloth")

static func school(r,q):
	if r.zone=="lobby":
		for s in [-1,1]:
			for i in 6:
				r.piece(s*.84,.213+i*.32,1.61-i*.7,.11,.037,.052,"ffdc84","lantern")
		r.piece(4.1,1.52,-.95,.12,.71,.15,INK)
		r.piece(4.1,1.81,-.93,1.15,.69,.13,INK)
		r.piece(4.1,1.81,-.852,1.01,.56,.034,TEAL)
		for i in 3: r.piece(4.,1.96-i*.14,-.82,.65-.12*i,.044,.022,PAPER)
		return
	if r.zone=="hall":
		for s in [-1,1]:
			for i in 7:
				var z=-2.54+.82*i
				r.piece(s*5.44,.97,z,.42,1.93,.78,INK)
				r.piece(s*5.21,.98,z,.06,1.78,.71,TEAL if i%2 else "528987","metal")
				r.piece(s*5.15,1.,z+.23,.08,.16,.05,HONEY)
				for j in 3: r.piece(s*5.17,1.71-j*.08,z,.03,.032,.41,INK)
			r.solid(s*5.44,-.08,.56,5.73)
		return
	for x in [-3.86,-.95,1.96]:
		if r.zone=="lab":
			r.piece(x-.85,.51,-.52,.36,.59,.74,INK,"metal")
			for j in 3: r.piece(x-.85,.37+.12*j,-.14,.21,.022,.015,"77d6cd","lantern")
			if q>0:
				for i in 3: r.piece(x+.67,.94,-.36+i*.085,.034,.037,.075,INK)
		else:
			for s in [-1,1]:
				for j in 5: r.piece(x+.18*s,.958,-.69+j*.067,.25,.008,.012,"7e9aa4")
			r.piece(x+.51,.906,-.37,.04,.04,.45,HONEY,"wood",Basis(Vector3.UP,.31))
			r.piece(x-.76,1.04,-.74,.21,.31,.21,TEAL,"pole")
			for i in 4: r.piece(x-.82+i*.04,1.24,-.74,.027,.36,.027,[CORAL,INK,TEAL,HONEY][i],"box",Basis(Vector3.BACK,.21-i*.13))

static func retail(r,q):
	var id=r.venue.id+5 if r.venue else r.workplace.id
	var tone=[TEAL,CORAL,INK,"99587d",OAK,"45678b","59834c","ab5838"][id]
	# Backlit counter kickplate, then a different display for each trade.
	for s in [-1,1]:
		r.piece(s*1.52,.18,-.89,.86,.061,.045,HONEY,"lantern")
	var x=-4.27
	var z=-3.31
	if id in [1,5,6,7]:
		x=1.52
		z=-1.4
	# Place equipment on the existing counter or on a wall-mounted shelf.
	var y=1.1 if r.venue else 1.05
	if z< -3.:
		y=2.46
		r.piece(x,y-.056,z,2.19,.112,.82,OAK,"wood")
	match id:
		0,5:
			for j in (8 if id==0 else 3):
				var dx=x+(j-3.5)*.22 if id==0 else x
				var by=y if id==0 else y+j*.079
				r.piece(dx,by+(.21 if id==0 else .037),z,.19 if id==0 else .61,.42 if id==0 else .074,.36,[tone,HONEY,CORAL][j%3],"pole" if id==0 else "box")
				r.piece(dx,by+(.21 if id==0 else .037),z+.18,.17 if id==0 else .49,.115 if id==0 else .04,.019,PAPER)
		1:
			for i in 3:
				r.piece(x,y+.063+i*.127,z,.31,.115,.31,PAPER,"pole")
				r.piece(x+.16,y+.07+i*.127,z,.099,.078,.044,HONEY)
		2:
			for i in 3:
				r.piece(x-.72+i*.72,y+.39,z,.6,.76,.47,INK,"metal")
				for j in 5: r.piece(x-.72+i*.72,y+.17+j*.11,z+.245,.44,.031,.021,"7cddcd","lantern")
		3,4:
			for i in 7:
				var dx=x-.87+.29*i
				var color=[tone,HONEY,TEAL,CORAL][i%4] if id==3 else ["804027","b97c4c","e4ad6e"][i%3]
				r.piece(dx,y+.32,z,.24,.64,.43,color,"cloth" if id==3 else "wood")
				r.piece(dx,y+.21,z+.22,.18,.084,.019,PAPER)
		6: r.venue.bouquet(x,y,z,2)
		7:
			r.piece(x,y+.033,z,.8,.066,.62,OAK,"wood")
			r.venue.loaf(x,y+.19,z,1)
			if q>0: r.piece(x,y+.425,z,.135,.087,.135,HONEY,"ball")
	if r.venue:
		r.label("의뢰  ·  F",-.91,.64,-.896,.0043)

static func company(r,q):
	var hq=r.headquarters
	var tier=hq.floor_id if hq else r.workplace.id
	var tone=hq.TINT[tier] if hq else ["237b71","b35636","375288"][tier]
	for s in [-1,1]:
		for bay in (tier+1 if hq else 3):
			var z=-2.8+bay*1.88
			r.piece(s*5.42,1.08,z,.26,1.97,1.47,tone,"metal")
			if hq or tier==2:
				for j in (4+q):
					r.piece(s*5.266,.41+j*.21,z,.062,.18,1.29,INK)
					r.piece(s*5.226,.41+j*.21,z-.42,.026,.041,.24,HONEY if j%3==0 else "69dac7","lantern")
			elif tier==1:
				for j in 4:
					r.piece(s*5.25,.33+.19*j,z-.51+j*.33,.076,.32+.38*j,.24,HONEY,"metal")
			else:
				for j in 3:
					r.piece(s*5.21,.46+j*.58,z,.39,.065,1.42,OAK,"wood")
					for k in 5: r.piece(s*5.18,.69+j*.58,z-.51+.24*k,.26,.37,.21,[TEAL,HONEY,PAPER][k%3])
			r.solid(s*5.42,z,.37,1.47)
	if hq and r.zone=="executive":
		for x in [-3.1,3.1]:
			for dx in [-.42,.42]: r.piece(x+dx,.82,1.44,.72,.26,.67,HONEY,"cloth")
