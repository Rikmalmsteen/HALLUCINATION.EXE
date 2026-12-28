extends Node3D
const Terminal = preload("res://scripts/terminal.gd")
const AI = preload("res://scripts/ai_logic.gd")
const Hooks = preload("res://scripts/audio_hooks.gd")
const CRTPointer = preload("res://scripts/crt_pointer.gd")
const CABINET = preload("res://assets/workstation/workstation.glb")

const DESK = preload("res://assets/desk/desk.glb")
const INTERIOR = preload("res://assets/office/office.glb")
const Receipt = preload("res://scripts/receipt.gd")
const Inspection = preload("res://scripts/inspection.gd")
const PixelScene = preload("res://scripts/pixel_scene.gd")
const Appeal = preload("res://scripts/appeal.gd")
const TOP_HEIGHT := 0.98
const CRT_SCALE := 0.49

var appeal := Appeal.new()
var inspection := Inspection.new()
var pixel_scene: CanvasLayer
var pointer: CRTPointer
var glass := ShaderMaterial.new()
var edge_light: OmniLight3D
var lamp: OmniLight3D
var desk_glow: OmniLight3D
var desk_fill: OmniLight3D
var close_up := false
var camera: Camera3D
var screen: MeshInstance3D
var viewport: SubViewport
var terminal: Control
var intelligence = AI.new()
var audio_hooks: Node
var room_change: MeshInstance3D
var paper := ShaderMaterial.new()
var paper_feed: Tween
var left_pool: OmniLight3D
var right_pool: OmniLight3D
var room_environment: Environment
var room_light: OmniLight3D
var reveal_props: Array[Dictionary] = []

func _ready() -> void:
	build_room()
	build_terminal()
	add_child(inspection)
	add_child(appeal)
	intelligence.decided.connect(_on_decided)

func build_interior() -> void:
	var room: Node3D = INTERIOR.instantiate()
	add_child(room)
	var timing := {
		"Shell": 21.0, "Chair": 27.0, "Fluorescent": 31.0,
		"FilingCabinet": 34.0, "Printer": 39.0, "NoticeBoard": 43.0, "Records": 46.0,
	}
	for group in timing:
		var part := room.get_node(group) as MeshInstance3D
		part.reparent(self)
		part.visible = false
		reveal_props.append({"node": part, "at": timing[group]})
	# The key light is above the ceiling. Only furniture casts its shadow.
	$Shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	$Fluorescent.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var haze := MeshInstance3D.new()
	haze.mesh = QuadMesh.new()
	haze.mesh.size = Vector2(3.35, 1.08)
	haze.position = Vector3(-0.08, 2.74, 0.16)
	haze.rotation_degrees.y = -3.0
	haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://shaders/tubes.gdshader")
	haze.material_override = glow
	$Fluorescent.add_child(haze)
	var layer := CanvasLayer.new()
	var frame := ColorRect.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var falloff := ShaderMaterial.new()
	falloff.shader = preload("res://shaders/corners.gdshader")
	frame.material = falloff
	layer.add_child(frame)
	add_child(layer)
	room_change = room.get_node("Printout") as MeshInstance3D
	room_change.visible = false
	paper.shader = preload("res://shaders/form.gdshader")
	room_change.material_override = paper
	left_pool = _bulb(Vector3(-2.01, 2.64, -0.02), Color("ffda9d"), 3.42)
	right_pool = _bulb(Vector3(1.47, 2.73, -0.27), Color("ffe4ac"), 3.30)

