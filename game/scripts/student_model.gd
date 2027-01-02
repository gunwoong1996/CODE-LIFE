extends RefCounted

# Student in bind pose, facing -Z. Profiles run from hem to collar.
const IVORY="fff4da"
const INK="483341"
const SKIN="ffdab8"
const GOLD="dda552"
const TRIM="137e87"
const BOOT="384865"
var rig
var bone="head"
var detail=false

func loft(color,rows,count=24,pleat=0.):
	var v=PackedVector3Array()
	var n=PackedVector3Array()
	var c=PackedColorArray()
	var b=PackedInt32Array()
	var w=PackedFloat32Array()
	var ix=PackedInt32Array()
	var tint=Color(color)
	if color==SKIN: tint.a=.5
	elif detail: tint.a=.75
	elif color in ["ebae54","ffda79","f4c366","ffe397","ca8344"]: tint.a=.25
	if tint.a==.25 or (color==SKIN and count==36):
		# Round the profile while preserving the tips and the hair part.
		for iteration in 2:
			var rounded=[rows[0]]
			for k in range(1,rows.size()):
				for blend in [.25,.75]:
					var section=[]
					for axis in 5:
						section.append(lerpf(rows[k-1][axis],rows[k][axis],blend))
					rounded.append(section)
			rounded.append(rows.back())
			rows=rounded
	for j in rows.size():
		var row=rows[j]
		var center=Vector3(row[1],row[0],row[2])
		for i in count:
			var a=TAU*i/count
			var radius=1.+pleat*cos(a*10.)*(1.-float(j)/(rows.size()-1))
			var p=center+Vector3(row[3]*sin(a),0,-row[4]*cos(a))*radius
			if bone=="head" or bone=="blink":
				p=Vector3(0,1.382,0)+(p-Vector3(0,1.397,0))*Vector3(.85,.837,.84)
			v.append(p)
			c.append(tint)
			var other=bone
			var weight=0.
			if bone=="spine" and p.y<1.:
				other="hips"
				weight=1.-smoothstep(.82,1.,p.y)
				if p.y<.815 and color not in [TRIM,IVORY]:
					other="thigh0" if p.x<0 else "thigh2"
					weight=.88*(1.-smoothstep(.57,.815,p.y))
			elif bone.begins_with("arm"):
				if p.y>1.1:
					other="spine"
					weight=smoothstep(1.14,1.28,p.y)*(1.-smoothstep(.13,.24,abs(p.x)))
				else:
					other="elbow"+bone.right(1)
					weight=1.-smoothstep(.866,1.,p.y)
			elif bone.begins_with("shin") and p.y<.19:
				other="foot"+bone.right(1)
				weight=1.-smoothstep(.1,.19,p.y)
			b.append_array(PackedInt32Array([rig.ids[bone],rig.ids[other],0,0]))
			w.append_array(PackedFloat32Array([1.-weight,weight,0.,0.]))
			if j:
				var k=j*count+i
				var l=j*count+(i+1)%count
				for idx in [k-count,l-count,k,k,l-count,l]: ix.append(idx)
	for j in rows.size():
		for i in count:
			var tangent=v[j*count+(i+1)%count]-v[j*count+(i+count-1)%count]
			var up=v[min(j+1,rows.size()-1)*count+i]-v[max(j-1,0)*count+i]
			n.append(up.cross(tangent).normalized())
	rig.surfaces[1 if detail else 0].append([v,n,c,b,w,ix])

func oval(color,x,y,z,rx,ry,rz,count=16):
	var rows=[]
	for j in 11:
		var a=1.568*(j/5.-1.)
		rows.append([y+ry*sin(a),x,z,rx*cos(a),rz*cos(a)])
	loft(color,rows,count)

func line(color,points,r):
	for i in range(1,points.size()):
		var start=points[i-1]
		var end=points[i]
		var steps=max(2,ceili(start.distance_to(end)/r))
		for j in steps:
			var p=start.lerp(end,j/float(steps))
			var size=r*(.55 if i==1 and j==0 else 1.)
			loft(color,[[p.y-size,p.x,p.z,.0001,.0001],[p.y,p.x,p.z,size,size],[p.y+size,p.x,p.z,.0001,.0001]],6)

