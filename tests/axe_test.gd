extends SceneTree

var failures := 0
var axe: Axe
var player: Player
var target: PracticeTarget


func _initialize() -> void:
	_run()


func _check(id: String, condition: bool, message: String) -> void:
	if not condition:
		failures += 1
	print("PASS " if condition else "FAIL ", id, " ", message)


func _step(count: int, fps := 60) -> void:
	for i in count:
		axe._physics_process(1.0 / fps)


func _run() -> void:
	var scene := preload("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	await physics_frame
	player = scene.get_node("Player")
	target = scene.get_node("World/Target5")
	axe = player.get_node("Tool")
	axe.set_physics_process(false)
	player.set_physics_process(false)
	player.position = Vector3(5, 0, 5.5)
	player.pivot.rotation = Vector3.ZERO
	var ui := player.touch
	_check(
		"A34",
		(
			axe.get_node("HandR/Axe") == axe.blade
			and axe.blade.mesh.get_surface_count() == 1
			and axe.blade.mesh.get_faces().size() <= 1500
		),
		"Hand und Mesh"
	)
	ui.touch_event(0, Vector2(200, 400), true)
	ui.drag_event(0, Vector2(200, 300), Vector2.UP * 100)
	ui.touch_event(1, Vector2(800, 300), true)
	ui.drag_event(1, Vector2(820, 300), Vector2.RIGHT * 20)
	ui.touch_event(2, ui.button_rect(0).get_center(), true)
	_check(
		"A42",
		(
			ui.button_rect(0).size.x >= 96
			and ui.button_rect(1).size.y >= 96
			and axe.state == Axe.State.SWING
		),
		"Schlag und Tastengröße"
	)
	_step(5)
	_check("A35", target.hits == 0, "Vorbereitung")
	_step(1)
	axe.strike()
	_step(17)
	_check("A36", target.hits == 1 and axe.state == Axe.State.SWING, "ein Treffer")
	_step(1)
	axe.strike()
	_check("A35", axe.state == Axe.State.HELD, "Ende nach 0,4 s, Spam blockiert")
	_step(12)
	var wall := Builder.box(scene, "Barrier", Vector3(1, 2, 0.06), Vector3(5, 1, 4.7), Color.WHITE)
	await physics_frame
	axe.strike()
	_step(16)
	_check(
		"A36",
		axe.state == Axe.State.SWING and target.hits == 1,
		"nach 0,6 s bereit, Wand blockiert"
	)
	wall.queue_free()
	await physics_frame
	_step(21)
	player.position.z = 7
	ui.touch_event(3, ui.button_rect(1).get_center(), true)
	_step(1)
	_check(
		"A37",
		is_equal_approx(axe.velocity.length(), 18) and axe.hand.get_child_count() == 0,
		"18 m/s"
	)
	var before := axe.blade.global_basis
	axe.toss()
	axe.strike()
	_step(3)
	_check(
		"A40",
		axe.state == Axe.State.FLIGHT and ui.move_vector.y < 0 and ui.consume_look().x == 20,
		"Multitouch und leere Hand"
	)
	_check("A37", axe.velocity.y < 0 and before != axe.blade.global_basis, "Bogen und Drehung")
	_step(20)
	_check("A38", target.hits == 2 and axe.state == Axe.State.REST, "Wurftreffer")
	player.position = axe.blade.global_position - Vector3.UP + Vector3.BACK * 1.51
	_step(1)
	_check("A39", axe.state == Axe.State.REST, "1,51 m")
	player.position.z -= 0.02
	_step(1)
	_check("A39", axe.state == Axe.State.HELD, "1,49 m")
	for fps in [30, 60]:
		for sample in [
			[Vector3(-10, 0, 0), -2.875],
			[Vector3(-8.1, 0, 0), -2.875],
			[Vector3(14, 0, -16), -19.85]
		]:
			player.position = sample[0]
			axe.toss()
			_step(fps, fps)
			_check(
				"A38",
				(
					axe.state == Axe.State.REST
					and absf(axe.blade.global_position.z - sample[1]) < 0.08
				),
				"Wand/Rahmen/Zaun bei %d Hz" % fps
			)
			axe.blade.global_position = Vector3(0, -11, 0)
			_step(1)
			_check("A40", axe.state == Axe.State.HELD, "Rücksetzung")
	player.position = Vector3(0, 0, 8)
	axe.toss()
	_step(60)
	_check("A38", axe.state == Axe.State.REST and axe.blade.global_position.y < 0.1, "Boden")
	axe.blade.global_position = Vector3(21, 0, 0)
	_step(1)
	_check("A40", axe.state == Axe.State.HELD, "Außengrenze")
	_check(
		"A41", axe.find_children("*", "Area3D", true, false).is_empty(), "keine zusätzliche Area"
	)
	print("AXE: ", "OK" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
