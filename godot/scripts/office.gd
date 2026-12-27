extends Node3D
const Terminal = preload("res://scripts/terminal.gd")
const AI = preload("res://scripts/ai_logic.gd")
const Hooks = preload("res://scripts/audio_hooks.gd")
const CRTPointer = preload("res://scripts/crt_pointer.gd")
const CABINET = preload("res://assets/workstation/workstation.glb")

var pointer: CRTPointer
var glass := ShaderMaterial.new()
var edge_light: OmniLight3D
var lamp: OmniLight3D
var close_up := false
var camera: Camera3D
var screen: MeshInstance3D
var viewport: SubViewport
var terminal: Control
var intelligence = AI.new()
var audio_hooks: Node
var room_change: MeshInstance3D
var indicator: OmniLight3D
var room_environment: Environment
var room_light: OmniLight3D
var reveal_props: Array[Dictionary] = []

func _ready() -> void:
	build_room()
	build_details()
	build_terminal()
	intelligence.decided.connect(_on_decided)

func material(color: Color, emission := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	if emission:
		m.emission_enabled = true
		m.emission = color
	return m

func box(parent: Node3D, label: String, pos: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.material_override = material(color)
	node.position = pos
	parent.add_child(node)
	var timing := {
		"DeskTop": 27.0, "DeskLeg": 27.0,
		"FluorescentHousing": 31.0, "FluorescentTube": 31.0,
		"FilingCabinet": 34.0, "DrawerHandle": 34.0, "CabinetTopFile": 34.0,
		"Printer": 39.0, "PrinterSlot": 39.0, "PrinterPaper": 39.0,
		"NoticeFrame": 43.0, "NoticePaper": 43.0, "NoticeLine": 43.0,
		"InTray": 46.0, "UnfiledDocument": 46.0, "StampBase": 46.0, "StampHandle": 46.0
	}
	if timing.has(label):
		node.visible = false
		reveal_props.append({"node": node, "at": timing[label]})
	return node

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
	edge_light = _bulb(Vector3(1.46, 3.58, -0.75), Color("c2d9d5"), 3.65)
	lamp = _bulb(Vector3(0.77, 1.78, 0.54), Color("ff1466"), 0.24)
	box(self, "Floor", Vector3(0,-0.12,0), Vector3(9,0.2,9), Color("454a41"))
	box(self, "BackWall", Vector3(0,2,-3), Vector3(9,4,0.2), Color("373b30"))
	box(self, "LeftWall", Vector3(-4.5,2,0), Vector3(0.2,4,6), Color("36392e"))
	box(self, "RightWall", Vector3(4.5,2,0), Vector3(0.2,4,6), Color("36392e"))
	box(self, "DeskTop", Vector3(0,0.88,0), Vector3(3.8,0.2,2.18), Color("41362c"))
	for x in [-1.6, 1.6]:
		box(self, "DeskLeg", Vector3(x,0.4,0), Vector3(0.16,0.8,1.4), Color("414840"))
	var workstation: Node3D = CABINET.instantiate()
	workstation.name = "Workstation"
	workstation.position = Vector3(0, 0.98, 0)
	workstation.scale = Vector3.ONE * 0.66
	add_child(workstation)
	# Keep the emitting glass visible in darkness while the shell is still hidden.
	screen = workstation.find_child("Phosphor", true, false) as MeshInstance3D
	screen.reparent(self, true)
	workstation.visible = false
	reveal_props.append({"node": workstation, "at": 23.0})
	box(self, "FilingCabinet", Vector3(-2.7,0.75,-1.7), Vector3(1,1.5,0.85), Color("7e8172"))
	for y in [0.35,0.8,1.25]:
		box(self, "DrawerHandle", Vector3(-2.7,y,-1.25), Vector3(0.3,0.05,0.05), Color("3b4239"))
	box(self, "Printer", Vector3(2.6,0.5,-1.5), Vector3(1.1,1,0.8), Color("817b6a"))
	room_change = box(self, "RoomEvidence", Vector3(3.12,1.9,-2.87), Vector3(0.65,0.85,0.08), Color("a4a48f"))
	room_change.visible = false
	indicator = OmniLight3D.new()
	indicator.position = Vector3(3.12,2.1,-2.1)
	indicator.omni_range = 3
	indicator.light_energy = 0
	add_child(indicator)
	audio_hooks = Hooks.new()
	add_child(audio_hooks)

# Replaceable graybox details: a workplace assembled from questionable assumptions.
func build_details() -> void:
	var bone := Color("aaa38b")
	var dark := Color("383d35")
	# Uneven piles of official paper and a tray on the desk.
	box(self, "InTray", Vector3(-1.38,1.02,0.12), Vector3(0.65,0.07,0.56), dark)
	for n in range(5):
		var page := box(self, "UnfiledDocument", Vector3(-1.38+n*0.015,1.08+n*0.025,0.12), Vector3(0.49,0.018,0.42), bone)
		page.rotation.y = (n-2) * 0.045
	box(self, "StampBase", Vector3(1.38,1.05,0.30), Vector3(0.28,0.07,0.22), Color("534037"))
	box(self, "StampHandle", Vector3(1.38,1.15,0.30), Vector3(0.09,0.16,0.09), Color("38352d"))
	# The cabinet is too full, the printer has already produced a verdict.
	box(self, "CabinetTopFile", Vector3(-2.7,1.55,-1.7), Vector3(0.7,0.12,0.56), Color("9b8769"))
	box(self, "PrinterSlot", Vector3(2.6,1.03,-1.12), Vector3(0.77,0.06,0.05), dark)
	box(self, "PrinterPaper", Vector3(2.6,1.08,-1.13), Vector3(0.53,0.025,0.46), bone)
	# Functional-looking fluorescent fixture and wall notice.
	box(self, "FluorescentHousing", Vector3(0,3.8,-1.3), Vector3(2.8,0.13,0.42), dark)
	var tube := box(self, "FluorescentTube", Vector3(0,3.71,-1.3), Vector3(2.5,0.04,0.22), Color("d0c8a4"))
	tube.material_override = material(Color("b5ad88"), true)
	box(self, "NoticeFrame", Vector3(-2.35,2.7,-2.87), Vector3(0.95,0.75,0.08), dark)
	box(self, "NoticePaper", Vector3(-2.35,2.7,-2.81), Vector3(0.82,0.62,0.04), bone)
	for n in range(4):
		box(self, "NoticeLine", Vector3(-2.35,2.83-n*0.11,-2.78), Vector3(0.55-(n%2)*0.12,0.018,0.01), Color("606054"))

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
	var focus := Vector3(-0.207, 2.323, 0.396)
	var desk := Vector3(-0.035, 2.066, 0.19)
	camera.position = Vector3(-0.88, 2.68, 4.0)
	camera.look_at(focus.lerp(desk, wide), Vector3.UP)
	camera.fov = lerpf(19.4, 35.3, wide)

func _reveal_room(seconds: float) -> void:
	_frame_tube(seconds)
	var reveal := smoothstep(21.0, 48.0, seconds)
	room_environment.ambient_light_energy = reveal * 0.16
	room_light.light_energy = reveal * 3.35
	edge_light.light_energy = reveal * 2.45
	lamp.light_energy = 0.052 if seconds >= 23.0 else 0.0
	glass.set_shader_parameter("room_light", reveal)
	for prop in reveal_props:
		prop.node.visible = seconds >= prop.at

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			if terminal.elapsed < 23.0: return
			close_up = not close_up
			_frame_tube(terminal.elapsed)
	elif event is InputEventMouse:
		pointer.forward(event)

func _on_decided(state: String) -> void:
	terminal.show_result(state, intelligence.response())
	room_change.visible = true
	var colors := {"APPROVED": Color("99483e"), "CORRECTED": Color("b8b894"), "UNRESOLVED": Color("5d786a")}
	room_change.material_override = material(colors[state])
	indicator.light_color = colors[state]
	indicator.light_energy = 0.76
