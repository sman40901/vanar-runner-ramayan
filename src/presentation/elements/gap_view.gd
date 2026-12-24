## A gap in the road: its rocks, its name, and the stone rows laid by the army.
class_name GapView
extends ElementView

const FLOAT_IN_TIME := 0.18

var _slabs := MultiMeshInstance3D.new()
var _sign: Label3D


func build() -> void:
	var gap: GapElement = element
	_slabs.multimesh = MultiMesh.new()
	_slabs.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_slabs.multimesh.mesh = ModelLibrary.mesh("props/bridge_slab")
	_slabs.multimesh.instance_count = gap.rows
	_slabs.multimesh.visible_instance_count = 0
	_slabs.custom_aabb = AABB(Vector3(-5, -2, -gap.rows - 1), Vector3(10, 4, gap.rows + 2))
	add_child(_slabs)
	_sign = Shapes.text(gap.title, 1.0, Color("0f5f70"), true)
	_sign.position = Vector3(0, 2.6, 1)
	add_child(_sign)
	for island in gap.islands:
		_add_island(island)


func refresh(_dt: float) -> void:
	var gap: GapElement = element
	visible = true
	_sign.visible = gap.next_row == 0
	_slabs.multimesh.visible_instance_count = gap.laid.size()
	for i in range(maxi(0, gap.laid.size() - 8), gap.laid.size()):   # older rows have settled
		var row := gap.laid[i]
		var drop := maxf(0.0, FLOAT_IN_TIME - (gap.run.time - row.laid_at)) * 4.0
		_slabs.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1.12, 1, 1)), Vector3(row.x, -0.27 + drop, gap.distance - row.distance)))


## A flat rock with grass on top, safe to run on.
func _add_island(island: IslandData) -> void:
	var middle := -(island.start + island.length / 2.0)
	var top := BoxMesh.new()
	top.size = Vector3(island.width, 0.9, island.length)
	var rock: ShaderMaterial = ModelLibrary.material("rock").duplicate()
	rock.set_shader_parameter(&"moss", 1.0)
	rock.set_shader_parameter(&"tint", Color("b7a68c"))
	var body := Shapes.instance(top, rock)
	body.position = Vector3(island.x, -0.455, middle)
	add_child(body)
	var count := int(island.length * 1.6)
	for i in count:
		var side := 1.0 if i % 2 else -1.0
		var boulder := Shapes.instance(ModelLibrary.mesh("nature/boulder"), rock)
		boulder.position = Vector3(island.x + side * island.width * 0.47, -0.72, middle + (float(i) / count - 0.5) * island.length)
		boulder.rotation = Vector3(i * 1.7, i * 2.3, 0)
		boulder.scale = Vector3.ONE * (0.72 + 0.12 * (i % 3))
		add_child(boulder)
	for i in 5:
		var tuft := Shapes.model("nature/grass", false)
		tuft.position = Vector3(island.x + (island.width * 0.42) * (1.0 if i % 2 else -1.0), -0.02, middle + (i / 4.0 - 0.5) * island.length * 0.85)
		add_child(tuft)
