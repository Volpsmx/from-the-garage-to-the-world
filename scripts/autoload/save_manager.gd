extends Node

const SAVE_PATH := "user://garage_world_save.json"
const SAVE_VERSION := 1

func save_game() -> bool:
	var payload := {
		"version": SAVE_VERSION,
		"player_name": GameState.player_name,
		"money": GameState.money,
		"day": TimeManager.day,
		"hour": TimeManager.hour,
		"minute": TimeManager.minute,
		"current_location": GameState.current_location,
		"band_name": GameState.band_name,
		"musicians": GameState.musicians,
		"owned_instruments": GameState.owned_instruments,
		"songs": GameState.songs,
		"followers": GameState.followers,
		"reputation": GameState.reputation,
		"owned_gear": GameState.owned_gear,
		"gigs_played": GameState.gigs_played,
		"flags": GameState.flags,
		"relations": GameState.relations,
		"inventory": GameState.inventory
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing.")
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	GameState.notify("Game saved.")
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Save file is invalid.")
		return false
	var data: Dictionary = parsed
	if int(data.get("version", 0)) > SAVE_VERSION:
		push_error("Save was created by a newer game version.")
		return false
	GameState.player_name = str(data.get("player_name", "Alex"))
	GameState.money = int(data.get("money", 450))
	TimeManager.day = int(data.get("day", 1))
	TimeManager.hour = int(data.get("hour", 9))
	TimeManager.minute = int(data.get("minute", 0))
	GameState.day = TimeManager.day
	GameState.hour = TimeManager.hour
	GameState.current_location = str(data.get("current_location", "garage"))
	GameState.band_name = str(data.get("band_name", "Untitled"))
	GameState.musicians = data.get("musicians", [])
	GameState.owned_instruments.clear()
	for instrument in data.get("owned_instruments", []):
		GameState.owned_instruments.append(str(instrument))
	GameState.songs = data.get("songs", [])
	GameState.followers = int(data.get("followers", 0))
	GameState.reputation = float(data.get("reputation", 0.0))
	GameState.owned_gear.clear()
	for gear_id in data.get("owned_gear", []):
		GameState.owned_gear.append(str(gear_id))
	GameState.gigs_played = int(data.get("gigs_played", 0))
	var saved_flags: Variant = data.get("flags", {})
	GameState.flags = saved_flags if typeof(saved_flags) == TYPE_DICTIONARY else {}
	var saved_relations: Variant = data.get("relations", {})
	GameState.relations = saved_relations if typeof(saved_relations) == TYPE_DICTIONARY else {}
	GameState.inventory.clear()
	for item_id in data.get("inventory", []):
		GameState.inventory.append(str(item_id))
	GameState.inventory_changed.emit("")
	GameState.money_changed.emit(GameState.money)
	GameState.band_changed.emit()
	GameState.notify("Game loaded.")
	GameState.game_loaded.emit()
	return true
