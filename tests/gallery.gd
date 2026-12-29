## Shows characters up close, side by side, at a chosen moment of a movement.
## Set AIM in the environment to look at another height, in metres.
## Run:  godot --path . tests/gallery.tscn -- <picture.jpg> <distance> <character>:<movement>:<seconds>[@degrees] [...]
## For example:  ... -- rama.jpg 5 rama:special:0.8@150 hanuman:idle:0
extends Node3D

const HEIGHT := 2.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var far := args[1].to_float()
	SkyBuilder.apply(load("res://data/themes/kishkindha_forest.tres"), $Environment.environment, $Sun)
	$Environment.environment.fog_enabled = false
	var count := args.size() - 2
	for i in count:
		var wanted := args[i + 2].get_slice("@", 0).split(":")
		var actor := Actor.named(wanted[0], HEIGHT)
		add_child(actor)
		actor.position.x = (i - (count - 1) / 2.0) * far * 0.42
		actor.rotation_degrees.y = args[i + 2].get_slice("@", 1).to_float() if "@" in args[i + 2] else 150.0
		actor.show_moment(wanted[1], wanted[2].to_float())
	var aim := OS.get_environment("AIM").to_float() if OS.has_environment("AIM") else far * 0.27
	$Camera.position = Vector3(0, aim + far * 0.09, far)
	$Camera.look_at(Vector3(0, aim, 0))
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(args[0], 0.92)
	get_tree().quit()
