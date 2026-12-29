## The player's choices: sound, music and graphics quality.
extends Node

signal changed

enum Quality { LOW, BALANCED, HIGH }

const PATH := "user://settings.cfg"

var sound_on := true:
	set(value):
		sound_on = value
		_apply()
var music_on := true:
	set(value):
		music_on = value
		_apply()
var quality := Quality.HIGH:
	set(value):
		quality = value
		_apply()

var _ready_to_save := false


func _ready() -> void:
	var file := ConfigFile.new()
	file.load(PATH)
	quality = file.get_value("video", "quality", Quality.BALANCED if OS.has_feature("mobile") else Quality.HIGH)
	sound_on = file.get_value("audio", "sound", true)
	music_on = file.get_value("audio", "music", true)
	_ready_to_save = true


## Share of the scenery that is placed.
func scenery_density() -> float:
	return [0.45, 0.75, 1.0][quality]


## Metres at which scenery disappears into the haze.
func view_distance() -> float:
	return [95.0, 120.0, 150.0][quality]


## True on phones without Vulkan, where Godot falls back to OpenGL.
func is_old_renderer() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility"


func shadows_on() -> bool:
	return quality != Quality.LOW


## Real shadows for hundreds of vanaras are too much for phones. The soft round shadows under their feet stay.
func crowd_shadows() -> bool:
	return quality == Quality.HIGH


func glow_on() -> bool:
	return quality != Quality.LOW


func _apply() -> void:
	var viewport := get_viewport()
	if viewport:
		viewport.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][quality]
		viewport.scaling_3d_scale = [0.7, 0.85, 1.0][quality]
	changed.emit()
	if not _ready_to_save:
		return
	var file := ConfigFile.new()
	file.set_value("video", "quality", quality)
	file.set_value("audio", "sound", sound_on)
	file.set_value("audio", "music", music_on)
	file.save(PATH)
