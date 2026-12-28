extends "res://tests/crt_input.gd"

func _run() -> void:
	office = OFFICE.instantiate()
	root.add_child(office)
	var terminal = office.terminal
	terminal.set_process(false)
	terminal._process(20)
	terminal._confirm_presence()
	terminal._process(38)
	terminal._choose("CORRECTED")
	office.inspection.set_process(false)
	office.inspection._process(9)
	office.appeal.set_process(false)
	office.appeal._process(2)
	office.appeal.submit()
	office.appeal._process(8.5)
	assert(office.appeal.complete and office.pixel_scene)
	await create_timer(6.6).timeout
	var scene = office.pixel_scene
	assert(scene.active and scene.button.visible and scene.phase == 0)
	assert(scene.observer_atlas and scene.observer_atlas.atlas)
	scene.animation_clock = 0.0
	scene._process(0.1)
	assert(scene.observer_atlas.region.position.x == 0.0)
	scene._process(1.5)
	assert(scene.observer_atlas.region.position.x == 546.0)
	scene.animation_clock = 4.36
	scene._process(0.01)
	assert(scene.observer_atlas.region.position.x == 1092.0)
	for i in 3:
		await process_frame
		_click(scene.button.get_global_rect().get_center())
		assert(scene.phase == i + 1)
	assert(scene.line.text.contains("SEI TU"))
	await process_frame
	_click(scene.button.get_global_rect().get_center())
	assert(scene.button.disabled)
	print("PASS: transition from 3D hall, dialogue and final reveal")
	quit()
