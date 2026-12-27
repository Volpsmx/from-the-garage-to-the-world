class_name GigStage
extends Node2D

signal finished

const W := GigBackdrops.W
const H := GigBackdrops.H
const SCALE := [0, 3, 5, 7, 10, 12, 15, 17]
const HOLD := 0.14
const JAMIE := Vector2(205, 124)
const RILEY := Vector2(118, 140)
const MORGAN := Vector2(332, 140)
const ALEX := Vector2(252, 149)
const CROWD_FRAMES := 24

const CROWD := {
	"empty_lot": {"max": 26, "rows": 3, "y": 196, "gap": 15, "margin": 60},
	"house_party": {"max": 24, "rows": 3, "y": 196, "gap": 15, "margin": 70},
	"dive_bar": {"max": 32, "rows": 4, "y": 194, "gap": 14, "margin": 40},
	"cantina": {"max": 36, "rows": 4, "y": 194, "gap": 14, "margin": 40},
	"wedding": {"max": 30, "rows": 3, "y": 196, "gap": 15, "margin": 60},
	"indie_club": {"max": 54, "rows": 5, "y": 190, "gap": 13, "margin": 12},
	"festival_local": {"max": 66, "rows": 5, "y": 190, "gap": 13, "margin": 6},
	"theater": {"max": 40, "rows": 4, "y": 190, "gap": 17, "margin": 20},
	"stadium": {"max": 78, "rows": 5, "y": 190, "gap": 13, "margin": 4},
}
const BEAMS := {
	"empty_lot": 1, "house_party": 1, "dive_bar": 3, "cantina": 2, "wedding": 2,
	"indie_club": 5, "festival_local": 4, "theater": 3, "stadium": 6,
}
const SEATED := ["theater"]
const PHONES := ["stadium", "festival_local", "theater", "indie_club"]

var venue: Dictionary = {}
var theme := "empty_lot"
var accent := Color("ff3cb8")
var energy := 0.5
var duration := 18.0
var _events: Array = []
var _idx := 0
var _t := 0.0
var _flash := 0.0
var _done := false

var _back: Node2D
var _lights: Node2D
var _bulbs: Array = []
var _particles: Array = []
var _crowd: Array = []
var _hud: CanvasLayer
var _title: Label
var _comment: Label
var _bar: ColorRect
var _bar_back: ColorRect
var _mix_note := 0

var _jamie: Sprite2D
var _riley: Sprite2D
var _morgan: Sprite2D
var _alex: Sprite2D
var _mic: Sprite2D
var _drum_state := {"age": 9.0, "rank": 0}
var _synth_state := {"age": 9.0, "turn": 0}
var _hit := {"morgan": 0.0, "alex": 0.0, "jamie": 0.0, "riley": 0.0}
var _alex_free := false

func setup(venue_data: Dictionary, events: Array, score: float, fans: int) -> void:
	venue = venue_data
	theme = str(venue.get("theme", "empty_lot"))
	accent = Color(str(venue.get("accentHex", "#ff3cb8")))
	energy = clampf(score / 100.0, 0.05, 1.0)
	_events = events.duplicate()
	_events.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var last := 0.0
	var has_alex := false
	for ev in _events:
		last = maxf(last, float(ev[0]))
		if ev[1] == "guitar" or ev[1] == "voice":
			has_alex = true
	_alex_free = not has_alex
	duration = last + 1.6
	scale = Vector2(3, 3)
	_build_back()
	_build_gear()
	_build_performers()
	_build_crowd(fans)
	_build_lights()
	_build_hud()

func _build_back() -> void:
	_back = Node2D.new()
	_back.draw.connect(func(): GigBackdrops.draw(_back, theme, accent))
	add_child(_back)

func _sprite(path: String, frames := 1, offset := Vector2.ZERO) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.hframes = frames
	s.centered = false
	s.offset = offset
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s

