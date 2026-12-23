extends Node3D
# A tall, thin, wrong-looking person.

var head := Node3D.new()
var clock := 0.0

func _part(parent: Node3D, a: Vector3, b: Vector3, r: float, c := Color(0.006, 0.005, 0.005)) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = r
	mesh.height = a.distance_to(b) + r * 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	var data := mesh.get_mesh_arrays()
	var verts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var noise := FastNoiseLite.new()
	noise.frequency = 9.0
	for i in verts.size():
		var n := noise.get_noise_3dv(verts[i] + a)
		verts[i] += Vector3(verts[i].x, 0, verts[i].z) * n * 0.9
	data[Mesh.ARRAY_VERTEX] = verts
	var lumpy := ArrayMesh.new()
	lumpy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var m := MeshInstance3D.new()
	m.mesh = lumpy
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 1.0
	m.material_override = mat
	m.position = (a + b) / 2.0
	var dir := (b - a).normalized()
	if absf(dir.y) < 0.999:
		m.basis = Basis(Vector3.UP.cross(dir).normalized(), Vector3.UP.angle_to(dir))
	parent.add_child(m)

func _ready() -> void:
	for s in [-1.0, 1.0]:
		_part(self, Vector3(s * 0.1, 0, 0), Vector3(s * 0.12, 1.1, 0.03), 0.05)
		_part(self, Vector3(s * 0.2, 1.75, 0), Vector3(s * 0.34, 1.15, -0.03), 0.035)
		_part(self, Vector3(s * 0.34, 1.15, -0.03), Vector3(s * 0.3, 0.45, -0.1), 0.028)
		for f in 4:
			_part(self, Vector3(s * 0.3, 0.45, -0.1), Vector3(s * (0.25 + f * 0.035), 0.18, -0.14), 0.007)
	_part(self, Vector3(0, 1.1, 0.03), Vector3(0, 1.72, -0.06), 0.13)
	_part(self, Vector3(-0.18, 1.74, -0.03), Vector3(0.18, 1.74, -0.03), 0.06)
	_part(self, Vector3(0, 1.75, -0.04), Vector3(0, 1.98, -0.12), 0.035)
	head.position = Vector3(0, 2.1, -0.13)
	head.rotation.z = 0.45
	add_child(head)
	var pale := Color(0.13, 0.125, 0.11)
	_part(head, Vector3(0, -0.08, 0), Vector3(0, 0.08, 0), 0.1, pale)
	for side in [-1.0, 1.0]: # deep sockets with a pinprick of light
		_part(head, Vector3(side * 0.04, 0.045, -0.085), Vector3(side * 0.045, 0.015, -0.09), 0.027, Color.BLACK)
		var pupil := MeshInstance3D.new()
		pupil.mesh = SphereMesh.new()
		pupil.mesh.radius = 0.004
		pupil.mesh.height = 0.008
		var shine := StandardMaterial3D.new()
		shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shine.albedo_color = Color(0.9, 0.9, 0.85)
		pupil.material_override = shine
		pupil.position = Vector3(side * 0.042, 0.03, -0.12)
		head.add_child(pupil)
	# Hanging jaw and uneven teeth
	_part(head, Vector3(0, -0.055, -0.08), Vector3(0.012, -0.15, -0.07), 0.033, Color.BLACK)
	for t in 6:
		var x := -0.022 + t * 0.009
		_part(head, Vector3(x, -0.045, -0.112), Vector3(x, -0.062 - randf() * 0.012, -0.11), 0.0028, Color(0.45, 0.4, 0.28))
	# Long wet hair, parted over the face
	for h in 140:
		var angle := randf() * TAU
		var root := Vector3(cos(angle) * 0.09, 0.14 + randf() * 0.04, sin(angle) * 0.09)
		if absf(root.x) < 0.045 and root.z < 0.0:
			root.x = 0.05 * signf(root.x)
		var mid := root * Vector3(1.35, 0.3, 1.35)
		_part(head, root, mid, 0.003)
		_part(head, mid, mid + Vector3(randf_range(-0.04, 0.04), -randf_range(0.15, 0.5), randf_range(-0.03, 0.03)), 0.002)

func _process(delta: float) -> void:
	clock -= delta
	if clock <= 0.0: # sudden twitches
		clock = randf_range(0.05, 1.4)
		head.rotation = Vector3(randf_range(-0.15, 0.15), randf_range(-0.2, 0.2), randf_range(0.25, 0.7))
