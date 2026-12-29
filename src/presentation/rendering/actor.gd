## A single rigged character with his own movements, such as Ram, a boss or the commander.
## Movements are not played by themselves: whoever owns the actor says which moment to show, so he can never get out of step with the rules.
class_name Actor
extends Node3D

const MODEL := "res://assets/models/cast/%s.glb"

var _player: AnimationPlayer


## Stands `height` metres tall and faces away from the camera (-Z).
func _init(scene: PackedScene, height: float) -> void:
	var figure := scene.instantiate() as Node3D
	var body := figure.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	_player = figure.find_children("*", "AnimationPlayer", true, false)[0]
	_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var skin := body.mesh.surface_get_material(0) as BaseMaterial3D
	skin.rim_enabled = true
	skin.rim = 0.35
	skin.rim_tint = 0.6
	figure.scale = Vector3.ONE * (height / body.mesh.get_aabb().size.y)
	figure.rotation.y = PI
	add_child(figure)


## For example Actor.named("rama", 3.2).
static func named(character: String, height: float) -> Actor:
	return Actor.new(load(MODEL % character), height)


## Makes him brighter than he was painted.
func brighten(times: float) -> void:
	var body := find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var skin := body.mesh.surface_get_material(0).duplicate() as BaseMaterial3D
	skin.albedo_color = Color(times, times, times)
	body.material_override = skin


## Shows one moment of a movement, in seconds.
func show_moment(movement: StringName, seconds: float) -> void:
	if _player.current_animation != movement:
		_player.play(movement)
	_player.seek(minf(seconds, length_of(movement) - 0.001), true)


## Shows a movement that repeats for ever.
func show_loop(movement: StringName, seconds: float) -> void:
	show_moment(movement, fposmod(seconds, length_of(movement)))


func length_of(movement: StringName) -> float:
	return _player.get_animation(movement).length
