extends SceneTree
## Echte Render-Messung (A11) mit Mobile/Vulkan unter xvfb, optional mit Screenshots.
## xvfb-run -a godot --path . --rendering-driver vulkan -s tests/render_check.gd -- [ordner]


func _initialize() -> void:
	_run()


func _run() -> void:
	var out := ""
	var fails := 0
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.5).timeout
	var player: Player = main.get_node("Player")
	var outside := 0.0
	var shots := [
		["spawn", Vector3(0, 0.1, 8), 0.0, -20.0],
		["front", Vector3(0, 0.1, 8), PI, -10.0],
		["house_a", Vector3(-9, 0.1, 3), 0.0, -30.0],
		["indoor_b", Vector3(9, 0.1, -4), PI, -20.0],
		["south", Vector3(0, 0.1, 3), PI, -16.0],
		["indoor", Vector3(-9, 0.1, -4), 0.0, -35.0],
	]
	for s in shots:
		player.global_position = s[1]
		player.pivot.rotation.y = s[2]
		player.pivot.rotation.x = deg_to_rad(s[3])
		for frame in 6:
			await physics_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := root.get_viewport().get_texture().get_image()
		if out != "":
			img.save_png("%s/%s.png" % [out, s[0]])
		var draws := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
		)
		var tris := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
		)
		var ok := draws > 0 and draws <= 95 and tris <= 100000
		var room := _brightness(img, Rect2i(250, 220, 220, 230))
		var body := _brightness(img, Rect2i(603, 327, 74, 112))
		if s[0] == "spawn":
			outside = room
		if s[0].begins_with("indoor"):
			ok = ok and room >= 0.08 and absf(room - outside) > 0.025
		ok = ok and body > 0.012 and body < 0.92
		print("A44/A48 ", s[0], " Umgebung ", room, " Figur ", body)
		if not ok:
			fails += 1
		print(
			(
				"%s A11/A27/A47 %s: %d Draw Calls, %d Dreiecke"
				% ["PASS" if ok else "FAIL", s[0], draws, tris]
			)
		)
	print("RENDER: %s" % ("OK" if fails == 0 else "FEHLER"))
	quit(0 if fails == 0 else 1)


func _brightness(image: Image, rect: Rect2i) -> float:
	var sum := 0.0
	var count := 0
	for x in range(rect.position.x, rect.end.x, 4):
		for y in range(rect.position.y, rect.end.y, 4):
			sum += image.get_pixel(x, y).get_luminance()
			count += 1
	return sum / count
