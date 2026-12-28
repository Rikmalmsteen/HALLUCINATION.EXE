extends Node3D
# The new case never edits the subject's first verdict or their paper record.
const Registry = preload("res://scripts/registry_hall.gd")
const HUM = preload("res://assets/appeal/hum.ogg")
const RELAYS = preload("res://assets/appeal/relays.ogg")
const STAMP := 0.128
const CONTACT := 2.127
const PAN := 5.85
const WAIT := 1.8
const WIDE := Vector3(0,4.0,6.6)
const AIM := Vector3(0,2.52,-4.6)
const ANGLE := 47.0
const HIDE := ["Shell","Chair","Fluorescent","NoticeBoard","Printer","FilingCabinet"]

var office: Node3D
var hum := AudioStreamPlayer.new()
var relays := AudioStreamPlayer.new()
var hall: Node3D
var offered := false
var submitted := false
var complete := false
var wait := 0.0
var age := 0.0
var initial_fov: float
var initial_rotation: Quaternion

func _ready() -> void:
	office = get_parent()
	hum.stream = HUM
	relays.stream = RELAYS
	add_child(hum)
	add_child(relays)
	office.terminal.appealed.connect(submit)
	set_process(false)

func start() -> void:
	if DisplayServer.get_name() != "headless":
		hum.play()
	set_process(true)

func _process(delta: float) -> void:
	if not submitted:
		if office.inspection.filed and not offered:
			wait += delta
			if wait >= WAIT:
				offered = true
				office.inspection.record.hide()
				office.terminal.offer_appeal()
		return
	var before := age
	age += delta
	if before < STAMP and age >= STAMP:
		office.terminal.stamp_appeal()
	if age < CONTACT:
		return
	if before < CONTACT:
		_open_hall()
	var u := clampf((age-CONTACT)/PAN,0.0,1.0)
	var pull := smoothstep(0.0,1.0,u)
	var camera := office.camera as Camera3D
	camera.position = Vector3(0.62,2.18,3.64).lerp(WIDE,pull)
	var end := Basis.looking_at(AIM-WIDE).get_rotation_quaternion()
	camera.quaternion = initial_rotation.slerp(end,pull)
	camera.fov = lerpf(initial_fov,ANGLE,smoothstep(0.0,0.83,u))
	hall.finish.set_shader_parameter("rise",u)
	office.room_light.light_energy = 0.15 + 1.86*smoothstep(0.26,0.96,u)
	office.edge_light.light_energy = 0.12 + 1.43*smoothstep(0.36,0.94,u)
	office.desk_fill.light_energy = 0.23 + 0.42*pull
	if u >= 1.0:
		complete = true
		office.close_up = false
		office.begin_pixel_scene()
		set_process(false)

func submit() -> void:
	if submitted or not offered:
		return
	submitted = true
	office.inspection.auto_frame = false
	initial_fov = office.camera.fov
	initial_rotation = office.camera.quaternion
	if DisplayServer.get_name() != "headless":
		relays.play()
	hall = Registry.new()
	hall.name = "RegistryHall"
	hall.hide()
	add_child(hall)

func _open_hall() -> void:
	for prop in HIDE:
		office.get_node(prop).hide()
	office.room_change.hide()
	office.room_light.light_color = Color("ffac73")
	office.edge_light.light_color = Color("ed773a")
	office.room_environment.ambient_light_color = Color("8d6d5f")
	office.room_environment.background_color = Color("1d140e")
	hall.show()

func track(point: Vector2) -> void:
	if hall:
		hall.finish.set_shader_parameter("observation",point)

func change_view() -> void:
	if not complete:
		return
	office.close_up = not office.close_up
	if office.close_up:
		office.camera.position = Vector3(0.62,2.18,3.64)
		office.inspection.frame(1.0)
	else:
		office.camera.position = WIDE
		office.camera.look_at(AIM,Vector3.UP)
		office.camera.fov = ANGLE
