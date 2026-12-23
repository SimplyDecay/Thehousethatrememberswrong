extends Node3D
# Shared helpers for building the scene in code.

var mats := {}

func mat(tex: String, tint := Color.WHITE, scale := 1.0, rough := 0.85) -> StandardMaterial3D:
	var key := [tex, tint, scale, rough]
	if not mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = tint
		m.roughness = rough
		if tex != "":
			m.albedo_texture = load("res://tex/%s.png" % tex)
			m.normal_enabled = true
			m.normal_texture = load("res://tex/%s_n.png" % tex)
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE * scale
		mats[key] = m
	return mats[key]

func glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	return m

func put(p: Node3D, mesh: Mesh, pos: Vector3, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = pos
	p.add_child(n)
	return n

# A box with rounded edges, so nothing looks like a toy brick
func box(p: Node3D, pos: Vector3, size: Vector3, m: Material, r := 0.012) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	b.subdivide_width = 10
	b.subdivide_height = 6
	b.subdivide_depth = 10
	var data := b.get_mesh_arrays()
	var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var nor: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var rad := minf(r, minf(size.x, minf(size.y, size.z)) * 0.45)
	var inner := size / 2.0 - Vector3.ONE * rad
	for i in v.size():
		var q := v[i].clamp(-inner, inner)
		nor[i] = (v[i] - q).normalized()
		v[i] = q + nor[i] * rad
	data[Mesh.ARRAY_VERTEX] = v
	data[Mesh.ARRAY_NORMAL] = nor
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	return put(p, mesh, pos, m)

func rod(p: Node3D, pos: Vector3, r: float, h: float, m: Material, top := -1.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if top < 0.0 else top
	c.height = h
	return put(p, c, pos, m)

func picture(p: Node3D, pos: Vector3, size: Vector2, file: String) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://tex/%s.png" % file)
	return put(p, q, pos, m)

func node(p: Node3D, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	p.add_child(n)
	return n

# layer 1 blocks the player, layer 2 can only be looked at
func body(p: Node3D, size: Vector3, id := "", layer := 1, offset := Vector3.ZERO) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.position = offset
	b.collision_layer = layer
	b.set_meta("id", id)
	var col := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	col.shape = s
	b.add_child(col)
	p.add_child(b)
	return b

func light(p: Node3D, pos: Vector3, c: Color, energy: float, reach: float, shadows := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = c
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = shadows
	p.add_child(l)
	return l
