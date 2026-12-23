extends "res://build.gd"
# The bedroom.

var lamp: OmniLight3D
var ceiling: OmniLight3D
var shade: MeshInstance3D
var bed: Node3D
var chair: Node3D
var door: Node3D
var robe_door: Node3D
var drawer: Node3D
var photo: MeshInstance3D
var art: MeshInstance3D
var blocks: Array = []
var scraps: Array = []
var key: Node3D
var tick: AudioStreamPlayer3D

var wood := mat("wood", Color(0.75, 0.68, 0.62), 1.3, 0.5)
var dark := mat("wood", Color(0.42, 0.34, 0.3), 1.3, 0.45)
var brass := mat("", Color(0.6, 0.45, 0.18), 1, 0.25)

func _ready() -> void:
	brass.metallic = 0.8
	var paper := mat("paper", Color.WHITE, 0.9)
	body(node(self, Vector3(0, -0.11, 0)), Vector3(6, 0.2, 6))
	box(self, Vector3(0, -0.09, 0), Vector3(6, 0.2, 6), mat("floor", Color.WHITE, 0.55, 0.45), 0.001)
	box(self, Vector3(0, 2.9, 0), Vector3(6, 0.2, 6), mat("plaster", Color(0.55, 0.53, 0.5)), 0.001)
	for side in 4:
		var wall := node(self)
		wall.rotation.y = side * PI / 2
		body(wall, Vector3(6.4, 2.8, 0.2), "", 1, Vector3(0, 1.4, -3.1))
		var parts := [[0.0, 1.4, 6.4, 2.8]]
		if side == 0: # leave a hole for the window
			parts = [[-1.225, 1.4, 3.95, 2.8], [2.625, 1.4, 1.15, 2.8], [1.4, 0.525, 1.3, 1.05], [1.4, 2.475, 1.3, 0.65]]
		for r in parts:
			box(wall, Vector3(r[0], r[1], -3.1), Vector3(r[2], r[3], 0.2), paper, 0.001)
		box(wall, Vector3(0, 0.09, -2.98), Vector3(6, 0.18, 0.04), dark)
		box(wall, Vector3(0, 0.19, -2.985), Vector3(6, 0.03, 0.03), dark)
		box(wall, Vector3(0, 2.76, -2.97), Vector3(6, 0.08, 0.07), mat("plaster"), 0.03)
	_window()
	_bed()
	_furniture()
	_details()

func _window() -> void:
	var white := mat("wood", Color(1.6, 1.6, 1.5), 1.5)
	body(node(self, Vector3(1.4, 1.6, -3.0)), Vector3(1.3, 1.1, 0.1), "window")
	for x in [-0.66, 0.0, 0.66]:
		box(self, Vector3(1.4 + x, 1.6, -3.0), Vector3(0.05, 1.14, 0.06), white)
	for y in [-0.55, 0.12, 0.55]:
		box(self, Vector3(1.4, 1.6 + y, -3.0), Vector3(1.36, 0.045, 0.06), white)
	box(self, Vector3(1.4, 1.03, -2.9), Vector3(1.55, 0.05, 0.24), white)
	rod(self, Vector3(1.4, 2.32, -2.88), 0.018, 2.1, brass).rotation.z = PI / 2
	for side in [-1.0, 1.0]:
		for f in 7:
			var x: float = 1.4 + side * (0.72 + f * 0.04)
			rod(self, Vector3(x, 1.5, -2.89 + (f % 2) * 0.035), 0.045, 1.62, mat("fabric", Color(0.3, 0.05, 0.05), 3), 0.025)
	light(self, Vector3(1.4, 1.8, -2.7), Color(0.4, 0.5, 0.85), 0.35, 4.0)

