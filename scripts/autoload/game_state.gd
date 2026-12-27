extends Node

signal money_changed(new_amount: int)
signal band_changed
signal notification_requested(message: String)
signal inventory_changed(added: String)
signal game_loaded

var player_name: String = "Alex"
var money: int = 450
var day: int = 1
var hour: int = 9
var current_location: String = "garage"
var band_name: String = "Untitled"
var musicians: Array = []
var owned_instruments: Array[String] = ["electric_guitar", "used_drum_kit"]
var songs: Array = []
var followers: int = 0
var reputation: float = 0.0
var owned_gear: Array[String] = []
var gigs_played: int = 0
var flags: Dictionary = {}
var relations: Dictionary = {}
var inventory: Array[String] = []

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if amount < 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true

func has_item(id: String) -> bool:
	return inventory.has(id)

func add_item(id: String) -> void:
	if not inventory.has(id):
		inventory.append(id)
		inventory_changed.emit(id)

func remove_item(id: String) -> void:
	if inventory.has(id):
		inventory.erase(id)
		inventory_changed.emit("")

func notify(message: String) -> void:
	notification_requested.emit(message)

func create_starter_band() -> void:
	if not musicians.is_empty():
		return
	musicians = [
		{"id":"musician_001","name":"Jamie","instrument":"drums","technique":38,"creativity":42,"discipline":55,"charisma":34,"energy":100,"morale":75},
		{"id":"musician_002","name":"Morgan","instrument":"bass","technique":35,"creativity":48,"discipline":46,"charisma":40,"energy":100,"morale":75},
		{"id":"musician_003","name":"Riley","instrument":"synthesizer","technique":30,"creativity":62,"discipline":40,"charisma":52,"energy":100,"morale":75}
	]
	band_changed.emit()