func _build_gear() -> void:
	var owned: Array = GameState.owned_gear
	var pieces: Array = []
	if owned.has("acoustic_foam"):
		pieces.append(["foam", Vector2(30, 148), Vector2(17, 51), null])
		pieces.append(["foam", Vector2(420, 148), Vector2(17, 51), null])
	if owned.has("tube_amp"):
		pieces.append(["tube_amp", Vector2(52, 132), Vector2(19, 43), null])
		pieces.append(["tube_amp", Vector2(374, 130), Vector2(19, 43), null])
	if owned.has("analog_rack"):
		pieces.append(["rack", Vector2(398, 146), Vector2(14, 47), null])
	if owned.has("studio_monitors"):
		pieces.append(["monitors", Vector2(176, 154), Vector2(6, 16), Rect2(0, 0, 12, 18)])
		pieces.append(["monitors", Vector2(300, 154), Vector2(6, 16), Rect2(46, 0, 12, 18)])
	pieces.sort_custom(func(a, b): return a[1].y < b[1].y)
	for pc in pieces:
		var sp := _sprite("res://art/gear/%s.png" % pc[0], 1, -(pc[2] as Vector2))
		sp.position = pc[1]
		if pc[3] != null:
			sp.region_enabled = true
			sp.region_rect = pc[3]
		add_child(sp)
	if owned.has("neon_sign") and not theme in ["dive_bar", "stadium", "festival_local", "theater"]:
		var neon := _sprite("res://art/gear/neon.png", 1, Vector2(-32, -14))
		neon.position = Vector2(213, 40)
		add_child(neon)
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var glow := _sprite("res://art/gear/neon.png", 1, Vector2(-32, -14))
		glow.position = neon.position
		glow.material = mat
		glow.modulate = Color(1, 1, 1, 0.5)
		add_child(glow)

func _build_performers() -> void:
	_jamie = _sprite("res://art/playing/drums_jamie.png", 5, Vector2(-35, -77))
	_jamie.position = Vector2(JAMIE.x, JAMIE.y)
	var kit := _sprite("res://art/props/drums.png", 1, Vector2(-43, -65))
	kit.position = JAMIE
	add_child(_jamie)
	add_child(kit)
	var keys := _sprite("res://art/props/synth.png", 1, Vector2(-37, -43))
	keys.position = RILEY
	_riley = _sprite("res://art/playing/synth_riley.png", 7, Vector2(-35, -60))
	_riley.position = RILEY
	add_child(keys)
	add_child(_riley)
	_morgan = _sprite("res://art/characters/morgan_extras.png", 5, Vector2(-16, -38))
	_morgan.frame = 1
	_morgan.position = MORGAN
	_alex = _sprite("res://art/characters/alex_extras.png", 5, Vector2(-16, -38))
	_alex.frame = 1
	_alex.position = ALEX
	_mic = _sprite("res://art/props/mic_stand.png", 1, Vector2(-13, -57))
	_mic.position = ALEX + Vector2(19, 1)
	for n in [_morgan, _alex, _mic]:
		add_child(n)

func _build_crowd(fans: int) -> void:
	var cfg: Dictionary = CROWD.get(theme, CROWD["empty_lot"])
	var slots: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(venue.get("id", theme))) + 11
	var rows: int = cfg["rows"]
	var margin: float = cfg["margin"]
	for row in rows:
		var y: float = float(cfg["y"]) + row * float(cfg["gap"])
		var spacing := 21.0
		var x: float = margin + (10.0 if row % 2 == 1 else 0.0)
		if theme == "theater":
			spacing = 22.0
			x = 17.0 + (row % 2) * 10.0
		while x < W - margin:
			if theme == "theater" and absf(x - 213.0) < 26.0:
				x += spacing
				continue
			slots.append({"pos": Vector2(x + rng.randf_range(-2.0, 2.0), y + rng.randf_range(-1.0, 1.0)), "row": row})
			x += spacing
	for s in slots:
		s["rank"] = float(s["row"]) + absf(s["pos"].x - 213.0) / 120.0 + rng.randf() * 0.9
	slots.sort_custom(func(a, b): return a["rank"] < b["rank"])
	var capacity := maxi(1, int(venue.get("capacity", 50)))
	var count := clampi(int(round(float(fans) / float(capacity) * float(cfg["max"]))), 3, mini(slots.size(), int(cfg["max"])))
	slots = slots.slice(0, count)
	slots.sort_custom(func(a, b): return a["pos"].y < b["pos"].y)
	var tex: Texture2D = load("res://art/crowd.png")
	for s in slots:
		var person := rng.randi() % 12
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.hframes = CROWD_FRAMES
		sp.centered = false
		sp.offset = Vector2(-16, -38)
		sp.frame = person * 2
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = s["pos"]
		add_child(sp)
		_crowd.append({"sprite": sp, "base": s["pos"], "phase": rng.randf() * TAU, "person": person, "phone": theme in PHONES and rng.randf() < 0.28, "arms_at": rng.randf_range(0.15, 0.85)})

