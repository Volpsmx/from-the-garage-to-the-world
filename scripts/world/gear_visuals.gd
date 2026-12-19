class_name GearVisuals
extends Node

const PIXEL := CanvasItem.TEXTURE_FILTER_NEAREST

const LAYOUT := {
	"acoustic_foam": [
		["foam", Vector2(240, 312), Vector2(17, 51), Rect2(-14, -4, 28, 4)],
		["foam", Vector2(276, 312), Vector2(17, 51), Rect2(-14, -4, 28, 4)],
	],
	"neon_sign": [["neon", Vector2(352, 72), Vector2(32, 28), null, -40]],
	"tube_amp": [["tube_amp", Vector2(470, 262), Vector2(19, 43), Rect2(-15, -8, 30, 8)]],
	"studio_monitors": [["monitors", Vector2(194, 124), Vector2(29, 12), null, null, Rect2(14, 5, 30, 12)]],
	"analog_rack": [["rack", Vector2(388, 200), Vector2(14, 47), Rect2(-11, -5, 22, 5)]],
}

var world: Node2D
var _shown := ""
var _nodes: Array = []
var _neon: Node2D

func setup(w: Node2D) -> void:
	world = w
	var t := Timer.new()
	t.wait_time = 0.4
	t.autostart = true
	t.timeout.connect(refresh)
	add_child(t)
	refresh()

func refresh() -> void:
	var key := ",".join(PackedStringArray(GameState.owned_gear))
	if key == _shown:
		return
	_shown = key
	for n in _nodes:
		n.queue_free()
	_nodes.clear()
	_neon = null
	var sofa_node := world.get_node_or_null("sofa")
	if sofa_node and sofa_node.get_child_count() > 0:
		var tex := "res://art/gear/sofa_chester.png" if GameState.owned_gear.has("vintage_sofa") else "res://art/props/sofa.png"
		(sofa_node.get_child(0) as Sprite2D).texture = load(tex)
	for id in LAYOUT.keys():
		if not GameState.owned_gear.has(id):
			continue
		for entry in LAYOUT[id]:
			_place(entry)

func _place(entry: Array) -> void:
	var holder := Node2D.new()
	holder.position = entry[1]
	world.add_child(holder)
	var sp := Sprite2D.new()
	sp.texture = load("res://art/gear/%s.png" % entry[0])
	sp.centered = false
	sp.offset = -(entry[2] as Vector2)
	sp.texture_filter = PIXEL
	if entry.size() > 5 and entry[5] != null:
		sp.region_enabled = true
		sp.region_rect = entry[5]
		sp.offset = -(entry[2] as Vector2)
	holder.add_child(sp)
	if entry[3] != null:
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		var foot: Rect2 = entry[3]
		shape.size = foot.size
		cs.shape = shape
		cs.position = foot.get_center()
		body.add_child(cs)
		holder.add_child(body)
	if entry.size() > 4 and entry[4] != null:
		holder.z_index = int(entry[4])
	if entry[0] == "neon":
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var glow := Sprite2D.new()
		glow.texture = sp.texture
		glow.centered = false
		glow.offset = sp.offset
		glow.material = mat
		glow.modulate = Color(1, 1, 1, 0.5)
		glow.texture_filter = PIXEL
		holder.add_child(glow)
		var tw := glow.create_tween().set_loops()
		tw.tween_property(glow, "modulate:a", 0.15, 0.9)
		tw.tween_property(glow, "modulate:a", 0.6, 0.12)
		tw.tween_property(glow, "modulate:a", 0.45, 1.4)
	_nodes.append(holder)
