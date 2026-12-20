class_name Progression
extends Node

const Content := preload("res://scripts/data/game_content.gd")
const ACCENT := Color("ff3cb8")
const CYAN := Color("7ae8ff")
const GOLD := Color("f0b820")

var world: Node2D
var is_open := false

var _layer: CanvasLayer
var _body: VBoxContainer
var _frozen := false
var _view := ""
var _live: Dictionary = {}
var _stage_layer: CanvasLayer
var _stage: GigStage
var _player: AudioStreamPlayer

func setup(world_node: Node2D) -> void:
	world = world_node
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_layer = CanvasLayer.new()
	_layer.layer = 8
	_layer.visible = false
	add_child(_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.0, 0.06, 0.72)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(shade)
	var panel := PanelContainer.new()
	panel.position = Vector2(170, 50)
	panel.custom_minimum_size = Vector2(940, 620)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.04, 0.14, 0.98)
	style.border_color = ACCENT
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	_layer.add_child(panel)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 8)
	panel.add_child(_body)

func gear_total(key: String) -> int:
	var total := 0
	for item in Content.GEAR:
		if item["id"] in GameState.owned_gear:
			total += int(item[key])
	return total

func band_average(key: String) -> float:
	if GameState.musicians.is_empty():
		return 0.0
	var sum := 0.0
	for m in GameState.musicians:
		if key == "skill":
			sum += (float(m.get("technique", 30)) + float(m.get("creativity", 30)) + float(m.get("discipline", 30)) + float(m.get("charisma", 30))) / 4.0
		else:
			sum += float(m.get(key, 50))
	return sum / GameState.musicians.size()

func finished_songs() -> Array:
	return GameState.songs.filter(func(s): return s.get("status", "") != "draft")

func recording_quality(instruments: int, player_takes: int) -> int:
	return clampi(30 + 4 * instruments + 6 * player_takes + gear_total("bonusQuality") + int(band_average("skill") * 0.25) + randi_range(0, 5), 10, 100)

func gig_requirement(venue: Dictionary) -> String:
	if GameState.followers < int(venue["minFollowers"]):
		return "Necesitas %d seguidores" % venue["minFollowers"]
	if finished_songs().size() < int(venue["minSongsFinished"]):
		return "Necesitas %d canciones grabadas" % venue["minSongsFinished"]
	if band_average("energy") < float(venue["energyCost"]):
		return "La banda está agotada: descansen en el sillón"
	return ""

func _open(view: String) -> void:
	if not is_open:
		is_open = true
		if not world.activities.is_active():
			var player: CharacterBody2D = world.player
			player.set_physics_process(false)
			player.set_process_unhandled_input(false)
			player.velocity = Vector2.ZERO
			_frozen = true
		_layer.visible = true
	_view = view

func close() -> void:
	if not is_open:
		return
	_player.stop()
	is_open = false
	_layer.visible = false
	if _frozen:
		world.player.set_physics_process(true)
		world.player.set_process_unhandled_input(true)
		_frozen = false

func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_ESCAPE and _view != "live" and _view != "event":
		if _view == "songs":
			open_gigs()
		else:
			close()
		get_viewport().set_input_as_handled()

func _clear() -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()