func _build_lights() -> void:
	_lights = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lights.material = mat
	_lights.draw.connect(_draw_lights)
	add_child(_lights)
	_bulbs = GigBackdrops.bulbs(theme)

func _build_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 10
	add_child(_hud)
	var top := ColorRect.new()
	top.color = Color(0, 0, 0, 0.4)
	top.position = Vector2(0, 0)
	top.size = Vector2(1280, 56)
	_hud.add_child(top)
	_title = Label.new()
	_title.position = Vector2(20, 8)
	_title.text = "EN VIVO   %s" % str(venue.get("name", ""))
	_title.add_theme_font_size_override("font_size", 24)
	_title.add_theme_color_override("font_color", Color("ffffff"))
	_hud.add_child(_title)
	var sub := Label.new()
	sub.position = Vector2(20, 34)
	sub.text = str(venue.get("subtitle", ""))
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", accent.lightened(0.4))
	_hud.add_child(sub)
	var skip := Label.new()
	skip.position = Vector2(1000, 20)
	skip.text = "Enter: saltar"
	skip.add_theme_font_size_override("font_size", 13)
	skip.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	_hud.add_child(skip)
	var bottom := ColorRect.new()
	bottom.color = Color(0, 0, 0, 0.6)
	bottom.position = Vector2(0, 664)
	bottom.size = Vector2(1280, 56)
	_hud.add_child(bottom)
	_comment = Label.new()
	_comment.position = Vector2(20, 674)
	_comment.add_theme_font_size_override("font_size", 19)
	_comment.add_theme_color_override("font_color", Color("f0b820"))
	_hud.add_child(_comment)
	_bar_back = ColorRect.new()
	_bar_back.color = Color(1, 1, 1, 0.18)
	_bar_back.position = Vector2(0, 716)
	_bar_back.size = Vector2(1280, 4)
	_hud.add_child(_bar_back)
	_bar = ColorRect.new()
	_bar.color = accent
	_bar.position = Vector2(0, 716)
	_bar.size = Vector2(0, 4)
	_hud.add_child(_bar)

func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	_flash = maxf(0.0, _flash - delta * 3.2)
	while _idx < _events.size() and float(_events[_idx][0]) <= _t:
		_play(_events[_idx])
		_idx += 1
	_animate(delta)
	_lights.queue_redraw()
	_bar.size.x = 1280.0 * clampf(_t / duration, 0.0, 1.0)
	var lines := ["Afinan rápido y arrancan el primer tema...", "La gente empieza a mover la cabeza.", "Alguien grita el nombre de la banda.", "Llega el solo. Se escucha hasta la calle.", "Último estribillo, todos cantando."]
	_comment.text = lines[mini(lines.size() - 1, int(_t / duration * lines.size()))]
	if _t >= duration:
		_end()

func _unhandled_input(event: InputEvent) -> void:
	if _done or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_end()

func _end() -> void:
	if _done:
		return
	_done = true
	finished.emit()

func _play(ev: Array) -> void:
	var inst := str(ev[1])
	var key := int(ev[2])
	match inst:
		"drums":
			_hit["jamie"] = 0.12
			_strike_drums(key)
			if key == 0 or key == 1:
				_flash = 1.0
			if key == 7:
				_burst()
		"synth":
			_hit["riley"] = 0.12
			var idx := SCALE.find(key - 57)
			_strike_synth(idx if idx >= 0 else key % 8)
		"bass":
			_hit["morgan"] = 0.12
			if _alex_free and (_mix_note % 2 == 0):
				_hit["alex"] = 0.12
			_mix_note += 1
		_:
			_hit["alex"] = 0.12

