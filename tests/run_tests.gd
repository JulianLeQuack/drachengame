extends SceneTree
## Headless-Tests zu den Abnahme-IDs in SPEC.md.
## godot --headless --fixed-fps 60 --path . -s tests/run_tests.gd

var _fails := 0
var _main: Node
var _player: Player
var _touch: TouchControls


func _initialize() -> void:
	_run()


func _check(id: String, ok: bool, msg: String) -> void:
	print("%s %s: %s" % ["PASS" if ok else "FAIL", id, msg])
	if not ok:
		_fails += 1


func _ticks(n: int) -> void:
	for i in n:
		await physics_frame


func _spawn_main() -> void:
	if _main != null:
		_main.free()
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)
	await process_frame
	_player = _main.get_node("Player")
	_touch = _main.get_node("UI/Touch")


## Joystick per direkter API: vec = Auslenkung -1..1 (y<0 = vorwärts).
func _push(vec: Vector2) -> void:
	_touch.touch_event(0, Vector2(200, 500), true)
	var target := Vector2(200, 500) + vec * TouchControls.RADIUS
	_touch.drag_event(0, target, vec * TouchControls.RADIUS)


func _release() -> void:
	_touch.touch_event(0, Vector2(200, 500), false)


func _place(pos: Vector3, yaw := 0.0) -> void:
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	_player.pivot.rotation.y = yaw


func _run() -> void:
	Input.use_accumulated_input = false
	await _spawn_main()
	await _ticks(5)
	await _a2()
	_a3()
	await _a4()
	await _a5()
	await _a6_a10()
	await _a7()
	await _a8()
	await _a9()
	await _details()
	await _spawn_main()
	await _ticks(5)
	_a11()
	print("TESTS: %s (%d Fehler)" % ["OK" if _fails == 0 else "FEHLER", _fails])
	quit(0 if _fails == 0 else 1)


func _a2() -> void:
	var world := _main.get_node_or_null("World")
	var houses := 0
	if world != null:
		for n in ["HouseA", "HouseB", "HouseC", "HouseD"]:
			if world.get_node_or_null(n) != null:
				houses += 1
	_check("A2", world != null and houses == 4 and _player != null, "Welt, 4 Häuser, Figur")
	await _ticks(10)
	_check("A2", _player.is_on_floor(), "Figur steht nach dem Start auf dem Boden")


func _colored(part: MeshInstance3D, expected: Color) -> bool:
	var material := part.mesh.surface_get_material(0) as StandardMaterial3D
	if part.material_override is ShaderMaterial:
		if part.material_override.shader != preload("res://lighting/fabric.gdshader"):
			return false
	else:
		material = part.get_active_material(0) as StandardMaterial3D
	if not material.vertex_color_use_as_albedo or material.albedo_color != Color.WHITE:
		return false
	var colors: PackedColorArray = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	for color in colors:
		if color.to_html(false) != expected.to_html(false):
			return false
	return not colors.is_empty()


func _world_aabb(node: Node) -> AABB:
	var box := AABB()
	var first := true
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c
		var b := mi.global_transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


func _a3() -> void:
	var v: Node = _player.get_node("Visual")
	_check("A23", v.scene_file_path == "res://assets/character/Resident.glb", "GLB-Figur geladen")
	_check("A3", _colored(v.get_node("Hair"), Player.C_HAIR), "Haare braun")
	_check("A3", _colored(v.get_node("Beard"), Player.C_BEARD), "Bart vorhanden")
	_check("A3", _colored(v.get_node("Shirt"), Player.C_SHIRT), "Shirt schwarz")
	var materials := {}
	var triangles := 0
	for part: MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
		triangles += part.mesh.get_faces().size() / 3
		for i in part.mesh.get_surface_count():
			materials[part.get_active_material(i)] = true
	_check(
		"A24",
		triangles <= 15000 and materials.size() <= 3,
		"%d Dreiecke, %d Materialien" % [triangles, materials.size()]
	)
	for side in ["L", "R"]:
		_check(
			"A3",
			_colored(v.find_child("Pants" + side, true, false), Player.C_PANTS),
			"Jogginghose " + side
		)
		var foot := v.find_child("Foot" + side, true, false) as MeshInstance3D
		_check("A3", _colored(foot, Player.C_SKIN), "Barfuß " + side)
		var y := (foot.global_transform * foot.get_aabb()).position.y
		_check("A25", absf(y) <= 0.05, "Fuß %s bei %.3f m" % [side, y])
	var shirt: MeshInstance3D = v.get_node("Shirt")
	var shirt_box := shirt.global_transform * shirt.get_aabb()
	var all_box := _world_aabb(v)
	_check(
		"A3",
		shirt_box.size.x >= 0.9 and shirt_box.size.x / all_box.size.y >= 0.5,
		(
			"Oberkörper breit: %.2f m bei %.2f m Höhe (Standardfigur ca. 0.5/1.8)"
			% [shirt_box.size.x, all_box.size.y]
		)
	)


