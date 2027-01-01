extends RefCounted

# Shared styles are immutable after creation. Layout is in 1280 x 720 logical units.
const FILLS={
	"plain":["1a3548","245569","122636"],
	"primary":["076d65","098675","07554f"],
	"quiet":["122738","20404f","0c1e2b"],
	"selected":["254c53","2e6266","17393f"]
}
var cache={}

func decorate(control,tone="plain"):
	if not cache.has(tone):
		var group={}
		var states=["normal","hover","pressed","disabled"]
		for i in states.size():
			var style=StyleBoxFlat.new()
			style.bg_color=Color("142838" if i==3 else FILLS[tone][i])
			style.set_corner_radius_all(13)
			if i==0:
				style.shadow_color=Color("060f1938")
				style.shadow_offset=Vector2(0,2)
				style.shadow_size=3
			style.set_border_width_all(1)
			style.border_color=Color("284051" if i==3 else ("f6d798" if i==1 or tone=="selected" else ("5ed5b1" if tone=="primary" else "426170")))
			if tone=="primary": style.border_width_bottom=3
			group[states[i]]=style
		cache[tone]=group
	for key in cache[tone]: control.add_theme_stylebox_override(key,cache[tone][key])
	control.add_theme_color_override("font_color",Color("fff4ce" if tone=="selected" else "f4f8fa"))
	control.add_theme_color_override("font_disabled_color",Color("8da5b7"))
	return control

func bar(parent,x,y,width,height=6):
	var n=ProgressBar.new()
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	n.show_percentage=false
	n.position=Vector2(x,y)
	n.size=Vector2(width,height)
	n.max_value=6
	for k in ["background","fill"]:
		var s=StyleBoxFlat.new()
		s.bg_color=Color("334d5b" if k=="background" else "72e7c6")
		s.set_corner_radius_all(3)
		n.add_theme_stylebox_override(k,s)
	parent.add_child(n)
	return n

func rule(parent,x,y,w,h,tint="365561"):
	var strip=ColorRect.new()
	strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	strip.position=Vector2(x,y)
	strip.size=Vector2(w,h)
	strip.color=Color(tint)
	parent.add_child(strip)
	return strip

func badge(parent,kind,x,y,scale_factor=1.):
	var node=preload("res://scripts/menu_icon.gd").new()
	node.kind=kind
	node.position=Vector2(x,y)
	node.scale=Vector2.ONE*scale_factor
	parent.add_child(node)
	return node
