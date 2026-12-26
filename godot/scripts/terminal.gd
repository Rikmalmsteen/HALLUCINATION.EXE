extends Control
signal choice_made(choice: String)
signal hook_requested(name: String)
signal boot_progress(seconds: float)
const Portrait = preload("res://scripts/portrait.gd")
var portrait: Control
var log_label: Label
var status_label: Label
var actions: HBoxContainer
var result_label: Label
var elapsed := 0.0
var line_index := 0
var complete := false
var awaiting_presence := false
var presence_confirmed := false
var presence_button: Button
var lines := [
	"HALLUCINATION.EXE  /  CIVIL IMAGE BUREAU",
	"INITIALISING HUMAN RECONSTRUCTION SYSTEM...",
	"EMPATHY ................................ MISSING",
	"DESIRE ................................. MISSING",
	"CONSENT ................................ MISSING",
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
	var bg := ColorRect.new()
	bg.color = Color("101b17")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 24)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	status_label = Label.new()
	status_label.text = "C.I.B.   /   INTERNAL TERMINAL                         STATION 04"
	style_label(status_label, 16, Color("a0cba3"))
	column.add_child(status_label)
	var rule := HSeparator.new()
	column.add_child(rule)
	log_label = Label.new()
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	style_label(log_label, 18, Color("b8d7af"))
	column.add_child(log_label)
	presence_button = Button.new()
	presence_button.text = "I AM STILL HERE"
	presence_button.pressed.connect(_confirm_presence)
	presence_button.hide()
	column.add_child(presence_button)
	var file := HBoxContainer.new()
	file.name = "File"
	file.size_flags_vertical = Control.SIZE_EXPAND_FILL
	file.add_theme_constant_override("separation", 22)
	column.add_child(file)
	portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(180, 218)
	file.add_child(portrait)
	var file_text := VBoxContainer.new()
	file_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	file.add_child(file_text)
	var heading := Label.new()
	heading.text = "EVIDENCE 0001  /  PORTRAIT\nSUBJECT: 0001\nSTATE: ORIGINAL"
	heading.name = "Heading"
	style_label(heading, 18, Color("b8d7af"))
	file_text.add_child(heading)
	var description := Label.new()
	description.text = "\nThe record says this person wanted to be seen.\nThe image suggests otherwise.\n\nIs this reconstruction acceptable?"
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	style_label(description, 17, Color("94b496"))
	file_text.add_child(description)
	result_label = Label.new()
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	style_label(result_label, 16, Color("d4c197"))
	file_text.add_child(result_label)
	file.hide()
	actions = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	column.add_child(actions)
	for entry in [["APPROVE", "APPROVED"], ["REJECT", "CORRECTED"], ["LEAVE UNRESOLVED", "UNRESOLVED"]]:
		var button := Button.new()
		button.text = entry[0]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(_choose.bind(entry[1]))
		actions.add_child(button)
	actions.hide()
	var footer := Label.new()
	footer.text = "PROPERTY OF THE BUREAU  /  YOUR COOPERATION IS RECORDED"
	style_label(footer, 13, Color("759c7a"))
	column.add_child(footer)
	hook_requested.emit("boot")

func style_label(label: Label, font_size: int, color: Color) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)

func _process(delta: float) -> void:
	if complete or awaiting_presence: return
	# Stop the clock at the question: the operator must actually answer.
	var next_time := elapsed + delta
	if not presence_confirmed:
		next_time = minf(next_time, 20.0)
	elapsed = next_time
	boot_progress.emit(elapsed)
	while line_index < lines.size() and elapsed >= schedule[line_index]:
		log_label.text += lines[line_index] + "\n"
		line_index += 1
		hook_requested.emit("terminal")
	if not presence_confirmed and elapsed >= 20.0:
		awaiting_presence = true
		presence_button.show()
	if line_index == lines.size():
		complete = true
		log_label.hide()
		find_child("File", true, false).show()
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
	find_child("Heading", true, false).text = "EVIDENCE 0001  /  PORTRAIT\nSUBJECT: 0001\nSTATE: " + state
	result_label.text = "\n" + message
	hook_requested.emit("corrupted_voice")
