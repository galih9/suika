extends Node

## Synthesizes lightweight in-memory PCM SFX and plays them via a fixed player pool.

const SAMPLE_RATE := 22050
const POOL_SIZE := 6

## Combo splash: an mp3 asset, played with a chance so it stays special.
const SPLASH_COMBO_PATH := "res://assets/audio/splash_combo.mp3"
## Smallest combo (merges in quick succession) that can splash.
const SPLASH_MIN_COMBO := 2
## Never splash again within this many seconds (the clip is ~1.7s long).
const SPLASH_COOLDOWN := 1.2
const SPLASH_VOLUME_DB := -2.0

## Landing thuds: one of these plays (at random) when a dropped fruit first hits something.
const LAND_SOUND_PATHS: Array[String] = ["res://assets/audio/fall_1.mp3", "res://assets/audio/fall_2.mp3"]
## Seconds of near-silence to skip at the start of each landing clip, so the thud is on time.
const LAND_SOUND_OFFSETS: Array[float] = [0.0, 0.12]
const LAND_VOLUME_DB := -5.0
## Don't start a new landing sound if one started this recently (avoids a wall of thuds).
const LAND_MIN_INTERVAL := 0.07
const LAND_PLAYER_COUNT := 3

const TOAST_SOUND_PATH := "res://assets/audio/toast.mp3"
const IMPORTANT_TOAST_SOUND_PATH := "res://assets/audio/important_toast.mp3"
const TOAST_VOLUME_DB := -3.0
## Several normal toasts appearing together only chime once.
const TOAST_MIN_INTERVAL := 0.35

## The island's theme and one loop per mini-game (the loop points are inside the WAVs).
const MUSIC_PATHS := {
	GameMode.Mode.MERGE: "res://assets/audio/sunny_nap_loop.wav",
	GameMode.Mode.NORMAL: "res://assets/audio/music/fruit_drop_loop.wav",
	GameMode.Mode.FRENZY: "res://assets/audio/music/frenzy_loop.wav",
	GameMode.Mode.SLASH: "res://assets/audio/music/slash_loop.wav",
	GameMode.Mode.SKEWER: "res://assets/audio/music/skewer_loop.wav",
	GameMode.Mode.JUMBLE: "res://assets/audio/music/jumble_loop.wav",
	GameMode.Mode.BASKET: "res://assets/audio/music/basket_loop.wav",
	GameMode.Mode.CAKE: "res://assets/audio/music/cake_loop.wav",
	GameMode.Mode.CAFE: "res://assets/audio/music/cafe_loop.wav",
	GameMode.Mode.BOAT: "res://assets/audio/music/boat_loop.wav",
	GameMode.Mode.DANCE: "res://assets/audio/music/festival_dance_loop.wav",
	GameMode.Mode.DJ: "res://assets/audio/music/festival_dj_loop.wav",
	GameMode.Mode.BAND: "res://assets/audio/music/festival_band_loop.wav",
	GameMode.Mode.GUARD: "res://assets/audio/music/harvest_guard_loop.wav",
	GameMode.Mode.WHACK: "res://assets/audio/music/harvest_whack_loop.wav",
	GameMode.Mode.SIP: "res://assets/audio/music/harvest_sip_loop.wav",
	GameMode.Mode.SKI: "res://assets/audio/music/ski_loop.wav",
	GameMode.Mode.ICE_HOLES: "res://assets/audio/music/ski_ice_holes_loop.wav",
	GameMode.Mode.IGLOO: "res://assets/audio/music/ski_igloo_loop.wav",
	GameMode.Mode.COCO: "res://assets/audio/music/summer_coco_loop.wav",
	GameMode.Mode.HOOK: "res://assets/audio/music/summer_hook_loop.wav",
	GameMode.Mode.SHOOTER: "res://assets/audio/music/summer_shoot_loop.wav",
	GameMode.Mode.PYRAMID: "res://assets/audio/music/desert_pyramid_loop.wav",
	GameMode.Mode.CARAVAN: "res://assets/audio/music/desert_caravan_loop.wav",
	GameMode.Mode.DIG: "res://assets/audio/music/desert_dig_loop.wav",
	GameMode.Mode.GHOST: "res://assets/audio/music/manor_ghost_loop.wav",
	GameMode.Mode.MAZE: "res://assets/audio/music/manor_maze_loop.wav",
	GameMode.Mode.POUR: "res://assets/audio/music/manor_pour_loop.wav",
	GameMode.Mode.POTIONS: "res://assets/audio/music/castle_potion_loop.wav",
}
## The sound of each weather over the island: its loop, how loud, and its pitch.
const WEATHER_SOUNDS := {
	MergeWeather.Kind.RAIN: ["res://assets/audio/weather/rain_loop.wav", -15.0, 1.15],
	MergeWeather.Kind.STORM: ["res://assets/audio/weather/rain_loop.wav", -7.0, 0.8],
	MergeWeather.Kind.SAND: ["res://assets/audio/weather/wind_loop.wav", -8.0, 1.0],
	MergeWeather.Kind.SNOW: ["res://assets/audio/weather/wind_loop.wav", -19.0, 0.7],
	MergeWeather.Kind.LEAVES: ["res://assets/audio/weather/wind_loop.wav", -16.0, 1.2],
}
const THUNDER_PATH := "res://assets/audio/weather/thunder.wav"
const WEATHER_FADE := 1.2
const NO_MUSIC := -1
const MUSIC_VOLUME_DB := 0.0
const MUSIC_SILENT_DB := -50.0
const MUSIC_FADE_IN := 0.8
const MUSIC_FADE_OUT := 0.4

