class_name WorldBuilder
extends RefCounted
## Baut Hof, Zaun, Bäume und drei alte Häuser rein prozedural.

const YARD_HALF := 20.0
const WALL_T := 0.25
const WALL_H := 3.0
const DOOR_W := 1.6
const DOOR_H := 2.3
const SPAWN := Vector3(0, 0.1, 8)

const C_GROUND := Color("5d7f3a")
const C_PATH := Color("8a7556")
const C_FENCE := Color("6b5a45")
const C_WALL_A := Color("a89b86")
const C_WALL_B := Color("8f7f6a")
const C_WALL_C := Color("9a8b78")
const C_ROOF := Color("7a3b2e")
const C_FLOOR := Color("8a6a45")
const C_WOOD := Color("5a4330")
const C_STONE := Color("77777a")
const C_LEAF := Color("3e6b2c")

# Name, Mittelpunkt, Breite, Tiefe, Wandfarbe, mit Tür
const HOUSES := [
	["HouseA", Vector3(-9, 0, -6), 8.0, 6.0, C_WALL_A, true],
	["HouseB", Vector3(9, 0, -5), 7.0, 7.0, C_WALL_B, true],
	["HouseC", Vector3(0, 0, -14), 6.0, 5.0, C_WALL_C, false],
]


static func build() -> Node3D:
	var world := Node3D.new()
	world.name = "World"
	_environment(world)
	_ground_and_fence(world)
	for h in HOUSES:
		_house(world, h[0], h[1], h[2], h[3], h[4], h[5])
	_props(world)
	return world