func _event_touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = root.get_final_transform() * pos
	e.pressed = pressed
	Input.parse_input_event(e)


func _event_drag(index: int, pos: Vector2, rel: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = root.get_final_transform() * pos
	e.relative = root.get_final_transform().basis_xform(rel)
	Input.parse_input_event(e)


func _a4() -> void:
	_place(Vector3(0, 0.1, 8))
	await _ticks(3)
	var z0 := _player.global_position.z
	# Voller Ausschlag nach oben über echte Input-Events
	_event_touch(0, Vector2(200, 500), true)
	_event_drag(0, Vector2(200, 390), Vector2(0, -110))
	await _ticks(60)
	var full := z0 - _player.global_position.z
	_check("A4", full > 2.5, "volle Auslenkung: %.2f m in 1 s vorwärts (-Z)" % full)
	_event_touch(0, Vector2(200, 500), false)
	await _ticks(3)
	var z1 := _player.global_position.z
	await _ticks(30)
	_check("A4", absf(_player.global_position.z - z1) < 0.01, "Loslassen = Stillstand")
	# Halbe Auslenkung = etwa halbe Strecke
	z0 = _player.global_position.z
	_event_touch(0, Vector2(200, 500), true)
	_event_drag(0, Vector2(200, 445), Vector2(0, -55))
	await _ticks(60)
	var half := z0 - _player.global_position.z
	_event_touch(0, Vector2(200, 500), false)
	await _ticks(3)
	_check(
		"A4",
		half > 0.5 and absf(half / full - 0.5) < 0.12,
		"halbe Auslenkung: %.2f m (%.2f des Vollen)" % [half, half / full]
	)


func _a5() -> void:
	var yaw0 := _player.pivot.rotation.y
	_event_touch(1, Vector2(900, 300), true)
	_event_drag(1, Vector2(1000, 300), Vector2(100, 0))
	await _ticks(2)
	_check("A5", absf(_player.pivot.rotation.y - yaw0) > 0.1, "Wischen dreht die Kamera")
	_event_drag(1, Vector2(1000, 0), Vector2(0, -5000))
	await _ticks(2)
	var up := rad_to_deg(_player.pivot.rotation.x)
	_event_drag(1, Vector2(1000, 700), Vector2(0, 9000))
	await _ticks(2)
	var down := rad_to_deg(_player.pivot.rotation.x)
	_event_touch(1, Vector2(1000, 700), false)
	_check(
		"A5", up <= 20.001 and down >= -60.001, "Nick-Winkel begrenzt: %.1f° bis %.1f°" % [down, up]
	)
	_check(
		"A5",
		is_equal_approx(maxf(up, down), 20.0) and is_equal_approx(minf(up, down), -60.0),
		"beide Grenzen werden erreicht"
	)


## Läuft vom Start in Richtung vec (relativ zur Kamera, yaw 0) und gibt die Endposition zurück.
func _walk_from(start: Vector3, vec: Vector2, ticks: int) -> Vector3:
	_place(start)
	await _ticks(2)
	_push(vec)
	await _ticks(ticks)
	_release()
	await _ticks(2)
	return _player.global_position


func _a6_a10() -> void:
	for house in WorldBuilder.HOUSES:
		var center: Vector3 = house[1]
		var left: float = center.x - house[2] / 2.0
		var reached := await _walk_from(Vector3(left - 1.8, 0.1, center.z), Vector2.RIGHT, 80)
		_check(
			"A6", reached.x < left and reached.x > left - 0.7, house[0] + " Seitenwand blockiert"
		)
	# A6: Hauswand (HouseA linke Außenwand bei x = -13.125)
	var p := await _walk_from(Vector3(-16, 0.1, -6), Vector2(1, 0), 200)
	_check("A6", p.x < -13.4, "Hauswand blockiert: x = %.2f (Wand außen bei -13.125)" % p.x)
	# A10: alle vier Zäune
	p = await _walk_from(Vector3(0, 0.1, 8), Vector2(0, 1), 400)
	_check("A10", p.z < 19.7 and p.z > 18.0, "Zaun Süd: z = %.2f" % p.z)
	p = await _walk_from(Vector3(0, 0.1, 8), Vector2(1, 0), 600)
	_check("A10", p.x < 19.7 and p.x > 18.0, "Zaun Ost: x = %.2f" % p.x)
	p = await _walk_from(Vector3(0, 0.1, 8), Vector2(-1, 0), 600)
	_check("A10", p.x > -19.7 and p.x < -18.0, "Zaun West: x = %.2f" % p.x)
	p = await _walk_from(Vector3(-14, 0.1, 8), Vector2(0, -1), 600)
	_check("A10", p.z > -19.7 and p.z < -18.0, "Zaun Nord: z = %.2f" % p.z)
	# A10: Sturz ins Leere -> Respawn
	_place(Vector3(0, -20, 0))
	await _ticks(3)
	_check("A10", _player.global_position.y > -1.0, "Sturz unter die Welt setzt Figur zurück")


func _a7() -> void:
	var world := _main.get_node("World")
	var scene_before := current_scene
	for n in ["HouseA", "HouseB"]:
		var h: Node3D = world.get_node(n)
		var cz := h.position.z
		var d: float = (h.get_node("WallLeft/Mesh") as MeshInstance3D).mesh.size.z
		var cx := h.position.x
		_place(Vector3(cx, 0.1, cz + d / 2 + 3))
		await _ticks(2)
		_push(Vector2(0, -1))
		var reached := false
		for i in 400:
			await physics_frame
			if _player.global_position.z < cz + 0.5:
				reached = true
				break
		_check("A7", reached, "%s: durch die Tür bis zur Raummitte" % n)
		await _ticks(5)
		_check(
			"A7",
			_player.indoor and not world.get_node(n + "/Roof").visible,
			"%s: Innenmodus (Dach ausgeblendet)" % n
		)
		_check("A7", absf(_player.global_position.y) < 0.15, "%s: Figur bleibt auf dem Boden" % n)
		await _ticks(200)
		var inner_back := cz - d / 2 + 0.125
		_check(
			"A7",
			_player.global_position.z > inner_back + 0.2,
			(
				"%s: Rückwand blockiert (z = %.2f, Wand %.2f)"
				% [n, _player.global_position.z, inner_back]
			)
		)
		_release()
		_push(Vector2(0, 1))
		var out := false
		for i in 400:
			await physics_frame
			if _player.global_position.z > cz + d / 2 + 1.5:
				out = true
				break
		_release()
		await _ticks(5)
		_check(
			"A7",
			out and not _player.indoor and world.get_node(n + "/Roof").visible,
			"%s: wieder draußen, Dach sichtbar" % n
		)
	_check("A7", current_scene == scene_before, "kein Szenenwechsel/Ladebildschirm")
	for n in ["HouseC", "HouseD"]:
		var c: Node3D = world.get_node(n)
		var half := 2.5 if n == "HouseC" else 3.0
		var p := await _walk_from(c.position + Vector3(0, 0.1, half + 1.5), Vector2.UP, 100)
		_check(
			"A7", p.z > c.position.z + half and p.z < c.position.z + half + 0.6, n + " verschlossen"
		)


func _a8() -> void:
	for n in ["HouseA", "HouseB"]:
		await _camera_inside(_main.get_node("World/" + n))


func _camera_inside(h: Node3D) -> void:
	var inner_back: float = h.position.z - h.get_node("WallLeft/Mesh").mesh.size.z / 2.0 + 0.125
	_place(Vector3(h.position.x, 0.1, inner_back + 0.9), PI)
	await _ticks(60)
	var cam := _player.camera.global_position
	var head := _player.pivot.global_position
	_check("A8", _player.indoor, "Figur im Haus erkannt")
	_check(
		"A31",
		_player.indoor and not h.get_node("Roof").visible and cam.z > inner_back,
		h.name + " Kamera vor Wand"
	)
	_check(
		"A8",
		cam.z > inner_back,
		"Kamera bleibt vor der Rückwand (z = %.2f, Wand %.2f)" % [cam.z, inner_back]
	)
	var q := PhysicsRayQueryParameters3D.create(cam, head, 1)
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	_check("A8", hit.is_empty(), "freie Sicht von der Kamera zur Figur")
	_check(
		"A8", cam.distance_to(head) > 0.3, "Kamera nicht im Kopf (%.2f m)" % cam.distance_to(head)
	)


func _a9() -> void:
	# Leere Eingabe: nichts passiert, kein Absturz
	_place(Vector3(0, 0.1, 8))
	await _ticks(3)
	var p0 := _player.global_position
	_touch.touch_event(7, Vector2(10, 10), false)
	_touch.drag_event(7, Vector2(10, 10), Vector2.ZERO)
	await _ticks(20)
	_check("A9", p0.distance_to(_player.global_position) < 0.01, "ohne Eingabe keine Bewegung")
	# Multitouch: Joystick und Kamera gleichzeitig
	var yaw0 := _player.pivot.rotation.y
	_event_touch(0, Vector2(200, 500), true)
	_event_touch(1, Vector2(900, 300), true)
	_event_drag(0, Vector2(200, 400), Vector2(0, -100))
	_event_drag(1, Vector2(960, 300), Vector2(60, 0))
	await _ticks(3)
	_check("A9", _touch.move_vector.y < -0.5, "Joystick aktiv bei gleichzeitigem Wischen")
	_check(
		"A9",
		absf(_player.pivot.rotation.y - yaw0) > 0.05,
		"Kamera dreht bei gleichzeitigem Joystick"
	)
	_event_touch(0, Vector2(200, 400), false)
	_event_touch(1, Vector2(960, 300), false)
	await _ticks(3)
	_check("A9", _touch.move_vector == Vector2.ZERO, "nach Loslassen beider Finger Stillstand")


func _a11() -> void:
	var world := _main.get_node("World")
	_check(
		"A26",
		WorldBuilder.YARD_HALF >= 20 and WorldBuilder.HOUSES.size() >= 4,
		"Hof mindestens 40 m"
	)
	var simple := true
	for shape: CollisionShape3D in world.find_children("*", "CollisionShape3D", true, false):
		simple = (
			simple
			and (
				shape.shape is BoxShape3D
				or shape.shape is CylinderShape3D
				or shape.shape is ConvexPolygonShape3D
			)
		)
	_check("A28", simple, "Einfache Kollisionsformen")
	var draws := 0
	var tris := 0
	var textures := {}
	var valid := true
	for mi: MeshInstance3D in _main.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree():
			continue
		draws += mi.mesh.get_surface_count()
		tris += mi.mesh.get_faces().size() / 3
		var limit := 1024 if _player.is_ancestor_of(mi) else 2048
		for i in mi.mesh.get_surface_count():
			var material := mi.get_active_material(i)
			var tex: Texture2D
			if material is ShaderMaterial:
				tex = material.get_shader_parameter("folds")
			elif material is StandardMaterial3D:
				tex = material.albedo_texture
			if tex:
				textures[tex] = true
				valid = valid and maxi(tex.get_width(), tex.get_height()) <= limit
	_check("A11", tris <= 100000, "%d Dreiecke (Grenze 100000)" % tris)
	_check("A17", draws <= 95 and tris <= 100000, "%d statische Draw Calls (Grenze 95)" % draws)
	_check("A11", draws <= 95, "%d Draw Calls statisch geschätzt (Grenze 95)" % draws)
	_check("A11", textures.size() <= 8 and valid, "Atlasgrenzen 1024/2048")


func _details() -> void:
	var face := _player.visual
	for part in ["Eye", "Brow", "Nose"]:
		var nodes := face.find_children(part + "*", "MeshInstance3D", true, false)
		var expected := (
			Player.C_SKIN
			if part == "Nose"
			else (Player.C_SHIRT if part == "Eye" else Player.C_HAIR)
		)
		var ok := nodes.size() == (1 if part == "Nose" else 2)
		for node in nodes:
			ok = ok and _colored(node, expected) and node.get_aabb().get_center().z > 0
		_check("A14", ok, part + ": Anzahl, Farbe und Vorderseite")
	var world := _main.get_node("World")
	for path in ["Path", "CrossPath", "HouseAPath", "HouseBPath"]:
		var mesh := world.get_node(path) as MeshInstance3D
		var top := mesh.position.y + mesh.get_aabb().end.y
		_check(
			"A15",
			(
				top <= 0.040001
				and mesh.find_children("*", "CollisionObject3D", true, false).is_empty()
			),
			path + " flach und ohne Kollision"
		)
	for house in ["HouseA", "HouseB", "HouseC", "HouseD"]:
		var trim := world.get_node(house).find_children("Trim*", "MeshInstance3D", true, false)
		_check(
			"A16",
			trim.size() == 1 and trim[0].mesh.get_surface_count() == 1,
			house + " eine Trim-Oberfläche"
		)
	for side: int in [-1, 1]:
		_place(WorldBuilder.SPAWN)
		await _ticks(4)
		_push(Vector2.UP)
		await _ticks(137)
		_check(
			"A14",
			face.global_basis.z.normalized().dot(Vector3.FORWARD) > 0.99,
			"Blick in Laufrichtung"
		)
		_push(Vector2(side, 0))
		await _ticks(154)
		_push(Vector2.UP)
		await _ticks(85)
		_release()
		await _ticks(3)
		_check(
			"A15",
			(
				_player.indoor
				and absf(_player.position.x - side * 9) < 0.3
				and _player.position.z < -4.5
			),
			"Vom Start über Querweg ins Haus %d" % side
		)
