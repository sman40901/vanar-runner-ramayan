## Plays sound effects and music by name.
extends Node

const EFFECTS_FOLDER := "res://assets/audio/sfx/%s.wav"
const VOICES := 10
const MUSIC_VOLUME_DB := -13.0

var _effects := {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _music := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	add_child(_music)
	Settings.changed.connect(_apply_settings)


func play(effect: StringName, volume_db := 0.0, pitch_spread := 0.0) -> void:
	if not Settings.sound_on:
		return
	if effect not in _effects:
		_effects[effect] = load(EFFECTS_FOLDER % effect)
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = _effects[effect]
	voice.volume_db = volume_db
	voice.pitch_scale = randf_range(1.0 - pitch_spread, 1.0 + pitch_spread)
	voice.play()


func play_music(track: AudioStream) -> void:
	if _music.stream == track and _music.playing:
		return
	if track is AudioStreamOggVorbis:
		track.loop = true
	_music.stream = track
	_music.volume_db = MUSIC_VOLUME_DB
	if track:
		_music.play()
	_apply_settings()


func _apply_settings() -> void:
	_music.stream_paused = not Settings.music_on
