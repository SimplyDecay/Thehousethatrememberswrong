extends Node3D

const Sound := preload("res://sound.gd")
const Player := preload("res://player.gd")
const Figure := preload("res://figure.gd")
const Room := preload("res://room.gd")
const Street := preload("res://street.gd")
const Lines := preload("res://lines.gd")

# The story, in order: task, how many things to find, quiet seconds before it
const STEPS := [["window", 1, 6], ["lamp", 1, 8], ["bed", 1, 10], ["photo", 1, 12], ["scraps", 3, 10], ["music", 1, 12],
	["drawing", 1, 12], ["clock", 1, 14], ["radio", 1, 12], ["key", 1, 14], ["drawer", 1, 8], ["wardrobe", 1, 14],
	["mirror", 1, 14], ["again", 1, 16], ["door", 1, 18]]
const NOTES := {
	"scraps": "\"...I hear it on the stairs at night. It uses my voice. If she answers it, it will know...\"",
	"drawer": "A newspaper cutting: CHILD MISSING FROM LOCKED BEDROOM. It is your address. It is your photo.",
}

var player := Player.new()
var room := Room.new()
var street := Street.new()
var stranger := Figure.new()
var cam := Camera3D.new()
var voice := AudioStreamPlayer.new()
var heart: AudioStreamPlayer
var ui := CanvasLayer.new()
var black := ColorRect.new()
var subtitle := Label.new()
var note := Label.new()
var prompt := Label.new()
var env := Environment.new()
var index := 0
var stage := -1 # -1 while the narrator is busy
var found: Array = []
var pending := Callable()
var pending_spot := Vector3.ZERO
var pending_time := 0.0
var lamp_on := false
var dark := false
var flicker := 0.0
var skip := false
var finished := false
var move: Tween

func _ready() -> void:
	var we := WorldEnvironment.new()
	we.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.008, 0.01, 0.02)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.25, 0.4)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.glow_enabled = true
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.055, 0.08)
	env.fog_density = 0.012
	add_child(we)
	add_child(street)
	add_child(room)
	add_child(stranger)
	stranger.hide()
	player.position = Vector3(-0.8, 0, -0.8)
	add_child(player)
	add_child(cam)
	add_child(voice)
	_build_ui()
	_audio("drone", -20.0)
	_audio("rain", -17.0)
	heart = _audio("heart", -60.0)
	await _intro()
	_next()

func _build_ui() -> void:
	add_child(ui)
	var film := ColorRect.new()
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nvoid fragment() {\n float g = fract(sin(dot(UV + fract(TIME), vec2(12.9898, 78.233))) * 43758.5453);\n float v = smoothstep(0.25, 0.8, distance(UV, vec2(0.5)));\n COLOR = vec4(vec3(g * 0.2), 0.07 + v * 0.85);\n}"
	film.material = ShaderMaterial.new()
	film.material.shader = shader
	black.color = Color.BLACK
	for r in [film, black]:
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(r)
	for l in [subtitle, note, prompt]:
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.add_theme_font_size_override("font_size", 22)
		ui.add_child(l)
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	subtitle.offset_bottom = -36
	note.offset_left = 220
	note.offset_right = -220
	note.add_theme_color_override("font_color", Color(0.9, 0.85, 0.65))

func _audio(kind: String, db: float) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = Sound.make(kind)
	a.volume_db = db
	add_child(a)
	a.play()
	return a

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _fade(alpha: float, seconds: float) -> void:
	create_tween().tween_property(black, "color:a", alpha, seconds)

# Your own recording in voice/mine/ replaces the built-in line
func _say(key: String, pause := 1.0) -> void:
	if skip:
		return
	var path := "res://voice/%s.ogg" % key
	for ext in ["wav", "mp3", "ogg"]:
		var mine := "res://voice/mine/%s.%s" % [key, ext]
		if ResourceLoader.exists(mine):
			path = mine
	subtitle.text = Lines.L[key]
	voice.stream = load(path)
	voice.play()
	var left: float = voice.stream.get_length() + pause
	while left > 0.0 and not skip:
		await get_tree().process_frame
		left -= get_process_delta_time()
	voice.stop()
	subtitle.text = ""

