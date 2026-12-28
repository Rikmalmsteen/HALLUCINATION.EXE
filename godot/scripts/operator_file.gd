extends Control

# A Bureau silhouette entirely drawn from primitives. The only live input
# for this file is the pointer within the game window.
const GREEN := Color("87d49b")
const PALE := Color("ceffaf")
const PAPER := Color("a6c484")
const INK := Color("08190f")
const AMBER := Color("ffbf6a")
var progress := 0.0
var cursor := Vector2.ZERO

func update_reading(amount: float, point: Vector2) -> void:
	if cursor == point and progress == amount:
		return
	progress = amount
	cursor = point
	queue_redraw()

func _line(text: String, x: int, y: int, pixels: int, color: Color) -> void:
	draw_string(get_theme_default_font(), Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, color)

func _draw() -> void:
	var filed := progress >= 1.0
	var tint := AMBER if filed else PALE
	draw_rect(Rect2(0,0,234,300), PAPER)
	draw_rect(Rect2(6,6,222,288), INK)
	for i in 10:
		draw_line(Vector2(8,21+28*i),Vector2(226,21+28*i),Color("183622"))
	for i in 8:
		draw_line(Vector2(19+28*i,8),Vector2(19+28*i,292),Color("183622"))
	# Empty ID portrait, with a tracking reticle in place of a face.
	for y in range(35,270,3):
		var head := 62.0 * sqrt(maxf(0.0, 1.0 - pow((y-112.0)/78.0,2)))
		var neck := 32.0 if y >= 163 and y < 230 else 0.0
		var shoulders := clampf((y-202.0)*2.1+32.0,0,99) if y >= 202 else 0.0
		var width := maxf(head,maxf(neck,shoulders))
		if width > 0.0:
			draw_line(Vector2(117-width,y),Vector2(117+width,y),Color("638c59"),2.0)
	var pos := Vector2(117,115) + cursor*32.0
	draw_rect(Rect2(41,95,152,42), INK)
	draw_line(pos-Vector2(58,0),pos+Vector2(58,0),tint,2)
	draw_line(pos-Vector2(0,55),pos+Vector2(0,55),tint,2)
	draw_arc(pos,37.0,0,TAU,48,tint,3,true)
	draw_circle(pos,6,tint)
	draw_rect(Rect2(31,225,172,40), INK)
	_line("OPERATOR",57,254,24,PALE)
	_line("EVIDENCE 0002  /  LIVE",260,25,20,GREEN)
	_line("SUBJECT 0002",260,76,41,PALE)
	_line("STATEMENT ON FILE",260,129,20,GREEN)
	_line("\"I AM STILL HERE\"",260,164,26,PALE)
	_line("ASSIGNED REVIEWER",260,221,20,GREEN)
	_line("SUBJECT 0001",260,260,30,AMBER)
	draw_rect(Rect2(3,321,618,54),tint)
	if filed:
		_line("CONSENT ........ INFERRED",109,358,26,INK)
	else:
		_line("HOLD STILL",23,358,26,INK)
		for j in 20:
			draw_rect(Rect2(225+j*18,335,13,26),INK if j < floori(progress*20) else Color("87ba78"))