func _strike_drums(key: int) -> void:
	match key:
		0:
			_jamie.position.y = JAMIE.y + 1.0
			_drum_state["age"] = minf(_drum_state["age"], HOLD * 0.5)
			return
		2, 3:
			_jamie.frame = 1
			_drum_state["rank"] = 1
		7:
			_jamie.frame = 3
			_drum_state["rank"] = 3
		_:
			if _drum_state["age"] < 0.03 and _drum_state["rank"] > 2:
				return
			_jamie.frame = 2
			_drum_state["rank"] = 2
	_drum_state["age"] = 0.0

func _strike_synth(index: int) -> void:
	_synth_state["turn"] += 1
	var turn: int = _synth_state["turn"]
	if index >= 6:
		_riley.frame = 3 + turn % 2
	elif index >= 4:
		_riley.frame = 6
	else:
		_riley.frame = 5 if turn % 2 == 0 else 1
	_synth_state["age"] = 0.0

func _animate(delta: float) -> void:
	_drum_state["age"] += delta
	_synth_state["age"] += delta
	if _drum_state["age"] > HOLD:
		_jamie.frame = 0
		_drum_state["rank"] = 0
		_jamie.position.y = JAMIE.y
	if _synth_state["age"] > HOLD:
		_riley.frame = 0
	for k in _hit.keys():
		_hit[k] = maxf(0.0, _hit[k] - delta)
	_morgan.position.y = MORGAN.y + (1.0 if _hit["morgan"] > 0.0 else 0.0)
	_morgan.position.x = MORGAN.x + roundf(sin(_t * 2.6))
	_alex.position.y = ALEX.y + (1.0 if _hit["alex"] > 0.0 else 0.0) - (1.0 if sin(_t * 9.0) > 0.7 and energy > 0.5 else 0.0)
	_alex.position.x = ALEX.x + roundf(sin(_t * 1.7) * 3.0)
	var show := clampf(_t / maxf(duration, 0.1), 0.0, 1.0)
	var heat := clampf(energy * (0.45 + 0.7 * sin(show * PI)) + _flash * 0.25, 0.0, 1.0)
	var rate := 6.0 + 5.0 * heat
	for p in _crowd:
		var sp: Sprite2D = p["sprite"]
		var bounce := absf(sin(_t * rate * 0.5 + float(p["phase"])))
		var up: float = floorf(bounce * (0.6 + heat * 2.6))
		if theme in SEATED:
			up = floorf(up * 0.5)
		sp.position = Vector2(float(p["base"].x) + (1.0 if sin(_t * 1.5 + float(p["phase"])) > 0.8 and heat > 0.5 else 0.0), float(p["base"].y) - up)
		var arms := heat > float(p["arms_at"]) and sin(_t * rate * 0.25 + float(p["phase"]) * 2.0) > -0.2
		sp.frame = int(p["person"]) * 2 + (1 if arms else 0)
	_update_particles(delta)

func _burst() -> void:
	var spots: Array = [Vector2(112, 150), Vector2(318, 150)]
	if theme in ["festival_local", "wedding", "house_party"]:
		spots = [Vector2(70, 150), Vector2(213, 120), Vector2(357, 150)]
	var confetti := theme in ["festival_local", "wedding", "house_party", "cantina"]
	for s in spots:
		for i in 26:
			var a := randf_range(-PI * 0.9, -PI * 0.1)
			var sp := randf_range(40.0, 110.0)
			var col: Color = Color("ffd060") if not confetti else [Color("ff3cb8"), Color("f0b820"), Color("7ae8ff"), Color("3acb9a"), Color("fff")][i % 5]
			_particles.append({"p": s, "v": Vector2(cos(a), sin(a)) * sp, "life": randf_range(0.8, 1.5), "col": col, "g": 90.0 if not confetti else 40.0})

func _update_particles(delta: float) -> void:
	for p in _particles:
		p["v"].y += float(p["g"]) * delta
		p["p"] += p["v"] * delta
		p["life"] -= delta
	_particles = _particles.filter(func(p): return p["life"] > 0.0)