var _players: Array[AudioStreamPlayer] = []
var _next_player_idx: int = 0

var _stream_drop: AudioStreamWAV
var _stream_merge: AudioStreamWAV
var _stream_click: AudioStreamWAV
var _stream_game_over: AudioStreamWAV
var _stream_bomb_explode: AudioStreamWAV
var _stream_nuclear_explode: AudioStreamWAV
var _stream_concrete_crush: AudioStreamWAV
var _stream_sticky: AudioStreamWAV
var _stream_charged_bounce: AudioStreamWAV
var _stream_shadow_split: AudioStreamWAV
var _stream_wave_clear: AudioStreamWAV
var _stream_unlock: AudioStreamWAV
var _stream_pop: AudioStreamWAV
var _stream_whoosh: AudioStreamWAV
var _stream_slice: AudioStreamWAV
var _stream_heart_loss: AudioStreamWAV
var _stream_splash: AudioStreamWAV
var _stream_throw: AudioStreamWAV
var _stream_splat: AudioStreamWAV
var _stream_squeak: AudioStreamWAV
var _stream_clang: AudioStreamWAV
var _stream_scratch: AudioStreamWAV
var _last_ms := {}  # Sound -> when it last started, for those that come in crowds (see _play_spaced).
var _last_whoosh_ms: int = -100000
var _stream_splash_combo: AudioStream
var _splash_player: AudioStreamPlayer
var _last_splash_ms: int = -100000
var _rng := RandomNumberGenerator.new()
var _land_streams: Array[AudioStream] = []
var _land_offsets: Array[float] = []
var _land_players: Array[AudioStreamPlayer] = []
var _next_land_player: int = 0
var _last_land_ms: int = -100000
var _stream_toast: AudioStream
var _stream_important_toast: AudioStream
var _toast_player: AudioStreamPlayer
var _important_toast_player: AudioStreamPlayer
var _last_toast_ms: int = -100000
## The island has its own player, so its theme can wait, paused, while a mini-game's loop plays.
var _island_player: AudioStreamPlayer
var _game_player: AudioStreamPlayer
var _weather_player: AudioStreamPlayer
var _thunder_player: AudioStreamPlayer
var _weather: int = MergeWeather.Kind.CLEAR
var _weather_tween: Tween
var _music_tweens := {}  # AudioStreamPlayer -> Tween
## The mode whose music belongs on screen now (also while the music is off), or NO_MUSIC.
var _music_mode: int = NO_MUSIC
var _latency := -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_build_streams()
	_build_player_pool()
	_stream_splash_combo = _load_audio(SPLASH_COMBO_PATH)
	# Own player so the long splash never gets cut off by the round-robin SFX pool.
	_splash_player = AudioStreamPlayer.new()
	_splash_player.bus = &"Master"
	_splash_player.volume_db = SPLASH_VOLUME_DB
	add_child(_splash_player)
	_build_asset_sounds()
	_island_player = _make_player(MUSIC_SILENT_DB)
	_island_player.stream = _load_audio(MUSIC_PATHS[GameMode.Mode.MERGE])
	_game_player = _make_player(MUSIC_SILENT_DB)
	_weather_player = _make_player(MUSIC_SILENT_DB)
	_thunder_player = _make_player(0.0)
	SaveManager.sfx_enabled_changed.connect(func(_enabled: bool) -> void: _refresh_weather())
	SaveManager.music_enabled_changed.connect(func(_enabled: bool) -> void: _refresh_music())


