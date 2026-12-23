extends "res://build.gd"
# A rainy terraced street. The room's window looks out on to it.

var neighbour: MeshInstance3D
var police: Array = []
var car: Node3D

func _ready() -> void:
	var ground := -3.0
	box(self, Vector3(0, ground - 0.1, -10.5), Vector3(90, 0.2, 7), mat("asphalt", Color.WHITE, 0.5, 0.15))
	for side in [-6.0, -15.0]:
		box(self, Vector3(0, ground, side), Vector3(90, 0.25, 2.2), mat("plaster", Color(0.35, 0.35, 0.36), 0.6, 0.35), 0.05)
	for i in range(-14, 15):
		box(self, Vector3(i * 3.0, ground + 0.01, -10.5), Vector3(1.4, 0.01, 0.12), mat("", Color(0.55, 0.55, 0.45)))
	var tints := [Color(1, 1, 1), Color(0.75, 0.7, 0.68), Color(0.9, 0.75, 0.65), Color(0.6, 0.62, 0.65)]
	for i in range(-7, 8):
		_house(Vector3(i * 5.0, ground, -17.8), 0.0, tints[posmod(i, 4)], i)
		if i != 0:
			_house(Vector3(i * 5.0 + signf(i) * 1.5, ground, -1.75), PI, tints[posmod(i + 2, 4)], i + 40)
	# Your own house front, around the bedroom window
	for r in [[-1.4, 0.5, 4.3, 7.0], [3.5, 0.5, 2.9, 7.0], [1.4, -0.975, 1.3, 4.05], [1.4, 3.075, 1.3, 1.85]]:
		box(self, Vector3(r[0], r[1], -3.3), Vector3(r[2], r[3], 0.12), mat("brick", Color.WHITE, 0.55))
	box(self, Vector3(1.4, 1.0, -3.38), Vector3(1.5, 0.1, 0.2), mat("plaster"))
	box(self, Vector3(0, -2.0, -3.42), Vector3(1.1, 2.1, 0.1), mat("wood", Color(0.35, 0.12, 0.1)))
	var roof := PrismMesh.new()
	roof.size = Vector3(5.0, 1.6, 7.0)
	put(self, roof, Vector3(0.0, 4.8, 0.0), mat("slate"))
	for i in range(-4, 5):
		var at := Vector3(i * 9.0 + 2.5, ground, -7.0)
		rod(self, at + Vector3(0, 2.2, 0), 0.06, 4.4, mat("", Color(0.05, 0.05, 0.05), 1, 0.4))
		box(self, at + Vector3(0, 4.45, -0.3), Vector3(0.25, 0.14, 0.7), mat("", Color(0.08, 0.08, 0.08)))
		box(self, at + Vector3(0, 4.36, -0.45), Vector3(0.18, 0.04, 0.3), glow(Color(1.0, 0.65, 0.3)))
		if absi(i) < 3:
			light(self, at + Vector3(0, 4.1, -0.5), Color(1.0, 0.6, 0.28), 2.5, 9.0)
	for c in [[-13.0, Color(0.1, 0.13, 0.2)], [-5.0, Color(0.25, 0.03, 0.03)], [8.0, Color(0.2, 0.2, 0.21)]]:
		_car(Vector3(c[0], ground, -8.0), c[1])
	car = _car(Vector3(-30, ground, -11.5), Color(0.05, 0.05, 0.06))
	for x in [-9.0, 4.5, 13.0]:
		box(self, Vector3(x, ground + 0.6, -6.2), Vector3(0.55, 1.0, 0.6), mat("", Color(0.04, 0.09, 0.05), 1, 0.4), 0.06)
	_rain()
	for c in [Color(0.1, 0.2, 1.0), Color(1.0, 0.05, 0.05)]:
		var l := light(self, Vector3(-1.0 + police.size() * 3.0, -1.0, -7.0), c, 0.0, 14.0)
		police.append(l)

