class_name MusicianData
extends Resource

@export var musician_id: String
@export var musician_name: String
@export var portrait_path: String
@export var preferred_genres: Array[String] = []
@export var instrument_skills: Dictionary = {}
@export_range(0, 100) var creativity: int = 30
@export_range(0, 100) var discipline: int = 30
@export_range(0, 100) var charisma: int = 30
@export_range(0, 100) var ego: int = 30
