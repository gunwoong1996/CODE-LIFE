extends CanvasLayer

const DEFAULTS={
	"size":23, "indent":true, "pairs":true, "blink":true,
	"fullscreen":false, "sensitivity":100
}
var values=DEFAULTS.duplicate()
var path="user://settings.cfg"
var host
var controls={}
var status
var sample

func setup(game):
	host=game
	layer=6
	if host.testing: path="user://test-settings.cfg"
	var shade=ColorRect.new()
	add_child(shade)
	shade.color=Color("071526cb")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var base=host.panel(self,133,40,1014,640)
	base.get_theme_stylebox("panel").bg_color=Color("0d2030")
	host.words(base,"설정",34,21,150,28)
	status=host.words(base,"",180,24,400,16)
	status.modulate=Color("8ed8cd")
	host.button(base,"닫기   Esc",834,18,148,close)
	var code=section(base,30,90,464,450,"코드 편집기")
	stepper(code,"글자 크기","size",68,1)
	sample=host.words(code,'print("안녕!")',24,130,416,23)
	sample.add_theme_font_override("font",host.editor.get_theme_font("font"))
	sample.modulate=Color("91e9c6")
	switch(code,"자동 들여쓰기","indent",194)
	switch(code,"괄호 자동 완성","pairs",272)
	switch(code,"입력 커서 깜빡임","blink",350)
	var screen=section(base,517,90,467,209,"화면과 조작")
	switch(screen,"전체 화면   F11","fullscreen",65)
	stepper(screen,"카메라 감도","sensitivity",133,10)
	var data=section(base,517,314,467,226,"저장 데이터")
	host.words(data,"진도와 작성 코드를 파일로 옮길 수 있어요.",22,60,430,17)
	host.transfer_controls(data)
	host.button(data,"백업 폴더 열기",22,163,421,func(): OS.shell_open(ProjectSettings.globalize_path("user://")))
	host.button(base,"기본값 복원",30,563,176,reset_options)
	host.words(base,"설정만 초기화하며 학습 기록은 유지돼요.",225,570,555,16)
	host.words(base,"v0.4.0",910,570,90,16).modulate=Color("91aabf")
	if not host.testing: read_options()
	apply_options()
	hide()

func section(base,x,y,w,h,caption):
	var box=host.panel(base,x,y,w,h)
	var style=box.get_theme_stylebox("panel")
	style.border_color=Color("335465")
	style.bg_color=Color("142d40")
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

func apply_options():
	values["size"]=clampi(values["size"],16,32)
	values.sensitivity=clampi(values.sensitivity,30,200)
	for key in controls:
		if values[key] is bool:
			controls[key].text="켜짐" if values[key] else "꺼짐"
			controls[key].modulate=Color.WHITE if values[key] else Color("adbdce")
	controls["size"].text=str(values["size"])+" px"
	controls.sensitivity.text=str(values.sensitivity)+"%"
	sample.add_theme_font_size_override("font_size",values["size"])
	host.editor.add_theme_font_size_override("font_size",values["size"])
	host.editor.indent_automatic=values.indent
	host.editor.auto_brace_completion_enabled=values.pairs
	host.editor.caret_blink=values.blink
	if not host.testing:
		var window=get_window()
		if values.fullscreen and window.mode!=Window.MODE_FULLSCREEN:
			window.mode=Window.MODE_FULLSCREEN
		elif not values.fullscreen and window.mode==Window.MODE_FULLSCREEN:
			window.mode=Window.MODE_WINDOWED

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
