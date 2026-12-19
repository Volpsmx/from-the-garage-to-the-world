class_name InstrumentData
extends Resource

@export var instrument_id: String
@export var display_name: String
@export_enum("strings", "electronic", "dj", "wind", "experimental", "percussion") var family: String = "strings"
@export var musician_skill: String = "guitar"
@export var requires_performer: bool = true
@export var requires_equipment: bool = true
@export_range(0, 100) var complexity: int = 30
@export_range(0, 100) var sound_character: int = 50
@export var purchase_price: int = 100
@export var maintenance_per_day: int = 1
@export var polyphony: int = 1
