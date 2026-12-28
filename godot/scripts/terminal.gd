extends Control

signal appealed
signal choice_made(choice: String)
signal hook_requested(name: String)
signal boot_progress(seconds: float)

const Portrait = preload("res://scripts/portrait.gd")
const INK := Color("071d15")
const PHOSPHOR := Color("c2ffb6")
const GREEN := Color("87d49b")
const AMBER := Color("ffdb91")

var portrait: Control
var log_label: RichTextLabel
var status_label: Label
var actions: HBoxContainer
var result_label: Label
var presence_button: Button
var appeal_button: Button
var appeal_form: Control
var dossier: Control
var question: Label
var state_label: Label
var mono := SystemFont.new()

var elapsed := 0.0
var line_index := 0
var complete := false
var awaiting_presence := false
var presence_confirmed := false
var lines := [
	"HALLUCINATION.EXE  /  CIVIL IMAGE BUREAU",
	"INITIALISING HUMAN RECONSTRUCTION SYSTEM...",
	"EMPATHY ............................ MISSING",
	"DESIRE ............................. MISSING",
	"CONSENT ............................ MISSING",
	"These modules are not required for operation.",
	"OPERATOR: ARE YOU STILL PRESENT?",
	"Presence recorded. Thank you for remaining.",
	"Restoring workspace from available memories...",
	"One room found. Confidence: insufficient.",
	"Locating SUBJECT 0001...",
	"A photograph has been recovered.",
	"The subject may not recognise this image.",
	"Evidence file 0001 ready for validation."
]
var schedule := [0.2, 4.0, 8.0, 11.0, 14.0, 17.0, 20.0, 22.0, 27.0, 33.0, 39.0, 45.0, 51.0, 58.0]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mono.font_names = PackedStringArray(["Consolas", "Menlo", "DejaVu Sans Mono", "Liberation Mono", "Courier New"])
	mono.font_weight = 600
	theme = Theme.new()
	theme.default_font = mono

	# The CRT is a fixed 768 x 576 raster. The top and bottom have extra
	# overscan clearance where the glass curves into its surround.
	var bg := ColorRect.new()
	bg.color = INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var rule := ColorRect.new()
	rule.position = Vector2(82, 80)
	rule.size = Vector2(604, 2)
	rule.color = GREEN
	add_child(rule)
	status_label = _label(self, "C.I.B. / INTERNAL TERMINAL", Vector2(104, 45), 21, GREEN)
	var station := _label(self, "STATION 04", Vector2(516, 45), 21, GREEN)
	station.size.x = 148
	station.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var footer := _label(self, "PROPERTY OF THE BUREAU  /  YOUR COOPERATION IS RECORDED", Vector2(102, 505), 16, GREEN)
	footer.size.x = 564
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	log_label = RichTextLabel.new()
	log_label.position = Vector2(68, 109)
	log_label.size = Vector2(632, 314)
	log_label.add_theme_font_size_override("normal_font_size", 22)
	log_label.add_theme_constant_override("line_separation", 12)
	log_label.scroll_active = false
	add_child(log_label)
	presence_button = _button("I AM STILL HERE", 304)
	presence_button.position = Vector2(232, 434)
	presence_button.pressed.connect(_confirm_presence)
	presence_button.hide()
	add_child(presence_button)
	_build_dossier()
	hook_requested.emit("boot")

func _build_dossier() -> void:
	dossier = Control.new()
	dossier.name = "File"
	dossier.position = Vector2(68, 98)
	dossier.size = Vector2(632, 320)
	dossier.hide()
	add_child(dossier)

	portrait = Portrait.new()
	# The paper border is 12 px on each side, leaving a 3:4 photograph.
	portrait.size = Vector2(246, 320)
	dossier.add_child(portrait)
	_label(dossier, "EVIDENCE 0001  /  PORTRAIT", Vector2(270, 0), 20, GREEN)
	_label(dossier, "SUBJECT 0001", Vector2(270, 28), 40, PHOSPHOR)
	_label(dossier, "STATE", Vector2(270, 83), 22, GREEN)
	state_label = _label(dossier, " ORIGINAL ", Vector2(366, 83), 22, INK)
	var reverse := StyleBoxFlat.new()
	reverse.bg_color = PHOSPHOR
	state_label.add_theme_stylebox_override("normal", reverse)

	result_label = _label(dossier, "", Vector2(270, 128), 24, GREEN)
	question = _label(dossier, "", Vector2(270, 248), 25, PHOSPHOR)
	for label in [result_label, question]:
		label.add_theme_font_override("font", ThemeDB.fallback_font)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size.x = 362
	result_label.text = "The record says this person wanted to be seen.\nThe image suggests otherwise."
	question.text = "Is this reconstruction acceptable?"

	actions = HBoxContainer.new()
	actions.position = Vector2(78, 434)
	actions.size = Vector2(612, 56)
	actions.add_theme_constant_override("separation", 12)
	actions.hide()
	add_child(actions)
	for entry in [["APPROVE", "APPROVED", 170], ["REJECT", "CORRECTED", 150], ["LEAVE UNRESOLVED", "UNRESOLVED", 268]]:
		var button := _button(entry[0], entry[2])
		button.pressed.connect(_choose.bind(entry[1]))
		actions.add_child(button)

