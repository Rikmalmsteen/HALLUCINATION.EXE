extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for choice in ["APPROVED", "CORRECTED", "UNRESOLVED"]:
		var office = load("res://scenes/office.tscn").instantiate()
		root.add_child(office)
		await process_frame
		assert(not office.terminal.complete)
		office.terminal._process(57.0)
		assert(office.terminal.awaiting_presence)
		assert(office.terminal.elapsed == 20.0)
		assert(not office.terminal.complete)
		office.terminal._process(60.0)
		assert(office.terminal.elapsed == 20.0)
		office.terminal._confirm_presence()
		office.terminal._process(8.0)
		var documents := office.get_node("DeskTop/Stationery") as MeshInstance3D
		var desk := office.get_node("DeskTop/Desk") as MeshInstance3D
		assert(desk.is_visible_in_tree() and not documents.is_visible_in_tree())
		var top := desk.global_transform * desk.get_aabb()
		var items := documents.global_transform * documents.get_aabb()
		var crt := office.get_node("Workstation").find_child("Cabinet", true, false) as MeshInstance3D
		var base := crt.global_transform * crt.get_aabb()
		assert(absf(top.end.y - base.position.y) < 0.002)
		assert(absf(top.end.y - items.position.y) < 0.002)
		assert(not office.get_node("FilingCabinet").visible)
		for event in [["Fluorescent", 31.0], ["FilingCabinet", 34.0], ["Printer", 39.0],
				["NoticeBoard", 43.0], ["Records", 46.0]]:
			var prop := office.get_node(event[0]) as MeshInstance3D
			assert(prop and prop.mesh and not prop.visible)
			office.terminal._process(event[1] - office.terminal.elapsed - 0.1)
			assert(not prop.visible)
			office.terminal._process(0.1)
			assert(prop.is_visible_in_tree())
		office.terminal._process(11.0)
		assert(documents.is_visible_in_tree())
		assert(office.get_node("FilingCabinet").visible)
		assert(not office.terminal.complete)
		office.terminal._process(2.0)
		assert(office.terminal.complete)
		assert(office.terminal.portrait.state == "ORIGINAL")
		assert(not office.room_change.visible)
		office.terminal._choose(choice)
		assert(office.intelligence.state == choice)
		assert(office.terminal.portrait.state == choice)
		assert(office.room_change.is_visible_in_tree())
		var sheet := office.paper.get_shader_parameter("sheet") as ViewportTexture
		assert(sheet and sheet.get_size() == Vector2(640, 540))
		office.paper_feed.custom_step(0.6)
		var halfway: float = office.paper.get_shader_parameter("feed")
		assert(halfway > 0.45 and halfway < 0.55)
		office.paper_feed.custom_step(0.7)
		assert(office.paper.get_shader_parameter("feed") == 1.0)
		office.intelligence.decide("APPROVED" if choice != "APPROVED" else "CORRECTED")
		assert(office.intelligence.state == choice)
		office.queue_free()
		await process_frame
	print("PASS: boot, presence confirmation, room reveal, all decisions, portrait states, paper advance and decision lock")
	quit()
