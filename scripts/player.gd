class_name Player
extends CharacterBody3D
## Dicker Mann: braune zerzauste Haare, 5-Tage-Bart, schwarzes T-Shirt,
## graue Jogginghose, barfuß. Alles aus einfachen Low-Poly-Formen.

const SPEED := 3.5
const GRAVITY := 20.0
const LOOK_SENS := 0.005
const PITCH_MIN := deg_to_rad(-60.0)
const PITCH_MAX := deg_to_rad(20.0)
const ARM_OUTDOOR := 4.0
const ARM_INDOOR := 2.2

const C_SKIN := Color("e0ac8a")
const C_HAIR := Color("4a2e1a")
const C_BEARD := Color("3b2f2a")
const C_SHIRT := Color("151515")
const C_PANTS := Color("8a8d91")

var touch: TouchControls
var indoor := false
var visual: Node3D
var pivot: Node3D
var arm: SpringArm3D
var camera: Camera3D
var _walk_phase := 0.0
var _leg_l: Node3D
var _leg_r: Node3D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.8
	cs.shape = cap
	cs.position.y = 0.9
	add_child(cs)
	_build_visual()
	_build_camera()


func set_indoor(value: bool) -> void:
	indoor = value


func _build_camera() -> void:
	pivot = Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position.y = 1.5
	pivot.rotation.x = deg_to_rad(-20.0)
	add_child(pivot)
	arm = SpringArm3D.new()
	arm.name = "Arm"
	arm.spring_length = ARM_OUTDOOR
	arm.collision_mask = 1
	arm.margin = 0.2
	var s := SphereShape3D.new()
	s.radius = 0.25
	arm.shape = s
	pivot.add_child(arm)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 70.0
	camera.near = 0.1
	camera.far = 80.0
	arm.add_child(camera)
	camera.current = true


func _build_visual() -> void:
	visual = Node3D.new()
	visual.name = "Visual"
	visual.scale = Vector3.ONE * 0.88
	visual.rotation.y = PI  # blickt zu Spielbeginn nach -Z (in Laufrichtung)
	add_child(visual)
	# Schwarzes T-Shirt: breiter Oberkörper, Bauch, kurze Ärmel
	var shirt := Node3D.new()
	shirt.name = "Shirt"
	visual.add_child(shirt)
	Builder.sphere(shirt, "Torso", 0.5, Vector3(0, 1.15, 0), C_SHIRT, Vector3(1.05, 0.95, 0.9))
	Builder.sphere(shirt, "Belly", 0.42, Vector3(0, 0.98, 0.28), C_SHIRT)
	Builder.capsule(shirt, "SleeveL", 0.15, 0.4, Vector3(-0.51, 1.35, 0), C_SHIRT)
	Builder.capsule(shirt, "SleeveR", 0.15, 0.4, Vector3(0.51, 1.35, 0), C_SHIRT)
	# Nackte Unterarme, Kopf
	var skin := Node3D.new()
	skin.name = "Skin"
	visual.add_child(skin)
	Builder.capsule(skin, "ForearmL", 0.12, 0.5, Vector3(-0.54, 1.0, 0.02), C_SKIN)
	Builder.capsule(skin, "ForearmR", 0.12, 0.5, Vector3(0.54, 1.0, 0.02), C_SKIN)
	Builder.sphere(skin, "Head", 0.26, Vector3(0, 1.8, 0), C_SKIN)
	Builder.sphere(skin, "Nose", 0.05, Vector3(0, 1.78, 0.25), C_SKIN)
	for side: int in [-1, 1]:
		Builder.sphere(visual, "Eye%d" % side, 0.029, Vector3(side * 0.095, 1.825, 0.243), C_SHIRT)
		Builder.box(
			visual,
			"Brow%d" % side,
			Vector3(0.1, 0.023, 0.03),
			Vector3(side * 0.095, 1.88, 0.233),
			C_HAIR,
			false
		)
	# Zerzauste braune Haare: Kappe plus Büschel
	var hair := Node3D.new()
	hair.name = "Hair"
	visual.add_child(hair)
	Builder.sphere(hair, "HairCap", 0.28, Vector3(0, 1.93, -0.055), C_HAIR, Vector3(1.0, 0.7, 1.05))
	var tufts := [[-0.18, 0.12, -25.0], [0.15, 0.1, 30.0], [0.0, -0.2, -10.0], [-0.05, 0.2, 15.0]]
	var i := 0
	for t in tufts:
		var m := Builder.sphere(hair, "Tuft%d" % i, 0.09, Vector3(t[0], 2.06, t[1]), C_HAIR)
		m.rotation_degrees.z = t[2]
		m.scale = Vector3(0.8, 1.5, 0.8)
		i += 1
	# 5-Tage-Bart
	Builder.sphere(visual, "Beard", 0.22, Vector3(0, 1.7, 0.08), C_BEARD, Vector3(1.0, 0.75, 0.85))
	# Graue Jogginghose: Hüfte und zwei Beine (Pivot an der Hüfte für das Laufen)
	var pants := Node3D.new()
	pants.name = "Pants"
	visual.add_child(pants)
	Builder.sphere(pants, "Hips", 0.46, Vector3(0, 0.82, 0), C_PANTS, Vector3(1.0, 0.7, 0.9))
	_leg_l = _leg(pants, "LegL", -0.2)
	_leg_r = _leg(pants, "LegR", 0.2)


func _leg(pants: Node3D, node_name: String, x: float) -> Node3D:
	var pv := Node3D.new()
	pv.name = node_name
	pv.position = Vector3(x, 0.85, 0)
	pants.add_child(pv)
	Builder.capsule(pv, "Mesh", 0.22, 0.8, Vector3(0, -0.4, 0), C_PANTS)
	# Barfuß: Fuß in Hautfarbe, ohne Schuh
	var foot_name := "FootL" if x < 0.0 else "FootR"
	var foot := Builder.box(
		pv, foot_name, Vector3(0.27, 0.14, 0.43), Vector3(0, -0.78, 0.08), C_SKIN, false
	)
	foot.name = foot_name
	return pv


func _keyboard_vector() -> Vector2:
	var v := Vector2.ZERO
	v.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	v.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	return v.limit_length(1.0)


func _physics_process(delta: float) -> void:
	var look := Vector2.ZERO
	var mv := _keyboard_vector()
	if touch != null:
		look = touch.consume_look()
		if touch.move_vector != Vector2.ZERO:
			mv = touch.move_vector
	pivot.rotation.y -= look.x * LOOK_SENS
	pivot.rotation.x = clampf(pivot.rotation.x - look.y * LOOK_SENS, PITCH_MIN, PITCH_MAX)
	arm.spring_length = lerpf(
		arm.spring_length, ARM_INDOOR if indoor else ARM_OUTDOOR, minf(1.0, 6.0 * delta)
	)

	var dir := Basis(Vector3.UP, pivot.rotation.y) * Vector3(mv.x, 0.0, mv.y)
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	velocity.y = -2.0 if is_on_floor() else velocity.y - GRAVITY * delta
	move_and_slide()
	if global_position.y < -10.0:
		global_position = WorldBuilder.SPAWN
		velocity = Vector3.ZERO

	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.1:
		var target := atan2(dir.x, dir.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target, minf(1.0, 12.0 * delta))
		_walk_phase += delta * speed * 2.6
	var swing := sin(_walk_phase) * 0.6 * clampf(speed / SPEED, 0.0, 1.0)
	_leg_l.rotation.x = swing
	_leg_r.rotation.x = -swing
	visual.position.y = absf(sin(_walk_phase)) * 0.05 * clampf(speed / SPEED, 0.0, 1.0)
