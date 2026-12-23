extends SceneTree

## Makes the weather sounds of the Merge island: a rain loop, a wind loop and a clap of thunder.
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_weather_sounds.gd
## Output goes to res://assets/audio/weather/. Files that already exist are left alone.

const DIR := "res://assets/audio/weather/"
const RATE := 22050

var _rng := RandomNumberGenerator.new()


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_rng.seed = 2026
	_save("rain_loop.wav", _looped(_rain(5.0), 0.8), 0.5)
	_save("wind_loop.wav", _looped(_wind(9.0), 1.2), 0.6)
	_save("thunder.wav", _thunder(3.6), 0.9)
	quit()


## A soft hiss with the patter of single drops in it.
func _rain(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	var low := 0.0
	var lower := 0.0
	for i in range(out.size()):
		var n := _rng.randf_range(-1.0, 1.0)
		low += (n - low) * 0.45
		lower += (low - lower) * 0.06
		out[i] = (low - lower) * 0.35
	for d in range(int(seconds * 90.0)):
		var at := _rng.randi_range(0, out.size() - 1)
		var hz := _rng.randf_range(900.0, 3200.0)
		var loud := pow(_rng.randf(), 3.0) * 0.5
		for i in range(int(0.018 * RATE)):
			if at + i < out.size():
				var t := float(i) / (0.018 * RATE)
				out[at + i] += sin(TAU * hz * float(i) / RATE) * loud * (1.0 - t) * (1.0 - t)
	return out


## Noise through a narrow filter that wanders up and down, which is what makes wind howl.
func _wind(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	var low := 0.0
	var band := 0.0
	var hiss := 0.0
	for i in range(out.size()):
		var t := float(i) / RATE
		var gust := 0.5 + 0.28 * sin(TAU * t / 4.1) + 0.22 * sin(TAU * t / 1.7 + 1.0)
		var f := 2.0 * sin(PI * lerpf(240.0, 720.0, gust) / RATE)
		var n := _rng.randf_range(-1.0, 1.0)
		low += f * band
		band += f * (n - low - 0.16 * band)
		hiss += (n - hiss) * 0.3
		out[i] = band * 0.22 * (0.35 + 0.65 * gust) + hiss * 0.13 * gust
	return out


## A crack, then a rumble that rolls away.
func _thunder(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	var low := 0.0
	var lower := 0.0
	for i in range(out.size()):
		var t := float(i) / RATE
		var n := _rng.randf_range(-1.0, 1.0)
		low += (n - low) * lerpf(0.11, 0.025, minf(t / 1.2, 1.0))
		lower += (low - lower) * 0.3
		var roll := 0.62 + 0.38 * sin(TAU * t * 1.9 + 2.0 * sin(TAU * t * 0.7))
		var fade := minf(t / 0.02, 1.0) * pow(1.0 - t / seconds, 1.6)
		out[i] = lower * 4.0 * roll * fade + n * 0.22 * exp(-t * 16.0) * minf(t / 0.004, 1.0)
	return out


## Fades the tail into the start, so the loop has no seam.
func _looped(raw: PackedFloat32Array, blend: float) -> PackedFloat32Array:
	var n := int(blend * RATE)
	var out := raw.slice(0, raw.size() - n)
	for i in range(n):
		var t := float(i) / n
		out[i] = raw[i] * sqrt(t) + raw[raw.size() - n + i] * sqrt(1.0 - t)
	return out


func _save(file: String, sound: PackedFloat32Array, peak: float) -> void:
	if FileAccess.file_exists(DIR + file):
		print("kept ", file)
		return
	var top := 0.001
	for v in sound:
		top = maxf(top, absf(v))
	var pcm := PackedByteArray()
	pcm.resize(sound.size() * 2)
	for i in range(sound.size()):
		pcm.encode_s16(i * 2, int(sound[i] / top * peak * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = pcm
	wav.save_to_wav(ProjectSettings.globalize_path(DIR + file))
	print("made ", file)
