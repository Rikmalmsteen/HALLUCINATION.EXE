extends Node3D

# The original verdict and the receipt are final. This is a separate file.
const OperatorFile = preload("res://scripts/operator_file.gd")
const EYE = preload("res://shaders/inspection.gdshader")
const WAIT := 3.6
const OPEN := 1.65
const HOLD := 3.0
const SLOPE := 0.092

var clock := 0.0
var still := 0.0
var filed := false
var target := Vector2.ZERO
var anchor := Vector2.ZERO
var look: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var eyes: Array[MeshInstance3D] = []
var record: OperatorFile
var office: Node3D
var auto_frame := true
var started_close := false

func _ready() -> void:
	office = get_parent()
	set_process(false)

func begin() -> void:
	# The original positions and radii are defined in build_workstation.py.
	var dome := SphereMesh.new()
	dome.is_hemisphere = true
	dome.height = 1.0
	dome.radius = 1.0
	dome.radial_segments = 48
	dome.rings = 12
	for dial in [Vector3(1.131, 2.31, 0.213),Vector3(1.137, 1.855, 0.111)]:
		var eye := MeshInstance3D.new()
		eye.name = "Iris" + str(eyes.size())
		eye.mesh = dome
		eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lens := ShaderMaterial.new()
		lens.shader = EYE
		lens.set_shader_parameter("seed", float(eyes.size()) * 1.37)
		eye.material_override = lens
		var axis := Vector3(0,SLOPE,1).normalized()
		var base := Vector3(dial.x, dial.y, 0.625-SLOPE*(dial.y-2.0))
		eye.position = Vector3.UP*office.TOP_HEIGHT + (base+axis*dial.z*0.995)*office.CRT_SCALE
		eye.scale = Vector3.ONE*dial.z*0.918*office.CRT_SCALE
		eye.rotation.x = PI/2.0 - atan(SLOPE)
		add_child(eye)
		eye.hide()
		eyes.append(eye)
	set_process(true)

func point(pixel: Vector2) -> void:
	target = (pixel/get_viewport().get_visible_rect().size * 2.0 - Vector2.ONE).clamp(
			-Vector2.ONE,Vector2.ONE)
	if not filed and target.distance_to(anchor) > 0.018:
		still = 0.0
		anchor = target

func _process(delta: float) -> void:
	clock += delta
	var t := clock-WAIT
	if t < 0:
		return
	if not record:
		started_close = office.close_up
		office.close_up = true
		record = OperatorFile.new()
		office.terminal.show_operator(record)

	if t - delta <= OPEN:
		_approach(smoothstep(0.0, OPEN, t))
	if t >= OPEN and not filed:
		still = minf(HOLD,still+minf(delta,t-OPEN))
		filed = still >= HOLD
	if record.visible:
		record.update_reading(still/HOLD,target)
	for i in 2:
		var age := t - 0.13 - i*0.59
		var phase := fposmod(age+1.23,4.35+i*0.41)
		var blink := smoothstep(0.0,0.102,phase)*(1.0-smoothstep(0.102,0.27,phase))
		var opening := smoothstep(0.0,0.81,age)*(1.0-blink)
		var eye := eyes[i]
		eye.visible = opening>0.004
		var direction := Vector2(target.x*0.397,-target.y*0.268)
		look[i] = look[i].lerp(direction,1.0-exp(-delta*(13.0-i*6.0)))
		var lens := eye.material_override as ShaderMaterial
		lens.set_shader_parameter("opening",opening)
		lens.set_shader_parameter("gaze",look[i])
		var iris := 0.30 - 0.129 * smoothstep(0.6, 1.55, age)
		lens.set_shader_parameter("pupil", iris + 0.019 * sin(age * 3.1) + 0.048 * float(filed))

func _approach(amount: float) -> void:
	if auto_frame:
		frame(amount)
	var dim := 1.0 - 0.79 * amount
	office.left_pool.light_energy = 1.16 * dim
	office.right_pool.light_energy = 0.94 * dim
	office.room_light.light_energy = 3.16 - 1.94 * amount
	office.edge_light.light_energy = 1.13 - 0.8 * amount
	office.lamp.light_energy = 0.028 + 0.12 * amount

func frame(amount: float) -> void:
	# Keep both dials in view when the player was already zoomed into the glass.
	var start := Vector3(0.0,1.727,0.08)
	if started_close:
		start = Vector3.UP*office.TOP_HEIGHT+Vector3(-0.314,2.035,0.6)*office.CRT_SCALE
	office.camera.look_at(start.lerp(Vector3(0.035,1.977,0.33),amount),Vector3.UP)
	office.camera.fov = lerpf(15.7 if started_close else 36.5,17.4,amount)
