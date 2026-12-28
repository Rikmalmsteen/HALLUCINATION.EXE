extends CanvasLayer

const BACKDROP = preload("res://assets/pixel/office_background.png")
const OBSERVER_FRAMES = preload("res://assets/pixel/observer_frames.png")
var active := false
var phase := 0
var transition := ShaderMaterial.new()
var box: PanelContainer
var line: Label
var button: Button
var title: Label
var animation_clock := 0.0
var observer_atlas: AtlasTexture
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
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	# Four independently drawn poses, sequenced over a fixed background.
	observer_atlas = AtlasTexture.new()
	observer_atlas.atlas = OBSERVER_FRAMES
	observer_atlas.region = Rect2(0, 0, 546, 720)
	var monster := TextureRect.new()
	monster.texture = observer_atlas
	monster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	monster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	monster.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	monster.anchor_left = 0.62
	monster.anchor_right = 0.94
	monster.anchor_top = 0.01
	monster.anchor_bottom = 0.76
	monster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(monster)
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
	if observer_atlas:
		animation_clock += delta
		var cycle := fposmod(animation_clock, 4.8)
		var frame := 0
		if cycle >= 4.35 and cycle < 4.50:
			frame = 2
		elif cycle >= 3.1:
			frame = 3
		elif cycle >= 1.4:
			frame = 1
		observer_atlas.region = Rect2(frame * 546, 0, 546, 720)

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
