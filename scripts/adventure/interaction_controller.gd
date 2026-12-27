class_name InteractionController
extends Node2D

const MENU_WIDTH := 250.0
const ACCENT := Color("ff3cb8")
const GLOW := Color(1.35, 1.35, 1.35, 1.0)
const SPEAKER_COLOURS := {
	"alex": Color("f0d060"),
	"jamie": Color("ff9a3c"),
	"morgan": Color("c08cff"),
	"riley": Color("6ee0ff"),
}

var world: Node2D
var hover: WorldInteractable
var pending_item: WorldInteractable
var pending_action := ""
var menu_item: WorldInteractable
var menu: PanelContainer
var _layer: CanvasLayer
var _menu_box: VBoxContainer
var _bubbles: Array = []
var _sequence_id := 0
var _marker := Vector2.ZERO
var _marker_time := 0.0
var _pulse := 0.0
var _glowing: CanvasItem
var _alpha_cache := {}
var _mouse_screen := Vector2.ZERO
var selected_item := ""
var inventory: InventoryUI
var dialogue: DialogueController
var _cursor_icon: TextureRect

func setup(owner_world: Node2D) -> void:
	world = owner_world
	z_index = 55
	_layer = CanvasLayer.new()
	_layer.layer = 6
	add_child(_layer)
	menu = PanelContainer.new()
	menu.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.03, 0.12, 0.96)
	style.border_color = ACCENT
	style.set_border_width_all(2)
	style.set_content_margin_all(8)
	menu.add_theme_stylebox_override("panel", style)
	_menu_box = VBoxContainer.new()
	_menu_box.add_theme_constant_override("separation", 4)
	menu.add_child(_menu_box)
	_layer.add_child(menu)
	_cursor_icon = TextureRect.new()
	_cursor_icon.custom_minimum_size = Vector2(36, 36)
	_cursor_icon.size = Vector2(36, 36)
	_cursor_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cursor_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cursor_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cursor_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor_icon.visible = false
	_layer.add_child(_cursor_icon)
	inventory = InventoryUI.new()
	add_child(inventory)
	inventory.setup(self)
	dialogue = DialogueController.new()
	add_child(dialogue)
	dialogue.setup(world, self)
	world.player.walk_ended.connect(_on_walk_ended)
	_mouse_screen = get_viewport().get_mouse_position()

