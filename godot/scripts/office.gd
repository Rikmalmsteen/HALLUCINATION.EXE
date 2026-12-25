extends Node3D
const Terminal = preload("res://scripts/terminal.gd")
const AI = preload("res://scripts/ai_logic.gd")
const Hooks = preload("res://scripts/audio_hooks.gd")
var camera: Camera3D
var screen: MeshInstance3D
var viewport: SubViewport
var terminal: Control
var intelligence = AI.new()
var audio_hooks: Node
var room_change: MeshInstance3D
var indicator: OmniLight3D

func _ready() -> void:
	build_room()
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
	return node

func build_room() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("101714")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("899487")
	environment.ambient_light_energy = 0.62
	env.environment = environment
	add_child(env)
	camera = Camera3D.new()
	camera.position = Vector3(0, 2.25, 5.2)
	add_child(camera)
	camera.look_at(Vector3(0, 1.65, 0), Vector3.UP)
	camera.fov = 46
	var light := OmniLight3D.new()
	light.position = Vector3(-1, 3.8, 2)
	light.light_energy = 1.4
	light.omni_range = 9
	add_child(light)
	box(self, "Floor", Vector3(0,-0.12,0), Vector3(9,0.2,9), Color("454a41"))
	box(self, "BackWall", Vector3(0,2,-3), Vector3(9,4,0.2), Color("73776a"))
	box(self, "LeftWall", Vector3(-4.5,2,0), Vector3(0.2,4,6), Color("565e52"))
	box(self, "DeskTop", Vector3(0,0.88,0), Vector3(3.8,0.2,1.8), Color("796e5c"))
	for x in [-1.6, 1.6]:
		box(self, "DeskLeg", Vector3(x,0.4,0), Vector3(0.16,0.8,1.4), Color("414840"))
	# Separate named boxes are replaceable with modular Blender props.
	box(self, "CRT_Base", Vector3(0,1.07,0), Vector3(1.05,0.2,0.85), Color("8a8066"))
	box(self, "CRT_Case", Vector3(0,1.85,-0.05), Vector3(2.42,1.55,0.95), Color("a69a7c"))
	box(self, "CRT_Bezel", Vector3(0,1.85,0.44), Vector3(2.22,1.34,0.12), Color("514e40"))
	box(self, "Keyboard", Vector3(0,1.03,1.12), Vector3(1.55,0.1,0.42), Color("aaa084"))
	for i in range(12):
		box(self, "Key", Vector3(-0.67+i*0.12,1.09,1.12), Vector3(0.08,0.035,0.22), Color("756e59"))
	box(self, "FilingCabinet", Vector3(-2.7,0.75,-1.7), Vector3(1,1.5,0.85), Color("7e8172"))
	for y in [0.35,0.8,1.25]:
		box(self, "DrawerHandle", Vector3(-2.7,y,-1.25), Vector3(0.3,0.05,0.05), Color("3b4239"))
	box(self, "Printer", Vector3(2.6,0.5,-1.5), Vector3(1.1,1,0.8), Color("817b6a"))
	room_change = box(self, "RoomEvidence", Vector3(2.25,1.9,-2.87), Vector3(0.65,0.85,0.08), Color("a4a48f"))
	room_change.visible = false
	indicator = OmniLight3D.new()
	indicator.position = Vector3(2.25,2.1,-2.1)
	indicator.omni_range = 3
	indicator.light_energy = 0
	add_child(indicator)
	audio_hooks = Hooks.new()
	add_child(audio_hooks)

func build_terminal() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(640, 480)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg = false
	add_child(viewport)
	terminal = Terminal.new()
	terminal.choice_made.connect(intelligence.decide)
	terminal.hook_requested.connect(audio_hooks.play_hook)
	viewport.add_child(terminal)
	var shader_rect := ColorRect.new()
	shader_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shader_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader_mat := ShaderMaterial.new()
	shader_mat.shader = load("res://shaders/crt.gdshader")
	# Screen-reading shader samples the already rendered UI through a BackBufferCopy.
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	terminal.add_child(copy)
	# A full-screen canvas shader uses a screen texture for the terminal image.
	shader_rect.material = shader_mat
	terminal.add_child(shader_rect)
	screen = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.02, 1.19)
	screen.mesh = quad
	screen.position = Vector3(0,1.85,0.515)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = viewport.get_texture()
	screen.material_override = mat
	add_child(screen)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var origin := camera.project_ray_origin(event.position)
		var direction := camera.project_ray_normal(event.position)
		if abs(direction.z) < 0.0001: return
		var t := (screen.global_position.z - origin.z) / direction.z
		if t <= 0: return
		var hit := origin + direction * t - screen.global_position
		var uv := Vector2(hit.x / 2.02 + 0.5, 0.5 - hit.y / 1.19)
		var forwarded := event.duplicate() as InputEventMouse
		forwarded.position = uv * Vector2(viewport.size)
		forwarded.global_position = forwarded.position
		viewport.push_input(forwarded, true)

func _on_decided(state: String) -> void:
	terminal.show_result(state, intelligence.response())
	room_change.visible = true
	var colors := {"APPROVED": Color("99483e"), "CORRECTED": Color("b8b894"), "UNRESOLVED": Color("5d786a")}
	room_change.material_override = material(colors[state])
	indicator.light_color = colors[state]
	indicator.light_energy = 1.8
