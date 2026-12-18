extends SceneTree


## Tileable woven folds for shirt and trousers.
func _initialize() -> void:
	var image := Image.create_empty(256, 256, false, Image.FORMAT_RGB8)
	for y in 256:
		for x in 256:
			var u := x * TAU / 256.0
			var v := y * TAU / 256.0
			var ridge := sin(4 * v + 1.6 * sin(u * 2) + 0.4 * sin(5 * u))
			var n := (
				Vector3(
					0.19 * sin(7 * u + cos(v)) + 0.09 * sin(98 * u),
					0.50 * ridge + 0.07 * sin(104 * v),
					1
				)
				. normalized()
			)
			image.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
	quit(image.save_png("res://lighting/folds.png"))
