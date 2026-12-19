class_name ActivityController
extends Node

const KEYS := [KEY_A, KEY_S, KEY_D, KEY_F, KEY_G, KEY_H, KEY_J, KEY_K]
const BPM := 110
const BEATS := 16
const PASSES := 2
const SCALE := [0, 3, 5, 7, 10, 12, 15, 17]
const DRUM_NAMES := ["Bombo", "Tarola", "Hi-hat", "Abierto", "Tom 1", "Tom 2", "Piso", "Crash"]

const SPOTS := {
	"instruments": {"name": "Guitarra", "inst": "guitar", "root": 45, "pos": Vector2(330, 214), "pose": "guitar"},
	"drums": {"name": "Batería", "inst": "drums", "root": 0, "pos": Vector2(496, 159), "pose": "drums"},
	"synth": {"name": "Sintetizador", "inst": "synth", "root": 57, "pos": Vector2(360, 233), "pose": "synth"},
	"mic": {"name": "Micrófono", "inst": "voice", "root": 57, "pos": Vector2(462, 208), "pose": "sing"},
	"sofa": {"name": "Sillón", "inst": "", "pos": Vector2(120, 281), "pose": "sit"},
	"workbench": {"name": "Computadora", "inst": "", "pos": Vector2(158, 171), "pose": "desk"},
}

var world: Node2D
var bank: InstrumentBank
var current := ""
var takes := {}
var recording_take := false
var recording_band := false
var auto_play := false

var _clock := 0.0
var _last_step := -1
var _events: Array = []
var _event_index := 0
var _home := Vector2.ZERO
var _sheet: Texture2D
var _extras: Texture2D
var _started_frame := 0
var _rest := 0.0
var _anim := 0.0
var _last_recording := ""

var _layer: CanvasLayer
var _title: Label
var _hint: Label
var _pads: HBoxContainer
var _actions: HBoxContainer
var _fx: Node2D
var _mix_player: AudioStreamPlayer

func setup(world_node: Node2D) -> void:
	world = world_node
	bank = InstrumentBank.new()
	add_child(bank)
	_mix_player = AudioStreamPlayer.new()
	add_child(_mix_player)
	_extras = load("res://art/characters/alex_extras.png")
	_fx = preload("res://scripts/world/activity_fx.gd").new()
	_fx.z_index = 52
	world.add_child(_fx)
	_build_ui()

func is_active() -> bool:
	return current != ""

func handles(id: String) -> bool:
	return SPOTS.has(id)

func start(id: String) -> void:
	if is_active():
		return
	var spot: Dictionary = SPOTS[id]
	var player: CharacterBody2D = world.player
	current = id
	_started_frame = Engine.get_process_frames()
	_home = player.position
	_sheet = player.sprite.texture
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	player.velocity = Vector2.ZERO
	player.get_node("CollisionShape2D").set_deferred("disabled", true)
	player.position = spot["pos"]
	_apply_pose(spot["pose"])
	if id == "drums":
		_fx.add_rig(player, "drums", "alex")
	elif id == "synth":
		_fx.add_rig(player, "synth", "alex")
	elif id == "mic":
		_fx.mic_holder = player
	if id == "drums":
		_band("jamie").position = Vector2(446, 232)
	if id == "synth":
		_band("riley").position = Vector2(414, 229)
	if id == "mic":
		_band("jamie").position = Vector2(500, 228)
	_layer.visible = true
	_refresh_panel()
	if id == "instruments":
		GameState.notify("Agarraste la guitarra. Equipo: " + ", ".join(GameState.owned_instruments))
	elif id == "sofa":
		GameState.notify("Te echas un rato en el sillón. El tiempo pasa...")
	else:
		GameState.notify(spot["name"])

func stop() -> void:
	if not is_active():
		return
	var player: CharacterBody2D = world.player
	_cancel_band()
	recording_take = false
	auto_play = false
	_layer.visible = false
	world.toast_label.text = ""
	world.toast_label.position.y = 674
	_fx.clear()
	player.sprite.texture = _sheet
	player.sprite.hframes = 5
	player.sprite.vframes = 4
	player.sprite.position = Vector2.ZERO
	player.sprite.frame_coords = Vector2i(4, player.facing_row)
	player.position = _home
	player.get_node("CollisionShape2D").set_deferred("disabled", false)
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	if current == "drums":
		_restore_member("jamie")
	if current == "synth":
		_restore_member("riley")
	if current == "mic":
		_restore_member("jamie")
	current = ""

