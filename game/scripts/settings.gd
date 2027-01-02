extends CanvasLayer

const DEFAULTS={
	"size":23, "indent":true, "pairs":true, "blink":true, "suggest":true,
	"quality":2, "economy":false, "fullscreen":false, "sensitivity":100, "brightness":100, "window_size":1
}
var values=DEFAULTS.duplicate()
var path="user://settings.cfg"
var host
var controls={}
var status
var sample
var light_filter
var last_window=-1
const WIDTHS=[896,1024,1152,1280,1440,1600,1920]

func setup_filter():
	var layer_top=CanvasLayer.new()
	layer_top.layer=20
	host.add_child(layer_top)
	light_filter=ColorRect.new()
	layer_top.add_child(light_filter)
	light_filter.mouse_filter=Control.MOUSE_FILTER_IGNORE
	light_filter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform float gain=1.0;
void fragment(){
	vec3 rgb=textureLod(screen,SCREEN_UV,0.0).rgb;
	COLOR=vec4(pow(max(rgb,vec3(0.)),vec3(1./gain))*min(1.,gain*.4+.6),1.);
}"""
	light_filter.material=mat

func fit_window():
	var win=get_window()
	if values.fullscreen:
		if win.mode!=Window.MODE_FULLSCREEN: win.mode=Window.MODE_FULLSCREEN
		last_window=-1
		return
	if win.mode==Window.MODE_FULLSCREEN: win.mode=Window.MODE_WINDOWED
	if last_window==values.window_size: return
	last_window=values.window_size
	var area=DisplayServer.screen_get_usable_rect(win.current_screen)
	if area.size.x<=0: return
	var w=mini(WIDTHS[last_window],mini(area.size.x-48,int((area.size.y-84)*16./9.)))
	win.mode=Window.MODE_WINDOWED
	win.size=Vector2i(w,int(w*9./16.))
	win.position=area.position+(area.size-win.size)/2


func setup(game):
	host=game
	setup_filter()
	layer=6
	if host.testing: path="user://test-settings.cfg"
	var shade=ColorRect.new()
	add_child(shade)
	shade.color=Color("071526cb")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var base=host.panel(self,133,40,1014,640)
	base.get_theme_stylebox("panel").bg_color=Color("0d2030")
	host.skin.badge(base,"gear",49,42,1.3)
	host.words(base,"설정",84,22,88,26)
	host.skin.rule(base,30,78,954,1)
	status=host.words(base,"",180,24,400,16)
	status.modulate=Color("8ed8cd")
	host.tryout.setup(host,base)
	host.button(base,"닫기   Esc",834,18,148,close)
	var code=section(base,30,90,464,450,"코드 편집기")
	stepper(code,"글자 크기","size",68,1)
	sample=host.words(code,'print("안녕!")',24,130,416,23)
	sample.add_theme_font_override("font",host.editor.get_theme_font("font"))
	sample.modulate=Color("91e9c6")
	switch(code,"자동 들여쓰기","indent",170)
	switch(code,"괄호 자동 완성","pairs",222)
	switch(code,"입력 커서 깜빡임","blink",274)
	switch(code,"코드 자동완성","suggest",326)
	host.skin.rule(code,22,378,420,1)
	host.words(code,"Ctrl + Space 추천   ·   Tab 완성   ·   Esc 닫기",22,392,420,16).modulate=Color("b7d3de")
	var screen=section(base,517,90,467,322,"화면과 조작")
	switch(screen,"전체 화면   F11","fullscreen",51)
	stepper(screen,"창 크기","window_size",103,1)
	stepper(screen,"밝기","brightness",155,5)
	stepper(screen,"카메라 감도","sensitivity",207,10)
	stepper(screen,"그래픽 품질","quality",259,1)
	var data=section(base,517,421,467,124,"저장 데이터")
	host.transfer_controls(data)
	host.button(data,"백업 폴더",303,16,140,func(): OS.shell_open(ProjectSettings.globalize_path("user://")))
	host.button(base,"기본값 복원",30,563,176,reset_options)
	host.words(base,"설정만 초기화하며 학습 기록은 유지돼요.",225,570,555,16)
	host.words(base,host.VERSION,910,570,90,16).modulate=Color("91aabf")
	if not host.testing: read_options()
	apply_options()
	hide()

func section(base,x,y,w,h,caption):
	var box=host.panel(base,x,y,w,h)
	var style=box.get_theme_stylebox("panel")
	style.border_color=Color("335465")
	style.bg_color=Color("112939")
	style.shadow_size=0
	host.words(box,caption,22,17,w-44,20).modulate=Color("ffda87")
	return box

func switch(box,caption,key,y):
	host.words(box,caption,22,y+6,220,18)
	controls[key]=host.button(box,"",260,y,182,change.bind(key,0))

func stepper(box,caption,key,y,step):
	host.words(box,caption,22,y+6,175,18)
	host.button(box,"−",214,y,54,change.bind(key,-step))
	controls[key]=host.words(box,"",270,y+6,114,19)
	controls[key].horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	host.button(box,"+",388,y,54,change.bind(key,step))

func read_options():
	var file=ConfigFile.new()
	if file.load(path)!=OK: return
	for key in DEFAULTS:
		var value=file.get_value("preferences",key,DEFAULTS[key])
		if typeof(value)==typeof(DEFAULTS[key]): values[key]=value

	if not file.has_section_key("preferences","quality") and values.economy: values.quality=0

func apply_options():
	values.quality=clampi(values.quality,0,3)
	var q=values.quality
	values.economy=q==0
	controls.quality.text=["최저","낮음","높음","최상"][q]
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][q]
	host.sun.directional_shadow_max_distance=[15.,22.,36.,48.][q]
	host.sun.shadow_enabled=not values.economy
	host.plaza_art.set_quality(q)
	host.sun.shadow_blur=[.5,.82,1.25,1.65][q]
	if host.grass_batch: host.grass_batch.visible_instance_count=-1 if q==3 else mini([2700,5400,9000][q],host.grass_batch.instance_count)
	values["size"]=clampi(values["size"],16,32)
	values.sensitivity=clampi(values.sensitivity,30,200)
	values.brightness=clampi(values.brightness,60,150)
	values.window_size=clampi(values.window_size,0,WIDTHS.size()-1)
	light_filter.visible=values.brightness!=100
	light_filter.material.set_shader_parameter("gain",values.brightness/100.0)
	controls.brightness.text=str(values.brightness)+"%"
	var width=WIDTHS[values.window_size]
	controls.window_size.text="%d×%d" % [width,width*9/16]
	controls.window_size.add_theme_font_size_override("font_size",16)
	for key in controls:
		if values[key] is bool:
			controls[key].text="켜짐" if values[key] else "꺼짐"
			host.skin.decorate(controls[key],"primary" if values[key] else "quiet")
	controls["size"].text=str(values["size"])+" px"
	controls.sensitivity.text=str(values.sensitivity)+"%"
	sample.add_theme_font_size_override("font_size",values["size"])
	host.editor.add_theme_font_size_override("font_size",values["size"])
	host.suggestions.enabled=values.suggest
	host.suggestions.hide()
	host.editor.indent_automatic=values.indent
	host.editor.auto_brace_completion_enabled=values.pairs
	host.editor.caret_blink=values.blink
	fit_window()

func change(key,step):
	if step==0: values[key]=not values[key]
	else: values[key]+=step
	persist()

func persist():
	apply_options()
	var file=ConfigFile.new()
	for key in values: file.set_value("preferences",key,values[key])
	status.text="변경 사항 저장됨" if file.save(path)==OK else "설정을 저장하지 못했어요."

func reset_options():
	values=DEFAULTS.duplicate()
	persist()

func open():
	host.commit_input()
	host.save_progress()
	host.editor.release_focus()
	show()

func close():
	hide()
	if host.lesson.visible: host.editor.grab_focus()
