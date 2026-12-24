## The picture of one level element. Subclasses build it once and then follow the element's state.
class_name ElementView
extends Node3D

var element: LevelElement


func _init(source: LevelElement) -> void:
	element = source
	follow()
	build()


func build() -> void:
	pass


func refresh(_dt: float) -> void:
	follow()
	visible = element.active


func follow() -> void:
	position = element.position()
