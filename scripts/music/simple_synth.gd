extends Node

@export var sample_rate: int = 22050
@export var buffer_length: float = 0.25

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _active_notes: Array[Dictionary] = []

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = sample_rate
	generator.buffer_length = buffer_length
	_player.stream = generator
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

func play_midi_note(pitch: int, duration: float = 0.25, velocity: float = 0.7) -> void:
	var frequency := 440.0 * pow(2.0, (float(pitch) - 69.0) / 12.0)
	_active_notes.append({
		"frequency": frequency,
		"remaining": maxf(0.03, duration),
		"total": maxf(0.03, duration),
		"velocity": clampf(velocity, 0.0, 1.0),
		"phase": 0.0
	})

func _process(_delta: float) -> void:
	if _playback == null:
		return
	var frames := _playback.get_frames_available()
	for _frame in range(frames):
		var sample := 0.0
		for n in range(_active_notes.size() - 1, -1, -1):
			var note: Dictionary = _active_notes[n]
			var phase := float(note.phase)
			var remaining := float(note.remaining)
			var total := float(note.total)
			var envelope := minf(1.0, remaining / minf(0.04, total))
			sample += sin(phase * TAU) * float(note.velocity) * 0.12 * envelope
			phase += float(note.frequency) / float(sample_rate)
			if phase >= 1.0:
				phase -= 1.0
			remaining -= 1.0 / float(sample_rate)
			if remaining <= 0.0:
				_active_notes.remove_at(n)
			else:
				note.phase = phase
				note.remaining = remaining
				_active_notes[n] = note
		sample = clampf(sample, -0.95, 0.95)
		_playback.push_frame(Vector2(sample, sample))
