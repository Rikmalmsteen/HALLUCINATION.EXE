extends "res://tests/crt_input.gd"

# Cross the print delay, verify both zoom origins, then test the reverse review
# with real mouse events outside the glass as well as over the dossier.
func _run() -> void:
	for choice in RESULTS:
		office = OFFICE.instantiate()
		root.add_child(office)
		var stage = office.inspection
		var terminal = office.terminal
		terminal.set_process(false)
		terminal._process(20)
		terminal._confirm_presence()
		terminal._process(38)
		await _settle("")
		assert(not stage.is_processing() and stage.eyes.is_empty())
		if choice == "CORRECTED":
			_zoom()
		assert(_press(terminal.actions.get_child(RESULTS.find(choice))))
		assert(stage.is_processing())
		stage.set_process(false)
		office.paper_feed.custom_step(1.5)
		stage._process(3.55)
		assert(terminal.dossier.visible and not stage.record)
		assert(not stage.eyes[0].visible and not stage.eyes[1].visible)
		stage._process(0.5)
		assert(stage.record.visible and not terminal.actions.visible)
		assert(stage.eyes[0].visible and not stage.eyes[1].visible)
		stage._process(1.5)
		assert(stage.eyes[0].visible and stage.eyes[1].visible)
		for eye in stage.eyes:
			assert(root.get_visible_rect().has_point(office.camera.unproject_position(eye.global_position)))
		_move(Vector2(0.92,0.12))
		stage._process(2.6)
		assert(not stage.filed and stage.look[0].x > 0.1 and stage.look[1].y > 0.05)
		_move(Vector2(0.08,0.86))
		assert(stage.still == 0.0)
		stage._process(2.9)
		assert(not stage.filed and stage.look[1].x < -0.1 and stage.look[0].y < -0.05)
		stage._process(0.11)
		assert(stage.filed and stage.record.progress == 1.0)
		_zoom()
		stage._process(0.1)
		assert(not office.close_up and is_equal_approx(office.camera.fov,36.5))
		_zoom()
		assert(office.close_up and is_equal_approx(office.camera.fov,17.4))
		_click(Vector2(20,20))
		stage._process(0.1)
		assert(stage.filed and office.room_change.visible)
		assert(terminal.portrait.state == choice and office.intelligence.state == choice)
		office.queue_free()
		await process_frame
	print("PASS: delayed reveal, asymmetric eyes, motion, stillness, zoom and locked original verdict")
	quit()

func _move(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point * root.get_visible_rect().size
	event.global_position = event.position
	root.push_input(event,true)
