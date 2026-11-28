extends Node
## Music and sound effects. Registered as the autoload `Audio`, so the music keeps playing
## through scene reloads (bus crash, restart). See docs/AUDIO_PLAN.md.

## name -> [path, volume_db, start_seconds]. Volumes even out the tracks' loudness.
const MUSIC := {
	&"main": ["res://assets/audio/music/main.mp3", 0.0, 0.0],
	&"ordinary": ["res://assets/audio/music/ordinary.mp3", 0.0, 0.0],
	&"miracle": ["res://assets/audio/music/miracle.mp3", 2.0, 0.0],
	&"apocalypse": ["res://assets/audio/music/apocalypse.mp3", 1.6, 1.4],  # skips 1.4 s of silence
}
const MAIN_LOOP_FROM := 12.0  # the repeat skips the quiet intro
const FADE_SECONDS := 3.0
const SFX_DIR := "res://assets/audio/sfx/"
const LOOPS: Array[StringName] = [&"walnut_roll", &"bus_engine", &"fire_crackle", &"hose_spray"]

var _music := {}  # name -> AudioStreamPlayer
var _level := {}  # name -> fade level 0..1
var _current: StringName = &""
var _sfx := {}    # name -> AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps playing in the pause menu
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for key: StringName in MUSIC:
		var player := AudioStreamPlayer.new()
		player.stream = load(MUSIC[key][0])
		player.bus = &"Music"
		add_child(player)
		_music[key] = player
		_level[key] = 0.0
	var main: AudioStreamMP3 = _music[&"main"].stream
	main.loop = true
	main.loop_offset = MAIN_LOOP_FROM
	for file in ResourceLoader.list_directory(SFX_DIR):
		if file.get_extension() not in ["ogg", "wav"]:
			continue
		var player := AudioStreamPlayer.new()
		player.stream = load(SFX_DIR + file)
		player.bus = &"SFX"
		player.max_polyphony = 4
		var key := StringName(file.get_basename())
		if key in LOOPS:
			if player.stream is AudioStreamWAV:  # the PixelLab clips are WAV, which loop by sample range
				var wav: AudioStreamWAV = player.stream
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = int(wav.get_length() * wav.mix_rate)
			else:
				player.stream.loop = true
		add_child(player)
		_sfx[key] = player
	to_main()


## Fades in real time, so slow motion during a decision does not stretch the fade.
func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.0001)
	for key: StringName in _music:
		var player: AudioStreamPlayer = _music[key]
		_level[key] = move_toward(_level[key], 1.0 if key == _current else 0.0, real_delta / FADE_SECONDS)
		player.volume_db = linear_to_db(maxf(_level[key], 0.0001)) + MUSIC[key][1]
		if _level[key] <= 0.0 and player.playing:
			player.stop()


## Crossfades from whatever plays now into `track` (main, ordinary, miracle or apocalypse).
func play_music(track: StringName) -> void:
	if track == _current or not _music.has(track):
		return
	_current = track
	var player: AudioStreamPlayer = _music[track]
	if not player.playing:
		player.play(MUSIC[track][2])


func to_main() -> void:
	play_music(&"main")


## The main theme flows into the ending's track.
func to_ending(ending: StringName) -> void:
	play_music(ending)


## Back to a clean state on a new run: loops off, main theme on.
func reset() -> void:
	for key in LOOPS:
		loop(key, false)
	to_main()


func sfx(key: StringName) -> void:
	if _sfx.has(key):
		_sfx[key].play()
	else:
		push_warning("Audio: no sound named %s" % key)


func loop(key: StringName, on: bool) -> void:
	if not _sfx.has(key):
		return
	var player: AudioStreamPlayer = _sfx[key]
	if on and not player.playing:
		player.volume_db = 0.0
		player.play()
	elif not on and player.playing:
		player.stop()


## Sets a sound's loudness, 0..1 (the approaching bus).
func volume(key: StringName, amount: float) -> void:
	if _sfx.has(key):
		_sfx[key].volume_db = linear_to_db(maxf(amount, 0.0001))


func is_playing(key: StringName) -> bool:
	return _sfx.has(key) and _sfx[key].playing


func current_music() -> StringName:
	return _current