func face():
	bone="head"
	loft(SKIN,[[1.397,0,-.061,.009,.013],[1.405,0,-.051,.043,.042],[1.424,0,-.032,.073,.07],[1.455,0,-.014,.101,.096],[1.486,0,-.006,.115,.111],[1.526,0,0,.119,.119],[1.57,0,0,.119,.117],[1.615,0,0,.103,.098],[1.65,0,0,.065,.07],[1.669,0,0,.001,.001]],36)
	for side in [-1,1]:
		oval(SKIN,side*.116,1.48,.001,.017,.032,.018)
	detail=true
	for side in [-1,1]:
		bone="head"
		line("895038",[Vector3(side*.023,1.553,-.117),Vector3(side*.046,1.559,-.111),Vector3(side*.071,1.551,-.095)],.0019)
		oval("f4a386",side*.064,1.481,-.100,.016,.004,.002)
		oval("eb9d7e",side*.121,1.482,-.013,.007,.016,.004,10)
		for j in 3: oval("c78368",side*(.052+j*.008),1.49+.002*sin(3.7*j),-.109+j*.004,.0016,.0016,.001,8)
		bone="blink"
		var x=side*.048
		oval("fff8e7",x,1.517,-.109,.024,.019,.009)
		oval("433040",x,1.518,-.116,.0148,.019,.005)
		oval("217978",x,1.514,-.12,.012,.014,.003)
		oval("7bceb1",x,1.506,-.123,.006,.002,.001)
		oval("243546",x,1.521,-.122,.0075,.012,.002)
		oval("ffffff",x-.004,1.527,-.124,.0046,.005,.0016)
		oval("fff3bd",x+.004,1.507,-.123,.002,.002,.001)
		line("432738",[Vector3(side*.025,1.524,-.118),Vector3(side*.037,1.536,-.119),Vector3(side*.054,1.538,-.116),Vector3(side*.069,1.532,-.111),Vector3(side*.077,1.534,-.105)],.0026)
	bone="head"
	oval(SKIN,0,1.478,-.116,.005,.008,.005)
	oval("c58068",.001,1.474,-.121,.0024,.0013,.001)
	line("a95549",[Vector3(-.019,1.455,-.11),Vector3(-.007,1.448,-.112),Vector3(.008,1.448,-.112),Vector3(.019,1.456,-.11)],.00145)
	detail=false

func hair():
	# Narrow locks at the temples follow the head and inherit the selected hair tint.
	for side in [-1,1]:
		for i in 3:
			var x=side*(.106+i*.008)
			loft("ffda79" if i==1 else "f4c366",[[1.438+i*.019,x,-.061,.0004,.0004],[1.516,x,-.064+i*.012,.009,.014],[1.581,x*.94,-.068,.015,.021]],8)
	loft("f4c366",[[1.539,0,.035,.117,.087],[1.57,0,.007,.134,.135],[1.609,0,.006,.124,.127],[1.65,.003,.009,.098,.101],[1.68,.008,.012,.058,.057],[1.69,.012,.014,.001,.001]],36)
	loft("f4c366",[[1.38,0,.073,.057,.041],[1.42,0,.07,.109,.068],[1.498,0,.052,.124,.096],[1.565,0,.039,.126,.098],[1.621,0,.034,.106,.097],[1.66,0,.028,.054,.042]],32)
	for side in [-1,1]:
		line("ffeaa2",[Vector3(side*.078,1.642,-.081),Vector3(side*.105,1.614,-.074),Vector3(side*.119,1.591,-.062)],.0028)
	for i in 19:
		var a=lerpf(1.03,TAU-1.03,i/18.)+.043*sin(i*1.73)
		var x=sin(a)
		var z=-cos(a)
		var tip=1.356+.012*sin(i*2.47)+.041*abs(x)
		var sweep=.024*cos(a*3.+.43)+.018*sin(i*1.7)
		loft(["f4c366","ffda79","ffda79","f4c366","f4c366"][i%5],[
			[tip,x*.082+sweep,z*.066+.049,.0007,.0007],
			[tip+.025,x*.104+sweep*.71,z*.086+.044,.013,.012],
			[1.435,x*.121+sweep*.23,z*.106+.033,.027,.026],
			[1.50,x*.124,z*.124+.017,.024,.021],
			[1.569,sin(a+.14)*.118,-cos(a+.14)*.117+.01,.026,.023],
			[1.631,sin(a+.27)*.094+.003,-cos(a+.27)*.094+.009,.024,.021],
			[1.674,sin(a+.43)*.056+.009,-cos(a+.43)*.055+.009,.018,.017],
			[1.689,.012,.013,.004,.004]],12)
	for i in 9:
		var x=[-.109,-.105,-.095,-.072,-.041,-.007,.061,.099,.116][i]
		var y=[1.413,1.493,1.523,1.551,1.557,1.564,1.542,1.525,1.435][i]
		var z=-.132+3.88*x*x
		var sweep=.032 if i<6 else -.028
		var root=x*.72+.012
		loft(["ebae54","ffda79","f4c366","ffda79","ffe397","ffda79","ffda79","f4c366","ffda79"][i],[
			[y,x,z,.0006,.0006],
			[y+.016,x+sweep*.29,z-.004,.008,.006],
			[max(y+.031,1.548),x+sweep*.61,z+.004,.02,.011],
			[1.61,root,z*.87,.029,.015],
			[1.65,root*.76+.015,z*.71,.027,.017],
			[1.68,.019+root*.41,-.038,.019,.012],
			[1.69,.018,.009,.004,.004]],14)

