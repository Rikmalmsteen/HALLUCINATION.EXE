extends Node3D
# A single instanced desk mesh and one architectural mesh. UV2.x selects
# the finish. Vertex colour holds the baked directional tint of each facet.
enum Finish { PAINT, TERMINAL, TUBE, DIODE, TRANSMISSION, BANNER, GRAIN, TILE }

const ROWS := 10
const COLUMNS := 13
var surface := SurfaceTool.new()
var finish := ShaderMaterial.new()

func _ready() -> void:
	finish.shader = preload("res://shaders/registry.gdshader")
	finish.set_shader_parameter("portrait",preload("res://assets/subject_0001.png"))
	_make_station()
	_make_architecture()

func _quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3, color: Color, style := Finish.PAINT) -> void:
	surface.set_uv2(Vector2(style,0))
	surface.set_color(color)
	for p in [0,1,2,0,2,3]:
		surface.set_uv([Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)][p])
		surface.add_vertex([a,b,c,d][p])

func _panel(x: float, y: float, z: float, w: float, h: float, tint: Color, style := Finish.PAINT) -> void:
	_quad(Vector3(x-w/2,y+h/2,z),Vector3(x+w/2,y+h/2,z),
			Vector3(x+w/2,y-h/2,z),Vector3(x-w/2,y-h/2,z),tint,style)

func _box(center: Vector3, size: Vector3, color: Color, style := Finish.PAINT) -> void:
	var p := center - size*0.5
	var x := Vector3.RIGHT*size.x
	var y := Vector3.UP*size.y
	var z := Vector3.BACK*size.z
	_quad(p+y+z,p+x+y+z,p+x+z,p+z,color,style)
	_quad(p+y,p+x+y,p+x+y+z,p+y+z,color*1.35,style)
	_quad(p+y,p+y+z,p+z,p,color*0.62,style)
	_quad(p+x+y+z,p+x+y,p+x,p+x+z,color*0.48,style)
	_quad(p,p+x,p+x+z,p+z,color*0.27,style)
	_quad(p+y,p+x+y,p+x,p,color*0.38,style)

func _rounded(x: float,y: float,z: float,w: float,h: float,radius: float,depth: float,paint: Color) -> void:
	var rim: Array[Vector3] = []
	for corner in 4:
		var centre := Vector3(x+(w*0.5-radius)*[1,-1,-1,1][corner],
				y+(h*0.5-radius)*[1,1,-1,-1][corner],z)
		for j in 4:
			var a := (corner+j/3.0)*PI/2.0
			rim.append(centre+Vector3(cos(a),sin(a),0)*radius)
	var axis := Vector3(x,y,z)
	for j in rim.size():
		var a := rim[j]
		var b := rim[(j+1)%rim.size()]
		var outward := (b-a).cross(Vector3.BACK).normalized()
		var shade := 0.62+0.53*outward.dot(Vector3(-0.45,0.89,0))
		var front_a := axis+(a-axis)*0.938+Vector3.BACK*radius*0.21
		var front_b := axis+(b-axis)*0.938+Vector3.BACK*radius*0.21
		_quad(a,b,b-Vector3.BACK*depth,a-Vector3.BACK*depth,paint*shade*0.69,Finish.GRAIN)
		_quad(a,b,front_b,front_a,paint*(0.62+shade*0.78),Finish.GRAIN)
		_quad(front_a,front_b,axis+Vector3.BACK*radius*0.21,axis+Vector3.BACK*radius*0.21,paint,Finish.GRAIN)