func _bed() -> void:
	bed = node(self, Vector3(-2.2, 0, -1.7))
	body(bed, Vector3(1.3, 0.7, 2.1), "bed", 1, Vector3(0, 0.35, 0))
	var sheet := mat("fabric", Color(0.8, 0.78, 0.72), 2.5)
	var cover := mat("fabric", Color(0.14, 0.2, 0.34), 2.5)
	for x in [-0.66, 0.66]:
		box(bed, Vector3(x, 0.3, 0), Vector3(0.07, 0.18, 2.1), wood)
		for z in [-1.06, 1.06]:
			var tall := 1.15 if z < 0 else 0.75
			rod(bed, Vector3(x, tall / 2, z), 0.04, tall, wood)
			var knob := SphereMesh.new()
			knob.radius = 0.055
			knob.height = 0.11
			put(bed, knob, Vector3(x, tall + 0.04, z), wood)
	for z in [-1.06, 1.06]:
		var h := 1.05 if z < 0 else 0.66
		box(bed, Vector3(0, h, z), Vector3(1.3, 0.09, 0.05), wood)
		for i in 9:
			rod(bed, Vector3(-0.52 + i * 0.13, (h + 0.3) / 2, z), 0.018, h - 0.3, wood)
	box(bed, Vector3(0, 0.45, 0), Vector3(1.24, 0.24, 2.04), sheet, 0.1)
	box(bed, Vector3(0, 0.56, 0.3), Vector3(1.36, 0.14, 1.45), cover, 0.07)
	box(bed, Vector3(0, 0.63, -0.39), Vector3(1.37, 0.06, 0.24), sheet, 0.03)
	box(bed, Vector3(0.02, 0.66, -0.74), Vector3(0.78, 0.17, 0.4), sheet, 0.09).rotation.y = 0.09
	for i in 9:
		var fold := box(bed, Vector3(randf_range(-0.4, 0.4), 0.62, randf_range(-0.1, 0.9)), Vector3(0.55, 0.05, 0.1), cover, 0.025)
		fold.rotation.y = randf_range(-0.9, 0.9)

func _panel(p: Node3D, pos: Vector3, w: float, h: float) -> void:
	box(p, pos, Vector3(0.035, h, w), dark)
	box(p, pos + Vector3(-0.022, 0, 0), Vector3(0.012, h - 0.14, w - 0.14), wood, 0.005)

func _furniture() -> void:
	var robe := node(self, Vector3(2.68, 0, 1.6))
	body(robe, Vector3(0.6, 2.1, 1.3), "wardrobe", 1, Vector3(0, 1.05, 0))
	box(robe, Vector3(0, 1.08, 0), Vector3(0.56, 2.04, 1.3), dark)
	box(robe, Vector3(-0.02, 2.14, 0), Vector3(0.66, 0.1, 1.42), wood, 0.03)
	_panel(robe, Vector3(-0.3, 1.08, 0.31), 0.6, 1.9)
	rod(robe, Vector3(-0.34, 1.1, 0.06), 0.02, 0.1, brass)
	robe_door = node(robe, Vector3(-0.3, 1.08, -0.62))
	_panel(robe_door, Vector3(0, 0, 0.31), 0.6, 1.9)
	rod(robe_door, Vector3(-0.04, 0, 0.55), 0.02, 0.1, brass)
	# Desk with a drawer and the lamp
	var desk := node(self, Vector3(-2.62, 0, 1.4))
	body(desk, Vector3(0.7, 0.8, 1.4), "", 1, Vector3(0, 0.4, 0))
	box(desk, Vector3(0, 0.77, 0), Vector3(0.74, 0.05, 1.46), wood)
	for x in [-0.3, 0.3]:
		for z in [-0.65, 0.65]:
			rod(desk, Vector3(x, 0.37, z), 0.022, 0.75, dark, 0.035)
	drawer = node(desk, Vector3(0.02, 0.66, -0.3))
	box(drawer, Vector3.ZERO, Vector3(0.62, 0.15, 0.55), dark)
	rod(drawer, Vector3(0.34, 0, 0), 0.022, 0.05, brass).rotation.z = PI / 2
	body(drawer, Vector3(0.1, 0.18, 0.55), "drawer", 2, Vector3(0.36, 0, 0))
	rod(desk, Vector3(-0.1, 0.81, -0.45), 0.09, 0.025, brass)
	rod(desk, Vector3(-0.1, 0.96, -0.45), 0.012, 0.3, brass)
	shade = rod(desk, Vector3(-0.1, 1.14, -0.45), 0.16, 0.18, mat("fabric", Color(0.8, 0.6, 0.35), 3), 0.09)
	lamp = light(desk, Vector3(-0.05, 1.08, -0.45), Color(1.0, 0.68, 0.36), 0.0, 5.5, true)
	body(desk, Vector3(0.36, 0.45, 0.36), "lamp", 2, Vector3(-0.1, 1.05, -0.45))
	chair = node(self, Vector3(-1.9, 0, 1.4))
	chair.rotation.y = PI / 2
	body(chair, Vector3(0.45, 0.9, 0.45), "", 1, Vector3(0, 0.45, 0))
	box(chair, Vector3(0, 0.46, 0), Vector3(0.46, 0.05, 0.44), wood, 0.02)
	for x in [-0.19, 0.19]:
		rod(chair, Vector3(x, 0.22, -0.18), 0.018, 0.45, dark, 0.026)
		rod(chair, Vector3(x, 0.5, 0.2), 0.024, 1.0, dark)
	box(chair, Vector3(0, 0.93, 0.2), Vector3(0.44, 0.12, 0.035), wood)
	for x in [-0.08, 0.0, 0.08]:
		rod(chair, Vector3(x, 0.68, 0.2), 0.012, 0.4, wood)