func _shot(from: Vector3, to: Vector3, look: Vector3, seconds: float) -> void:
	cam.position = from
	cam.look_at(look)
	if move:
		move.kill()
	move = create_tween().set_trans(Tween.TRANS_SINE)
	move.tween_property(cam, "position", to, seconds)

func _control(on: bool) -> void:
	player.set_physics_process(on)
	player.set_process_unhandled_input(on)
	prompt.visible = on

func _intro() -> void:
	_control(false)
	cam.make_current()
	await _say("i1")
	# Driving down the street
	_fade(0.0, 3.0)
	create_tween().tween_property(street.car, "position:x", -1.0, 12.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_shot(Vector3(-24, 1.5, -12.5), Vector3(-5, -0.6, -11), Vector3(4, -0.8, -8), 12.0)
	await _say("i2", 7.0)
	# The house, then up to the lit bedroom window
	_shot(Vector3(-4.5, -1.3, -11.5), Vector3(-0.5, -0.6, -8.5), Vector3(0.8, 0.6, -3.3), 9.0)
	await _say("i3", 4.0)
	_shot(Vector3(0.6, 1.0, -7.0), Vector3(1.4, 1.65, -4.0), Vector3(1.4, 1.6, -3.0), 6.0)
	await _wait(5.0)
	_fade(1.0, 1.0)
	await _wait(1.5)
	# Waking up
	cam.position = Vector3(-2.2, 0.85, -2.3)
	cam.rotation = Vector3(1.4, PI, 0.2)
	_fade(0.0, 4.0)
	await _say("i4", 1.5)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(cam, "position", Vector3(-2.2, 1.25, -1.9), 3.0)
	t.parallel().tween_property(cam, "rotation", Vector3(-0.2, PI, 0.0), 3.0)
	t.tween_property(cam, "rotation:y", PI + 0.8, 2.2)
	t.tween_property(cam, "rotation:y", PI - 0.6, 3.0)
	t.tween_property(cam, "position", Vector3(-0.8, 1.6, -0.8), 3.0)
	t.parallel().tween_property(cam, "rotation", Vector3(0, PI, 0), 3.0)
	while t.is_running() and not skip:
		await get_tree().process_frame
	t.kill()
	move.kill()
	black.color.a = 0.0
	street.car.position.x = -1.0
	player.rotation.y = PI
	player.camera.make_current()
	_control(true)
	skip = false

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and event.physical_keycode == KEY_SPACE and not player.is_physics_processing() and index == 0:
		skip = true

func _next() -> void:
	var step: Array = STEPS[index]
	await _wait(step[2] * 0.5)
	_ambient()
	await _wait(step[2] * 0.5)
	await _say("go_" + step[0])
	found = []
	stage = index

# Small noises and glimpses that fill the quiet
func _ambient() -> void:
	if index < 2:
		return
	if index % 4 == 3:
		_glimpse([Vector3(2.5, 0, -2.4), Vector3(-2.5, 0, 2.5), Vector3(2.4, 0, 0.6)][index % 3])
	else:
		_audio(["scratch", "knock", "thud"][index % 3], -18.0)

# It stands in the dark for a moment. The lamp dies while it is there.
func _glimpse(at: Vector3) -> void:
	stranger.position = at
	stranger.look_at(Vector3(player.position.x, 0, player.position.z))
	stranger.show()
	dark = true
	var left := 3.0
	var seen := 0.0
	while left > 0.0 and seen < 0.35:
		await get_tree().process_frame
		left -= get_process_delta_time()
		if _sees(at + Vector3.UP * 1.7, 0.85):
			seen += get_process_delta_time()
	stranger.hide()
	await _wait(0.8)
	dark = false

func _use(id: String, item: Node3D) -> void:
	var need: int = STEPS[index][1]
	found.append(item)
	if id == "scraps":
		item.hide()
		item.get_child(0).collision_layer = 0
		_audio("scratch", -14.0)
	if found.size() < need:
		note.text = "%d of %d" % [found.size(), need]
		await _wait(1.5)
		note.text = ""
		return
	stage = -1
	player.fear = index / 18.0
	if NOTES.has(id):
		if id == "drawer":
			create_tween().tween_property(room.drawer, "position:x", 0.35, 1.2)
		note.text = NOTES[id]
		await _wait(8.0)
		note.text = ""
	await _wait(1.0)
	match id:
		"lamp":
			lamp_on = true
		"window":
			_later(street.neighbour.global_position, func(): street.neighbour.material_override = room.mat("", Color(0.02, 0.02, 0.03)))
		"bed":
			_later(room.bed.position, func():
				room.bed.rotation.y = -PI / 2
				room.bed.position = Vector3(-0.9, 0, 2.25)
				if player.position.z > 1.1 and player.position.x < 0.6: player.position = Vector3(-0.3, 0, 0.2))
		"photo":
			_later(Vector3(-3, 1.6, 0.1), func(): room.photo.material_override.albedo_texture = load("res://tex/photo1.png"))
		"music":
			_audio("music", -8.0)
			await _wait(6.0)
		"drawing":
			_later(Vector3(-3, 1.5, 1.6), func():
				room.art.material_override.albedo_texture = load("res://tex/drawing1.png")
				for i in room.blocks.size():
					room.blocks[i].position = Vector3(-0.5 + i * 0.16, 0.07, 2.2))
		"clock":
			room.tick.stop()
			_later(room.chair.position, func(): room.chair.position = Vector3(-0.2, 0, -0.3); room.chair.rotation.y = 0.0)
		"radio":
			var noise := _audio("static", -10.0)
			await _wait(5.0)
			noise.queue_free()
		"key":
			item.hide()
		"wardrobe":
			create_tween().tween_property(room.robe_door, "rotation:y", -1.1, 2.5)
			await _wait(2.0)
			await _glimpse(Vector3(2.3, 0, 1.2))
		"mirror":
			var back := player.global_basis.z
			_glimpse((player.position + Vector3(back.x, 0, back.z).normalized() * 1.4).clamp(Vector3(-2.7, 0, -2.7), Vector3(2.7, 0, 2.7)))
		"again":
			stranger.position = Vector3(0.5, -3.0, -8.0)
			stranger.rotation.y = PI
			stranger.show()
			dark = true
			await _wait(5.0)
		"door":
			await _finale()
			return
	await _say(id)
	if id == "again":
		stranger.hide()
		dark = false
	while pending.is_valid():
		await get_tree().process_frame
	index += 1
	_next()

# Changes happen when you are not looking
func _later(spot: Vector3, action: Callable) -> void:
	pending_spot = spot
	pending = action
	pending_time = 0.0

func _sees(point: Vector3, limit: float) -> bool:
	var view := get_viewport().get_camera_3d()
	return (point - view.global_position).normalized().dot(-view.global_basis.z) > limit

func _finale() -> void:
	_audio("knock", -2.0)
	await _say("knock", 3.0)
	_audio("knock", 3.0)
	await _say("plead", 2.0)
	dark = true
	await _wait(4.0)
	create_tween().tween_property(room.door, "rotation:y", -1.7, 4.0)
	await _wait(6.0)
	await _glimpse(Vector3(0.6, 0, 2.6))
	dark = true
	await _wait(5.0)
	_audio("scratch", -6.0)
	await _say("behind")
	var back := player.global_basis.z
	stranger.position = player.position + Vector3(back.x, 0, back.z).normalized() * 0.9
	stranger.look_at(Vector3(player.position.x, 0, player.position.z))
	stranger.show()
	var waited := 0.0
	while not _sees(stranger.position + Vector3.UP * 1.9, 0.7) and waited < 12.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	_control(false)
	# The only time you see it properly
	var look := player.camera.global_position
	var away := Vector3(look.x - stranger.position.x, 0, look.z - stranger.position.z).normalized()
	stranger.position = Vector3(look.x, look.y - 2.08, look.z) - away * 0.85
	stranger.look_at(Vector3(look.x, stranger.position.y, look.z))
	player.camera.look_at(stranger.head.global_position)
	var flash := room.light(self, look, Color(0.8, 0.85, 1.0), 1.2, 4.0)
	_audio("sting", 4.0)
	await _wait(1.3)
	create_tween().tween_property(stranger, "position", stranger.position + away * 0.55, 0.15)
	await _wait(0.2)
	black.color = Color(0.25, 0.0, 0.0, 1.0)
	_audio("thud", 4.0)
	flash.queue_free()
	stranger.hide()
	create_tween().tween_property(black, "color", Color.BLACK, 1.5)
	await _wait(4.0)
	await _crime_scene()

func _crime_scene() -> void:
	heart.stop()
	room.tick.stop()
	dark = false
	lamp_on = false
	env.ambient_light_color = Color(0.5, 0.55, 0.65)
	env.ambient_light_energy = 0.55
	room.ceiling.light_energy = 1.0
	# A covered shape, evidence markers and police tape
	var sheet := room.mat("fabric", Color(0.85, 0.87, 0.9), 2)
	room.box(self, Vector3(0.1, 0.16, 0.4), Vector3(0.55, 0.26, 1.35), sheet, 0.13)
	room.box(self, Vector3(0.1, 0.19, -0.33), Vector3(0.28, 0.27, 0.3), sheet, 0.13)
	for i in 5:
		var at := Vector3(randf_range(-1.2, 1.4), 0.07, randf_range(-0.8, 1.6))
		room.box(self, at, Vector3(0.13, 0.13, 0.02), room.mat("", Color(1.0, 0.8, 0.05)))
		var number := Label3D.new()
		number.text = str(i + 1)
		number.font_size = 40
		number.pixel_size = 0.002
		number.modulate = Color.BLACK
		number.position = at + Vector3(0, 0, -0.015)
		number.rotation.y = PI
		add_child(number)
	for i in 2:
		var tape := room.box(self, Vector3(0.6, 0.95 + i * 0.35, 2.75), Vector3(1.5, 0.07, 0.005), room.mat("", Color(0.9, 0.75, 0.0)))
		tape.rotation.z = 0.25 - i * 0.5
	var siren := _audio("siren", -24.0)
	_audio("static", -30.0)
	cam.make_current()
	_fade(0.0, 3.0)
	_shot(Vector3(2.3, 2.4, -2.3), Vector3(1.2, 1.7, -1.4), Vector3(0, 0.1, 0.6), 9.0)
	await _say("police1", 3.0)
	_shot(Vector3(-0.8, 0.5, -0.9), Vector3(-0.3, 0.6, 0.4), Vector3(0.6, 0.7, 2.9), 8.0)
	await _say("police2", 3.0)
	_shot(Vector3(1.4, 1.7, -4.2), Vector3(2.5, 0.5, -9.5), Vector3(1.4, 1.5, -3.0), 9.0)
	stranger.position = Vector3(0.9, 0, -2.6)
	stranger.rotation.y = 0.0
	stranger.show()
	await _say("police3", 4.0)
	_fade(1.0, 2.0)
	await _wait(3.0)
	siren.stop()
	await _say("end")
	subtitle.text = "THE END"
	finished = true

func _process(delta: float) -> void:
	heart.volume_db = lerpf(-45.0, 0.0, player.fear)
	heart.pitch_scale = 1.0 + player.fear * 0.5
	flicker -= delta
	if flicker <= 0.0:
		flicker = randf_range(0.04, 0.12) if randf() < player.fear * 0.3 else randf_range(0.6, 3.5)
	var blink := 0.3 if flicker < 0.2 else 1.0
	room.lamp.light_energy = 1.3 * blink if lamp_on and not dark else 0.0
	if not black.color.a > 0.99 and not finished:
		room.ceiling.light_energy = 0.0 if dark else (1.0 if not player.is_physics_processing() else 0.3 * blink)
	for i in street.police.size():
		var on := index >= STEPS.size() - 1 and not heart.playing
		street.police[i].light_energy = (4.0 if int(Time.get_ticks_msec() / 350.0) % 2 == i else 0.0) if on else 0.0
	if pending.is_valid():
		pending_time += delta
		var seen := _sees(pending_spot, 0.5)
		if not seen or pending_time > 10.0:
			dark = seen
			pending.call()
			pending = Callable()
			if seen:
				await _wait(0.5)
				dark = false
	prompt.text = "·"
	if stage < 0:
		return
	var from := player.camera.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from - player.camera.global_basis.z * 2.6, 3)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var want: String = STEPS[stage][0]
	if want == "again":
		want = "window"
	if hit and hit.collider.get_meta("id", "") == want:
		var item: Node3D = hit.collider.get_parent()
		if item in found:
			return
		prompt.text = "[E]"
		if Input.is_physical_key_pressed(KEY_E):
			_use(STEPS[stage][0], item)