func _make_station() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color("47291a")
	var case := Color("b89560")
	var recess := Color("1e1914")
	_box(Vector3(0,0.91,0),Vector3(3.84,0.14,1.72),wood,Finish.GRAIN)
	_box(Vector3(0,0.58,0.01),Vector3(3.62,0.44,0.13),Color("2a1c15"))
	for s in [-1,1]:
		var x: float = s*1.38
		_box(Vector3(x,0.44,0),Vector3(0.88,0.88,1.52),Color("281910"))
		for i in 3:
			_box(Vector3(x,0.18+i*0.26,0.77),Vector3(0.80,0.24,0.04),wood)
			_box(Vector3(x,0.19+i*0.26,0.81),Vector3(0.24,0.04,0.04),Color("997848"))
	_box(Vector3(0,1.07,0),Vector3(1.48,0.97,0.18),Color("5b4933"))
	_rounded(0,1.94,0.275,1.65,1.38,0.23,1.01,case)
	_rounded(-0.155,1.964,0.325,1.12,0.91,0.138,0.08,Color("48301e"))
	_panel(-0.155,1.966,0.359,1.024,0.812,Color.WHITE,Finish.TERMINAL)
	for i in 4:
		_panel(0.56,2.50-i*0.043,0.33,0.27,0.022,recess)
	for i in 2:
		var radius := 0.093 - i*0.031
		_rounded(0.56,2.14-i*0.237,0.385,2*radius,2*radius,radius,0.079,Color("5f4629"))
		_rounded(0.56,2.14-i*0.237,0.394,1.59*radius,1.59*radius,radius*0.795,0.028,case)
		_panel(0.56,2.14-i*0.237+radius*0.4,0.42,0.011,radius*0.75,recess)
	_panel(0.56,1.57,0.334,0.184,0.061,Color("ff1642"),Finish.DIODE)
	_box(Vector3(0,1.248,0.467),Vector3(1.65,0.15,0.523),case)
	for i in 4:
		_box(Vector3(-0.16,1.341,0.335+i*0.094),Vector3(1.113,0.045,0.068),recess)
		for key in 11:
			_box(Vector3(-0.676+key*0.103,1.37,0.335+i*0.094),Vector3(0.083,0.045,0.064),Color("705232"))
	for i in 6:
		_panel(-0.67+i*0.049,1.248,0.732,0.022,0.052,recess)
	for i in 2:
		_box(Vector3(0.478+0.138*i,1.714,0.36),Vector3(0.113,0.102,0.076),Color("94704e"))
	_rounded(0.554,1.354,0.515,0.219,0.218,0.106,0.108,Color("584027"))
	_box(Vector3(1.134,1.066,0.08),Vector3(0.47,0.172,0.491),Color("957448"),Finish.GRAIN)
	_box(Vector3(-1.183,1.012,0.23),Vector3(0.495,0.067,0.612),Color("968962"),Finish.GRAIN)
	var rows := MultiMesh.new()
	rows.transform_format = MultiMesh.TRANSFORM_3D
	rows.mesh = surface.commit()
	rows.instance_count = ROWS*COLUMNS-1
	var index := 0
	for j in ROWS:
		for i in range(-floori(COLUMNS/2.0),ceili(COLUMNS/2.0)):
			if i==0 and j==0:
				continue
			var offset := Vector3(i*4.28,0,-3.1*j)
			rows.set_instance_transform(index,Transform3D(Basis.IDENTITY, offset))
			index+=1
	var operator_rows := MultiMeshInstance3D.new()
	operator_rows.name = "Stations"
	operator_rows.multimesh = rows
	operator_rows.material_override = finish
	operator_rows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(operator_rows)

func _make_architecture() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("35312a")
	var stone := Color("5b5040")
	_quad(Vector3(-32,0,-36),Vector3(32,0,-36),Vector3(32,0,5),Vector3(-32,0,5),
			Color("433c33"),Finish.TILE)
	_panel(0,7,-33,64,16,Color("231e19"))
	_box(Vector3(0,11,-11),Vector3(65,0.51,55),Color("2a2119"))
	for j in 8:
		var z := -j*4.6
		_box(Vector3(0,10.36,z),Vector3(64,0.67,0.51),iron)
		for s in [-1,1]:
			for lane in [6.43,15.0,23.58]:
				var x: float = lane*s
				_box(Vector3(x,5.25,z-0.8),Vector3(0.63,10.5,0.72),stone,Finish.GRAIN)
				_box(Vector3(x,5.5,z-0.41),Vector3(0.45,10.5,0.10),iron)
				for k in 5:
					_box(Vector3(x,1.51+2*k,z-0.8),Vector3(0.712,0.084,0.805),iron)
				_panel(x,3.8,z-0.34,0.16,0.071,Color("fe3111"),Finish.DIODE)
	for i in range(-5,6):
		var x := i*4.28
		_box(Vector3(x,10.10,-13),Vector3(0.36,0.36,40),iron)
		for j in 7:
			if abs(i) < 2 and j < 5:
				continue
			var z := -1.17-j*4.65
			for dx in [-0.91,0.91]:
				_box(Vector3(x+dx,8.094,z),Vector3(0.028,3.85,0.028),iron)
			_box(Vector3(x,6.17,z),Vector3(2.84,0.17,0.49),iron)
			_box(Vector3(x,6.064,z),Vector3(2.67,0.072,0.38),Color("ffe598"),Finish.TUBE)
	# Suspended transmission wall and the two red registry standards.
	_box(Vector3(0,6.414,-14.5),Vector3(10.47,5.07,0.44),iron)
	_panel(0,6.414,-14.24,10.17,4.78,Color("100905"))
	_panel(0,6.414,-14.20,9.97,4.58,Color.WHITE,Finish.TRANSMISSION)
	for s in [-1,1]:
		_box(Vector3(s*3.92,9.85,-14.5),Vector3(0.16,2.26,0.21),iron)
		for i in [0,1]:
			var x: float = s*(6.36+i*8.6)
			var z: float = -12.64+i*3.55
			_box(Vector3(x,9.4,z),Vector3(2.48,0.10,0.12),stone)
			_panel(x,6.29,z,2.23,6.18,Color.WHITE,Finish.BANNER)
			for k in 2:
				_box(Vector3(x+(-0.74+1.48*k),10.02,z),Vector3(0.041,1.24,0.04),iron)
	var hall := MeshInstance3D.new()
	hall.mesh = surface.commit()
	hall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hall.material_override = finish
	add_child(hall)
