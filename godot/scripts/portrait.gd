extends Control

const PHOTO = preload("res://assets/subject_0001.png")
var state := "ORIGINAL"
func set_state(value: String) -> void:
	state = value
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("b9bca1"))
	var frame := Rect2(7, 7, size.x - 14, size.y - 14)
	draw_rect(frame, Color("252c29"))
	var photo := Rect2(12, 12, size.x - 24, size.y - 24)
	var tint := Color.WHITE
	if state == "APPROVED":
		# An artificially cleaner, warmer version of the same evidence.
		tint = Color(1.17, 1.15, 1.02)
	draw_texture_rect(PHOTO, photo, false, tint)
	if state == "APPROVED":
		draw_rect(photo, Color(0.90, 0.88, 0.75, 0.12))
		draw_string(ThemeDB.fallback_font, Vector2(16, 29), "APPROVED", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("843b35"))
	elif state == "CORRECTED":
		# A mirrored half-face and a displaced strip imply forced symmetry.
		var right := Rect2(Vector2(photo.position.x + photo.size.x * 0.5, photo.position.y), Vector2(photo.size.x * 0.5, photo.size.y))
		var source := Rect2(PHOTO.get_width() * 0.5, 0, PHOTO.get_width() * 0.5, PHOTO.get_height())
		draw_set_transform(Vector2(size.x, 0), 0.0, Vector2(-1, 1))
		draw_texture_rect_region(PHOTO, right, source)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect_region(PHOTO, right, source)
		draw_rect(Rect2(size.x * 0.5-1, 12, 2, size.y-24), Color(0.7, 0.75, 0.6, 0.6))
	elif state == "UNRESOLVED":
		# Two competing registrations occupy the same image.
		var ghost := Rect2(photo.position + Vector2(6, -2), photo.size - Vector2(6, 0))
		draw_texture_rect(PHOTO, ghost, false, Color(0.75, 0.9, 0.78, 0.42))
		draw_string(ThemeDB.fallback_font, Vector2(16, 29), "PENDING", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("843b35"))
