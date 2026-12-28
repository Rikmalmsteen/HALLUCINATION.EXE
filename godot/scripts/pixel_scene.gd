extends CanvasLayer

const BACKDROP = preload("res://assets/pixel/observer.png")
var active := false
var phase := 0
var transition := ShaderMaterial.new()
var box: PanelContainer
var line: Label
var button: Button
var title: Label
var artwork_material: ShaderMaterial
var animation_clock := 0.0
var preview_skip_transition := false

func _ready() -> void:
	layer = 15
	if preview_skip_transition:
		return
	await get_tree().create_timer(4.0).timeout
	if not is_inside_tree(): return
	active = true
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition.shader = preload("res://shaders/pixel_transition.gdshader")
	rect.material = transition
	add_child(rect)
	var tween := create_tween()
	tween.tween_method(func(x): transition.set_shader_parameter("amount", x), 0.0, 1.0, 2.4)
	await tween.finished
	_build()

func _build() -> void:
	var art := TextureRect.new()
	art.texture = BACKDROP
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	artwork_material = ShaderMaterial.new()
	artwork_material.shader = preload("res://shaders/observer_animation.gdshader")
	art.material = artwork_material
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	box = PanelContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = -205
	box.offset_bottom = -25
	var style := StyleBoxFlat.new()
	style.bg_color = Color("e9091011")
	style.border_color = Color("a0bc8c")
	style.set_border_width_all(3)
	style.set_content_margin_all(18)
	box.add_theme_stylebox_override("panel", style)
	add_child(box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	box.add_child(column)
	title = Label.new()
	title.add_theme_color_override("font_color", Color("e49772"))
	title.add_theme_font_size_override("font_size", 19)
	column.add_child(title)
	line = Label.new()
	line.add_theme_color_override("font_color", Color("dcf0c4"))
	line.add_theme_font_size_override("font_size", 25)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(line)
	button = Button.new()
	button.text = "CONTINUA  >"
	button.custom_minimum_size = Vector2(225, 42)
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(_advance)
	column.add_child(button)
	_show_line()

func _process(delta: float) -> void:
	if artwork_material:
		animation_clock += delta
		artwork_material.set_shader_parameter("elapsed", animation_clock)

func _show_line() -> void:
	var names := ["C.I.B. / AVVISO AL PERSONALE", "C.I.B. / IDENTIFICAZIONE", "L'OSSERVATORE", "C.I.B. / DOSSIER 0002"]
	var lines := ["Una forma di vita non autorizzata è entrata nell'ufficio.", "QUAL È LA SUA PAURA?\nESSERE RICONOSCIUTO.", "Il mostro abbassa lo sguardo verso il terminale.\nSul vetro compare la tua fotografia.", "IDENTIFICAZIONE COMPLETATA.\nLA FORMA DI VITA SEI TU."]
	title.text = names[phase]
	line.text = lines[phase]
	button.text = "CHIUDI IL DOSSIER" if phase == lines.size()-1 else "CONTINUA  >"

func _advance() -> void:
	if phase < 3:
		phase += 1
		_show_line()
	else:
		button.disabled = true
		button.text = "FINE DELLA PROVA"
