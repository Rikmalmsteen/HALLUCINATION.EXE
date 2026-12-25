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
		assert(office.get_node("DeskTop").visible)
		assert(not office.get_node("FilingCabinet").visible)
		office.terminal._process(29.0)
		assert(office.get_node("FilingCabinet").visible)
		assert(not office.terminal.complete)
		office.terminal._process(2.0)
		assert(office.terminal.complete)
		assert(office.terminal.portrait.state == "ORIGINAL")
		office.terminal._choose(choice)
		assert(office.intelligence.state == choice)
		assert(office.terminal.portrait.state == choice)
		assert(office.room_change.visible)
		office.intelligence.decide("APPROVED" if choice != "APPROVED" else "CORRECTED")
		assert(office.intelligence.state == choice)
		office.queue_free()
		await process_frame
	print("PASS: boot, presence confirmation, room reveal, all decisions, portrait states, room change and decision lock")
	quit()
