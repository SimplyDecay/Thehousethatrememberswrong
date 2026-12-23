extends CharacterBody3D

const Sound := preload("res://sound.gd")
const WALK := 2.0
const RUN := 3.4
const CROUCH := 1.0
const MOUSE := 0.002

var camera := Camera3D.new()
var step := AudioStreamPlayer.new()
var shape := CapsuleShape3D.new()
var bob := 0.0
var clock := 0.0
var sway := 0.0
var fear := 0.0 # 0 calm, 1 terrified

func _ready() -> void:
	shape.radius = 0.25
	shape.height = 1.7
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 0.85
	add_child(col)
	camera.position.y = 1.6
	camera.fov = 72
	add_child(camera)
	step.stream = Sound.make("step")
	add_child(step)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * MOUSE, -1.4, 1.4)
		sway = clampf(sway - event.relative.x * 0.0002, -0.04, 0.04)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	clock += delta
	var input := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	).normalized()
	var crouching := Input.is_physical_key_pressed(KEY_CTRL)
	var speed := CROUCH if crouching else (RUN if Input.is_physical_key_pressed(KEY_SHIFT) else WALK)
	var target := transform.basis * Vector3(input.x, 0, input.y) * speed
	# Ease in and out, so the body has weight
	velocity.x = move_toward(velocity.x, target.x, 9.0 * delta)
	velocity.z = move_toward(velocity.z, target.z, 9.0 * delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	var moving := Vector2(velocity.x, velocity.z).length()
	var before := sin(bob * 2.0)
	bob += moving * delta * 3.6
	if moving > 0.3 and before >= 0.0 and sin(bob * 2.0) < 0.0:
		step.pitch_scale = randf_range(0.8, 1.15)
		step.volume_db = -16.0 if crouching else -6.0
		step.play()
	var amount := clampf(moving / WALK, 0.0, 1.5)
	var breathe := sin(clock * (1.6 + fear * 3.0)) * (0.008 + fear * 0.012)
	var height := 1.0 if crouching else 1.6
	camera.position.y = lerpf(camera.position.y, height + sin(bob * 2.0) * 0.035 * amount + breathe, minf(1.0, 12.0 * delta))
	camera.position.x = lerpf(camera.position.x, cos(bob) * 0.03 * amount, minf(1.0, 12.0 * delta))
	sway = lerpf(sway, 0.0, minf(1.0, 6.0 * delta))
	camera.rotation.z = lerpf(camera.rotation.z, -input.x * 0.025 + cos(bob) * 0.006 * amount + sway, minf(1.0, 8.0 * delta))
