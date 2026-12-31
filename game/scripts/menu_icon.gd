extends Node2D

var kind=""
const GOLD=Color("ffdfa0")

func line(points):
	draw_polyline(PackedVector2Array(points),GOLD,2.,true)

func _draw():
	match kind:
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
