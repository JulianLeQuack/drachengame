extends SceneTree

var errors := 0


func _initialize() -> void:
	_run()


func _check(id: String, ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", id, " ", message)
	if not ok:
		errors += 1


func _run() -> void:
	var scene := preload("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	var g: Graphics = scene.get_node("Player/Graphics")
	var world := scene.get_node("World")
	var gi: LightmapGI = world.get_node_or_null("BakedLight")
	_check(
		"A43",
		(
			gi != null
			and scene.find_children("*", "VoxelGI", true, false).is_empty()
			and not world.get_node("Environment").environment.sdfgi_enabled
		),
		"Lightmap ohne Echtzeit-GI"
	)
	if gi:
		var data := gi.light_data
		var pixels := 0
		for tex in data.get_lightmap_textures():
			pixels += tex.get_width() * tex.get_height() * tex.get_layers()
		_check(
			"A47",
			data.get_user_count() == 16 and pixels > 0 and pixels <= 4096 * 4096,
			"16 Flächen, %d Texel" % pixels
		)
	g.player.velocity = Vector3.RIGHT * Player.SPEED
	g._process(0)
	_check(
		"A45",
		(
			g.cloth.get_shader_parameter("speed") == 1.0
			and g.cloth.get_shader_parameter("folds").get_width() <= 1024
		),
		"Saum in Bewegung mit Normalmap"
	)
	g.player.velocity = Vector3.ZERO
	g._process(0)
	_check("A45", g.cloth.get_shader_parameter("speed") == 0.0, "Saum ruht")
	_check(
		"A46",
		g.cards.material_override.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR,
		"Haarkarten mit Alpha-Scissor"
	)
	g.toggle_meter()
	for i in 3601:
		g.record(1.0 / 60)
	_check("A49", g.report == "Ø 60.0 | 1 % Low 60.0 | Max 60.0", "60 Sekunden mit 60 FPS")
	g.toggle_meter()
	_check("A49", not g.meter.visible, "FPS ausgeblendet")
	g.set_low(true)
	_check("A51", not g.cards.visible and not g.sun.shadow_enabled, "Niedrig")
	g.set_low(false)
	_check("A51", g.cards.visible and g.sun.shadow_enabled, "Hoch")
	_check(
		"A52",
		not g.install_light(world, "res://missing.lmbake"),
		"Fehlende Lightmap meldet Warnung"
	)
	print("GRAPHICS: ", "OK" if errors == 0 else "FAIL")
	quit(0 if errors == 0 else 1)
