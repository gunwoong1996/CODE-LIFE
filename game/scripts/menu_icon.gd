extends Node2D

var kind=""
const GOLD=Color("ffdfa0")

func line(points):
	draw_polyline(PackedVector2Array(points),GOLD,2.,true)

func _draw():
	match kind:
		"home":
			line([Vector2(-10,0),Vector2(0,-9),Vector2(10,0)])
			line([Vector2(-7,-2),Vector2(-7,8),Vector2(7,8),Vector2(7,-2)])
			draw_line(Vector2(0,8),Vector2(0,2),GOLD,3.)
		"card":
			draw_rect(Rect2(-10,-7,20,14),GOLD,false,1.8,true)
			draw_circle(Vector2(-4,-2),2.1,GOLD)
			draw_arc(Vector2(-4,5),4,PI,TAU,16,GOLD,1.6)
			for y in [-2,2]: draw_line(Vector2(2,y),Vector2(7,y),GOLD,1.6)
		"professor","yuna","letter":
			draw_circle(Vector2.ZERO,17,Color("24485b"))
			draw_arc(Vector2.ZERO,17,0,TAU,48,GOLD,1.1,true)
			if kind=="letter":
				draw_rect(Rect2(-10,-6,20,13),GOLD,false,1.4)
				line([Vector2(-10,-6),Vector2(0,2),Vector2(10,-6)])
				return
			var hair=Color("38405b" if kind=="professor" else "b85332")
			draw_circle(Vector2(0,-1),12,hair)
			draw_circle(Vector2(0,2),9.6,Color("ffd4ab"))
			draw_arc(Vector2(0,14),8,PI,TAU,20,Color("7ac9c8" if kind=="professor" else "ef9a82"),3.)
			draw_arc(Vector2.ZERO,9,-PI,-.44,24,hair,5.)
			for side in [-1,1]:
				var eye=Vector2(4*side,1)
				draw_circle(eye,1.1,Color("302035"))
				if kind=="professor": draw_arc(eye,3,0,TAU,16,Color("342d42"),1.)
			if kind=="yuna": draw_circle(Vector2(9,-7),3,GOLD)
			draw_arc(Vector2(0,3),2,0,PI,10,Color("a65252"),1.)
		"gear":
			draw_arc(Vector2.ZERO,7,0,TAU,28,GOLD,2.,true)
			draw_circle(Vector2.ZERO,2.5,GOLD)
			for i in 8:
				var d=Vector2.RIGHT.rotated(i*PI/4.)
				draw_line(d*7,d*10,GOLD,3.,true)
		"book":
			for i in [-1,1]:
				line([Vector2(0,-5),Vector2(i*9,-8),Vector2(i*9,5),Vector2(0,8),Vector2(0,-5)])
		"gate":
			line([Vector2(-10,-2),Vector2(0,-9),Vector2(10,-2),Vector2(-10,-2)])
			for x in [-6,0,6]: draw_line(Vector2(x,0),Vector2(x,7),GOLD,2.)
			draw_line(Vector2(-10,8),Vector2(10,8),GOLD,2.)
		"code":
			for i in [-1,1]:
				line([Vector2(i*5,-5),Vector2(i*10,0),Vector2(i*5,5)])
			draw_line(Vector2(2,-8),Vector2(-2,8),GOLD,2.,true)
