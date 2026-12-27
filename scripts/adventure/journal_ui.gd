class_name JournalUI
extends Node

const ACCENT := Color("ff3cb8")

var manager: QuestManager
var is_open := false
var panel: PanelContainer
var _layer: CanvasLayer
var _content: VBoxContainer
var _toggle: Button

func setup(owner_manager: QuestManager) -> void:
	manager = owner_manager
	_layer = CanvasLayer.new()
	_layer.layer = 8
	add_child(_layer)
	_toggle = Button.new()
	_toggle.text = "Diario (J)"
	_toggle.position = Vector2(1110, 256)
	_toggle.pressed.connect(toggle)
	_layer.add_child(_toggle)
	panel = PanelContainer.new()
	panel.visible = false
	panel.position = Vector2(200, 50)
	panel.custom_minimum_size = Vector2(880, 600)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.02, 0.1, 0.97)
	style.border_color = ACCENT
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	var outer := VBoxContainer.new()
	panel.add_child(outer)
	var title := Label.new()
	title.text = "Diario"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("7ae8ff"))
	outer.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 6)
	scroll.add_child(_content)
	var close := Button.new()
	close.text = "Cerrar (J o Esc)"
	close.pressed.connect(close_journal)
	outer.add_child(close)
	_layer.add_child(panel)

func toggle() -> void:
	if is_open:
		close_journal()
	else:
		open_journal()

func open_journal() -> void:
	if is_open or world_busy():
		return
	is_open = true
	manager.world.interactions.close_menu()
	manager.world.interactions.deselect_item()
	manager.world.player.cancel_walk()
	manager.world.player.velocity = Vector2.ZERO
	manager.world.player.set_physics_process(false)
	manager.world.player.set_process_unhandled_input(false)
	refresh()
	panel.visible = true

func close_journal() -> void:
	if not is_open:
		return
	is_open = false
	panel.visible = false
	manager.world.player.set_physics_process(true)
	manager.world.player.set_process_unhandled_input(true)

func world_busy() -> bool:
	var w = manager.world
	return w.activities.is_active() or w.progression.is_open or w.editor_open or w.interactions.dialogue.active

func refresh() -> void:
	if _content == null:
		return
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_section("Misiones principales", true, false)
	_section("Misiones secundarias", false, false)
	_section("Completadas", null, true)

func _section(heading: String, main: Variant, completed: bool) -> void:
	var ids: Array = []
	for id in QuestDefs.ORDER:
		if not QuestDefs.is_started(id):
			continue
		if QuestDefs.is_done(id) != completed:
			continue
		if main != null and QuestDefs.QUESTS[id]["main"] != main:
			continue
		ids.append(id)
	if ids.is_empty():
		return
	var label := Label.new()
	label.text = heading
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color("ff9a3c"))
	_content.add_child(label)
	for id in ids:
		_content.add_child(_quest_block(id, completed))

func _quest_block(id: String, completed: bool) -> Control:
	var def: Dictionary = QuestDefs.QUESTS[id]
	var box := VBoxContainer.new()
	var title := Label.new()
	title.text = str(def["title"]) + ("   (completada)" if completed else "")
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("8fe07a") if completed else Color("f0d060"))
	box.add_child(title)
	var summary := Label.new()
	summary.text = str(def["summary"])
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size = Vector2(780, 0)
	summary.add_theme_font_size_override("font_size", 14)
	summary.add_theme_color_override("font_color", Color(0.78, 0.78, 0.86))
	box.add_child(summary)
	for step in def["steps"]:
		var line := Label.new()
		var done := QuestDefs.step_done(id, step["id"])
		line.text = "   %s %s" % ["[x]" if done else "[ ]", step["text"]]
		line.add_theme_font_size_override("font_size", 15)
		line.add_theme_color_override("font_color", Color(0.55, 0.62, 0.55) if done else Color.WHITE)
		box.add_child(line)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	box.add_child(spacer)
	return box

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_J:
		toggle()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_ESCAPE and is_open:
		close_journal()
		get_viewport().set_input_as_handled()
