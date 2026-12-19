class_name MidiNote
extends Resource

@export_range(0, 127) var pitch: int = 60
@export_range(0.0, 127.0) var velocity: float = 0.8
@export var start_beat: float = 0.0
@export var length_beats: float = 1.0
