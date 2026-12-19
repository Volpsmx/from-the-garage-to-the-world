extends Sprite2D

@export var flicker_chance: float = 0.01
@export var pulse: float = 0.05
@export var pulse_speed: float = 3.0
var _flicker_left := 0
var _t := 0.0

func _ready() -> void:
	_t = randf() * 10.0

func _process(delta: float) -> void:
	_t += delta
	var level := 1.0
	if _flicker_left > 0:
		_flicker_left -= 1
		level = 0.3 if (_flicker_left % 4) < 2 else 1.0
	elif randf() < flicker_chance:
		_flicker_left = 10 + randi() % 14
	level *= 1.0 - pulse * 0.5 + pulse * 0.5 * sin(_t * pulse_speed)
	modulate = Color(level, level, level, 1.0)