func build_room() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("020502")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("adb28e")
	environment.ambient_light_energy = 0.0
	room_environment = environment
	env.environment = environment
	add_child(env)
	camera = Camera3D.new()
	add_child(camera)
	_frame_tube(0.0)
	room_light = _bulb(Vector3(-1.75, 4.12, 2.44), Color("fff0d5"), 5.3)
	room_light.shadow_enabled = true
	room_light.shadow_bias = 0.048
	room_light.shadow_normal_bias = 0.68
	edge_light = _bulb(Vector3(1.16, 3.16, -0.43), Color("fddeb0"), 2.58)
	lamp = _bulb(Vector3(0.57, 1.574, 0.405), Color("ff1466"), 0.18)
	# A short-range bounce on the worn varnish below the indicator.
	desk_glow = _bulb(Vector3(0.585, TOP_HEIGHT + 0.126, 0.568), Color("ff1366"), 0.35)
	desk_fill = _bulb(Vector3(1.38, 1.99, 0.89), Color("ffdbad"), 1.73)
	build_interior()
	var furniture: Node3D = DESK.instantiate()
	furniture.name = "DeskTop"
	add_child(furniture)
	var stationery := furniture.get_node("Stationery") as MeshInstance3D
	furniture.visible = false
	stationery.visible = false
	reveal_props.append({"node": furniture, "at": 27.0})
	reveal_props.append({"node": stationery, "at": 46.0})
	var workstation: Node3D = CABINET.instantiate()
	workstation.name = "Workstation"
	workstation.position = Vector3(0, TOP_HEIGHT, 0)
	workstation.scale = Vector3.ONE * CRT_SCALE
	add_child(workstation)
	# Keep the emitting glass visible in darkness while the shell is still hidden.
	screen = workstation.find_child("Phosphor", true, false) as MeshInstance3D
	screen.reparent(self, true)
	workstation.visible = false
	reveal_props.append({"node": workstation, "at": 23.0})
	audio_hooks = Hooks.new()
	add_child(audio_hooks)

func build_terminal() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(768, 576)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg = false
	add_child(viewport)
	terminal = Terminal.new()
	terminal.choice_made.connect(intelligence.decide)
	terminal.hook_requested.connect(audio_hooks.play_hook)
	terminal.boot_progress.connect(_reveal_room)
	viewport.add_child(terminal)
	glass.shader = preload("res://shaders/crt.gdshader")
	glass.set_shader_parameter("phosphor", viewport.get_texture())
	screen.material_override = glass
	pointer = CRTPointer.new(screen, camera, viewport)

func _bulb(pos: Vector3, color: Color, radius: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = pos
	light.omni_range = radius
	light.light_color = color
	light.light_energy = 0
	add_child(light)
	return light

func _frame_tube(seconds: float) -> void:
	var wide := smoothstep(22.0, 35.0, seconds) if not close_up else 0.0
	var focus := Vector3.UP * TOP_HEIGHT + Vector3(-0.314, 2.035, 0.6) * CRT_SCALE
	var desk := Vector3(0.0, 1.727, 0.08)
	camera.position = Vector3(0.62, 2.18, 3.64)
	camera.look_at(focus.lerp(desk, wide), Vector3.UP)
	camera.fov = lerpf(15.7, 36.5, wide)

func _reveal_room(seconds: float) -> void:
	_frame_tube(seconds)
	var reveal := smoothstep(21.0, 48.0, seconds)
	room_environment.ambient_light_energy = reveal * 0.115
	room_light.light_energy = reveal * 3.16
	var fluorescent := smoothstep(31.0, 36.0, seconds)
	left_pool.light_energy = fluorescent * 1.16
	right_pool.light_energy = fluorescent * 0.94
	edge_light.light_energy = reveal * 1.13
	lamp.light_energy = 0.028 if seconds >= 23.0 else 0.0
	desk_fill.light_energy = 0.41 * reveal
	desk_glow.light_energy = 0.057 * smoothstep(27.0, 32.0, seconds)
	glass.set_shader_parameter("room_light", reveal)
	for prop in reveal_props:
		prop.node.visible = seconds >= prop.at

func _unhandled_input(event: InputEvent) -> void:
	if pixel_scene and pixel_scene.active:
		return
	if event is InputEventMouse:
		inspection.point(event.position)
		appeal.track(inspection.target)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			if appeal.submitted:
				appeal.change_view()
				return
			if terminal.elapsed < 23.0: return
			close_up = not close_up
			if inspection.record:
				inspection.auto_frame = false
			if close_up and inspection.record:
				inspection.frame(1.0)
			else:
				_frame_tube(terminal.elapsed)
	elif event is InputEventMouse:
		pointer.forward(event)

func _on_decided(state: String) -> void:
	terminal.show_result(state, intelligence.response())
	var copy := SubViewport.new()
	copy.size = Receipt.SIZE
	copy.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(copy)
	copy.add_child(Receipt.new(state))
	paper.set_shader_parameter("sheet", copy.get_texture())
	room_change.visible = true
	audio_hooks.play_hook("printer")
	inspection.begin()
	appeal.start()
	paper_feed = create_tween()
	paper_feed.tween_method(_advance_paper, 0.0, 1.0, 1.23)

func _advance_paper(distance: float) -> void:
	paper.set_shader_parameter("feed", distance)

func begin_pixel_scene() -> void:
	if pixel_scene:
		return
	pixel_scene = PixelScene.new()
	add_child(pixel_scene)