func _to_world(screen_pos: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * screen_pos

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_mouse_screen = event.position

func is_enabled() -> bool:
	if world == null or world.player == null or world.editor_open:
		return false
	if world.activities == null or world.progression == null:
		return false
	if world.quests != null and world.quests.journal.is_open:
		return false
	if world.locations != null and world.locations.transitioning:
		return false
	return not world.activities.is_active() and not world.progression.is_open and not dialogue.active

func hover_text() -> String:
	if not is_enabled() or menu.visible:
		return ""
	if selected_item != "":
		var label := "Usar %s con" % ItemDefs.name_of(selected_item)
		if hover != null:
			return "%s: %s" % [label, InteractionDefs.display_name(hover)]
		return label + "..."
	if pending_item != null:
		return "Yendo hacia: %s" % InteractionDefs.display_name(pending_item)
	if hover != null:
		return "%s    (clic: acciones, E: usar)" % InteractionDefs.display_name(hover)
	return ""

func run_default(item: WorldInteractable) -> void:
	_execute(item, InteractionDefs.default_action(item))

func target_at(pos: Vector2) -> WorldInteractable:
	var best: WorldInteractable
	var best_score := INF
	for node in get_tree().get_nodes_in_group("world_interactables"):
		var item := node as WorldInteractable
		if item == null:
			continue
		var score := _hit_score(item, pos)
		if score < best_score:
			best_score = score
			best = item
	return best

func _hit_score(item: WorldInteractable, pos: Vector2) -> float:
	var def := InteractionDefs.get_def(item.interaction_id)
	if def.has("prop"):
		var prop_id: String = def["prop"]
		var holder: Node2D = world.get_node_or_null(prop_id)
		if holder == null or not WorldLayout.PROPS.has(prop_id):
			return INF
		var info: Dictionary = WorldLayout.PROPS[prop_id]
		var origin: Vector2 = info["origin"]
		var local: Vector2 = pos - (holder.position - origin)
		var size: Vector2 = info["size"]
		if local.x < 0.0 or local.y < 0.0 or local.x >= size.x or local.y >= size.y:
			return INF
		if not _opaque(prop_id, Vector2i(int(local.x), int(local.y))):
			return INF
		return 1000.0 + size.x * size.y * 0.01
	var radius: float = def.get("hit", 22.0)
	var distance := (item.global_position + _hit_offset(def)).distance_to(pos)
	if distance > radius:
		return INF
	return distance

func _hit_offset(def: Dictionary) -> Vector2:
	return def.get("hit_offset", Vector2.ZERO)

func _opaque(prop_id: String, pixel: Vector2i) -> bool:
	if not _alpha_cache.has(prop_id):
		var image: Image
		var tex: Texture2D = load("res://art/props/%s.png" % prop_id)
		if tex != null:
			image = tex.get_image()
		_alpha_cache[prop_id] = image
	var img: Image = _alpha_cache[prop_id]
	if img == null or img.is_empty():
		return true
	if pixel.x >= img.get_width() or pixel.y >= img.get_height():
		return false
	return img.get_pixelv(pixel).a > 0.15

func _glow_target(item: WorldInteractable) -> CanvasItem:
	var def := InteractionDefs.get_def(item.interaction_id)
	if def.has("prop"):
		var holder: Node = world.get_node_or_null(str(def["prop"]))
		if holder != null and holder.get_child_count() > 0:
			return holder.get_child(0) as CanvasItem
	if def.has("node"):
		var holder_npc: Node = world.get_node_or_null(str(def["node"]))
		if holder_npc != null and "sprite" in holder_npc:
			return holder_npc.sprite
	if item.interaction_id.begins_with("band_"):
		var npc: Node = world.get_node_or_null(item.interaction_id.trim_prefix("band_").capitalize())
		if npc != null and "sprite" in npc:
			return npc.sprite
	return null

func _set_glow(target: CanvasItem) -> void:
	if _glowing == target:
		return
	if is_instance_valid(_glowing):
		_glowing.modulate = Color.WHITE
	_glowing = target
	if is_instance_valid(_glowing):
		_glowing.modulate = GLOW

func _process(delta: float) -> void:
	_pulse += delta
	_marker_time = maxf(0.0, _marker_time - delta)
	if not is_enabled():
		close_menu()
		hover = null
		pending_item = null
		deselect_item()
		_set_glow(null)
		queue_redraw()
		return
	_cursor_icon.visible = selected_item != ""
	_cursor_icon.position = _mouse_screen + Vector2(12, 12)
	if not menu.visible:
		hover = target_at(_to_world(_mouse_screen))
	else:
		hover = menu_item
	_set_glow(_glow_target(hover) if hover != null else null)
	_place_bubbles()
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if pending_item == null:
		return
	if not is_enabled() or not is_instance_valid(pending_item):
		pending_item = null
		return
	var player: CharacterBody2D = world.player
	var reach := pending_item.interaction_radius * 0.85
	if player.global_position.distance_to(pending_item.global_position) <= reach:
		player.cancel_walk()
		var item := pending_item
		var action := pending_action
		pending_item = null
		_execute(item, action)

func _unhandled_input(event: InputEvent) -> void:
	if not is_enabled():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and (menu.visible or selected_item != ""):
		close_menu()
		deselect_item()
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventMouseButton) or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		close_menu()
		deselect_item()
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	close_menu()
	var pos: Vector2 = _to_world(event.position)
	var item := target_at(pos)
	if selected_item != "":
		if item != null:
			_use_selected_on(item)
		else:
			deselect_item()
		return
	if item != null:
		open_menu(item, event.position)
	else:
		_walk_to_point(pos)

func _walk_to_point(pos: Vector2) -> void:
	pending_item = null
	var r: Rect2 = world.locations.walk_rect() if world.locations != null else WorldLayout.WALK_RECT
	var target := Vector2(clampf(pos.x, r.position.x, r.end.x), clampf(pos.y, r.position.y, r.end.y))
	_marker = target
	_marker_time = 0.7
	world.player.walk_to(target)