func _label(text: String, size := 16, color := Color.WHITE, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 880
	return l

func _button(text: String, action: Callable, disabled := false, width := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.disabled = disabled
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(width, 34)
	b.pressed.connect(action)
	return b

func _header(title: String, subtitle := "") -> void:
	_body.add_child(_label(title, 24, CYAN))
	_body.add_child(_label("Dinero $%d    Seguidores %d    Canciones grabadas %d    Energía banda %d%%    Ánimo %d%%" % [
		GameState.money, GameState.followers, finished_songs().size(), int(band_average("energy")), int(band_average("morale"))], 14, GOLD))
	if subtitle != "":
		_body.add_child(_label(subtitle, 14, Color("c8c4d8"), true))
	_body.add_child(HSeparator.new())

func _scroll() -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(900, 400)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(sc)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.custom_minimum_size.x = 880
	sc.add_child(list)
	return list

func _footer(back_text := "Cerrar (Esc)", back: Callable = close) -> void:
	_body.add_child(HSeparator.new())
	_body.add_child(_button(back_text, back, false, 160))

func open_gigs() -> void:
	_open("gigs")
	_clear()
	_header("Cartelera de toquines", "Elige dónde tocar. Mientras más seguidores y canciones grabadas tengas, más puertas se abren.")
	var list := _scroll()
	for venue in Content.VENUES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var info := VBoxContainer.new()
		info.custom_minimum_size.x = 570
		var reason := gig_requirement(venue)
		info.add_child(_label(venue["name"], 17, Color("ffffff") if reason == "" else Color("8a84a0")))
		var sub := _label(venue["subtitle"], 13, Color("c8c4d8"), true)
		sub.custom_minimum_size.x = 0
		info.add_child(sub)
		var detail := "Aforo %d  ·  Pago base $%d  ·  Cuesta %d de energía" % [venue["capacity"], venue["basePay"], venue["energyCost"]]
		info.add_child(_label(detail if reason == "" else detail + "    (bloqueado) " + reason, 13, GOLD if reason == "" else Color("ff6a8a")))
		row.add_child(info)
		row.add_child(_button("Ver escenario", _preview_gig.bind(venue), false, 120))
		row.add_child(_button("Tocar aquí", _pick_song.bind(venue), reason != "", 130))
		list.add_child(row)
		list.add_child(HSeparator.new())
	_footer()

func _pick_song(venue: Dictionary) -> void:
	_open("songs")
	_clear()
	_header(venue["name"], "¿Qué canción van a tocar? Una mejor grabación y mejor equipo dan una mejor presentación.")
	var list := _scroll()
	for song in finished_songs():
		var row := HBoxContainer.new()
		row.add_child(_label("%s    Calidad %d" % [song.get("title", "Canción"), int(song.get("quality", 35))], 17))
		row.get_child(0).custom_minimum_size.x = 660
		row.add_child(_button("Tocar esta", _start_gig.bind(venue, song), false, 140))
		list.add_child(row)
	_footer("Volver (Esc)", open_gigs)

func _start_gig(venue: Dictionary, song: Dictionary) -> void:
	_open("live")
	_clear()
	_live = {"venue": venue, "song": song}
	_roll_gig()
	_layer.visible = false
	_stage_layer = CanvasLayer.new()
	_stage_layer.layer = 9
	add_child(_stage_layer)
	_stage = GigStage.new()
	_stage.setup(venue, _song_events(song), float(_live["perf"]), int(_live["fans"]))
	_stage_layer.add_child(_stage)
	_stage.finished.connect(_finish_gig)
	var stream := _load_mix(str(song.get("audio_path", "")))
	if stream:
		_player.stream = stream
		_player.play()

func _preview_gig(venue: Dictionary) -> void:
	_open("live")
	_clear()
	_live = {"venue": venue, "song": {}, "preview": true}
	_layer.visible = false
	_stage_layer = CanvasLayer.new()
	_stage_layer.layer = 9
	add_child(_stage_layer)
	_stage = GigStage.new()
	_stage.setup(venue, world.activities.default_events(), 75.0, int(int(venue["capacity"]) * 0.7))
	_stage_layer.add_child(_stage)
	_stage.finished.connect(_finish_gig)

func _song_events(song: Dictionary) -> Array:
	var stored: Array = song.get("events", [])
	if not stored.is_empty():
		return stored
	return world.activities.default_events()

func _load_mix(path: String) -> AudioStreamWAV:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var bytes := FileAccess.get_file_as_bytes(path)
	var at := 12
	while at + 8 <= bytes.size():
		var chunk := bytes.slice(at, at + 4).get_string_from_ascii()
		var size := bytes.decode_u32(at + 4)
		if chunk == "data":
			var wav := AudioStreamWAV.new()
			wav.format = AudioStreamWAV.FORMAT_16_BITS
			wav.mix_rate = InstrumentBank.RATE
			wav.data = bytes.slice(at + 8, at + 8 + size)
			return wav
		at += 8 + size
	return null

func _roll_gig() -> void:
	var venue: Dictionary = _live["venue"]
	var song: Dictionary = _live["song"]
	var morale := band_average("morale")
	var perf := 0.5 * float(song.get("quality", 35)) + 0.3 * band_average("skill") + 0.8 * gear_total("bonusSkill") + (morale - 50.0) * 0.2 + randf_range(-8.0, 8.0)
	if band_average("energy") < 35.0:
		perf -= 12.0
	perf = clampf(perf, 5.0, 100.0)
	var draw_size := 8.0 + GameState.followers * 0.9
	var fans := mini(int(venue["capacity"]), int(round(draw_size * (0.6 + perf / 100.0))))
	var gross := float(venue["basePay"]) + fans * float(venue["ticketBonusPerFan"])
	var net := int(round(gross - float(venue["expenseCost"])))
	var followers_gain := maxi(2, int(round(fans * (0.35 + perf / 200.0))))
	var verdict := "Noche desastrosa"
	if perf >= 75.0: verdict = "¡Noche legendaria!"
	elif perf >= 55.0: verdict = "Gran show"
	elif perf >= 35.0: verdict = "Un show decente"
	var mood_change := 8 if perf >= 60.0 else (-10 if perf < 30.0 else 2)
	_live.merge({"perf": perf, "fans": fans, "gross": gross, "net": net, "followers_gain": followers_gain, "verdict": verdict, "mood_change": mood_change}, true)

func _finish_gig() -> void:
	if _stage == null:
		return
	_player.stop()
	_stage_layer.queue_free()
	_stage_layer = null
	_stage = null
	_layer.visible = true
	if _live.get("preview", false):
		open_gigs()
		return
	var venue: Dictionary = _live["venue"]
	var song: Dictionary = _live["song"]
	var perf: float = _live["perf"]
	var fans: int = _live["fans"]
	var gross: float = _live["gross"]
	var net: int = _live["net"]
	var followers_gain: int = _live["followers_gain"]
	var verdict: String = _live["verdict"]
	var mood_change: int = _live["mood_change"]
	GameState.add_money(maxi(net, -GameState.money))
	GameState.followers += followers_gain
	GameState.gigs_played += 1
	var grew := perf >= 50.0
	for m in GameState.musicians:
		m["energy"] = maxi(0, int(m.get("energy", 100)) - int(venue["energyCost"]))
		m["morale"] = clampi(int(m.get("morale", 75)) + mood_change, 0, 100)
		if grew:
			m["technique"] = mini(100, int(m.get("technique", 30)) + 1)
			m["charisma"] = mini(100, int(m.get("charisma", 30)) + 1)
	GameState.band_changed.emit()
	TimeManager.advance_minutes(300)
	_view = "result"
	_clear()
	_body.add_child(_label(verdict, 30, GOLD if perf >= 55.0 else Color("ff6a8a")))
	_body.add_child(_label("%s - %s" % [venue["name"], song.get("title", "Canción")], 16, CYAN))
	_body.add_child(HSeparator.new())
	_body.add_child(_label("Rendimiento: %d / 100" % int(perf), 18))
	_body.add_child(_label("Asistentes: %d de %d" % [fans, venue["capacity"]], 18))
	_body.add_child(_label("Ganancia: %s$%d  (pago $%d, gastos $%d)" % ["+" if net >= 0 else "-", absi(net), int(round(gross)), venue["expenseCost"]], 18, GOLD))
	_body.add_child(_label("Seguidores nuevos: +%d" % followers_gain, 18, CYAN))
	_body.add_child(_label("Energía de la banda: -%d    Ánimo: %s%d" % [venue["energyCost"], "+" if mood_change >= 0 else "", mood_change], 16, Color("c8c4d8")))
	if grew:
		_body.add_child(_label("Aprendieron del escenario: la banda mejoró su técnica y carisma.", 14, Color("c8c4d8")))
	_body.add_child(HSeparator.new())
	_body.add_child(_button("Continuar", func():
		if not maybe_event(1.0 if randf() < 0.4 else 0.0):
			open_gigs()
		, false, 160))

func open_shop() -> void:
	_open("shop")
	_clear()
	_header("Tienda de equipo", "Todo lo que compres mejora la calidad de tus grabaciones, el show en vivo o la recuperación de la banda.")
	var list := _scroll()
	for item in Content.GEAR:
		var owned: bool = item["id"] in GameState.owned_gear
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var info := VBoxContainer.new()
		info.custom_minimum_size.x = 660
		info.add_child(_label(item["name"], 17, GOLD if owned else Color.WHITE))
		var desc := _label(item["description"], 13, Color("c8c4d8"), true)
		desc.custom_minimum_size.x = 0
		info.add_child(desc)
		var effects: Array[String] = []
		if int(item["bonusSkill"]) > 0: effects.append("Habilidad en vivo +%d" % item["bonusSkill"])
		if int(item["bonusQuality"]) > 0: effects.append("Calidad de grabación +%d" % item["bonusQuality"])
		if int(item["bonusMoodRecovery"]) > 0: effects.append("Recuperación de ánimo +%d" % item["bonusMoodRecovery"])
		info.add_child(_label("  ·  ".join(effects), 13, CYAN))
		row.add_child(info)
		var text := "Comprado" if owned else "Comprar $%d" % item["cost"]
		row.add_child(_button(text, _buy.bind(item), owned or GameState.money < int(item["cost"]), 140))
		list.add_child(row)
		list.add_child(HSeparator.new())
	_footer()

func _buy(item: Dictionary) -> void:
	if GameState.spend_money(int(item["cost"])):
		GameState.owned_gear.append(str(item["id"]))
		GameState.notify("Compraste: " + str(item["name"]))
		open_shop()

func maybe_event(chance: float) -> bool:
	if chance <= 0.0 or randf() > chance:
		return false
	var pool: Array = Content.EVENTS + ExtraEvents.EVENTS
	_show_event(pool[randi() % pool.size()])
	return true

func _show_event(event: Dictionary) -> void:
	_open("event")
	_clear()
	_body.add_child(_label(event["tag"], 14, ACCENT))
	_body.add_child(_label(event["title"], 24, CYAN, true))
	_body.add_child(_label(event["description"], 17, Color.WHITE, true))
	_body.add_child(HSeparator.new())
	for choice in event["choices"]:
		var b := _button("%s\n%s" % [choice["label"], choice["effectText"]], _apply_event.bind(choice), false, 880)
		b.custom_minimum_size.y = 56
		_body.add_child(b)

func _apply_event(choice: Dictionary) -> void:
	if choice.has("moneyDelta"):
		GameState.add_money(maxi(int(choice["moneyDelta"]), -GameState.money))
	GameState.followers = maxi(0, GameState.followers + int(choice.get("followersDelta", 0)))
	var mood: int = int(choice.get("moodDelta", 0)) + int(choice.get("cohesionDelta", 0)) / 2
	for m in GameState.musicians:
		m["morale"] = clampi(int(m.get("morale", 75)) + mood, 0, 100)
		m["energy"] = clampi(int(m.get("energy", 100)) + int(choice.get("energyDelta", 0)), 0, 100)
	GameState.band_changed.emit()
	GameState.notify(str(choice["effectText"]))
	if world.activities.is_active() and world.activities.current == "workbench":
		close()
	else:
		open_gigs()
