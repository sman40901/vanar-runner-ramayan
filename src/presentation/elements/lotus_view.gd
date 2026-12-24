class_name LotusView
extends ElementView

var _flower: MeshInstance3D


func build() -> void:
	_flower = Shapes.model("props/lotus")
	_flower.scale = Vector3.ONE * 1.3
	add_child(_flower)


func refresh(dt: float) -> void:
	super(dt)
	_flower.rotation.y += dt * 1.6
	_flower.position.y = 0.75 + sin(element.run.time * 2.4) * 0.12