func open_menu(item: WorldInteractable, screen_pos: Vector2) -> void:
	var entries: Array = []
	for action in InteractionDefs.actions_for(item):
		entries.append({"label": str(action["label"]), "call": _choose.bind(item, str(action["id"]))})
	_show_menu(InteractionDefs.display_name(item), entries, screen_pos)
	menu_item = item

func open_item_menu(item_id: String, screen_pos: Vector2) -> void:
	var entries: Array = [
		{"label": "Examinar", "call": _examine_item.bind(item_id)},
		{"label": "Usar con...", "call": select_item.bind(item_id)},
	]
	_show_menu(ItemDefs.name_of(item_id), entries, screen_pos)

func _show_menu(title_text: String, entries: Array, screen_pos: Vector2) -> void:
	menu_item = null
	for child in _menu_box.get_children():
		child.queue_free()
		_menu_box.remove_child(child)
	var title := Label.new()
	title.text = title_text
	title.add_theme_color_override("font_color", Color("7ae8ff"))
	title.add_theme_font_size_override("font_size", 18)
	_menu_box.add_child(title)
	for entry in entries:
		var button := Button.new()
		button.text = str(entry["label"])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(MENU_WIDTH, 30)
		button.pressed.connect(entry["call"])
		_menu_box.add_child(button)
	menu.reset_size()
	var size := menu.get_combined_minimum_size()
	var vp := get_viewport().get_visible_rect().size
	menu.position = Vector2(
		clampf(screen_pos.x + 8.0, 8.0, vp.x - size.x - 8.0),
		clampf(screen_pos.y + 8.0, 8.0, vp.y - size.y - 8.0))
	menu.visible = true

func close_menu() -> void:
	if menu != null:
		menu.visible = false
	menu_item = null

func _choose(item: WorldInteractable, action_id: String) -> void:
	close_menu()
	if not is_instance_valid(item):
		return
	if action_id == "examine":
		_execute(item, action_id)
		return
	var player: CharacterBody2D = world.player
	if player.global_position.distance_to(item.global_position) <= item.interaction_radius * 0.85:
		_execute(item, action_id)
		return
	pending_item = item
	pending_action = action_id
	player.walk_to(item.global_position)

func _on_walk_ended(reason: String) -> void:
	if pending_item == null:
		return
	if reason == "cancelled":
		pending_item = null
		return
	if reason == "blocked":
		var item := pending_item
		var action := pending_action
		pending_item = null
		var distance: float = world.player.global_position.distance_to(item.global_position)
		if distance <= item.interaction_radius:
			_execute(item, action)
		else:
			say_player("No logro llegar hasta ahí.")

func _execute(item: WorldInteractable, action_id: String) -> void:
	world.player.cancel_walk()
	if action_id.begins_with("item:"):
		_apply_item(action_id.trim_prefix("item:"), item)
		return
	var reason := InteractionDefs.blocked_reason(item.interaction_id, action_id)
	if reason != "":
		say_player(reason)
		return
	var action := InteractionDefs.find_action(item.interaction_id, action_id)
	if action.has("gives"):
		_give(item, action)
		return
	if action.has("dialogue"):
		dialogue.start(str(action["dialogue"]))
		return
	if action.has("travel"):
		world.locations.go(str(action["travel"]), str(action.get("spawn", "default")))
		return
	if action.has("shop"):
		GameState.flags["shop_seen"] = 1
		world.progression.open_shop()
		return
	if action.has("say"):
		var flag_name := str(action.get("flag", ""))
		if flag_name != "":
			GameState.flags[flag_name] = 1
		say_player(str(action["say"]))
		return
	var method := "_act_" + action_id
	if has_method(method):
		call(method, item)

func _act_examine(item: WorldInteractable) -> void:
	var marker: String = str(InteractionDefs.get_def(item.interaction_id).get("examine_flag", ""))
	if marker != "":
		GameState.flags[marker] = 1
	say_player(InteractionDefs.examine_text(item))

func _act_use(item: WorldInteractable) -> void:
	world.use_object(item)

