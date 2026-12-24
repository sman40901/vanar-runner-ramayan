## The picture behind the menu: Hanuman among misty cliffs.
class_name MenuBackdrop
extends Node3D

const HERO_SIZE := 5.8
const HERO_AT := Vector3(1.0, -2.6, -31)

@export var world: LevelWorld
@export var camera: Camera3D

var _hero: Figure
var _time := 0.0


func show_place(level: LevelData) -> void:
	world.build(level)
	_hero = Figure.new(ModelLibrary.mesh("characters/hanuman_standing"), HERO_SIZE, 0.03)
	_hero.position = HERO_AT
	_hero.rotation.y = PI - 0.18
	add_child(_hero)
	var light := OmniLight3D.new()   # brightens his face under the crown
	light.position = HERO_AT + Vector3(-4, 9, 13)
	light.light_color = Color("ffe0b0")
	light.light_energy = 6.0
	light.omni_range = 20.0
	add_child(light)
	for cliff: Array in [[Vector3(-10.6, -3, -33), 1.9, 0.0], [Vector3(13.0, -3, -29), 1.8, 2.0], [Vector3(1.0, -14.6, -33), 1.35, 1.0]]:
		var rock := Shapes.model("nature/cliff")
		rock.position = cliff[0]
		rock.scale = Vector3.ONE * float(cliff[1])
		rock.rotation.y = cliff[2]
		add_child(rock)
	var quad := QuadMesh.new()
	for patch: Array in [[Vector3(-5, -0.5, -27), 17.0], [Vector3(5, -1, -26), 18.0], [Vector3(9, 1, -28), 14.0], [Vector3(0, -1.5, -24), 18.0]]:
		var mist := Shapes.instance(quad, ModelLibrary.material("mist"), false)
		mist.position = patch[0]
		mist.scale = Vector3(patch[1], patch[1] * 0.45, 1)
		add_child(mist)


func _process(delta: float) -> void:
	_time += delta
	var size := get_viewport().get_visible_rect().size
	var tall := size.x / size.y < 0.75
	camera.fov = 58.0 if tall else 46.0
	camera.position = Vector3(sin(_time * 0.12) * 0.7, 3.1, 10)
	camera.look_at(camera.position + Vector3(-camera.position.x * 0.03, -0.235 if tall else -0.2, -1.0))   # looks down a little, so the hero stands above the level list
	if _hero:
		_hero.set_pose(sin(_time * 0.9) * 0.12, 0.12, 0.0)
