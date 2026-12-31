extends Node2D
# A static illustrated room. Canvas drawing is cached until the location changes.
var lab=false
var period=0
const INK="203448"
const OAK="925039"
const PAPER="fff1c9"

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,Color(c),true,-1,true)

func _draw():
	rect(0,0,1280,720,"578786" if lab else "dcab7a")
	for x in range(0,1280,64): rect(x,0,3,500,"13294810")
	rect(0,316,1280,300,"314757" if lab else "84503b")
	for x in range(0,1280,94): rect(x,320,4,200,"15263335")
	# Arch window and rolling hills
	var sky=["78cfe9","66abdf","bb7892"][period]
	dot(462,189,181,OAK)
	rect(281,189,362,150,OAK)
	dot(462,189,166,sky)
	rect(296,189,332,139,sky)
	dot(537,118+period*40,32,"ffedb2")
	for i in 7:
		dot(342+i*40,254+17*sin(i),45,"617d89")
		dot(338+i*41,292+14*cos(i),42,"376961")
	for x in [356,454,551]: rect(x,70 if x!=454 else 16,12,262,PAPER)
	rect(294,174,335,12,PAPER)
	rect(262,316,394,22,"f9cd89")
	if lab:
		rect(672,56,507,260,OAK)
		rect(682,66,487,240,"214f52")
		for i in 3:
			draw_string(ThemeDB.fallback_font,Vector2(721,143+i*51),["# Python  /  01","print('Hello!')","_"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("f6eec5"))
		rect(697,292,88,7,PAPER)
	else:
		for row in 2:
			var y=140+row*130
			rect(795,y,395,16,OAK)
			for i in 11:
				var h=42+(i*17+row*9)%43
				rect(820+i*29,y-h,26,h,["39616a","ffce72","9f443d","547672",PAPER][(i+row)%5])
				rect(822+i*29,y-h+11,22,3,"ffe6ad")
		rect(0,310,277,101,"efc09b")
		rect(0,334,268,88,"3f7580")
		for i in 9: rect(i*30,334,6,88,"72b2ac")
	# Potted leaves
	for i in 9:
		var end=Vector2(1102+71*cos(i*2.),253-72*abs(sin(i)))
		draw_line(Vector2(1102,337),end,Color("286457"),5)
		dot(end.x,end.y,18,"6baa73" if i%2 else "367c67")
	rect(1065,315,74,66,"c26244")
	rect(1057,308,90,15,"fdab65")
	rect(0,380,1280,123,"bf7748")
	rect(0,385,1280,7,"f8ba76")
	for x in ([236,640,1044] if lab else [637]):
		rect(x-33,305,66,110,INK)
		rect(x-84,405,168,14,INK)
		rect(x-171,158,342,217,INK)
		rect(x-157,172,314,180,"153343")
		for i in 3: dot(x-136+i*14,189,4,["fe7664","ffcb6c","5bdab5"][i])
		for i in 6:
			rect(x-130+int(i%3)*15,216+i*19,64+((i+2)*37)%110,6,["70dfc3","ffd88b","ee9598"][i%3])
		rect(x-124,430,248,34,INK)
		for i in 15:
			for j in 2: rect(x-116+i*16,435+j*12,13,9,"91b4b3")
	if not lab:
		dot(902,401,26,PAPER)
		dot(902,401,16,"bf7748")
		rect(833,375,59,63,PAPER)
		rect(839,379,47,7,OAK)
		rect(212,406,172,44,"f7dcaa")
		rect(295,406,4,44,OAK)
	rect(0,472,1280,248,INK)
	if period==2: rect(0,0,1280,720,"622c5940")
