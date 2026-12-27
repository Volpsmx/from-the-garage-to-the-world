class_name QuestManager
extends Node

const CHECK_INTERVAL := 0.5
const MESSAGE_GAP := 3.2

var world: Node2D
var journal: JournalUI
var tracker: Label
var _layer: CanvasLayer
var _timer := 0.0
var _queue: Array = []
var _queue_time := 0.0

func setup(owner_world: Node2D) -> void:
	world = owner_world
	_layer = CanvasLayer.new()
	_layer.layer = 4
	add_child(_layer)
	tracker = Label.new()
	tracker.position = Vector2(16, 114)
	tracker.custom_minimum_size = Vector2(420, 0)
	tracker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tracker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tracker.add_theme_font_size_override("font_size", 15)
	tracker.add_theme_color_override("font_color", Color("f0d060"))
	tracker.add_theme_color_override("font_outline_color", Color.BLACK)
	tracker.add_theme_constant_override("outline_size", 5)
	_layer.add_child(tracker)
	journal = JournalUI.new()
	add_child(journal)
	journal.setup(self)
	evaluate()
	refresh_tracker()

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= CHECK_INTERVAL:
		_timer = 0.0
		evaluate()
	if not _queue.is_empty():
		_queue_time -= delta
		if _queue_time <= 0.0:
			GameState.notify(str(_queue.pop_front()))
			_queue_time = MESSAGE_GAP
	tracker.visible = not world.activities.is_active() and not journal.is_open and not world.interactions.dialogue.active

func evaluate() -> bool:
	var changed := false
	for id in QuestDefs.ORDER:
		if QuestDefs.is_done(id):
			continue
		var def: Dictionary = QuestDefs.QUESTS[id]
		if not QuestDefs.is_started(id):
			if not DialogueDefs.check(def["start"]):
				continue
			GameState.flags[QuestDefs.started_key(id)] = 1
			_push("Nueva misión: %s" % def["title"])
			changed = true
		var all_done := true
		for step in def["steps"]:
			if QuestDefs.step_done(id, step["id"]):
				continue
			if DialogueDefs.check(step["done"]):
				GameState.flags[QuestDefs.step_key(id, step["id"])] = 1
				_push("Objetivo cumplido: %s" % step["text"])
				changed = true
			else:
				all_done = false
		if all_done:
			GameState.flags[QuestDefs.done_key(id)] = 1
			DialogueDefs.apply(def["reward"])
			_push("Misión completada: %s. Recompensa: %s" % [def["title"], def["reward_text"]])
			changed = true
	if changed:
		refresh_tracker()
		journal.refresh()
	return changed

func _push(message: String) -> void:
	_queue.append(message)
	if _queue.size() == 1 and _queue_time <= 0.0:
		GameState.notify(str(_queue.pop_front()))
		_queue_time = MESSAGE_GAP

func refresh_tracker() -> void:
	var id := QuestDefs.tracked()
	if id == "":
		tracker.text = ""
		return
	tracker.text = "%s\n> %s" % [QuestDefs.QUESTS[id]["title"], QuestDefs.current_step(id)]
