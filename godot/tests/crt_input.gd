extends SceneTree

# Optional rendered captures: godot --script res://tests/crt_input.gd -- /absolute/directory
const OFFICE = preload("res://scenes/office.tscn")
const RESULTS := ["APPROVED", "CORRECTED", "UNRESOLVED"]
var output := ""
var office

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		output = args[0]
		if DisplayServer.get_name() == "headless" or not output.is_absolute_path() \
				or DirAccess.make_dir_recursive_absolute(output) != OK:
			push_error("Captures require a graphical display and a writable absolute directory.")
			quit(1)
			return
		# Allow a full-resolution viewport on smaller cloud desktops.
		root.content_scale_size = Vector2i(1920, 1080)
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	for index in RESULTS.size():
		office = OFFICE.instantiate()
		root.add_child(office)
		office.terminal.set_process(false)
		var error: String = await _exercise(index)
		office.queue_free()
		await process_frame
		if not error.is_empty():
			push_error(RESULTS[index] + ": " + error)
			quit(1)
			return
	print("PASS: projected CRT clicks, presence pause, off-glass misses and all three decisions")
	quit()

func _exercise(index: int) -> String:
	var terminal = office.terminal
	terminal._process(14.5)
	await _settle("boot" if index == 0 else "")
	if terminal.presence_button.visible or terminal.actions.visible:
		return "Controls appeared early during boot"
	terminal._process(5.5)
	terminal._process(60.0)
	await _settle("presence" if index == 0 else "")
	if not terminal.awaiting_presence or terminal.elapsed != 20.0:
		return "Boot did not pause for presence"
	_click(Vector2(5, 5))
	if terminal.presence_confirmed or not _press(terminal.presence_button):
		return "Incorrect presence hit test"
	if not terminal.presence_confirmed:
		return "Presence click did not resume boot"
	terminal._process(38.0)
	await _settle("original" if index == 0 else "")
	if not terminal.complete or terminal.portrait.state != "ORIGINAL":
		return "Original portrait not ready"
	_click(Vector2(5, 5))
	if office.intelligence.locked:
		return "Click outside glass submitted a decision"
	if index == 1:
		_zoom()
		await _settle("dossier")
	if not _press(terminal.actions.get_child(index)):
		return "Decision button not mapped to its displayed position"
	# Freeze the next file while taking the original verdict snapshots.
	office.inspection.set_process(false)
	office.paper_feed.custom_step(1.5)
	if index == 1:
		await _settle("verdict")
		_zoom()
	await _settle(RESULTS[index].to_lower())
	if terminal.portrait.state != RESULTS[index] or not office.room_change.visible:
		return "Decision did not update portrait and room"
	return ""

func _settle(label: String) -> void:
	# Wait for layout and for the SubViewport to propagate to the outer 3D view.
	await process_frame
	await process_frame
	if not output.is_empty() and not label.is_empty():
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(output.path_join(label + ".png")) != OK:
			push_error("Cannot save capture " + label)
			quit(1)

func _press(button: Button) -> bool:
	if not button.is_visible_in_tree() or button.disabled or not office.screen.is_visible_in_tree():
		return false
	var uv := button.get_global_rect().get_center() / Vector2(office.viewport.size)
	var point := _project(uv)
	if not root.get_visible_rect().has_point(point):
		return false
	# A wide button can still activate with incorrect picking. Check local pixel accuracy.
	var offsets: Array[Vector2] = []
	button.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			offsets.append(event.position - button.size * 0.5)
	)
	_click(point)
	print(button.text, " at ", point, ", pixel offsets: ", offsets)
	return offsets.size() == 1 and offsets[0].length() < 2.0

func _zoom() -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_RIGHT
		event.pressed = down
		root.push_input(event, true)

func _click(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.pressed = pressed
		event.position = point
		event.global_position = point
		root.push_input(event, true)

# Independently work forward from the rendered texture to a camera pixel.
func _project(uv: Vector2) -> Vector2:
	var screen: MeshInstance3D = office.screen
	var data := screen.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var ids = data[Mesh.ARRAY_INDEX]
	if ids == null or ids.is_empty():
		ids = range(vertices.size())
	for i in range(0, ids.size(), 3):
		var a: int = ids[i]
		var b: int = ids[i + 1]
		var c: int = ids[i + 2]
		var ab := uvs[b] - uvs[a]
		var ac := uvs[c] - uvs[a]
		var area := ab.cross(ac)
		if absf(area) < 1e-10:
			continue
		var p := uv - uvs[a]
		var u := p.cross(ac) / area
		var v := ab.cross(p) / area
		if minf(minf(u, v), 1.0 - u - v) >= -0.00001:
			var local := vertices[a] * (1.0 - u - v) + vertices[b] * u + vertices[c] * v
			return office.camera.unproject_position(screen.to_global(local))
	return Vector2.INF