func _house(at: Vector3, turn: float, tint: Color, n: int) -> void:
	var h := node(self, at)
	h.rotation.y = turn
	var stone := mat("plaster", Color(0.7, 0.68, 0.62))
	var frame := mat("plaster", Color(0.85, 0.85, 0.82))
	box(h, Vector3(0, 3.1, 0), Vector3(4.96, 6.2, 3.0), mat("brick", tint, 0.55))
	var roof := PrismMesh.new()
	roof.size = Vector3(3.6, 1.7, 5.05)
	var top := put(h, roof, Vector3(0, 7.0, 0), mat("slate"))
	top.rotation.y = PI / 2
	box(h, Vector3(1.8, 7.6, 0), Vector3(0.6, 1.3, 0.45), mat("brick", tint * 0.7, 0.55))
	for x in [1.62, 1.98]:
		rod(h, Vector3(x, 8.4, 0), 0.1, 0.35, mat("", Color(0.35, 0.16, 0.1)))
	box(h, Vector3(0, 6.2, 1.55), Vector3(5.0, 0.16, 0.2), mat("", Color(0.05, 0.05, 0.05)))
	rod(h, Vector3(2.35, 3.1, 1.58), 0.05, 6.2, mat("", Color(0.04, 0.04, 0.04)))
	for spot in [Vector3(-1.2, 1.5, 1.5), Vector3(-1.2, 4.3, 1.5), Vector3(1.1, 4.3, 1.5)]:
		box(h, spot, Vector3(1.25, 1.55, 0.06), frame)
		var lit: bool = posmod(n * 7 + int(spot.y * 3 + spot.x), 11) == 0
		var pane := box(h, spot + Vector3(0, 0, 0.03), Vector3(1.1, 1.4, 0.03), glow(Color(0.8, 0.55, 0.28)) if lit else mat("", Color(0.02, 0.025, 0.035), 1, 0.05))
		if n == 0 and spot.y > 4.0 and spot.x > 0.0:
			neighbour = pane
			pane.material_override = glow(Color(0.95, 0.68, 0.34))
		box(h, spot + Vector3(0, 0, 0.06), Vector3(0.05, 1.4, 0.02), frame)
		box(h, spot + Vector3(0, 0.15, 0.06), Vector3(1.1, 0.05, 0.02), frame)
		box(h, spot + Vector3(0, -0.85, 0.08), Vector3(1.4, 0.12, 0.24), stone)
		box(h, spot + Vector3(0, 0.88, 0.04), Vector3(1.4, 0.18, 0.1), stone)
	box(h, Vector3(1.1, 1.1, 1.52), Vector3(1.0, 2.2, 0.08), mat("wood", tint.darkened(0.6)))
	box(h, Vector3(1.1, 2.35, 1.6), Vector3(1.5, 0.12, 0.5), stone)
	box(h, Vector3(1.1, 0.08, 1.75), Vector3(1.3, 0.16, 0.6), stone)
	for i in 16: # front railings
		if i < 9 or i > 13:
			rod(h, Vector3(-2.4 + i * 0.32, 0.55, 2.4), 0.015, 1.0, mat("", Color(0.02, 0.02, 0.02), 1, 0.4))

func _car(at: Vector3, paint: Color) -> Node3D:
	var c := node(self, at)
	var body_mat := mat("", paint, 1, 0.12)
	body_mat.metallic = 0.6
	box(c, Vector3(0, 0.62, 0), Vector3(3.9, 0.6, 1.7), body_mat, 0.25)
	box(c, Vector3(-0.2, 1.12, 0), Vector3(2.0, 0.55, 1.55), body_mat, 0.25)
	box(c, Vector3(-0.2, 1.15, 0), Vector3(1.75, 0.36, 1.57), mat("", Color(0.01, 0.015, 0.02), 1, 0.03), 0.1)
	for x in [-1.3, 1.3]:
		for z in [-0.82, 0.82]:
			rod(c, Vector3(x, 0.34, z), 0.33, 0.22, mat("", Color(0.02, 0.02, 0.02))).rotation.x = PI / 2
			rod(c, Vector3(x, 0.34, z * 1.02), 0.16, 0.23, mat("", Color(0.4, 0.4, 0.42), 1, 0.2)).rotation.x = PI / 2
	for z in [-0.55, 0.55]:
		box(c, Vector3(1.95, 0.7, z), Vector3(0.06, 0.14, 0.3), glow(Color(1, 0.95, 0.8)))
		box(c, Vector3(-1.95, 0.7, z), Vector3(0.06, 0.14, 0.3), glow(Color(0.5, 0.02, 0.02)))
	return c

func _rain() -> void:
	var drop := BoxMesh.new()
	drop.size = Vector3(0.004, 0.22, 0.004)
	drop.material = glow(Color(0.35, 0.4, 0.5))
	var rain := CPUParticles3D.new()
	rain.mesh = drop
	rain.amount = 2500
	rain.preprocess = 2.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(25, 0.1, 5.5)
	rain.position = Vector3(0, 6, -10)
	rain.direction = Vector3.DOWN
	rain.spread = 3.0
	rain.initial_velocity_min = 9.0
	rain.initial_velocity_max = 11.0
	add_child(rain)