func _draw_lights() -> void:
	var beams: int = BEAMS.get(theme, 1)
	var cols := [accent, Color("7ae8ff"), Color("ff3cb8"), Color("f0b820"), Color("7a6aff"), Color("3acb9a")]
	var warm := theme in ["empty_lot", "house_party", "cantina", "wedding", "theater"]
	for i in beams:
		var sx := (float(i) + 0.5) / float(beams) * 300.0 + 60.0
		var sway := sin(_t * (0.9 + i * 0.23) + i * 1.7) * 70.0
		var tx := 213.0 + sway * (1.0 if i % 2 == 0 else -1.0) + (float(i) - float(beams - 1) * 0.5) * 18.0
		var col: Color = cols[(i + int(_t * 0.6)) % cols.size()]
		if warm:
			col = Color("ffd89a") if theme != "theater" else Color("fff0c0")
		var a := (0.07 + 0.05 * energy) + _flash * 0.11
		var top_y := 14.0 if theme != "empty_lot" else 40.0
		var poly := PackedVector2Array([Vector2(sx - 3, top_y), Vector2(sx + 3, top_y), Vector2(tx + 34, 164), Vector2(tx - 34, 164)])
		_lights.draw_colored_polygon(poly, Color(col.r, col.g, col.b, a))
		_lights.draw_circle(Vector2(tx, 156), 24.0, Color(col.r, col.g, col.b, 0.05 + _flash * 0.07))
	if _flash > 0.0:
		_lights.draw_rect(Rect2(60, GigBackdrops.STAGE_BACK, 307, GigBackdrops.STAGE_LIP - GigBackdrops.STAGE_BACK), Color(accent.r, accent.g, accent.b, 0.10 * _flash))
	for i in _bulbs.size():
		var b: Vector2 = _bulbs[i]
		var tw := 0.5 + 0.5 * sin(_t * 3.0 + float(i) * 1.9)
		_lights.draw_circle(b, 3.5, Color(1.0, 0.8, 0.45, 0.10 + 0.14 * tw))
		_lights.draw_rect(Rect2(b.x - 1, b.y - 1, 2, 2), Color(1.0, 0.9, 0.6, 0.55 + 0.4 * tw))
	_draw_screens()
	if theme in PHONES:
		for p in _crowd:
			if p["phone"] and p["sprite"].frame % 2 == 1:
				var q: Vector2 = p["sprite"].position
				_lights.draw_rect(Rect2(q.x - 1, q.y - 34, 3, 4), Color(0.8, 0.95, 1.0, 0.8))
	for p in _particles:
		var pp: Vector2 = p["p"]
		var life: float = clampf(float(p["life"]), 0.0, 1.0)
		var col2: Color = p["col"]
		_lights.draw_rect(Rect2(pp.x, pp.y, 2, 2), Color(col2.r, col2.g, col2.b, life))

func _draw_screens() -> void:
	var rect := Rect2()
	if theme == "stadium":
		rect = Rect2(132, 16, 163, 62)
	elif theme == "festival_local":
		rect = Rect2(132, 32, 163, 54)
	if rect.size.x > 0.0:
		var bars := 14
		for i in bars:
			var h := (0.25 + 0.75 * absf(sin(_t * 3.1 + float(i) * 0.7 + _flash * 2.0))) * rect.size.y * (0.5 + 0.5 * energy)
			var col := accent.lerp(Color("7ae8ff"), float(i) / float(bars))
			_lights.draw_rect(Rect2(rect.position.x + 3 + i * (rect.size.x - 6) / bars, rect.end.y - h - 2, (rect.size.x - 6) / bars - 2, h), Color(col.r, col.g, col.b, 0.8))
		_lights.draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.08 + _flash * 0.12))
	if theme == "dive_bar":
		var pulse := 0.10 + 0.08 * sin(_t * 17.0) * (1.0 if sin(_t * 0.7) > -0.3 else 0.0)
		_lights.draw_rect(Rect2(152, 20, 124, 36), Color(1.0, 0.25, 0.25, pulse))
	if theme == "indie_club" or theme == "theater":
		var fog := 0.04 + 0.02 * sin(_t * 0.8)
		_lights.draw_rect(Rect2(0, 100, W, 60), Color(accent.r, accent.g, accent.b, fog))