func casual():
	bone="spine"
	loft(SKIN,[[1.229,0,0,.073,.073],[1.304,0,0,.063,.058],[1.345,0,0,.039,.042],[1.39,0,0,.038,.041],[1.412,0,0,.042,.044],[1.43,0,0,.043,.045]])
	loft(TRIM,[[.755,0,0,.201,.153],[.79,0,0,.207,.156],[.86,0,0,.208,.139],[.88,0,0,.191,.123],[.93,0,0,.166,.106],[1.046,0,0,.166,.112],[1.152,0,0,.188,.127],[1.23,0,0,.184,.107],[1.259,0,0,.156,.091],[1.31,0,0,.069,.068]],32,.025)
	loft(IVORY,[[.79,0,-.14,.052,.026],[.879,0,-.115,.052,.027],[.948,0,-.092,.043,.026],[1.052,0,-.096,.045,.028],[1.16,0,-.111,.052,.029],[1.23,0,-.09,.063,.03],[1.279,0,-.059,.062,.03],[1.306,0,-.049,.061,.035],[1.317,0,-.045,.052,.026]])
	for side in [-1,1]:
		line(IVORY,[Vector3(side*.063,1.289,-.089),Vector3(side*.086,1.244,-.137),Vector3(side*.058,1.207,-.127)],.003)
		line(GOLD,[Vector3(side*.053,.845,-.151),Vector3(side*.117,.866,-.119),Vector3(side*.151,.882,-.088)],.0026)
	for i in 4: oval(GOLD,0,1.2-i*.095,-.144+.008*i,.008,.008,.006)
	line(GOLD,[Vector3(.08,1.19,-.126),Vector3(.115,1.178,-.11),Vector3(.135,1.2,-.093)],.004)
	loft(TRIM,[[1.263,0,0,.103,.093],[1.309,0,0,.078,.076],[1.318,0,0,.067,.066],[1.319,0,0,.052,.051]])
	for side in [-1,1]:
		bone="spine"
		loft(TRIM,[[1.204,side*.076,-.121,.002,.003],[1.244,side*.077,-.102,.037,.022],[1.308,side*.054,-.048,.031,.024]],16)
		var t=str(side+1)
		var x=side*.18
		bone="arm"+t
		loft(TRIM,[[.837,x,0,.065,.066],[.87,x,0,.073,.075],[.902,x,0,.072,.071],[.934,x,0,.073,.073],[.966,x,0,.072,.069],[1.,x,0,.073,.072],[1.081,x,0,.074,.077],[1.174,x,0,.069,.079],[1.219,x*.96,0,.067,.076],[1.25,x*.92,0,.054,.056],[1.263,x*.81,0,.028,.033],[1.266,x*.79,0,.003,.003]])
		bone="elbow"+t
		loft("e6ceab",[[.817,x,0,.064,.062],[.826,x,0,.071,.07],[.865,x,0,.072,.071],[.871,x,0,.064,.065]])
		loft(SKIN,[[.675,x,0,.033,.035],[.71,x,0,.034,.037],[.847,x,0,.055,.056]])
		oval(SKIN,x,.657,0,.036,.063,.047)
		for i in 4:
			oval(SKIN,x,.609+.006*abs(1-i),-.029+.019*i,.018,.037,.012,10)
		oval(SKIN,x*.92,.648,-.041,.018,.039,.017)
		bone="thigh"+t
		x=side*.098
		loft("384963",[[.384,x,0,.071,.07],[.45,x,0,.073,.076],[.485,x,0,.081,.083],[.63,x,0,.089,.096],[.758,x,0,.098,.107],[.841,x,0,.092,.098],[.863,x,0,.071,.074]])
		bone="shin"+t
		loft("3e506c",[[.14,x,0,.063,.061],[.162,x,0,.071,.065],[.179,x,0,.061,.056],[.296,x,.006,.074,.071],[.393,x,0,.074,.074],[.437,x,0,.068,.07],[.455,x,0,.051,.053]])
		loft("8094a6",[[.123,x,0,.063,.064],[.129,x,0,.068,.069],[.16,x,0,.067,.067]])
		loft(IVORY,[[.068,x,0,.05,.054],[.155,x,0,.049,.053]])
		bone="foot"+t
		loft(BOOT,[[.025,x,-.048,.073,.138],[.055,x,-.048,.074,.138],[.083,x,-.036,.069,.117],[.114,x,0,.066,.078],[.125,x,0,.059,.066],[.126,x,0,.043,.048]])
		loft(IVORY,[[.002,x,-.048,.071,.135],[.011,x,-.048,.077,.143],[.036,x,-.048,.077,.143],[.039,x,-.048,.072,.137]])
		oval(GOLD,x+side*.072,.067,-.045,.005,.009,.041)
		oval(IVORY,x,.048,-.148,.062,.023,.042)
		for i in 3:
			oval(IVORY,x,.106-i*.009,-.071-i*.018,.036,.005,.008,10)

func build(target):
	rig=target
	face()
	hair()
	casual()
	rig=null
