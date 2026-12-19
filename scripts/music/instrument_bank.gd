class_name InstrumentBank
extends Node

const RATE := 22050
const VOICES := 16

var _cache := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0

func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func play(instrument: String, key: int, volume_db := -4.0) -> void:
	var p := _players[_next]
	_next = (_next + 1) % VOICES
	p.stream = to_wav(samples(instrument, key))
	p.volume_db = volume_db
	p.play()

func samples(instrument: String, key: int) -> PackedFloat32Array:
	var id := "%s:%d" % [instrument, key]
	if not _cache.has(id):
		match instrument:
			"guitar": _cache[id] = _pluck(key, 1.3, 0.996, 3.5)
			"bass": _cache[id] = _pluck(key, 0.9, 0.994, 1.4)
			"drums": _cache[id] = _drum(key)
			"voice": _cache[id] = _voice(key)
			_: _cache[id] = _synth(key)
	return _cache[id]

static func freq(pitch: int) -> float:
	return 440.0 * pow(2.0, (pitch - 69) / 12.0)

static func to_wav(data: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size():
		bytes.encode_s16(i * 2, int(clampf(data[i], -1.0, 1.0) * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	return wav

func _buffer(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(RATE * seconds))
	return out

func _pluck(pitch: int, seconds: float, decay: float, drive: float) -> PackedFloat32Array:
	var out := _buffer(seconds)
	var rng := RandomNumberGenerator.new()
	rng.seed = pitch
	var n := maxi(2, int(round(RATE / freq(pitch))))
	var line := PackedFloat32Array()
	line.resize(n)
	var prev := 0.0
	for i in n:
		prev = lerpf(prev, rng.randf_range(-1.0, 1.0), 0.6)
		line[i] = prev
	for i in out.size():
		var a := line[i % n]
		line[i % n] = (a + line[(i + 1) % n]) * 0.5 * decay
		var fade := minf(1.0, float(out.size() - i) / (RATE * 0.08))
		out[i] = tanh(a * drive) * 0.42 * fade
	return out

func _drum(key: int) -> PackedFloat32Array:
	var seconds: float = [0.35, 0.25, 0.07, 0.35, 0.3, 0.35, 0.45, 1.2][key]
	var out := _buffer(seconds)
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + key
	var phase := 0.0
	var low := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var env := exp(-t * (5.0 / seconds))
		var noise := rng.randf_range(-1.0, 1.0)
		low = lerpf(low, noise, 0.35)
		var hiss := noise - low
		var v := 0.0
		match key:
			0:
				phase += (45.0 + 110.0 * exp(-t * 30.0)) / RATE
				v = sin(phase * TAU) * 0.95
			1:
				phase += 190.0 / RATE
				v = hiss * 0.55 + sin(phase * TAU) * 0.3 * exp(-t * 18.0)
			2, 3:
				v = hiss * 0.35
			4, 5, 6:
				var base: float = [180.0, 135.0, 95.0][key - 4]
				phase += (base + base * 0.6 * exp(-t * 20.0)) / RATE
				v = sin(phase * TAU) * 0.7 + low * 0.1
			7:
				v = hiss * 0.45
		out[i] = v * env
	return out

func _synth(pitch: int) -> PackedFloat32Array:
	var out := _buffer(0.6)
	var f := freq(pitch)
	var a := 0.0
	var b := 0.0
	var low := 0.0
	for i in out.size():
		var t := float(i) / RATE
		a = fposmod(a + f / RATE, 1.0)
		b = fposmod(b + f * 1.006 / RATE, 1.0)
		low = lerpf(low, (a + b - 1.0), 0.12 + 0.4 * exp(-t * 6.0))
		var env := minf(1.0, t / 0.01) * minf(1.0, (0.6 - t) / 0.15)
		out[i] = low * 0.45 * env
	return out

func _voice(pitch: int) -> PackedFloat32Array:
	var out := _buffer(0.7)
	var f := freq(pitch)
	var phase := 0.0
	var harmonics: Array[float] = []
	var h := 1
	while h * f < 3500.0 and h <= 24:
		var hz := h * f
		var gain := exp(-pow((hz - 750.0) / 220.0, 2.0)) + 0.6 * exp(-pow((hz - 1200.0) / 260.0, 2.0)) + 0.12 / h
		harmonics.append(gain / sqrt(float(h)))
		h += 1
	var total := 0.0
	for g in harmonics:
		total += g
	for i in out.size():
		var t := float(i) / RATE
		phase += f * (1.0 + 0.012 * sin(t * TAU * 5.5) * minf(1.0, t * 4.0)) / RATE
		var v := 0.0
		for k in harmonics.size():
			v += sin(phase * TAU * (k + 1)) * harmonics[k]
		var env := minf(1.0, t / 0.05) * minf(1.0, (0.7 - t) / 0.18)
		out[i] = v / total * 0.8 * env
	return out
