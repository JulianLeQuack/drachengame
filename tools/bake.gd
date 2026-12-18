extends SceneTree
## Offline CPU lightmap for the static courtyard boxes. No GPU or editor plug-in required.
const SIZE := 1024
const TILE := 256
const OUTPUT := "res://lighting/courtyard"
var world: Node3D
var sunlight: Vector3
var space: PhysicsDirectSpaceState3D
var atlas := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBH)
var data := LightmapGIData.new()


func _initialize() -> void:
	_run()


func _run() -> void:
	world = WorldBuilder.build()
	root.add_child(world)
	sunlight = world.get_node("Sun").basis.z
	# Temporary closed roof proxies exist only during the bake.
	for house in WorldBuilder.HOUSES:
		if house[5]:
			Builder.box(
				world,
				"Ceiling" + house[0],
				Vector3(house[2] + 1, 0.12, house[3] + 1),
				house[1] + Vector3.UP * 3.06,
				Color.WHITE
			)
	await physics_frame
	await physics_frame
	space = world.get_world_3d().direct_space_state
	var paths := ["Ground/Mesh", "Path"]
	for n in ["HouseA", "HouseB"]:
		for part in [
			"Floor",
			"WallBack/Mesh",
			"WallLeft/Mesh",
			"WallRight/Mesh",
			"WallFrontL/Mesh",
			"WallFrontR/Mesh",
			"Lintel/Mesh"
		]:
			paths.append(n + "/" + part)
	for i in paths.size():
		var rect := Rect2(
			Vector2(i % 4, floori(i / 4.0)) * TILE + Vector2.ONE * 2, Vector2.ONE * (TILE - 4)
		)
		data.add_user(
			NodePath("../" + paths[i]), Rect2(rect.position / SIZE, rect.size / SIZE), 0, -1
		)
		if not OS.get_cmdline_user_args().has("link"):
			_bake_box(world.get_node(paths[i]), rect)
	if OS.get_cmdline_user_args().has("link"):
		var textures: Array[TextureLayered] = [load(OUTPUT + ".exr")]
		data.set_lightmap_textures(textures)
		quit(ResourceSaver.save(data, OUTPUT + ".lmbake"))
	else:
		quit(atlas.save_exr(OUTPUT + ".exr"))


func _bake_box(node: MeshInstance3D, rect: Rect2) -> void:
	var box: BoxMesh = node.mesh
	box.add_uv2 = true
	var arrays := box.get_mesh_arrays()
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in [0, 1, 8, 9, 16, 17]:
		var start := rect.position + rect.size * uv[i]
		var span := rect.size * (uv[i + 6] - uv[i])
		for y in range(floori(start.y) - 1, ceili(start.y + span.y) + 1):
			for x in range(floori(start.x) - 1, ceili(start.x + span.x) + 1):
				var t := ((Vector2(x, y) + Vector2.ONE * 0.5 - start) / span).clamp(
					Vector2.ZERO, Vector2.ONE
				)
				var p := (
					points[i]
					+ (points[i + 2] - points[i]) * t.x
					+ (points[i + 4] - points[i]) * t.y
				)
				atlas.set_pixel(x, y, _irradiance(node.to_global(p), normals[i]))


func _irradiance(p: Vector3, n: Vector3) -> Color:
	var origin := p + n * 0.025
	var sun := maxf(0, n.dot(sunlight))
	var sky := 0.0
	for dir in [
		Vector3.UP, Vector3(1, 1, 0), Vector3(-1, 1, 0), Vector3(0, 1, 1), Vector3(0, 1, -1)
	]:
		var ray := PhysicsRayQueryParameters3D.create(origin, origin + (dir + n) * 6, 1)
		if space.intersect_ray(ray).is_empty():
			sky += 0.2
	if sun > 0:
		var ray := PhysicsRayQueryParameters3D.create(origin, origin + sunlight * 40, 1)
		if not space.intersect_ray(ray).is_empty():
			sun = 0
	return Color(0.20, 0.145, 0.105) + Color(0.37, 0.45, 0.55) * sky + Color(0.96, 0.78, 0.52) * sun
