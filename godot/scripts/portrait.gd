extends Control

var state := "ORIGINAL"
func set_state(value: String) -> void:
	state = value
	queue_redraw()

func _draw() -> void:
	var paper := Color("b9bca1")
	draw_rect(Rect2(Vector2.ZERO, size), paper)
	draw_rect(Rect2(7, 7, size.x-14, size.y-14), Color("252c29"))
	var center := Vector2(size.x * 0.5, size.y * 0.43)
	var skin := Color("a5aa91") if state != "CORRECTED" else Color("d0cbb0")
	# A deliberately schematic evidence portrait, not a photograph of a real person.
	draw_rect(Rect2(size.x*.17, size.y*.72, size.x*.66, size.y*.28), Color("626a60"))
	draw_rect(Rect2(center.x-13, center.y+38, 26, 28), skin)
	draw_circle(center, 43, skin)
	draw_rect(Rect2(center.x-38, center.y-42, 76, 15), Color("414b43"))
	var eye_y := center.y-4
	draw_rect(Rect2(center.x-26, eye_y, 12, 5), Color("202b27"))
	draw_rect(Rect2(center.x+14, eye_y, 12, 5), Color("202b27"))
	draw_line(Vector2(center.x-12, center.y+23), Vector2(center.x+12, center.y+23), Color("313b35"), 3)
	if state == "APPROVED":
		draw_line(Vector2(15, 34), Vector2(size.x-15, 34), Color("843b35"), 5)
		draw_string(ThemeDB.fallback_font, Vector2(17, 30), "APPROVED", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("843b35"))
	elif state == "CORRECTED":
		# Misaligned duplicated facial features make the correction visible.
		draw_rect(Rect2(center.x+24, eye_y+12, 12, 5), Color("202b27"))
		draw_line(Vector2(center.x-6, center.y+29), Vector2(center.x+18, center.y+27), Color("313b35"), 3)
	elif state == "UNRESOLVED":
		for y in range(10, int(size.y)-10, 12):
			draw_line(Vector2(8, y), Vector2(size.x-8, y), Color(0.1, 0.15, 0.13, 0.28), 3)
		draw_string(ThemeDB.fallback_font, Vector2(16, 29), "PENDING", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("843b35"))
