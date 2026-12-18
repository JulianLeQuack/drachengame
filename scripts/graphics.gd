class_name Graphics
extends Node
## Mobile quality settings and shared materials for the moving character.

const MAP := "res://lighting/courtyard.lmbake"
const ATLAS := "res://lighting/courtyard.exr"
var sun: DirectionalLight3D
var low := false
var cloth := ShaderMaterial.new()
var cards := MeshInstance3D.new()
var skin: StandardMaterial3D
var player: Player
var meter: Label
var samples := PackedFloat64Array()
var duration := 0.0
var report := ""
var _last_frame: int


func setup(actor: Player, world: Node3D) -> void:
	player = actor
	name = "Graphics"
	player.add_child(self)
	sun = world.get_node("Sun")
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 9
	# Erst nach dem Aufbau der ganzen Szene sind auch die Requisiten vorhanden.
	player.get_parent().ready.connect(_limit_shadows, CONNECT_ONE_SHOT)
	if install_light(world, MAP):
		sun.light_energy = 0.50
		sun.light_color = Color("ffe2b9")
	_setup_clothes()
	_setup_hair()
	_setup_ui()
	set_low(false)


func _limit_shadows() -> void:
	for part: MeshInstance3D in player.get_parent().find_children(
		"*", "MeshInstance3D", true, false
	):
		if not player.visual.is_ancestor_of(part):
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func install_light(world: Node3D, path: String) -> bool:
	if not ResourceLoader.exists(path) or not ResourceLoader.exists(ATLAS):
		push_warning("Lightmap fehlt. Direkte Beleuchtung aktiv.")
		return false
	var gi := LightmapGI.new()
	gi.name = "BakedLight"
	var data := load(path) as LightmapGIData
	if not data or data.get_lightmap_textures().is_empty():
		push_warning("Lightmap unlesbar. Direkte Beleuchtung aktiv.")
		gi.free()
		return false
	world.add_child(gi)
	for i in data.get_user_count():
		var part := gi.get_node(data.get_user_path(i)) as MeshInstance3D
		part.mesh.add_uv2 = true
		part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	gi.light_data = data
	return true


func _setup_clothes() -> void:
	cloth.shader = preload("res://lighting/fabric.gdshader")
	cloth.set_shader_parameter("folds", preload("res://lighting/folds.png"))
	for part: MeshInstance3D in player.visual.find_children("*", "MeshInstance3D", true, false):
		if part.name.begins_with("Pants") or part.name == "Shirt":
			part.material_override = cloth
		else:
			if not skin:
				skin = part.get_active_material(0).duplicate()
				skin.vertex_color_is_srgb = true
			part.material_override = skin
		# Nur die große Silhouette braucht einen Schattenpass.
		if part.name not in ["Hair", "Shirt", "PantsL", "PantsR"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED


func _setup_hair() -> void:
	var strands := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for x in 64:
		var length := int(12 + 28 * absf(sin(x * 0.31)) + 18 * absf(sin(x * 0.87)))
		for y in length:
			strands.set_pixel(x, 63 - y, Color("69422b") if x % 4 == 0 else Player.C_HAIR)
	strands.generate_mipmaps()
	var hair := StandardMaterial3D.new()
	hair.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	hair.alpha_scissor_threshold = 0.46
	hair.cull_mode = BaseMaterial3D.CULL_DISABLED
	hair.albedo_texture = ImageTexture.create_from_image(strands)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var angle := TAU * i / 12.0
		var axis := Vector3(sin(angle), 0, cos(angle))
		for uv in [
			Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN
		]:
			var pos: Vector3 = (
				Vector3.UP * (1.982 + sin(angle * 4) * 0.024 - uv.y * 0.136)
				+ axis * (0.105 + uv.y * 0.057)
			)
			st.set_uv(uv)
			st.set_normal((axis + Vector3.UP).normalized())
			st.add_vertex(pos + axis.cross(Vector3.UP) * (uv.x - 0.5) * 0.13)
	cards.name = "HairCards"
	cards.mesh = st.commit()
	cards.material_override = hair
	cards.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	player.visual.add_child(cards)


func set_low(enabled: bool) -> void:
	low = enabled
	sun.shadow_enabled = not low
	cards.visible = not low
	player.touch.get_node("Quality").text = "Niedrig" if low else "Hoch"


func _button(id: String, x: float, label: String) -> Button:
	var button := Button.new()
	button.name = id
	button.position = Vector2(x, 12)
	button.size = Vector2(120, 54)
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	player.touch.add_child(button)
	return button


func _setup_ui() -> void:
	var quality := _button("Quality", 14, "Hoch")
	quality.pressed.connect(func(): set_low(not low))
	if OS.is_debug_build():
		var fps := _button("FPS", 146, "FPS")
		meter = Label.new()
		meter.position = Vector2(280, 24)
		meter.add_theme_color_override("font_shadow_color", Color.BLACK)
		meter.hide()
		player.touch.add_child(meter)
		fps.pressed.connect(toggle_meter)


func toggle_meter() -> void:
	samples.clear()
	duration = 0.0
	report = ""
	_last_frame = Time.get_ticks_usec()
	meter.visible = not meter.visible


func record(delta: float) -> void:
	if delta <= 0:
		return
	samples.append(delta)
	duration += delta
	if duration < 60.0:
		return
	samples.sort()
	var count := ceili(samples.size() * 0.01)
	var slow := 0.0
	for i in count:
		slow += samples[-1 - i]
	report = (
		"Ø %.1f | 1 %% Low %.1f | Max %.1f"
		% [samples.size() / duration, count / slow, 1.0 / samples[0]]
	)
	print("FPS 60 s: ", report)
	duration = 0
	samples.clear()


func _process(_delta: float) -> void:
	var speed := Vector2(player.velocity.x, player.velocity.z).length() / Player.SPEED
	cloth.set_shader_parameter("speed", minf(1.0, speed))
	var shade := 0.83 if player.indoor else 1.0
	cloth.set_shader_parameter("shade", shade)
	skin.albedo_color = Color(shade, shade, shade)
	if meter and meter.visible:
		var now := Time.get_ticks_usec()
		record((now - _last_frame) / 1000000.0)
		_last_frame = now
		meter.text = "%d FPS · %ds  %s" % [Engine.get_frames_per_second(), duration, report]
