extends Panel

# Suggestions use only the current buffer, never lesson answers or saved files.
const FUNCTIONS="print range len sum int str float list dict set tuple max min sorted enumerate zip round abs all any bool pow reversed isinstance ord chr divmod"
const KEYWORDS="if elif else for in while break continue def return class import from as True False None not and or pass"
const METHODS="append extend insert remove pop clear copy count index reverse sort items keys values get update add union intersection difference split strip replace join upper lower startswith endswith find"
const MATH="sqrt ceil floor gcd factorial sin cos tan log exp radians degrees"
const INITIALS="ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
const ALIASES={"print":"출력","len":"길이","sum":"합계","range":"범위","sorted":"정렬","max":"최댓값","min":"최솟값","append":"추가","split":"분리","replace":"바꾸기","strip":"공백제거","int":"정수","str":"문자열","list":"리스트","dict":"딕셔너리"}
const VISIBLE_ROWS=5
var editor
var enabled=true
var buttons=[]
var entries=[]
var selected=0
var top=0
var prefix=""
var anchor=Vector2i.ZERO
var accepted=""
var supplied_names=[]
var token=RegEx.new()
var binding=RegEx.new()
var arg_name=RegEx.new()
var strings=RegEx.new()

func setup(field,font):
	editor=field
	hide()
	z_index=10
	var style=StyleBoxFlat.new()
	style.bg_color=Color("122d40")
	style.border_color=Color("50837f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	add_theme_stylebox_override("panel",style)
	for i in VISIBLE_ROWS:
		var button=Button.new()
		button.flat=true
		button.focus_mode=Control.FOCUS_NONE
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text=true
		button.position=Vector2(5,5+32*i)
		button.size=Vector2(342,32)
		button.add_theme_font_override("font",font)
		button.add_theme_font_size_override("font_size",16)
		button.pressed.connect(pick.bind(i))
		add_child(button)
		buttons.append(button)
	token.compile("[a-zA-Z_가-힣ㄱ-ㅎ][a-zA-Z_0-9가-힣ㄱ-ㅎ]*$")
	binding.compile(r"^\s*(?:(def|class)\s+([\w가-힣]+)\s*(?:\(([^)]*)\))?|(?:for\s+)?([\w가-힣, ]+?)\s*(?:=(?!=)|\s+in\s+)|import\s+([\w가-힣]+))")
	arg_name.compile(r"^\s*([\w가-힣]+)")
	strings.compile(r"""'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*" """.strip_edges())
	editor.text_changed.connect(schedule)
	editor.focus_exited.connect(hide)
	editor.get_v_scroll_bar().value_changed.connect(func(_v): hide())
	editor.get_h_scroll_bar().value_changed.connect(func(_v): hide())
	editor.caret_changed.connect(func():
		if anchor!=Vector2i(editor.get_caret_column(),editor.get_caret_line()): hide())

func schedule():
	refresh.call_deferred(false)

func initials(word):
	var result=""
	for i in word.length():
		var code=word.unicode_at(i)-0xac00
		result+=INITIALS[int(code/588.0)] if code>=0 and code<11172 else word[i]
	return result

func names(lines):
	var found={}
	for line in lines:
		var m=binding.search(line)
		if not m: continue
		if m.get_string(2)!="":
			found[m.get_string(2)]="함수" if m.get_string(1)=="def" else "클래스"
			for part in m.get_string(3).split(",",false):
				var arg=arg_name.search(part)
				if arg: found[arg.get_string(1)]="매개변수"
		elif m.get_string(5)!="":
			found[m.get_string(5)]="모듈"
		else:
			for item in m.get_string(4).split(","):
				var name_text=item.strip_edges()
				if name_text!="" and not " " in name_text: found[name_text]="변수"
	return found

func matches(name_text):
	var part=prefix.to_lower()
	if name_text.to_lower().begins_with(part): return true
	if part!="" and ALIASES.get(name_text,"").begins_with(part): return true
	if part=="" or not part[0] in INITIALS: return false
	return initials(name_text).begins_with(part) or initials(ALIASES.get(name_text,"")).begins_with(part)

func refresh(force=false):
	hide()
	if not enabled or not editor.has_focus() or not editor.is_visible_in_tree() or editor.has_selection() or editor.has_ime_text(): return
	if editor.text.length()>4096 or (not force and editor.text==accepted): return
	accepted=""
	anchor=Vector2i(editor.get_caret_column(),editor.get_caret_line())
	var line=editor.get_line(anchor.y)
	var left=line.left(anchor.x)
	var clean=strings.sub(left," ",true)
	if "#" in clean or "'" in clean or '"' in clean: return
	var word=token.search(left)
	prefix=word.get_string() if word else ""
	var before=left.left(anchor.x-prefix.length())
	var dot=before.ends_with(".")
	if dot and before.trim_suffix(".").strip_edges().is_valid_int(): return
	if not force and prefix=="" and not dot: return
	if anchor.x<line.length() and (token.search(line[anchor.x]) or line[anchor.x].is_valid_int()): return
	if before.strip_edges() in ["def","class","for"]: return
	var choices={}
	if dot:
		if before.ends_with("math."):
			for key in MATH.split(" "): choices[key]="함수"
			for key in ["pi","e","tau"]: choices[key]="상수"
		else:
			for key in METHODS.split(" "): choices[key]="메서드"
	else:
		var lines=[]
		for i in anchor.y: lines.append(editor.get_line(i))
		choices=names(lines)
		for key in FUNCTIONS.split(" "):
			if not choices.has(key): choices[key]="내장 함수"
		for key in KEYWORDS.split(" "): choices[key]="키워드"
		for key in supplied_names:
			if not choices.has(key): choices[key]="변수"
	if not force and choices.get(prefix,"") in ["변수","매개변수","모듈","키워드","상수"]: return
	entries.clear()
	for key in choices:
		var callable_name=choices[key] in ["함수","내장 함수","클래스","메서드"]
		if matches(key) and (key!=prefix or callable_name or force):
			entries.append([key,choices[key],callable_name])
	if entries.is_empty(): return
	selected=0
	top=0
	draw_rows()
	var rect=editor.get_rect_at_line_column(anchor.y,anchor.x)
	# A newly inserted line may not have a glyph rectangle until the next draw.
	var pt=editor.position+editor.get_caret_draw_pos()
	if rect.position.x>=0 and rect.position.y>=0:
		pt=editor.position+Vector2(rect.position.x,rect.end.y)
	var bounds=get_parent().size
	position.x=clampf(pt.x,editor.position.x,editor.position.x+editor.size.x-size.x)
	position.y=pt.y+3
	if position.y+size.y>bounds.y-6: position.y=maxf(6,pt.y-editor.get_line_height()-size.y-3)
	show()

func draw_rows():
	top=clampi(top,selected-VISIBLE_ROWS+1,selected)
	size=Vector2(352,10+32*mini(entries.size(),VISIBLE_ROWS))
	for i in buttons.size():
		var b=buttons[i]
		var idx=top+i
		b.visible=idx<entries.size()
		if not b.visible: continue
		var entry=entries[idx]
		b.text=("›  " if idx==selected else "    ")+entry[0]+("()" if entry[2] else "")+"    ·    "+entry[1]
		b.add_theme_color_override("font_color",Color("ffdb89" if idx==selected else "d0e5e9"))

func pick(row):
	if not visible or top+row>=entries.size(): return
	selected=top+row
	accept()

func accept():
	hide()
	if editor.has_selection() or editor.has_ime_text() or anchor!=Vector2i(editor.get_caret_column(),editor.get_caret_line()): return
	var line=editor.get_line(anchor.y)
	var start=anchor.x-prefix.length()
	if line.substr(start,prefix.length())!=prefix: return
	var entry=entries[selected]
	var pair=entry[2] and not line.substr(anchor.x).begins_with("(")
	editor.begin_complex_operation()
	if start<anchor.x: editor.select(anchor.y,start,anchor.y,anchor.x)
	editor.insert_text_at_caret(entry[0]+("()" if pair else ""))
	if entry[2]: editor.set_caret_column(start+entry[0].length()+1)
	editor.end_complex_operation()
	accepted=editor.text
	editor.grab_focus()

func handle(event):
	if not enabled or not editor.has_focus(): return false
	if event is InputEventKey and event.pressed and event.ctrl_pressed and event.keycode==KEY_SPACE:
		if editor.has_ime_text(): editor.apply_ime()
		refresh.call_deferred(true)
		return true
	if editor.has_ime_text():
		hide()
		return false
	if event is InputEventMouseButton and event.pressed:
		if visible and not get_global_rect().has_point(event.position): hide()
		return false
	if not event is InputEventKey or not event.pressed: return false
	if not visible: return false
	if event.ctrl_pressed or event.alt_pressed or event.shift_pressed:
		hide()
		return false
	match event.keycode:
		KEY_PAGEUP,KEY_PAGEDOWN:
			selected=clampi(selected+(VISIBLE_ROWS if event.keycode==KEY_PAGEDOWN else -VISIBLE_ROWS),0,entries.size()-1)
			draw_rows()
		KEY_UP,KEY_DOWN:
			selected=posmod(selected+(1 if event.keycode==KEY_DOWN else -1),entries.size())
			draw_rows()
		KEY_TAB,KEY_ENTER,KEY_KP_ENTER: accept()
		KEY_ESCAPE: hide()
		_:
			hide()
			return false
	return true
