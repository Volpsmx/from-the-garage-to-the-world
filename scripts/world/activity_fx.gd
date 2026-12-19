extends Node2D

const COLOURS := [Color("ff3cb8"), Color("7ae8ff"), Color("f0b820"), Color("a070ff")]
const SKIN := Color("e8b095")
const HOLD := 0.14
const FRAMES := {"drums": 5, "synth": 7}
const DROP := {"drums": 6, "synth": 4}

var mic_holder: Node2D
var _rigs := {}
var _notes: Array = []

func add_rig(node: Node2D, kind: String, who: String) -> void:
	remove_rig(node)
	var prop: Node2D = get_parent().get_node(kind)
	var sheet := Sprite2D.new()
	sheet.texture = load("res://art/playing/%s_%s.png" % [kind, who])
	sheet.hframes = FRAMES[kind]
	sheet.centered = false
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.z_index = 51
	var size := Vector2(sheet.texture.get_width() / FRAMES[kind], sheet.texture.get_height())
	sheet.offset = Vector2(-floorf(size.x / 2.0), DROP[kind] - size.y)
	prop.get_child(0).visible = false
	prop.add_child(sheet)
	_performer_sprite(node).visible = false
	_rigs[node] = {"kind": kind, "sheet": sheet, "prop": prop, "age": 9.0, "rank": 0, "turn": 0}

func remove_rig(node: Node2D) -> void:
	if not _rigs.has(node):
		return
	var rig: Dictionary = _rigs[node]
	rig["sheet"].queue_free()
	rig["prop"].get_child(0).visible = true
	_performer_sprite(node).visible = true
	_rigs.erase(node)

func _performer_sprite(node: Node2D) -> Sprite2D:
	return node.sprite

func strike(node: Node2D, key: int) -> void:
	if not _rigs.has(node):
		return
	var rig: Dictionary = _rigs[node]
	var frame := 0
	var rank := 1
	if rig["kind"] == "drums":
		match key:
			0:
				rig["sheet"].position.y = 1.0
				rig["age"] = minf(rig["age"], HOLD * 0.5)
				return
			2, 3: frame = 1
			7: frame = 3; rank = 3
			_: frame = 2; rank = 2
		if rig["age"] < 0.03 and rank < rig["rank"]:
			return
	else:
		rig["turn"] += 1
		if key >= 6:
			frame = 3 + rig["turn"] % 2
		elif key >= 4:
			frame = 6
		else:
			frame = 5 if rig["turn"] % 2 == 0 else 1
	rig["sheet"].frame = frame
	rig["rank"] = rank
	rig["age"] = 0.0

func note(at: Vector2, index: int) -> void:
	_notes.append([at, 0.0, COLOURS[index % COLOURS.size()]])

func clear() -> void:
	_notes.clear()
	for node in _rigs.keys():
		remove_rig(node)
	mic_holder = null
	queue_redraw()

func _process(delta: float) -> void:
	for n in _notes:
		n[0] += Vector2(0, -18.0 * delta)
		n[1] += delta
	_notes = _notes.filter(func(n): return n[1] < 0.9)
	for rig in _rigs.values():
		rig["age"] += delta
		if rig["age"] >= HOLD:
			rig["sheet"].frame = 0
			rig["sheet"].position.y = 0.0
	queue_redraw()

func _px(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c)

func _draw() -> void:
	if mic_holder:
		var m := mic_holder.global_position + Vector2(-2, -21)
		_px(m.x, m.y, 4, 4, Color("c8c4d8"))
		_px(m.x + 1, m.y + 1, 2, 1, Color("ffffff"))
		_px(m.x + 1, m.y + 4, 2, 5, Color("14101c"))
		_px(m.x + 3, m.y + 7, 3, 2, SKIN)
	for n in _notes:
		var p: Vector2 = n[0]
		var c: Color = n[2]
		c.a = 1.0 - n[1] / 0.9
		_px(p.x, p.y + 4, 3, 2, c)
		_px(p.x + 2, p.y - 1, 1, 6, c)
		_px(p.x + 3, p.y - 1, 2, 2, c)
