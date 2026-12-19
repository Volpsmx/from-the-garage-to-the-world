extends Node

signal time_changed(day: int, hour: int, minute: int)

var day: int = 1
var hour: int = 9
var minute: int = 0
var running: bool = true
var _accumulator: float = 0.0
@export var seconds_per_game_minute: float = 1.0

func _process(delta: float) -> void:
	if not running:
		return
	_accumulator += delta
	while _accumulator >= seconds_per_game_minute:
		_accumulator -= seconds_per_game_minute
		advance_minutes(1)

func advance_minutes(amount: int) -> void:
	for _i in range(amount):
		minute += 1
		if minute >= 60:
			minute = 0
			hour += 1
		if hour >= 24:
			hour = 0
			day += 1
	GameState.day = day
	GameState.hour = hour
	time_changed.emit(day, hour, minute)

func advance_hours(amount: int) -> void:
	advance_minutes(amount * 60)