func _act_talk(item: WorldInteractable) -> void:
	var who := item.interaction_id.trim_prefix("band_")
	var lines: Array = InteractionDefs.talk_lines(item.interaction_id)
	if lines.is_empty():
		say_player(item.description)
		return
	var key := "talk_" + who
	var count := int(GameState.flags.get(key, 0))
	GameState.flags[key] = count + 1
	var exchange: Array = lines[count % lines.size()]
	var entries: Array = []
	for pair in exchange:
		var speaker: String = pair[0]
		var node: Node2D = world.player if speaker == "alex" else world.get_node_or_null(speaker.capitalize())
		entries.append({"who": node, "text": str(pair[1]), "color": SPEAKER_COLOURS.get(speaker, Color.WHITE)})
	play_sequence(entries)

func _act_buy_soda(item: WorldInteractable) -> void:
	if not GameState.spend_money(8):
		return
	InteractionDefs.count_use(item.interaction_id, "buy_soda")
	for member in GameState.musicians:
		member["energy"] = mini(100, int(member.get("energy", 0)) + 4)
	GameState.band_changed.emit()
	GameState.notify("Refrescos fríos para todos: +4 de energía.")
	say_player("Salen helados. Y esta vez la máquina no me mordió.")

func _act_buy_tacos(item: WorldInteractable) -> void:
	if not GameState.spend_money(15):
		return
	InteractionDefs.count_use(item.interaction_id, "buy_tacos")
	for member in GameState.musicians:
		member["energy"] = mini(100, int(member.get("energy", 0)) + 8)
		member["morale"] = mini(100, int(member.get("morale", 0)) + 3)
	GameState.band_changed.emit()
	GameState.notify("Tacos para todos: +8 de energía y +3 de ánimo.")
	say_player("Pastor con todo. Que nadie pregunte de dónde sale la piña.")

func _give(item: WorldInteractable, action: Dictionary) -> void:
	var item_id: String = action["gives"]
	var key := "took_" + item_id
	if GameState.flags.has(key):
		say_player(str(action.get("text_empty", "Ya no queda nada útil.")))
		return
	GameState.flags[key] = 1
	GameState.add_item(item_id)
	GameState.notify("Recogiste: %s" % ItemDefs.name_of(item_id))
	say_player(str(action.get("text", "Encontré algo.")))

func _act_power(item: WorldInteractable) -> void:
	InteractionDefs.count_use(item.interaction_id, "power")
	for member in GameState.musicians:
		member["morale"] = mini(100, int(member.get("morale", 0)) + 5)
	GameState.band_changed.emit()
	GameState.notify("El amplificador ruge. Ánimo de la banda +5.")
	say_player("Suena a garage de verdad. Los tubos zumban felices.")

func select_item(item_id: String) -> void:
	close_menu()
	selected_item = item_id
	pending_item = null
	_cursor_icon.texture = ItemDefs.icon_of(item_id)
	_cursor_icon.visible = true
	inventory.refresh()

func deselect_item() -> void:
	if selected_item == "":
		return
	selected_item = ""
	_cursor_icon.visible = false
	if inventory != null:
		inventory.refresh()

func inventory_clicked(item_id: String) -> void:
	if not is_enabled():
		return
	if selected_item == "":
		open_item_menu(item_id, _mouse_screen)
		return
	if selected_item == item_id:
		deselect_item()
		return
	var first := selected_item
	deselect_item()
	_combine(first, item_id)

func _examine_item(item_id: String) -> void:
	close_menu()
	say_player(ItemDefs.description_of(item_id))

func _combine(a: String, b: String) -> void:
	var combo := ItemDefs.combo_for(a, b)
	if combo.is_empty():
		say_player(ItemDefs.fail_line())
		return
	GameState.remove_item(a)
	GameState.remove_item(b)
	GameState.add_item(str(combo["result"]))
	GameState.flags["made_" + str(combo["result"])] = 1
	GameState.notify("Combinaste: %s" % ItemDefs.name_of(str(combo["result"])))
	say_player(str(combo["text"]))

func _use_selected_on(item: WorldInteractable) -> void:
	var item_id := selected_item
	deselect_item()
	if world.player.global_position.distance_to(item.global_position) <= item.interaction_radius * 0.85:
		_apply_item(item_id, item)
		return
	pending_item = item
	pending_action = "item:" + item_id
	world.player.walk_to(item.global_position)

