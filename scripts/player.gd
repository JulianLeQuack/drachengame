class_name Player
extends CharacterBody3D
## Dicker Mann: braune zerzauste Haare, 5-Tage-Bart, schwarzes T-Shirt,
## graue Jogginghose, barfuß. Modulares GLB ohne Skelett.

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
var indoor: bool:
	get:
		return is_instance_valid(_current_roof)
var visual: Node3D
var pivot: Node3D
var arm: SpringArm3D
var camera: Camera3D
var _current_roof: Node3D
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
	Graphics.new().setup(self, get_parent().get_node("World"))


func set_indoor(roof: Node3D, value: bool) -> void:
	if value:
		_current_roof = roof
	elif _current_roof == roof:
		_current_roof = null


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
	visual = preload("res://assets/character/Resident.glb").instantiate()
	visual.name = "Visual"
	add_child(visual)
	var pants := visual.get_node("Pants") as Node3D
	_leg_l = _leg(pants, "L")
	_leg_r = _leg(pants, "R")
	visual.rotation.y = PI


func _leg(pants: Node3D, side: String) -> Node3D:
	var hip := Node3D.new()
	hip.name = "Leg" + side
	pants.add_child(hip)
	hip.position.y = 0.87
	for part in ["Pants", "Foot"]:
		var mesh := visual.find_child(part + side, true, false) as Node3D
		mesh.get_parent().remove_child(mesh)
		hip.add_child(mesh)
		mesh.position.y -= hip.position.y
	return hip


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
	var swing := sin(_walk_phase) * 0.34 * clampf(speed / SPEED, 0.0, 1.0)
	_leg_l.rotation.x = swing
	_leg_r.rotation.x = -swing
	visual.position.y = absf(sin(_walk_phase)) * 0.05 * clampf(speed / SPEED, 0.0, 1.0)