func _apply_pose(pose: String) -> void:
	var sprite: Sprite2D = world.player.sprite
	sprite.position = Vector2.ZERO
	match pose:
		"guitar": _use_extra(sprite, 1)
		"sit":
			_use_extra(sprite, 4)
			sprite.position = Vector2(0, -7)
		"desk":
			sprite.frame_coords = Vector2i(4, 3)
			sprite.position = Vector2(0, -10)
		_:
			sprite.frame_coords = Vector2i(4, 0)

func _use_extra(sprite: Sprite2D, column: int) -> void:
	sprite.texture = _extras
	sprite.vframes = 1
	sprite.hframes = 5
	sprite.frame_coords = Vector2i(column, 0)

func _unhandled_input(event: InputEvent) -> void:
	if not is_active() or world.progression.is_open or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var code: int = event.physical_keycode
	if code == KEY_ESCAPE or (code == KEY_E and Engine.get_process_frames() != _started_frame):
		stop()
	elif SPOTS[current]["inst"] != "" and code in KEYS:
		play_pad(KEYS.find(code))
	elif SPOTS[current]["inst"] != "" and code == KEY_R:
		toggle_take()
	elif SPOTS[current]["inst"] != "" and code == KEY_SPACE:
		toggle_auto()
	else:
		return
	get_viewport().set_input_as_handled()

func play_pad(index: int) -> void:
	if not is_active():
		return
	var spot: Dictionary = SPOTS[current]
	var inst: String = spot["inst"]
	var key: int = index if inst == "drums" else int(spot["root"]) + SCALE[index]
	bank.play(inst, key)
	if recording_take:
		takes[inst].append([_clock * BPM / 60.0, key])
	_fx.strike(world.player, key if inst == "drums" else index)
	_react(world.player.global_position, inst, index)

func toggle_take() -> void:
	var inst: String = SPOTS[current]["inst"]
	recording_take = not recording_take
	if recording_take:
		auto_play = false
		takes[inst] = []
		_clock = 0.0
		_last_step = -1
		GameState.notify("Grabando tu toma: toca durante %d tiempos." % BEATS)
	else:
		GameState.notify("Toma guardada (%d notas). Se suma al grabar en la compu." % takes[inst].size())
	_refresh_panel()

func toggle_auto() -> void:
	auto_play = not auto_play
	recording_take = false
	_clock = 0.0
	_last_step = -1
	_refresh_panel()

func _process(delta: float) -> void:
	if not is_active():
		return
	_anim += delta
	_rest = maxf(0.0, _rest - delta)
	var sprite: Sprite2D = world.player.sprite
	var pose: String = SPOTS[current]["pose"]
	if pose in ["guitar", "synth", "drums", "sing"]:
		sprite.position.y = 1.0 if _rest > 0.12 else 0.0
	if recording_band:
		_step_band(delta)
		return
	if current == "sofa":
		_clock += delta
		if _clock >= 2.0:
			_clock = 0.0
			TimeManager.advance_minutes(20)
			for m in GameState.musicians:
				m["energy"] = mini(100, int(m.get("energy", 100)) + 5)
				m["morale"] = mini(100, int(m.get("morale", 75)) + 2 + world.progression.gear_total("bonusMoodRecovery") / 5)
		return
	if not (recording_take or auto_play):
		return
	_clock += delta
	var step := int(_clock * BPM / 60.0 * 2.0)
	if recording_take:
		if step / 2 >= BEATS:
			toggle_take()
		elif step != _last_step and step % 2 == 0:
			bank.play("drums", 2, -14.0)
	elif step != _last_step:
		var inst: String = SPOTS[current]["inst"]
		for note in _riff(inst, step % (BEATS * 2)):
			var index: int = note if inst == "drums" else maxi(0, SCALE.find(note - int(SPOTS[current]["root"])))
			play_pad(index)
	_last_step = step

func _riff(inst: String, s: int) -> Array:
	var roots := [45, 45, 41, 43]
	var root: int = roots[(s / 8) % 4]
	match inst:
		"drums":
			var hits := [2]
			if s % 8 in [0, 5]: hits.append(0)
			if s % 4 == 2: hits.append(1)
			if s == 0: hits.append(7)
			return hits
		"bass":
			return [root - 12] if s % 8 in [0, 2, 3, 5, 6] else []
		"guitar":
			return [45 + SCALE[[0, 2, 3, 4, 3, 2, 1, 2][s % 8]]] if s % 8 != 7 else []
		"synth":
			return [57 + SCALE[[0, 3, 5, 3][(s / 2) % 4]]] if s % 2 == 0 else []
		"voice":
			return [57 + SCALE[[3, 4, 3, 2, 0, 2, 3, 1][(s / 4) % 8]]] if s % 4 == 0 else []
	return []

