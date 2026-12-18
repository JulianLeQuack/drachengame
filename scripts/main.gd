extends Node3D
## Hauptszene: baut Welt, Touch-Steuerung und Spielfigur zusammen.

var player: Player


func _ready() -> void:
	var world := WorldBuilder.build()
	add_child(world)
	var ui := CanvasLayer.new()
	ui.name = "UI"
	var touch := TouchControls.new()
	touch.name = "Touch"
	ui.add_child(touch)
	add_child(ui)
	player = Player.new()
	player.name = "Player"
	player.touch = touch
	add_child(player)
	player.position = WorldBuilder.SPAWN
