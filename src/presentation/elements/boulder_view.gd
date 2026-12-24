class_name BoulderView
extends ElementView

const RADIUS := 1.0

var _rock: MeshInstance3D


func build() -> void:
	_rock = Shapes.instance(ModelLibrary.mesh("nature/boulder"), ModelLibrary.material("rolling_rock"))
	_rock.scale = Vector3.ONE * 1.12
	_rock.position.y = RADIUS - 0.04
	add_child(_rock)


func refresh(dt: float) -> void:
	super(dt)
	_rock.rotation.x = (element as BoulderTrap).roll / RADIUS
