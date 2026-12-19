class_name SongData
extends Resource

@export var song_id: String
@export var title: String = "New Song"
@export var bpm: int = 120
@export var beats_per_bar: int = 4
@export var bars: int = 16
@export var key_signature: String = "C"
@export var genre_tags: Array[String] = []
@export var tracks: Array[TrackData] = []

func duration_seconds() -> float:
	if bpm <= 0:
		return 0.0
	return float(bars * beats_per_bar) * 60.0 / float(bpm)
