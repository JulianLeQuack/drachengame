class_name PracticeTarget
extends StaticBody3D

var hits := 0
var _marker: Node3D


func _ready() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.85, 1.65, 0.36)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.825
	add_child(collider)
	Builder.box(
		self, "Post", Vector3(0.23, 1.45, 0.22), Vector3(0, 0.725, 0), WorldBuilder.C_WOOD, false
	)
	_marker = Builder.box(
		self, "Straw", Vector3(0.85, 0.86, 0.36), Vector3(0, 1.18, 0), Color("e7b257"), false
	)
	Builder.box(_marker, "Mark", Vector3(0.5, 0.5, 0.39), Vector3.ZERO, Color("9d3527"), false)
	Builder.box(_marker, "Center", Vector3(0.2, 0.2, 0.41), Vector3.ZERO, Color("fff1cb"), false)


func register_hit() -> void:
	hits += 1
	_marker.rotation.z = 0.32
	create_tween().tween_property(_marker, "rotation:z", 0.0, 0.32).set_trans(Tween.TRANS_ELASTIC)
