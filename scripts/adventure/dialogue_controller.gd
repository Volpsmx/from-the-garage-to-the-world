class_name DialogueController
extends Node

signal choice_picked(index: int)

const ACCENT := Color("ff3cb8")

var world: Node2D
var interactions: InteractionController
var active := false
var instant := false
var choice_box: PanelContainer
var _layer: CanvasLayer
var _list: VBoxContainer
var _skip := false
var _asking := false

func setup(owner_world: Node2D, controller: InteractionController) -> void:
	world = owner_world
	interactions = controller
	_layer = CanvasLayer.new()
	_layer.layer = 7
	add_child(_layer)
	choice_box = PanelContainer.new()
	choice_box.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.02, 0.1, 0.95)
	style.border_color = ACCENT
	style.set_border_width_all(2)
	style.set_content_margin_all(10)
	choice_box.add_theme_stylebox_override("panel", style)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 4)
	choice_box.add_child(_list)
	_layer.add_child(choice_box)

func start(tree_id: String) -> void:
	if active or not DialogueDefs.TREES.has(tree_id):
		return
	var tree: Dictionary = DialogueDefs.TREES[tree_id]
	active = true
	interactions.close_menu()
	interactions.deselect_item()
	var player: CharacterBody2D = world.player
	player.cancel_walk()
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	var node_id: String = tree["start"]
	while node_id != "" and active:
		node_id = await _run_node(tree_id, tree, node_id)
	_finish()

func _finish() -> void:
	active = false
	choice_box.visible = false
	_asking = false
	interactions.clear_speech()
	if is_instance_valid(world.player):
		world.player.set_physics_process(true)
		world.player.set_process_unhandled_input(true)

func abort() -> void:
	if not active:
		return
	active = false
	if _asking:
		choice_picked.emit(-1)

func _run_node(tree_id: String, tree: Dictionary, node_id: String) -> String:
	var node: Dictionary = tree["nodes"].get(node_id, {})
	for variant in node.get("redirect", []):
		if DialogueDefs.check(variant["if"]):
			return str(variant["goto"])
	DialogueDefs.apply(node.get("effects", []))
	for line in node.get("lines", []):
		if not active:
			return ""
		await _say(line)
	if node.get("banter", false) and active:
		for line in InteractionDefs.next_banter("band_" + tree_id):
			if not active:
				return ""
			await _say(line)
	var options: Array = []
	var indices: Array = []
	var choices: Array = node.get("choices", [])
	for i in choices.size():
		var choice: Dictionary = choices[i]
		if choice.has("if") and not DialogueDefs.check(choice["if"]):
			continue
		if choice.get("once", false) and GameState.flags.has(DialogueDefs.choice_key(tree_id, node_id, i)):
			continue
		options.append(choice)
		indices.append(i)
	if options.is_empty():
		return str(node.get("next", ""))
	var picked: int = await _ask(options)
	if picked < 0 or not active:
		return ""
	var chosen: Dictionary = options[picked]
	if chosen.get("once", false):
		GameState.flags[DialogueDefs.choice_key(tree_id, node_id, indices[picked])] = 1
	DialogueDefs.apply(chosen.get("effects", []))
	await _say(["alex", str(chosen.get("say", chosen["text"]))])
	return str(chosen.get("next", ""))

func _say(line: Array) -> void:
	var speaker: String = line[0]
	var info: Dictionary = DialogueDefs.SPEAKERS.get(speaker, {})
	var who: Node2D = _speaker_node(speaker, info)
	var text := str(line[1])
	if info.get("tag", false):
		text = "%s: %s" % [info["name"], text]
	interactions.show_bubble(who, text, info.get("color", Color.WHITE))
	await _wait(interactions.speech_time(text))

func _speaker_node(speaker: String, info: Dictionary) -> Node2D:
	if speaker == "alex":
		return world.player
	if info.has("anchors"):
		var places: Dictionary = info["anchors"]
		var place := str(GameState.current_location)
		return interactions.find_interactable(str(places.get(place, places.values()[0])))
	if info.has("anchor"):
		return interactions.find_interactable(str(info["anchor"]))
	return world.get_node_or_null(speaker.capitalize())

func _wait(seconds: float) -> void:
	if instant:
		await get_tree().process_frame
		return
	_skip = false
	var elapsed := 0.0
	while elapsed < seconds and not _skip and active:
		await get_tree().process_frame
		elapsed += get_process_delta_time()

func _ask(options: Array) -> int:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i in options.size():
		var button := Button.new()
		button.text = str(options[i]["text"])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(700, 32)
		button.pressed.connect(func(): choice_picked.emit(i))
		_list.add_child(button)
	choice_box.reset_size()
	var size := choice_box.get_combined_minimum_size()
	choice_box.position = Vector2(40.0, 640.0 - size.y)
	choice_box.visible = true
	_asking = true
	var result: int = await choice_picked
	_asking = false
	choice_box.visible = false
	return result

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			abort()
		elif event.keycode in [KEY_SPACE, KEY_ENTER, KEY_E]:
			_skip = true
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_skip = true
		get_viewport().set_input_as_handled()
