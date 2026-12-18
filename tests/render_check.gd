extends SceneTree
## Echte Render-Messung (A11) mit OpenGL unter xvfb, optional mit Screenshots.
## xvfb-run -a godot --path . --rendering-driver opengl3 -s tests/render_check.gd -- [ordner]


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
		await create_timer(0.6).timeout
		var img := root.get_viewport().get_texture().get_image()
		if out != "":
			img.save_png("%s/%s.png" % [out, s[0]])
		var draws := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
		)
		var tris := RenderingServer.get_rendering_info(
			RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
		)
		var ok := draws > 0 and draws <= 95 and tris <= 50000
		if not ok:
			fails += 1
		print(
			(
				"%s A11/A27 %s: %d Draw Calls, %d Dreiecke"
				% ["PASS" if ok else "FAIL", s[0], draws, tris]
			)
		)
	print("RENDER: %s" % ("OK" if fails == 0 else "FEHLER"))
	quit(0 if fails == 0 else 1)
