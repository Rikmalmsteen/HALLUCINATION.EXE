extends RefCounted

const OUTSIDE := Vector2(-1, -1)

var _screen: MeshInstance3D
var _camera: Camera3D
var _viewport: SubViewport
var _triangles: TriangleMesh
var _vertices: PackedVector3Array
var _uvs: PackedVector2Array
var _indices: PackedInt32Array
var _last := OUTSIDE

func _init(screen: MeshInstance3D, camera: Camera3D, viewport: SubViewport) -> void:
	_screen = screen
	_camera = camera
	_viewport = viewport
	# The CRT glass has a single textured surface. Reuse Godot's BVH on every pick.
	_triangles = screen.mesh.generate_triangle_mesh()
	var data := screen.mesh.surface_get_arrays(0)
	_vertices = data[Mesh.ARRAY_VERTEX]
	_uvs = data[Mesh.ARRAY_TEX_UV]
	if data[Mesh.ARRAY_INDEX] != null:
		_indices = data[Mesh.ARRAY_INDEX]
	if _indices.is_empty():
		_indices = PackedInt32Array(range(_vertices.size()))

func _pixel(point: Vector2) -> Vector2:
	if not _screen.is_visible_in_tree():
		return OUTSIDE
	var inverse := _screen.global_transform.affine_inverse()
	var origin := inverse * _camera.project_ray_origin(point)
	var direction := inverse.basis * _camera.project_ray_normal(point)
	var hit := _triangles.intersect_ray(origin, direction.normalized())
	if hit.is_empty():
		return OUTSIDE
	var first: int = hit.face_index * 3
	var a := _indices[first]
	var b := _indices[first + 1]
	var c := _indices[first + 2]
	var weights := Geometry3D.get_triangle_barycentric_coords(
		hit.position, _vertices[a], _vertices[b], _vertices[c]
	)
	var uv := _uvs[a] * weights.x + _uvs[b] * weights.y + _uvs[c] * weights.z
	return uv * Vector2(_viewport.size)

func forward(event: InputEventMouse) -> void:
	var pixel := _pixel(event.position)
	if pixel == OUTSIDE:
		if _last != OUTSIDE:
			# BaseButton updates its drag state on motion, even when the last
			# event we got from the window was already a release off the glass.
			var leave := InputEventMouseMotion.new()
			leave.position = OUTSIDE
			leave.global_position = OUTSIDE
			leave.relative = OUTSIDE - _last
			leave.button_mask = event.button_mask
			_viewport.push_input(leave, true)
			_viewport.notify_mouse_exited()
			_last = OUTSIDE
		# A drag can start on a button and end off the tube. Always send the release.
		if not (event is InputEventMouseButton and not event.pressed):
			return
	elif _last == OUTSIDE:
		_viewport.notify_mouse_entered()
	var local := event.duplicate() as InputEventMouse
	local.position = pixel
	local.global_position = pixel
	if local is InputEventMouseMotion:
		local.relative = Vector2.ZERO if _last == OUTSIDE else pixel - _last
	_last = pixel
	_viewport.push_input(local, true)
