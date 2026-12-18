class_name Builder
extends RefCounted
## Hilfsfunktionen für prozedurale Low-Poly-Geometrie (keine Texturen, geteilte Materialien).

static var _materials := {}


static func mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if not _materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.roughness = 1.0
		_materials[key] = m
	return _materials[key]


static func mesh_node(
	parent: Node, node_name: String, mesh: Mesh, pos: Vector3, color: Color
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi


static func box(
	parent: Node, node_name: String, size: Vector3, pos: Vector3, color: Color, solid := true
) -> Node3D:
	var bm := BoxMesh.new()
	bm.size = size
	if not solid:
		return mesh_node(parent, node_name, bm, pos, color)
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	mesh_node(body, "Mesh", bm, Vector3.ZERO, color)
	parent.add_child(body)
	return body


static func sphere(
	parent: Node, node_name: String, radius: float, pos: Vector3, color: Color, scl := Vector3.ONE
) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	var mi := mesh_node(parent, node_name, sm, pos, color)
	mi.scale = scl
	return mi


static func capsule(
	parent: Node, node_name: String, radius: float, height: float, pos: Vector3, color: Color
) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = height
	cm.radial_segments = 10
	cm.rings = 3
	return mesh_node(parent, node_name, cm, pos, color)


static func cylinder(
	parent: Node,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	color: Color,
	solid := false
) -> Node3D:
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 8
	cm.rings = 1
	if not solid:
		return mesh_node(parent, node_name, cm, pos, color)
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	body.add_child(cs)
	mesh_node(body, "Mesh", cm, Vector3.ZERO, color)
	parent.add_child(body)
	return body