func _thing(id: String, pos: Vector3, size: Vector3) -> Node3D:
	var n := node(self, pos)
	body(n, size, id, 2)
	return n

func _details() -> void:
	var clock := _thing("clock", Vector3(-2.55, 0.93, 1.75), Vector3(0.22, 0.28, 0.28))
	rod(clock, Vector3.ZERO, 0.11, 0.08, mat("", Color(0.4, 0.05, 0.04), 1, 0.3)).rotation.z = PI / 2
	rod(clock, Vector3(0.045, 0, 0), 0.09, 0.01, mat("plaster", Color(1.3, 1.25, 1.1))).rotation.z = PI / 2
	box(clock, Vector3(0.055, 0.02, 0.025), Vector3(0.004, 0.06, 0.008), mat("", Color.BLACK)).rotation.x = 0.9
	box(clock, Vector3(0.055, -0.01, 0.0), Vector3(0.004, 0.075, 0.006), mat("", Color.BLACK)).rotation.x = -0.6
	tick = AudioStreamPlayer3D.new()
	tick.stream = preload("res://sound.gd").make("tick")
	clock.add_child(tick)
	tick.play()
	var musicbox := _thing("music", Vector3(-2.45, 0.86, 1.4), Vector3(0.24, 0.16, 0.24))
	box(musicbox, Vector3.ZERO, Vector3(0.18, 0.1, 0.22), dark, 0.02)
	box(musicbox, Vector3(0, 0.06, 0), Vector3(0.19, 0.025, 0.23), brass)
	var radio := _thing("radio", Vector3(2.6, 0.62, -0.4), Vector3(0.35, 0.3, 0.5))
	body(box(self, Vector3(2.68, 0.23, -0.4), Vector3(0.55, 0.46, 0.7), dark, 0.02), Vector3(0.55, 0.46, 0.7))
	box(radio, Vector3.ZERO, Vector3(0.2, 0.26, 0.44), wood, 0.07)
	box(radio, Vector3(-0.105, -0.01, -0.07), Vector3(0.01, 0.16, 0.22), mat("fabric", Color(0.3, 0.25, 0.18), 8))
	for y in [-0.05, 0.05]:
		rod(radio, Vector3(-0.11, y, 0.13), 0.022, 0.03, brass).rotation.z = PI / 2
	var mirror := _thing("mirror", Vector3(2.96, 1.45, -1.6), Vector3(0.1, 1.2, 0.7))
	box(mirror, Vector3.ZERO, Vector3(0.05, 1.2, 0.68), dark, 0.02)
	var glass := mat("", Color(0.25, 0.3, 0.34), 1, 0.02)
	glass.metallic = 1.0
	box(mirror, Vector3(-0.03, 0, 0), Vector3(0.01, 1.08, 0.56), glass)
	var frame := _thing("photo", Vector3(-2.97, 1.6, 0.1), Vector3(0.1, 0.55, 0.7))
	box(frame, Vector3.ZERO, Vector3(0.04, 0.55, 0.7), dark)
	photo = picture(frame, Vector3(0.025, 0, 0), Vector2(0.62, 0.47), "photo0")
	photo.rotation.y = PI / 2
	var paper := _thing("drawing", Vector3(-2.99, 1.5, 1.6), Vector3(0.1, 0.45, 0.55))
	art = picture(paper, Vector3(0.005, 0, 0), Vector2(0.52, 0.39), "drawing0")
	art.rotation = Vector3(0, PI / 2, 0.03)
	for spot in [Vector3(-1.45, 0.03, -0.9), Vector3(2.2, 0.03, -2.6), Vector3(0.9, 0.03, 2.5)]:
		var s := _thing("scraps", spot, Vector3(0.3, 0.15, 0.3))
		box(s, Vector3.ZERO, Vector3(0.14, 0.004, 0.1), mat("plaster", Color(1.4, 1.35, 1.15))).rotation.y = randf() * TAU
		scraps.append(s)
	key = _thing("key", Vector3(1.85, 0.05, 0.35), Vector3(0.22, 0.14, 0.22))
	rod(key, Vector3.ZERO, 0.008, 0.09, brass).rotation.x = PI / 2
	var ring := TorusMesh.new()
	ring.inner_radius = 0.012
	ring.outer_radius = 0.026
	put(key, ring, Vector3(0, 0, 0.06), brass)
	for i in 8:
		var toy := box(self, Vector3(randf_range(0.9, 1.7), 0.07, randf_range(0.3, 1.2)), Vector3.ONE * 0.12, mat("wood", Color.from_hsv(randf(), 0.6, 1.2), 3))
		toy.rotation.y = randf() * TAU
		blocks.append(toy)
	for s in [[2.6, 2.0, Color(0.3, 0.07, 0.07)], [2.3, 1.7, Color(0.5, 0.4, 0.25)], [1.5, 1.0, Color(0.25, 0.1, 0.1)]]:
		box(self, Vector3(0, 0.012 + 0.002 * (3.0 - s[0]), 0), Vector3(s[0], 0.012, s[1]), mat("fabric", s[2], 3), 0.005)
	for i in 14: # books on a shelf
		var h := randf_range(0.2, 0.3)
		box(self, Vector3(-1.1 + i * 0.052, 1.75 + h / 2, 2.89), Vector3(0.045, h, 0.17), mat("fabric", Color.from_hsv(randf(), 0.5, 0.35), 4))
	box(self, Vector3(-0.8, 1.73, 2.9), Vector3(0.9, 0.035, 0.2), wood)
	door = node(self, Vector3(0.1, 0, 2.95))
	box(door, Vector3(0.5, 1.05, 0), Vector3(1.0, 2.1, 0.06), wood)
	for y in [0.55, 1.5]:
		for x in [0.28, 0.72]:
			box(door, Vector3(x, y, -0.035), Vector3(0.32, 0.72, 0.02), dark)
	rod(door, Vector3(0.88, 1.02, -0.07), 0.03, 0.08, brass).rotation.x = PI / 2
	body(node(self, Vector3(0.6, 1.05, 2.88)), Vector3(1.0, 2.1, 0.1), "door")
	box(self, Vector3(0.6, 1.05, 2.995), Vector3(1.0, 2.1, 0.01), glow(Color.BLACK))
	for x in [0.05, 1.15]:
		box(self, Vector3(x, 1.08, 2.95), Vector3(0.1, 2.18, 0.06), dark)
	box(self, Vector3(0.6, 2.18, 2.95), Vector3(1.2, 0.1, 0.06), dark)
	rod(self, Vector3(0, 2.65, 0), 0.006, 0.3, mat("", Color.BLACK))
	rod(self, Vector3(0, 2.46, 0), 0.19, 0.14, mat("fabric", Color(0.5, 0.38, 0.25), 3), 0.07).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ceiling = light(self, Vector3(0, 2.32, 0), Color(0.9, 0.75, 0.55), 0.45, 5.5, true)