func _react(at: Vector2, _inst: String, index: int) -> void:
	_rest = 0.2
	_fx.note(at + Vector2(randf_range(-10, 10), -40), index)

func record_band() -> void:
	if current != "workbench" or recording_band:
		return
	var beat := 60.0 / BPM
	_events.clear()
	var parts := {"drums": "jamie", "bass": "morgan", "synth": "riley"}
	for loop in PASSES:
		for s in BEATS * 2:
			var at: float = (loop * BEATS * 2 + s) * beat / 2.0
			for inst in parts:
				for key in _riff(inst, s):
					_events.append([at, inst, key, parts[inst]])
		for inst in takes:
			if inst == "drums" and takes[inst].size() > 0:
				_events = _events.filter(func(ev): return not (ev[1] == "drums" and ev[0] >= loop * BEATS * beat))
			for take_note in takes[inst]:
				_events.append([(loop * BEATS + float(take_note[0])) * beat, inst, take_note[1], "jamie" if inst == "drums" else ""])
	_events.sort_custom(func(a, b): return a[0] < b[0])
	var mix := _mixdown(BEATS * PASSES * beat + 1.0)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://recordings"))
	var stamp := int(Time.get_unix_time_from_system())
	_last_recording = "user://recordings/take_%d.wav" % stamp
	var wav := InstrumentBank.to_wav(mix)
	wav.save_to_wav(_last_recording)
	_save_song(stamp)
	var jamie = _band("jamie")
	jamie.position = Vector2(496, 159)
	var riley = _band("riley")
	riley.position = Vector2(360, 233)
	var morgan = _band("morgan")
	morgan.perform(load("res://art/characters/morgan_extras.png"))
	jamie.perform(null)
	riley.perform(null)
	_fx.add_rig(jamie, "drums", "jamie")
	_fx.add_rig(riley, "synth", "riley")
	recording_band = true
	_clock = 0.0
	_event_index = 0
	_mix_player.stream = wav
	_mix_player.play()
	_refresh_panel()
	GameState.notify("REC  La banda está tocando...")

func _mixdown(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * InstrumentBank.RATE))
	var gains := {"drums": 0.55, "bass": 0.6, "synth": 0.4, "guitar": 0.55, "voice": 0.7}
	for ev in _events:
		var data := bank.samples(ev[1], ev[2])
		var offset := int(ev[0] * InstrumentBank.RATE)
		var gain: float = gains[ev[1]]
		for i in mini(data.size(), out.size() - offset):
			out[offset + i] += data[i] * gain
	for i in out.size():
		out[i] = tanh(out[i])
	return out

