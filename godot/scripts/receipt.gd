extends Control

# Print the same evidence state that the operator sees in the CRT.
const Portrait = preload("res://scripts/portrait.gd")
const SIZE := Vector2i(640, 540)
var verdict: String

func _init(state: String) -> void:
	verdict = state
	size = SIZE
	var copy := Portrait.new()
	copy.position = Vector2(70, 88)
	copy.size = Vector2(260, 364)
	copy.set_state(state)
	add_child(copy)

func _draw() -> void:
	var ink := Color("382a1e")
	var red := Color("8b2921")
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, size), Color("e6cd96"))
	for x in [22, 618]:
		for i in 14:
			draw_circle(Vector2(x, 21 + i * 38), 8, ink)
		draw_line(Vector2(x, 0), Vector2(x, size.y), ink, 1)
	draw_string(font, Vector2(68, 61), "C.I.B.   /   STATION  04", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, ink)
	draw_line(Vector2(66, 74), Vector2(570, 74), ink, 4)
	draw_string(font, Vector2(358, 171), "SUBJECT", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, ink)
	draw_string(font, Vector2(358, 239), "0001", HORIZONTAL_ALIGNMENT_LEFT, -1, 66, ink)
	for i in 7:
		draw_line(Vector2(358, 265+i*10), Vector2(560, 265+i*10), ink, 2)
	draw_rect(Rect2(346, 376, 238, 67), red, false, 5)
	draw_string(font, Vector2(349, 421), verdict, HORIZONTAL_ALIGNMENT_CENTER, 232, 29, red)
	draw_string(font, Vector2(70, 494), "COPY   1   OF   1       /       DO NOT DUPLICATE",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
