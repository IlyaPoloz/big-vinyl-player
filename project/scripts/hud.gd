extends CanvasLayer

signal start_pressed
signal resume_pressed
signal menu_pressed
signal quit_pressed
signal sensitivity_changed(value: float)

const ACCENT := Color(0.88, 0.47, 0.16)
const PANEL := Color(0.05, 0.05, 0.06, 0.78)

var _menu: Control
var _pause: Control
var _game: Control
var _help: Control
var _prompt_box: PanelContainer
var _prompt: Label
var _status: Label
var _toast: Label
var _toast_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)
	_game = _build_game_ui(root)
	_menu = _build_start_menu(root)
	_pause = _build_pause_menu(root)
	_help = _build_help(root)
	_toast = _label("", 20, Color.WHITE)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_KEEP_SIZE, 24)
	_toast.position.y = 90
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	root.add_child(_toast)


func show_menu() -> void:
	_menu.visible = true
	_pause.visible = false
	_game.visible = false
	_help.visible = false


func show_game() -> void:
	_menu.visible = false
	_pause.visible = false
	_game.visible = true


func show_pause() -> void:
	_pause.visible = true
	_game.visible = false


func toggle_help() -> void:
	_help.visible = not _help.visible


func set_prompt(text: String) -> void:
	_prompt_box.visible = text != ""
	_prompt.text = "[E]  " + text


func set_status(text: String) -> void:
	_status.text = "♪  " + text


func toast(text: String) -> void:
	_toast.text = text
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.5)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.6)


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 22
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 0.08)
	normal.set_corner_radius_all(10)
	normal.set_content_margin_all(14)
	normal.border_color = Color(1, 1, 1, 0.18)
	normal.set_border_width_all(1)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = ACCENT
	hover.border_color = ACCENT
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = ACCENT.darkened(0.2)
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_font_size("font_size", "Button", 24)
	return t


func _label(text: String, size: int, color := Color(1, 1, 1, 0.92), wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _panel(color := PANEL, radius := 14, margin := 22) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	p.add_theme_stylebox_override("panel", sb)
	return p


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 58)
	b.pressed.connect(on_press)
	return b


func _build_game_ui(root: Control) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(c)

	var dot := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.9)
	sb.set_corner_radius_all(4)
	sb.border_color = Color(0, 0, 0, 0.5)
	sb.set_border_width_all(1)
	dot.add_theme_stylebox_override("panel", sb)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dot.custom_minimum_size = Vector2(8, 8)
	dot.offset_left = -4; dot.offset_top = -4; dot.offset_right = 4; dot.offset_bottom = 4
	c.add_child(dot)

	_prompt_box = _panel(Color(0.05, 0.05, 0.06, 0.82), 12, 14)
	_prompt = _label("", 24)
	_prompt_box.add_child(_prompt)
	_prompt_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	_prompt_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_prompt_box.position.y -= 120
	_prompt_box.visible = false
	c.add_child(_prompt_box)

	var top := _panel(Color(0.05, 0.05, 0.06, 0.6), 12, 14)
	var v := VBoxContainer.new()
	_status = _label("", 22)
	v.add_child(_status)
	v.add_child(_label("H - vadība   ·   Esc - izvēlne", 17, Color(1, 1, 1, 0.6)))
	top.add_child(v)
	top.position = Vector2(24, 24)
	c.add_child(top)
	return c


func _build_start_menu(root: Control) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.04, 0.72)
	shade.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	shade.offset_right = 620
	c.add_child(shade)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.position = Vector2(70, 190)
	v.custom_minimum_size = Vector2(480, 0)
	c.add_child(v)
	v.add_child(_label("Milzu\natskaņotājs", 76, Color.WHITE))
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 18)
	v.add_child(gap)
	var start := _button("Sākt", func(): start_pressed.emit())
	v.add_child(start)
	v.add_child(_button("Vadība", toggle_help))
	var quit := _button("Iziet", func(): quit_pressed.emit())
	quit.visible = not OS.has_feature("web")
	v.add_child(quit)
	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0, 10)
	v.add_child(gap2)
	v.add_child(_label("Autors: Iļja Polozovs", 20, Color(1, 1, 1, 0.6)))
	return c


func _build_pause_menu(root: Control) -> Control:
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, 0.45)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.visible = false
	root.add_child(c)
	var p := _panel(PANEL, 18, 34)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	v.add_child(_label("Pauze", 44, Color.WHITE))
	v.add_child(_button("Turpināt", func(): resume_pressed.emit()))
	v.add_child(_button("Vadība", toggle_help))
	v.add_child(_button("Uz sākumu", func(): menu_pressed.emit()))
	var quit := _button("Iziet", func(): quit_pressed.emit())
	quit.visible = not OS.has_feature("web")
	v.add_child(quit)
	v.add_child(_label("Peles jutība", 18, Color(1, 1, 1, 0.7)))
	var slider := HSlider.new()
	slider.min_value = 0.0008
	slider.max_value = 0.006
	slider.step = 0.0001
	slider.value = 0.0025
	slider.value_changed.connect(func(x): sensitivity_changed.emit(x))
	v.add_child(slider)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.add_child(p)
	c.add_child(center)
	return c


func _build_help(root: Control) -> Control:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.visible = false
	var p := _panel(Color(0.05, 0.05, 0.06, 0.88), 18, 30)
	center.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 48)
	p.add_child(h)

	var keys := VBoxContainer.new()
	keys.add_theme_constant_override("separation", 8)
	keys.add_child(_label("Vadība", 34, Color.WHITE))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 6)
	for row in [["W A S D", "iet"], ["Pele", "skatīties apkārt"], ["Shift", "skriet"], ["Space", "lēkt"],
			["E", "lietot (poga, slēdzis)"], ["H", "parādīt / paslēpt vadību"], ["F12", "ekrānuzņēmums"],
			["Esc", "pauze un izvēlne"]]:
		grid.add_child(_label(row[0], 21, ACCENT))
		grid.add_child(_label(row[1], 21))
	keys.add_child(grid)
	h.add_child(keys)

	var ideas := VBoxContainer.new()
	ideas.add_theme_constant_override("separation", 8)
	ideas.add_child(_label("Ko izmēģināt", 34, Color.WHITE))
	for line in ["Uzkāp pa kāpnēm atskaņotāja labajā pusē.",
			"Ar START / STOP pogu ieslēdz vai aptur plati.",
			"Pagriez ātruma slēdzi: 33 1/3, 45 vai 78.",
			"Uzkāp uz plates un brauc tai līdzi.",
			"Ieej pa durvīm un apskati motoru iekšpusē.",
			"Pie luksofora nospied gājēju pogu."]:
		ideas.add_child(_label("•  " + line, 20))
	h.add_child(ideas)

	root.add_child(center)
	return center
