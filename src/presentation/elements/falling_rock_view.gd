class_name FallingRockView
extends ElementView

var _rock: MeshInstance3D
var _shadow: MeshInstance3D


func build() -> void:
	_rock = Shapes.instance(ModelLibrary.mesh("nature/boulder"), ModelLibrary.material("rolling_rock"))
	_rock.scale = Vector3(1.35, 1.5, 1.2)
	add_child(_rock)
	_shadow = Shapes.decal(ModelLibrary.material("blob_shadow"), Vector2.ONE * 3.6)
	_shadow.position.y = 0.03
	add_child(_shadow)


func refresh(dt: float) -> void:
	super(dt)
	var trap: FallingRockTrap = element
	_rock.position.y = trap.height + 0.75
	_shadow.set_instance_shader_parameter(&"strength", trap.shadow_strength() * 0.85)