func _save_song(stamp: int) -> void:
	var names := {"drums": "Jamie - Drums", "bass": "Morgan - Bass", "synth": "Riley - Synth", "guitar": "Alex - Guitar", "voice": "Alex - Vocals"}
	var tracks: Array = []
	var beat := 60.0 / BPM
	for inst in names:
		var notes: Array = []
		for ev in _events:
			var b: float = ev[0] / beat
			if ev[1] == inst and b < BEATS:
				var pitch: int = 48 + int(ev[2]) if inst == "drums" else clampi(int(ev[2]) + (12 if inst == "bass" else 0), 48, 71)
				if absf(b - roundf(b)) < 0.26 and int(roundf(b)) < BEATS:
					notes.append({"pitch": pitch, "start": roundf(b), "length": 1.0, "velocity": 0.75})
		if not notes.is_empty():
			tracks.append({"id": "track_%d" % tracks.size(), "name": names[inst], "type": "midi", "instrument": inst, "audio_path": "", "notes": notes})
	tracks.append({"id": "mix", "name": "Full band recording", "type": "audio", "instrument": "", "audio_path": _last_recording, "notes": []})
	var song_id := "song_%d" % stamp
	var title := "Garage take %d" % (GameState.songs.size() + 1)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://songs"))
	var file := FileAccess.open("user://songs/%s.json" % song_id, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version": 1, "id": song_id, "title": title, "bpm": BPM, "tracks": tracks}, "\t"))
	var quality: int = world.progression.recording_quality(tracks.size() - 1, takes.size())
	GameState.songs.append({"id": song_id, "title": title, "bpm": BPM, "tracks": tracks.size(), "status": "recorded", "quality": quality, "audio_path": _last_recording, "events": compact_events(_events)})
	GameState.notify("Calidad de la grabación: %d / 100" % quality)

func compact_events(events: Array) -> Array:
	var out: Array = []
	for ev in events:
		out.append([snappedf(float(ev[0]), 0.01), str(ev[1]), int(ev[2])])
	return out

func default_events() -> Array:
	var out: Array = []
	var beat := 60.0 / BPM
	for loop in PASSES:
		for s in BEATS * 2:
			var at: float = (loop * BEATS * 2 + s) * beat / 2.0
			for inst in ["drums", "bass", "synth"]:
				for key in _riff(inst, s):
					out.append([snappedf(at, 0.01), inst, int(key)])
	return out

func _step_band(delta: float) -> void:
	_clock += delta
	while _event_index < _events.size() and _events[_event_index][0] <= _clock:
		var ev: Array = _events[_event_index]
		if ev[3] != "":
			var member = _band(ev[3])
			member.hit()
			if ev[1] == "drums":
				_fx.strike(member, ev[2])
			elif ev[1] == "synth":
				_fx.strike(member, maxi(0, SCALE.find(int(ev[2]) - int(SPOTS["synth"]["root"]))))
			if ev[1] != "drums" or ev[2] != 2:
				_fx.note(member.global_position + Vector2(randf_range(-8, 8), -40), int(ev[2]))
		_event_index += 1
	if _clock >= _mix_player.stream.get_length():
		_cancel_band()
		TimeManager.advance_minutes(30)
		GameState.followers += 3
		GameState.money_changed.emit(GameState.money)
		GameState.notify("Canción grabada y guardada. +3 seguidores")
		_refresh_panel()
		world.progression.maybe_event(0.3)

func _cancel_band() -> void:
	if not recording_band:
		return
	recording_band = false
	_mix_player.stop()
	for member_name in ["jamie", "morgan", "riley"]:
		_fx.remove_rig(_band(member_name))
		_restore_member(member_name)

func play_last() -> void:
	if _last_recording != "" and _mix_player.stream != null and not recording_band:
		_mix_player.play()

func _band(member_name: String):
	return world.get_node(member_name.capitalize())

func _restore_member(member_name: String) -> void:
	for entry in WorldLayout.BAND_NPCS:
		if entry[0] == member_name:
			var member = _band(member_name)
			member.position = Vector2(entry[1], entry[2])
			member.rest()

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 5
	_layer.visible = false
	add_child(_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(240, 570)
	panel.custom_minimum_size = Vector2(800, 100)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.04, 0.14, 0.94)
	style.border_color = Color("ff3cb8")
	style.set_border_width_all(2)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	_layer.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	_title = Label.new()
	_title.add_theme_color_override("font_color", Color("7ae8ff"))
	box.add_child(_title)
	_pads = HBoxContainer.new()
	box.add_child(_pads)
	_actions = HBoxContainer.new()
	box.add_child(_actions)
	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 13)
	box.add_child(_hint)

func _button(parent: Node, text: String, action: Callable, width := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(width, 34)
	b.button_down.connect(action)
	parent.add_child(b)
	return b

func _refresh_panel() -> void:
	for box in [_pads, _actions]:
		for child in box.get_children():
			box.remove_child(child)
			child.queue_free()
	var spot: Dictionary = SPOTS[current]
	_title.text = spot["name"] + ("   REC" if recording_take or recording_band else "")
	_hint.text = "E / Esc: salir"
	if spot["inst"] != "":
		for i in 8:
			var key_name := OS.get_keycode_string(KEYS[i])
			var label: String = DRUM_NAMES[i] if spot["inst"] == "drums" else str(i + 1)
			_button(_pads, "%s  %s" % [key_name, label], play_pad.bind(i), 92)
		_button(_actions, "Parar riff" if auto_play else "Tocar riff (Espacio)", toggle_auto)
		_button(_actions, "Terminar toma (R)" if recording_take else "Grabar toma (R)", toggle_take)
		_hint.text = "A S D F G H J K: tocar    E / Esc: soltar"
	elif current == "workbench":
		_button(_actions, "Grabar a la banda", record_band)
		_button(_actions, "Conciertos", world.progression.open_gigs)
		_button(_actions, "Tienda", world.progression.open_shop)
		_button(_actions, "Escuchar última", play_last)
		_button(_actions, "Abrir estudio", func():
			stop()
			world._open_music_editor())
		_button(_actions, "Boceto rápido", func(): world._create_demo_song())
	_button(_actions, "Salir", stop)