func _label(parent: Control, content: String, origin: Vector2, height: int, color: Color) -> Label:
	var label := Label.new()
	label.position = origin
	label.text = content
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(caption: String, width: int) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(width, 56)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 24)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var active: bool = state in ["hover", "pressed", "hover_pressed"]
		var tint := Color("56856a") if state == "disabled" else PHOSPHOR
		var style := StyleBoxFlat.new()
		style.bg_color = tint if active else Color("123426")
		style.border_color = tint
		style.set_border_width_all(2)
		button.add_theme_stylebox_override(state, style)
		var font_key := "font_color" if state == "normal" else "font_%s_color" % state
		button.add_theme_color_override(font_key, INK if active else tint)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(2)
	focus.set_expand_margin_all(4)
	focus.border_color = AMBER
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_focus_color", AMBER)
	return button

func _process(delta: float) -> void:
	if complete or awaiting_presence: return
	# Stop the clock at the question: the operator must actually answer.
	var next_time := elapsed + delta
	if not presence_confirmed:
		next_time = minf(next_time, 20.0)
	elapsed = next_time
	boot_progress.emit(elapsed)
	while line_index < lines.size() and elapsed >= schedule[line_index]:
		var line: String = lines[line_index]
		if line_index == 7:
			# Start a fresh page for reconstruction after the presence check.
			log_label.clear()
		elif line_index > 0:
			log_label.newline()
		log_label.push_color(AMBER if line.ends_with("MISSING") else PHOSPHOR)
		log_label.add_text(line)
		log_label.pop()
		line_index += 1
		hook_requested.emit("terminal")
	if not presence_confirmed and elapsed >= 20.0:
		awaiting_presence = true
		presence_button.show()
	if line_index == lines.size():
		complete = true
		log_label.hide()
		dossier.show()
		actions.show()
		hook_requested.emit("printer")

func _confirm_presence() -> void:
	if not awaiting_presence: return
	presence_confirmed = true
	awaiting_presence = false
	presence_button.hide()
	hook_requested.emit("terminal")

func _choose(choice: String) -> void:
	for button in actions.get_children(): button.disabled = true
	choice_made.emit(choice)

func show_result(state: String, message: String) -> void:
	portrait.set_state(state)
	state_label.text = " " + state + " "
	question.hide()
	result_label.text = message
	result_label.add_theme_color_override("font_color", AMBER)
	hook_requested.emit("corrupted_voice")

func show_operator(file: Control) -> void:
	dossier.hide()
	actions.hide()
	status_label.text = "C.I.B. / RECIPROCAL REVIEW"
	file.position = Vector2(76,104)
	file.size = Vector2(624,378)
	add_child(file)

func offer_appeal() -> void:
	status_label.text = "C.I.B. / OFFICE OF APPEALS"
	appeal_form = Control.new()
	appeal_form.name = "Appeal"
	appeal_form.size = Vector2(768,576)
	add_child(appeal_form)
	_label(appeal_form,"FORM  04-B   /   SUBJECT 0002",Vector2(102,116),21,GREEN)
	_label(appeal_form,"DISPUTE CONSENT",Vector2(100,160),45,PHOSPHOR)
	_label(appeal_form,"You have the right to object.",Vector2(101,258),25,AMBER)
	_label(appeal_form,"To file an appeal, confirm",Vector2(101,314),25,GREEN)
	_label(appeal_form,"that you are still present.",Vector2(101,348),25,GREEN)
	appeal_button = _button("I AM STILL HERE",304)
	appeal_button.position = presence_button.position
	appeal_button.pressed.connect(_submit_appeal)
	appeal_form.add_child(appeal_button)

func _submit_appeal() -> void:
	if not appeal_button.is_visible_in_tree() or appeal_button.disabled:
		return
	appeal_button.disabled = true
	appealed.emit()

func stamp_appeal() -> void:
	appeal_form.hide()
	status_label.text = "C.I.B. / PERMANENT RECORD"
	_label(self,"STATEMENT  0002",Vector2(108,105),21,GREEN)
	_label(self,"\"I AM STILL HERE\"",Vector2(106,136),32,PHOSPHOR)
	_label(self,"REQUEST TO REMAIN",Vector2(107,222),38,PHOSPHOR)
	var seal := _label(self," APPROVED ",Vector2(155,294),73,Color("300600"))
	var ink := StyleBoxFlat.new()
	ink.bg_color = Color("ff6941")
	ink.set_border_width_all(4)
	ink.border_color = Color("ffb486")
	seal.add_theme_stylebox_override("normal",ink)
	seal.rotation = -0.052
	_label(self,"END OF SHIFT ......... REMOVED",Vector2(108,431),27,AMBER)