func _exit_tree() -> void:
	for player in [_island_player, _game_player, _weather_player, _thunder_player]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	for player in _players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	_players.clear()
	_stream_drop = null
	_stream_merge = null
	_stream_click = null
	_stream_game_over = null
	_stream_bomb_explode = null
	_stream_nuclear_explode = null
	_stream_concrete_crush = null
	_stream_sticky = null
	_stream_charged_bounce = null
	_stream_shadow_split = null
	_stream_wave_clear = null
	_stream_unlock = null
	_stream_pop = null
	_stream_whoosh = null
	_stream_slice = null
	_stream_heart_loss = null
	_stream_splash = null
	_stream_throw = null
	_stream_splat = null
	_stream_squeak = null
	_stream_clang = null
	_stream_scratch = null
	_stream_splash_combo = null
	_land_streams.clear()
	_stream_toast = null
	_stream_important_toast = null


func _build_player_pool() -> void:
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = &"Master"
		add_child(player)
		_players.append(player)


func _build_streams() -> void:
	_stream_drop = _synth_tone(420.0, 210.0, 0.11, 0.35)
	_stream_merge = _synth_chime([523.25, 659.25], 0.16, 0.40)
	_stream_click = _synth_tone(780.0, 620.0, 0.06, 0.25)
	_stream_game_over = _synth_chime([392.0, 329.63, 261.63], 0.36, 0.35)
	_stream_bomb_explode = _synth_explosion(180.0, 42.0, 0.34, 0.48, 0.55)
	_stream_nuclear_explode = _synth_explosion(240.0, 32.0, 0.52, 0.54, 0.65)
	_stream_concrete_crush = _synth_explosion(140.0, 55.0, 0.16, 0.42, 0.45)
	_stream_sticky = _synth_tone(260.0, 480.0, 0.09, 0.28)
	_stream_charged_bounce = _synth_chime([740.0, 1046.5], 0.10, 0.30)
	_stream_shadow_split = _synth_chime([440.0, 587.33, 880.0], 0.14, 0.30)
	_stream_wave_clear = _synth_chime([523.25, 659.25, 783.99, 1046.5], 0.24, 0.34)
	_stream_unlock = _synth_chime([659.25, 783.99, 1046.5, 1318.5], 0.11, 0.34)
	_stream_pop = _synth_tone(520.0, 900.0, 0.07, 0.26)
	_stream_whoosh = _synth_explosion(920.0, 340.0, 0.11, 0.24, 0.72)
	_stream_slice = _synth_slice(0.13, 0.40)
	_stream_heart_loss = _synth_chime([330.0, 220.0], 0.22, 0.36)
	_stream_splash = _synth_explosion(260.0, 90.0, 0.42, 0.42, 0.88)
	_stream_throw = _synth_tone(300.0, 620.0, 0.08, 0.12)
	_stream_splat = _synth_explosion(230.0, 80.0, 0.12, 0.26, 0.6)
	_stream_squeak = _synth_chime([1568.0, 2093.0, 1318.5], 0.16, 0.16)
	_stream_clang = _synth_chime([1244.5, 1864.7], 0.3, 0.22)
	_stream_scratch = _synth_slice(0.1, 0.2)