func _apply_item(item_id: String, target: WorldInteractable) -> void:
	if not GameState.has_item(item_id):
		return
	var rule := ItemDefs.use_for(item_id, target.interaction_id)
	if rule.is_empty():
		say_player(ItemDefs.fail_line())
		return
	if rule.has("effect"):
		var method := "_fx_" + str(rule["effect"])
		if has_method(method):
			call(method, item_id, target, rule)
		return
	say_player(str(rule.get("text", ItemDefs.fail_line())))

func _fx_fix_amp(item_id: String, _target: WorldInteractable, rule: Dictionary) -> void:
	if rule.get("consume", false):
		GameState.remove_item(item_id)
	GameState.flags["amp_fixed"] = 1
	for member in GameState.musicians:
		member["morale"] = mini(100, int(member.get("morale", 0)) + 10)
	GameState.band_changed.emit()
	GameState.notify("El amplificador combo vuelve a la vida. Ánimo de la banda +10.")
	play_sequence([
		{"who": world.player, "text": "Conecto el cable vendado... y se enciende un foquito rojo.", "color": SPEAKER_COLOURS["alex"]},
		{"who": world.get_node_or_null("Riley"), "text": "Ahora sí tenemos con qué asustar a los vecinos.", "color": SPEAKER_COLOURS["riley"]},
	])

func reset_state() -> void:
	close_menu()
	pending_item = null
	deselect_item()
	clear_speech()
	_set_glow(null)
	hover = null

func say_player(text: String) -> void:
	play_sequence([{"who": world.player, "text": text, "color": SPEAKER_COLOURS["alex"]}])

func play_sequence(entries: Array) -> void:
	_sequence_id += 1
	var mine := _sequence_id
	for entry in entries:
		if mine != _sequence_id:
			return
		_show_bubble(entry["who"], str(entry["text"]), entry["color"])
		await get_tree().create_timer(_duration(str(entry["text"]))).timeout
		if mine != _sequence_id:
			return
	_clear_bubbles()

func speech_time(text: String) -> float:
	return _duration(text)

func show_bubble(who: Node2D, text: String, colour: Color) -> void:
	_show_bubble(who, text, colour)

func clear_speech() -> void:
	_sequence_id += 1
	_clear_bubbles()

func find_interactable(id: String) -> WorldInteractable:
	for node in get_tree().get_nodes_in_group("world_interactables"):
		if node is WorldInteractable and node.interaction_id == id:
			return node
	return null

func _duration(text: String) -> float:
	return clampf(1.4 + text.length() * 0.05, 1.8, 6.5)

func _show_bubble(who: Node2D, text: String, colour: Color) -> void:
	_clear_bubbles()
	if who == null:
		return
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(300, 0)
	label.size = Vector2(300, 10)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 7)
	_layer.add_child(label)
	_bubbles.append({"label": label, "who": who})
	_place_bubbles()

func _place_bubbles() -> void:
	var vp := get_viewport().get_visible_rect().size
	for bubble in _bubbles:
		var label: Label = bubble["label"]
		var who: Node2D = bubble["who"]
		if not is_instance_valid(who) or not is_instance_valid(label):
			continue
		var anchor: Vector2 = get_viewport().get_canvas_transform() * (who.global_position + Vector2(0, -46))
		label.size.y = 0
		var size := label.get_combined_minimum_size()
		label.position = Vector2(
			clampf(anchor.x - size.x * 0.5, 8.0, vp.x - size.x - 8.0),
			maxf(8.0, anchor.y - size.y))

func _clear_bubbles() -> void:
	for bubble in _bubbles:
		if is_instance_valid(bubble["label"]):
			bubble["label"].queue_free()
	_bubbles.clear()

func _draw() -> void:
	if hover != null and _glow_target(hover) == null:
		var def := InteractionDefs.get_def(hover.interaction_id)
		var radius: float = def.get("hit", 22.0)
		var c := ACCENT
		c.a = 0.55 + 0.3 * sin(_pulse * 5.0)
		draw_arc(hover.global_position + _hit_offset(def), radius, 0.0, TAU, 28, c, 1.0)
	if _marker_time > 0.0:
		var m := Color("7ae8ff")
		m.a = clampf(_marker_time / 0.7, 0.0, 1.0)
		var p := _marker.floor()
		draw_rect(Rect2(p.x - 3, p.y, 7, 1), m)
		draw_rect(Rect2(p.x, p.y - 3, 1, 7), m)
