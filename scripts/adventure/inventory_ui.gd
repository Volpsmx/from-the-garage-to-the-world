class_name InventoryUI
extends Node

const SLOTS := 6
const SLOT_SIZE := 56.0

var controller: InteractionController
var panel: PanelContainer
var _layer: CanvasLayer
var _row: HBoxContainer
var _toggle: Button

func setup(owner_controller: InteractionController) -> void:
	controller = owner_controller
	_layer = CanvasLayer.new()
	_layer.layer = 5
	add_child(_layer)
	panel = PanelContainer.new()
	panel.position = Vector2(380, 12)
	panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.03, 0.12, 0.94)
	style.border_color = InteractionController.ACCENT
	style.set_border_width_all(2)
	style.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", style)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 6)
	panel.add_child(_row)
	_layer.add_child(panel)
	_toggle = Button.new()
	_toggle.text = "Inventario (I)"
	_toggle.position = Vector2(1110, 216)
	_toggle.pressed.connect(toggle)
	_layer.add_child(_toggle)
	GameState.inventory_changed.connect(_on_inventory_changed)
	refresh()

func toggle() -> void:
	panel.visible = not panel.visible
	if panel.visible:
		refresh()

func refresh() -> void:
	for child in _row.get_children():
		_row.remove_child(child)
		child.queue_free()
	for i in SLOTS:
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(SLOT_SIZE, SLOT_SIZE)
		if i < GameState.inventory.size():
			var id: String = GameState.inventory[i]
			var icon := TextureRect.new()
			icon.texture = ItemDefs.icon_of(id)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
			slot.add_child(icon)
			slot.tooltip_text = ItemDefs.name_of(id)
			slot.pressed.connect(controller.inventory_clicked.bind(id))
			if controller.selected_item == id:
				slot.modulate = Color(1.0, 0.7, 1.0)
		else:
			slot.disabled = true
		_row.add_child(slot)
	panel.reset_size()

func _on_inventory_changed(added: String) -> void:
	if added != "":
		panel.visible = true
	refresh()

func _unhandled_input(event: InputEvent) -> void:
	if not controller.is_enabled():
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
		toggle()
		get_viewport().set_input_as_handled()