static func _environment(world: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8fb8d8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9aa4b0")
	env.ambient_light_energy = 0.8
	var we := WorldEnvironment.new()
	we.name = "Environment"
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = false
	sun.light_energy = 0.9
	world.add_child(sun)


static func _ground_and_fence(world: Node3D) -> void:
	var size := YARD_HALF * 2.0
	Builder.box(world, "Ground", Vector3(size + 4, 1, size + 4), Vector3(0, -0.5, 0), C_GROUND)
	Builder.box(world, "Path", Vector3(2.4, 0.04, 16), Vector3(0, 0.02, 4), C_PATH, false)
	var t := 0.3
	var h := 1.4
	Builder.box(world, "FenceN", Vector3(size, h, t), Vector3(0, h / 2, -YARD_HALF), C_FENCE)
	Builder.box(world, "FenceS", Vector3(size, h, t), Vector3(0, h / 2, YARD_HALF), C_FENCE)
	Builder.box(world, "FenceW", Vector3(t, h, size), Vector3(-YARD_HALF, h / 2, 0), C_FENCE)
	Builder.box(world, "FenceE", Vector3(t, h, size), Vector3(YARD_HALF, h / 2, 0), C_FENCE)
	var i := 0
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			var p := Vector3(sx * YARD_HALF, 0.9, sz * YARD_HALF)
			Builder.box(world, "Post%d" % i, Vector3(0.5, 1.8, 0.5), p, C_WOOD, false)
			i += 1


static func _house(
	world: Node3D,
	node_name: String,
	center: Vector3,
	w: float,
	d: float,
	wall_color: Color,
	has_door: bool
) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = center
	world.add_child(root)
	var h := WALL_H
	var t := WALL_T
	Builder.box(root, "WallBack", Vector3(w, h, t), Vector3(0, h / 2, -d / 2), wall_color)
	Builder.box(root, "WallLeft", Vector3(t, h, d), Vector3(-w / 2, h / 2, 0), wall_color)
	Builder.box(root, "WallRight", Vector3(t, h, d), Vector3(w / 2, h / 2, 0), wall_color)
	if has_door:
		var seg := (w - DOOR_W) / 2.0
		var off := DOOR_W / 2.0 + seg / 2.0
		Builder.box(root, "WallFrontL", Vector3(seg, h, t), Vector3(-off, h / 2, d / 2), wall_color)
		Builder.box(root, "WallFrontR", Vector3(seg, h, t), Vector3(off, h / 2, d / 2), wall_color)
		var lintel_h := h - DOOR_H
		Builder.box(
			root,
			"Lintel",
			Vector3(DOOR_W, lintel_h, t),
			Vector3(0, DOOR_H + lintel_h / 2, d / 2),
			wall_color
		)
		Builder.box(root, "Floor", Vector3(w - t, 0.04, d - t), Vector3(0, 0.02, 0), C_FLOOR, false)
		_furniture(root, w, d)
	else:
		Builder.box(root, "WallFront", Vector3(w, h, t), Vector3(0, h / 2, d / 2), wall_color)
	# Satteldach als ein Prisma (nur Optik, keine Kollision).
	var prism := PrismMesh.new()
	prism.size = Vector3(w + 0.6, 1.4, d + 0.6)
	var roof := Builder.mesh_node(root, "Roof", prism, Vector3(0, h + 0.7, 0), C_ROOF)
	Builder.box(
		root, "Chimney", Vector3(0.5, 1.6, 0.5), Vector3(w / 4, h + 1.0, -d / 4), C_STONE, false
	)
	if has_door:
		_interior_area(root, roof, w, d)


static func _furniture(root: Node3D, w: float, d: float) -> void:
	Builder.box(root, "Table", Vector3(1.4, 0.8, 0.8), Vector3(w / 4, 0.4, -d / 4), C_WOOD)
	Builder.box(
		root, "Bed", Vector3(1.0, 0.5, 2.0), Vector3(-w / 2 + 0.9, 0.25, -d / 2 + 1.3), C_FLOOR
	)
	Builder.box(
		root, "Shelf", Vector3(0.5, 1.8, 1.2), Vector3(w / 2 - 0.5, 0.9, -d / 2 + 1.0), C_WOOD
	)


static func _interior_area(root: Node3D, roof: Node3D, w: float, d: float) -> void:
	var area := Area3D.new()
	area.name = "Interior"
	area.collision_layer = 0
	area.collision_mask = 2  # nur der Spieler (Ebene 2)
	area.position = Vector3(0, WALL_H / 2, 0)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(w - 0.6, WALL_H, d - 0.6)
	cs.shape = shape
	area.add_child(cs)
	root.add_child(area)
	area.body_entered.connect(_on_interior.bind(roof, true))
	area.body_exited.connect(_on_interior.bind(roof, false))


static func _on_interior(body: Node3D, roof: Node3D, inside: bool) -> void:
	if body.has_method("set_indoor"):
		body.set_indoor(inside)
		roof.visible = not inside


static func _props(world: Node3D) -> void:
	# Brunnen
	Builder.cylinder(world, "WellRing", 0.8, 0.9, Vector3(3, 0.45, 2), C_STONE, true)
	Builder.box(world, "WellRoof", Vector3(1.8, 0.15, 1.2), Vector3(3, 2.2, 2), C_ROOF, false)
	Builder.box(world, "WellPostL", Vector3(0.12, 1.4, 0.12), Vector3(2.2, 1.55, 2), C_WOOD, false)
	# Kisten
	Builder.box(world, "Crate1", Vector3(0.9, 0.9, 0.9), Vector3(-3, 0.45, 3), C_WOOD)
	Builder.box(world, "Crate2", Vector3(0.9, 0.9, 0.9), Vector3(-2.1, 0.45, 3.4), C_FLOOR)
	Builder.box(world, "Crate3", Vector3(0.9, 0.9, 0.9), Vector3(-2.6, 1.35, 3.1), C_WOOD)
	# Bäume
	var trees := [
		Vector2(-16, 12), Vector2(15, 13), Vector2(-17, -17), Vector2(16, -16), Vector2(8, 15)
	]
	var i := 0
	for p in trees:
		Builder.cylinder(world, "Trunk%d" % i, 0.3, 2.4, Vector3(p.x, 1.2, p.y), C_WOOD, true)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.6
		cone.height = 3.6
		cone.radial_segments = 8
		cone.rings = 1
		Builder.mesh_node(world, "Crown%d" % i, cone, Vector3(p.x, 4.0, p.y), C_LEAF)
		i += 1
