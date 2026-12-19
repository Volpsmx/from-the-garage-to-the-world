class_name TrackData
extends Resource

@export var track_id: String
@export var track_name: String = "Track"
@export_enum("midi", "audio") var track_type: String = "midi"
@export var instrument_id: String = "synthesizer"
@export var volume_db: float = 0.0
@export_range(-1.0, 1.0) var pan: float = 0.0
@export var muted: bool = false
@export var solo: bool = false
@export var midi_notes: Array[MidiNote] = []
@export var audio_path: String = ""