func _synth_tone(start_hz: float, end_hz: float, duration: float, volume: float) -> AudioStreamWAV:
	var sample_count := int(duration * float(SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	var phase := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var freq := lerpf(start_hz, end_hz, t)
		var env := (1.0 - t) * (1.0 - t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var sample := sin(phase) * env * volume
		var val := clampi(int(sample * 32767.0), -32768, 32767)
		pcm.encode_s16(i * 2, val)
	return _wrap_wav(pcm)


func _synth_chime(notes: Array[float], duration: float, volume: float) -> AudioStreamWAV:
	var sample_count := int(duration * float(SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	var note_count := maxi(notes.size(), 1)
	var phase := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var note_idx := mini(int(t * float(note_count)), note_count - 1)
		var local_t := fmod(t * float(note_count), 1.0)
		var freq := notes[note_idx]
		var env := sin(minf(local_t * 6.0, 1.0) * PI * 0.5) * (1.0 - local_t * 0.75)
		phase += TAU * freq / float(SAMPLE_RATE)
		var sample := (sin(phase) * 0.8 + sin(phase * 2.0) * 0.2) * env * volume
		var val := clampi(int(sample * 32767.0), -32768, 32767)
		pcm.encode_s16(i * 2, val)
	return _wrap_wav(pcm)


func _synth_explosion(start_hz: float, end_hz: float, duration: float, volume: float, noise_mix: float) -> AudioStreamWAV:
	var sample_count := int(duration * float(SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var phase := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var freq := lerpf(start_hz, end_hz, minf(t * 1.4, 1.0))
		var env := (1.0 - t) * (1.0 - t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var boom := sin(phase)
		var noise := rng.randf_range(-1.0, 1.0)
		var sample := lerpf(boom, noise, noise_mix) * env * volume
		var val := clampi(int(sample * 32767.0), -32768, 32767)
		pcm.encode_s16(i * 2, val)
	return _wrap_wav(pcm)


func _synth_slice(duration: float, volume: float) -> AudioStreamWAV:
	var sample_count := int(duration * float(SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var phase := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var freq := lerpf(1350.0, 380.0, pow(t, 0.7))
		var env := (1.0 - t) * (1.0 - t * 0.4)
		phase += TAU * freq / float(SAMPLE_RATE)
		var tone := sin(phase)
		var crisp := rng.randf_range(-1.0, 1.0) * (1.0 - minf(t * 2.4, 1.0))
		var sample := (tone * 0.65 + crisp * 0.35) * env * volume
		var val := clampi(int(sample * 32767.0), -32768, 32767)
		pcm.encode_s16(i * 2, val)
	return _wrap_wav(pcm)


func _wrap_wav(pcm: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	return stream


func _play_stream(stream: AudioStream, pitch: float = 1.0) -> void:
	if not SaveManager.is_sfx_enabled() or stream == null or _players.is_empty():
		return
	var player := _players[_next_player_idx]
	_next_player_idx = (_next_player_idx + 1) % _players.size()
	player.stop()
	player.stream = stream
	player.pitch_scale = pitch
	player.play()


func play_drop() -> void:
	_play_stream(_stream_drop, randf_range(0.96, 1.04))


func play_merge(level: int) -> void:
	_play_stream(_stream_merge, 0.85 + float(level) * 0.08)


func play_click() -> void:
	_play_stream(_stream_click, 1.0)


## Set while a run ends with a win and the player goes straight home.
var skip_game_over := false


func play_game_over() -> void:
	if skip_game_over:
		return
	_play_stream(_stream_game_over, 1.0)


func play_bomb_explode() -> void:
	_play_stream(_stream_bomb_explode, randf_range(0.95, 1.05))


func play_nuclear_explode() -> void:
	_play_stream(_stream_nuclear_explode, randf_range(0.96, 1.04))


func play_concrete_crush() -> void:
	_play_stream(_stream_concrete_crush, randf_range(0.92, 1.08))


func play_sticky() -> void:
	_play_stream(_stream_sticky, randf_range(0.94, 1.08))


func play_charged_bounce() -> void:
	_play_stream(_stream_charged_bounce, randf_range(0.95, 1.12))


func play_shadow_split() -> void:
	_play_stream(_stream_shadow_split, randf_range(0.95, 1.06))


func play_wave_clear() -> void:
	_play_stream(_stream_wave_clear, 1.0)


## Sparkly arpeggio for discovering a brand-new fruit.
func play_unlock() -> void:
	_play_stream(_stream_unlock)


## Short bubbly pop for UI moments (toasts, fruit guide pop).
func play_pop(pitch: float = 1.0) -> void:
	_play_stream(_stream_pop, pitch)


func play_whoosh() -> void:
	if not SaveManager.is_sfx_enabled():
		return
	var now := Time.get_ticks_msec()
	if now - _last_whoosh_ms < 160:
		return
	_last_whoosh_ms = now
	_play_stream(_stream_whoosh, randf_range(0.92, 1.12))


func play_slice(combo: int = 1) -> void:
	_play_stream(_stream_slice, 0.96 + 0.06 * float(mini(maxi(combo - 1, 0), 6)))


func play_heart_loss() -> void:
	_play_stream(_stream_heart_loss, 1.0)


## Something falls into the water.
func play_splash() -> void:
	_play_stream(_stream_splash, randf_range(0.92, 1.05))


## A paw slaps the water: the splash, short and high.
func play_paddle() -> void:
	_play_stream(_stream_splash, randf_range(2.1, 2.6))


## The sounds of Protect the Fruit and Whack-a-Rat. Many can come at once, so each only starts again after a moment.
func play_throw(pitch: float) -> void:
	_play_spaced(_stream_throw, pitch * randf_range(0.94, 1.06), 90)


func play_splat(pitch: float) -> void:
	_play_spaced(_stream_splat, pitch * randf_range(0.92, 1.1), 90)


## A rat is beaten.
func play_squeak(pitch: float) -> void:
	_play_spaced(_stream_squeak, pitch * randf_range(0.94, 1.08), 60)


## A cooking pot flies off.
func play_clang() -> void:
	_play_spaced(_stream_clang, randf_range(0.95, 1.05), 60)


func play_scratch() -> void:
	_play_spaced(_stream_scratch, randf_range(1.1, 1.3), 180)


func _play_spaced(stream: AudioStream, pitch: float, gap_ms: int) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last_ms.get(stream, -100000)) < gap_ms:
		return
	_last_ms[stream] = now
	_play_stream(stream, pitch)


# --- Asset-based sounds -----------------------------------------------------------------------

## Loads an imported audio asset; falls back to reading a raw .mp3 so it still works before
## the editor has imported the file.
func _load_audio(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		var stream := load(path) as AudioStream
		if stream != null:
			return stream
	if path.get_extension().to_lower() == "mp3" and FileAccess.file_exists(path):
		var mp3 := AudioStreamMP3.new()
		mp3.data = FileAccess.get_file_as_bytes(path)
		return mp3
	push_warning("AudioManager: could not load " + path)
	return null


## Chance that a merge at this combo count splashes: x2 30%, x3 45%, x4 60%, x5 75%, x6+ 85%.
static func get_splash_chance(combo: int) -> float:
	if combo < SPLASH_MIN_COMBO:
		return 0.0
	return clampf(0.3 + 0.15 * float(combo - SPLASH_MIN_COMBO), 0.0, 0.85)


## Call on every merge with the current combo count. Plays the splash only sometimes
## (chance grows with the combo, plus a cooldown). Returns true if it played.
func try_play_combo_splash(combo: int) -> bool:
	if _stream_splash_combo == null or not SaveManager.is_sfx_enabled():
		return false
	var chance := get_splash_chance(combo)
	if chance <= 0.0:
		return false
	var now := Time.get_ticks_msec()
	if now - _last_splash_ms < int(SPLASH_COOLDOWN * 1000.0):
		return false
	if _rng.randf() >= chance:
		return false
	_last_splash_ms = now
	_splash_player.stream = _stream_splash_combo
	# Slight random pitch so repeated splashes don't sound identical.
	_splash_player.pitch_scale = _rng.randf_range(0.94, 1.08)
	_splash_player.play()
	return true


func _build_asset_sounds() -> void:
	for i in range(LAND_SOUND_PATHS.size()):
		var stream := _load_audio(LAND_SOUND_PATHS[i])
		if stream != null:
			_land_streams.append(stream)
			_land_offsets.append(LAND_SOUND_OFFSETS[i] if i < LAND_SOUND_OFFSETS.size() else 0.0)
	for i in range(LAND_PLAYER_COUNT):
		_land_players.append(_make_player(LAND_VOLUME_DB))

	_stream_toast = _load_audio(TOAST_SOUND_PATH)
	_stream_important_toast = _load_audio(IMPORTANT_TOAST_SOUND_PATH)
	_toast_player = _make_player(TOAST_VOLUME_DB)
	_important_toast_player = _make_player(TOAST_VOLUME_DB)


func _make_player(volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = &"Master"
	player.volume_db = volume_db
	add_child(player)
	return player


## Thud when a dropped fruit first lands. Bigger fruits sound deeper and a bit louder.
func play_fruit_land(level: int) -> void:
	if _land_streams.is_empty() or not SaveManager.is_sfx_enabled():
		return
	var now := Time.get_ticks_msec()
	if now - _last_land_ms < int(LAND_MIN_INTERVAL * 1000.0):
		return
	_last_land_ms = now
	var idx := _rng.randi_range(0, _land_streams.size() - 1)
	var t := clampf(float(level) / 14.0, 0.0, 1.0)
	var player := _land_players[_next_land_player]
	_next_land_player = (_next_land_player + 1) % _land_players.size()
	player.stream = _land_streams[idx]
	player.volume_db = LAND_VOLUME_DB + lerpf(-4.0, 2.0, t)
	player.pitch_scale = lerpf(1.15, 0.85, t) * _rng.randf_range(0.95, 1.05)
	player.play(_land_offsets[idx])


## Chime for a toast. Important ones (new fruit, new best...) use the bigger jingle.
func play_toast(important: bool = false) -> void:
	if not SaveManager.is_sfx_enabled():
		return
	if important:
		if _stream_important_toast != null:
			_important_toast_player.stream = _stream_important_toast
			_important_toast_player.play()
		return
	var now := Time.get_ticks_msec()
	if _stream_toast == null or now - _last_toast_ms < int(TOAST_MIN_INTERVAL * 1000.0):
		return
	# Don't talk over the important jingle.
	if _important_toast_player.playing:
		return
	_last_toast_ms = now
	_toast_player.stream = _stream_toast
	_toast_player.play()


# --- Weather ----------------------------------------------------------------------------------

## The sound of the weather (a MergeWeather.Kind) while the island is open; CLEAR fades it out. It's an
## effect, so the Sound button switches it.
func play_weather(kind: int) -> void:
	_weather = kind
	_refresh_weather()


## Thunder after lightning; `far` goes from 0 (right here) to 1.
func play_thunder(far: float) -> void:
	if not SaveManager.is_sfx_enabled():
		return
	_thunder_player.stream = _load_audio(THUNDER_PATH)
	_thunder_player.volume_db = lerpf(-3.0, -11.0, far)
	_thunder_player.pitch_scale = lerpf(1.05, 0.78, far)
	_thunder_player.play()


func _refresh_weather() -> void:
	if _weather_tween != null:
		_weather_tween.kill()
	if _weather == MergeWeather.Kind.CLEAR or not SaveManager.is_sfx_enabled():
		_thunder_player.stop()
		if _weather_player.playing:
			_weather_tween = create_tween()
			_weather_tween.tween_property(_weather_player, "volume_db", MUSIC_SILENT_DB, MUSIC_FADE_OUT)
			_weather_tween.tween_callback(_weather_player.stop)
		return
	var sound: Array = WEATHER_SOUNDS[_weather]
	var loop := _load_audio(sound[0]) as AudioStreamWAV
	if loop == null:
		return
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * float(loop.mix_rate))
	if _weather_player.stream != loop or not _weather_player.playing:
		_weather_player.stream = loop
		_weather_player.volume_db = -30.0
		_weather_player.play()
	_weather_player.pitch_scale = sound[2]
	_weather_tween = create_tween()
	_weather_tween.tween_property(_weather_player, "volume_db", sound[1], WEATHER_FADE)


# --- Music ------------------------------------------------------------------------------------

## Fades in the music of a mode. The island theme carries on from where it was when the player
## last left; a mini-game's loop starts from the top.
func play_music(mode: GameMode.Mode) -> void:
	_music_mode = mode
	if mode != GameMode.Mode.MERGE:
		_game_player.stop()
		_game_player.volume_db = MUSIC_SILENT_DB
		_game_player.pitch_scale = 1.0
		_game_player.stream = _load_audio(MUSIC_PATHS[mode])
	_refresh_music()


## Fades the music of a mode out. Does nothing when another mode's music took over already.
func stop_music(mode: GameMode.Mode) -> void:
	if _music_mode == mode:
		_music_mode = NO_MUSIC
		_refresh_music()


## For games that go along with their song: the second of the loop being heard right now, or -1 when
## it isn't playing.
func music_position() -> float:
	if not SaveManager.is_music_enabled() or not _game_player.playing or _game_player.stream_paused:
		return -1.0
	var since := (AudioServer.get_time_since_last_mix() - music_latency()) * _game_player.pitch_scale
	return maxf(_game_player.get_playback_position() + since, 0.0)


## Seconds from playing a sound to hearing it. Asked for once: it's slow to look up.
func music_latency() -> float:
	if _latency < 0.0:
		_latency = clampf(AudioServer.get_output_latency(), 0.0, 0.4)
	return _latency


func seek_music(to: float) -> void:
	if _game_player.playing:
		_game_player.seek(to)


## Plays a mini-game's song faster (and a little higher). A new song starts at 1.
func set_music_speed(speed: float) -> void:
	_game_player.pitch_scale = speed


## The Music button decides; the Sound button is for the effects only.
func _refresh_music() -> void:
	var on := SaveManager.is_music_enabled()
	_fade_player(_island_player, on and _music_mode == GameMode.Mode.MERGE)
	_fade_player(_game_player, on and _music_mode != GameMode.Mode.MERGE and _music_mode != NO_MUSIC)


func _fade_player(player: AudioStreamPlayer, audible: bool) -> void:
	if player == null or player.stream == null:
		return
	var old: Tween = _music_tweens.get(player)
	if old != null and old.is_valid():
		old.kill()
	if audible:
		player.stream_paused = false
		if not player.playing:
			player.play()
		var fade_in := create_tween()
		fade_in.tween_property(player, "volume_db", MUSIC_VOLUME_DB, MUSIC_FADE_IN) \
				.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		_music_tweens[player] = fade_in
	elif player.playing:
		var fade_out := create_tween()
		fade_out.tween_property(player, "volume_db", MUSIC_SILENT_DB, MUSIC_FADE_OUT)
		fade_out.tween_callback(func() -> void: player.stream_paused = true)
		_music_tweens[player] = fade_out
