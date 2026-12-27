extends Node2D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const BAND_MEMBER_SCRIPT := preload("res://scripts/world/band_member.gd")
const NEON_FLICKER_SCRIPT := preload("res://scripts/world/neon_flicker.gd")
const PIXEL_FILTER := CanvasItem.TEXTURE_FILTER_NEAREST

var player: CharacterBody2D
var hud_label: Label
var prompt_label: Label
var toast_label: Label
var selected_interactable: WorldInteractable
var music_editor_script = preload("res://scripts/music/music_editor.gd")
var editor_open := false
var activities: ActivityController
var progression: Progression
var gear_visuals: GearVisuals
var interactions: InteractionController
var quests: QuestManager
var locations: LocationManager

func _ready() -> void:
	y_sort_enabled = true
	_setup_camera()
	_build_environment()
	_build_room_collisions()
	_build_props()
	_build_interactables()
	_spawn_player()
	_build_band()
	_build_overlays()
	_build_ui()
	_build_version_label()
	activities = ActivityController.new()
	add_child(activities)
	activities.setup(self)
	progression = Progression.new()
	add_child(progression)
	progression.setup(self)
	gear_visuals = GearVisuals.new()
	add_child(gear_visuals)
	gear_visuals.setup(self)
	interactions = InteractionController.new()
	add_child(interactions)
	interactions.setup(self)
	quests = QuestManager.new()
	add_child(quests)
	quests.setup(self)
	locations = LocationManager.new()
	add_child(locations)
	locations.setup(self)
	GameState.create_starter_band()
	GameState.notification_requested.connect(_show_toast)
	GameState.money_changed.connect(_refresh_hud)
	TimeManager.time_changed.connect(_on_time_changed)
	_refresh_hud()
	_show_toast("Welcome home. Build your first band.")

func _setup_camera() -> void:
	var cam := Camera2D.new()
	cam.name = "RoomCamera"
	cam.position = WorldLayout.ROOM_SIZE * 0.5
	cam.zoom = Vector2(2, 2)
	add_child(cam)
	cam.make_current()

func _build_environment() -> void:
	var room := Sprite2D.new()
	room.name = "RoomArt"
	room.texture = load("res://art/environment/room_bg.png")
	room.centered = false
	room.z_index = -100
	room.texture_filter = PIXEL_FILTER
	add_child(room)

func _build_room_collisions() -> void:
	var bounds := StaticBody2D.new()
	bounds.name = "RoomBounds"
	add_child(bounds)
	var r := WorldLayout.WALK_RECT
	_add_rect(bounds, Rect2(r.position.x - 40.0, r.position.y - 40.0, r.size.x + 80.0, 40.0))
	_add_rect(bounds, Rect2(r.position.x - 40.0, r.end.y, r.size.x + 80.0, 40.0))
	_add_rect(bounds, Rect2(r.position.x - 40.0, r.position.y, 40.0, r.size.y))
	_add_rect(bounds, Rect2(r.end.x, r.position.y, 40.0, r.size.y))

func _add_rect(parent: Node, rect: Rect2) -> void:
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	shape_node.shape = shape
	shape_node.position = rect.get_center()
	parent.add_child(shape_node)

func _build_props() -> void:
	for entry in WorldLayout.PLACEMENTS:
		var id: String = entry[0]
		var info: Dictionary = WorldLayout.PROPS[id]
		var origin: Vector2 = info["origin"]
		var holder := Node2D.new()
		holder.name = id
		holder.position = Vector2(entry[1], entry[2])
		add_child(holder)
		var sprite := Sprite2D.new()
		sprite.texture = load("res://art/props/%s.png" % id)
		sprite.centered = false
		sprite.offset = -origin
		sprite.texture_filter = PIXEL_FILTER
		holder.add_child(sprite)
		if info["solid"]:
			var body := StaticBody2D.new()
			holder.add_child(body)
			var foot: Rect2 = info["foot"]
			_add_rect(body, foot)

func _build_interactables() -> void:
	for entry in WorldLayout.INTERACTABLES:
		_add_interactable(entry[0], entry[1], Vector2(entry[3], entry[4]), entry[2])
	_add_interactable("toolchest", "Toolchest", Vector2(84, 138), "A messy toolbox.")
	_add_interactable("boxes", "Cable boxes", Vector2(204, 300), "Boxes full of cables.")
	_add_interactable("combo_amp", "Combo amp", Vector2(430, 200), "An old combo amp.")

func _add_interactable(id: String, title_text: String, pos: Vector2, desc: String) -> void:
	var item: WorldInteractable = WorldInteractable.new()
	item.interaction_id = id
	item.title = title_text
	item.description = desc
	item.position = pos
	item.interaction_radius = 40.0
	item.add_to_group("world_interactables")
	add_child(item)

func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.position = WorldLayout.PLAYER_SPAWN
	add_child(player)

func _build_band() -> void:
	var roles := {"jamie": "drums", "morgan": "bass", "riley": "synthesizer"}
	for entry in WorldLayout.BAND_NPCS:
		var member_name: String = entry[0]
		var npc = BAND_MEMBER_SCRIPT.new()
		npc.name = member_name.capitalize()
		npc.position = Vector2(entry[1], entry[2])
		add_child(npc)
		npc.setup(load("res://art/characters/%s.png" % member_name), player)
		var body := StaticBody2D.new()
		npc.add_child(body)
		_add_rect(body, Rect2(-5.0, -4.0, 10.0, 4.0))
		var role: String = roles.get(member_name, "musician")
		_add_interactable("band_" + member_name, member_name.capitalize(), npc.position + Vector2(0, -14),
			"%s (%s): Ready whenever you are." % [member_name.capitalize(), role])

func _build_overlays() -> void:
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var glow_layers := {
		"glow_static": {},
		"glow_sign_garage": {"flicker_chance": 0.010, "pulse": 0.04},
		"glow_sign_live": {"flicker_chance": 0.006, "pulse": 0.05},
		"glow_string": {"flicker_chance": 0.0, "pulse": 0.22, "pulse_speed": 2.2},
	}
	for layer_name in glow_layers:
		var glow := Sprite2D.new()
		glow.name = layer_name
		glow.texture = load("res://art/fx/%s.png" % layer_name)
		glow.centered = false
		glow.material = add_mat
		glow.z_index = 50
		glow.texture_filter = PIXEL_FILTER
		add_child(glow)
		var settings: Dictionary = glow_layers[layer_name]
		if not settings.is_empty():
			glow.set_script(NEON_FLICKER_SCRIPT)
			for key in settings:
				glow.set(key, settings[key])
	var mul_mat := CanvasItemMaterial.new()
	mul_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	var vignette := Sprite2D.new()
	vignette.name = "Vignette"
	vignette.texture = load("res://art/fx/vignette.png")
	vignette.centered = false
	vignette.material = mul_mat
	vignette.z_index = 60
	vignette.texture_filter = PIXEL_FILTER
	add_child(vignette)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(340, 92)
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 17)
	panel.add_child(hud_label)
	prompt_label = Label.new()
	prompt_label.position = Vector2(16, 650)
	prompt_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(prompt_label)
	toast_label = Label.new()
	toast_label.position = Vector2(372, 674)
	toast_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(toast_label)
	var save_button := Button.new()
	save_button.text = "Save"
	save_button.position = Vector2(1110, 16)
	save_button.pressed.connect(func(): SaveManager.save_game())
	layer.add_child(save_button)
	var load_button := Button.new()
	load_button.text = "Load"
	load_button.position = Vector2(1110, 96)
	load_button.pressed.connect(func(): SaveManager.load_game())
	layer.add_child(load_button)
	var song_button := Button.new()
	song_button.text = "New song"
	song_button.position = Vector2(1110, 56)
	song_button.pressed.connect(_create_demo_song)
	layer.add_child(song_button)
	var studio_button := Button.new()
	studio_button.text = "Open studio"
	studio_button.position = Vector2(1110, 136)
	studio_button.pressed.connect(_open_music_editor)
	layer.add_child(studio_button)
	var hire_button := Button.new()
	hire_button.text = "Find musician"
	hire_button.position = Vector2(1110, 176)
	hire_button.pressed.connect(_hire_demo_musician)
	layer.add_child(hire_button)

func _build_version_label() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.text = "v0.17.0"
	label.position = Vector2(1216, 692)
	label.add_theme_font_size_override("font_size", 14)
	layer.add_child(label)

func _process(_delta: float) -> void:
	if player == null:
		return
	if activities.is_active() or (interactions != null and interactions.dialogue.active):
		prompt_label.text = ""
	elif interactions != null and interactions.hover_text() != "":
		prompt_label.text = interactions.hover_text()
	elif is_instance_valid(player.nearby_interactable):
		prompt_label.text = "[E] %s" % InteractionDefs.display_name(player.nearby_interactable)
	else:
		prompt_label.text = "WASD / flechas: moverte    Clic: caminar o elegir objeto    E: interactuar"

func interact_with(item: WorldInteractable) -> void:
	interactions.run_default(item)

func use_object(item: WorldInteractable) -> void:
	if activities.handles(item.interaction_id):
		activities.start(item.interaction_id)
		return
	match item.interaction_id:
		"bandboard":
			progression.open_gigs()
		"exit":
			locations.go("barrio", "from_garage")
		_:
			GameState.notify(item.description)

func _open_music_editor() -> void:
	if editor_open: return
	activities.stop()
	editor_open = true
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	var layer := CanvasLayer.new()
	layer.name = "MusicStudioLayer"
	get_tree().root.add_child(layer)
	var editor := Control.new()
	editor.set_script(music_editor_script)
	layer.add_child(editor)
	editor.tree_exited.connect(_on_music_editor_exited.bind(layer))

func _on_music_editor_exited(layer: CanvasLayer) -> void:
	editor_open = false
	if is_instance_valid(player):
		player.set_physics_process(true)
		player.set_process_unhandled_input(true)
	if is_instance_valid(layer):
		layer.queue_free()

func _create_demo_song() -> void:
	var project := MusicProject.new("Basement Demo")
	var synth_track := project.add_midi_track("Synth sketch", "synthesizer")
	project.add_note(synth_track, 60, 0.0, 1.0)
	project.add_note(synth_track, 64, 1.0, 1.0)
	project.add_note(synth_track, 67, 2.0, 2.0)
	GameState.songs.append({
		"id": project.song.song_id,
		"title": project.song.title,
		"bpm": project.song.bpm,
		"tracks": project.song.tracks.size(),
		"status": "draft"
	})
	GameState.notify("Created a demo arrangement with a MIDI synth track.")
	TimeManager.advance_minutes(30)

func _hire_demo_musician() -> void:
	if GameState.musicians.size() >= 5:
		GameState.notify("Your current lineup is full for this prototype.")
		return
	GameState.musicians.append({
		"id":"musician_%03d" % (GameState.musicians.size() + 1),
		"name":"Taylor",
		"instrument":"saxophone",
		"technique":28,
		"creativity":58,
		"discipline":42,
		"charisma":47,
		"energy":100,
		"morale":70
	})
	GameState.band_changed.emit()
	GameState.notify("Taylor joined the project as a saxophonist.")
	TimeManager.advance_minutes(60)

func _refresh_hud(_amount: int = 0) -> void:
	if hud_label:
		hud_label.text = "%s  ·  Day %d  ·  %02d:%02d\nMoney: $%d  ·  Band members: %d\nSongs: %d  ·  Followers: %d" % [
			GameState.player_name, TimeManager.day, TimeManager.hour, TimeManager.minute,
			GameState.money, GameState.musicians.size(), GameState.songs.size(), GameState.followers
		]

func _on_time_changed(_day: int, _hour: int, _minute: int) -> void:
	_refresh_hud()

func _show_toast(message: String) -> void:
	if toast_label:
		toast_label.text = message
		toast_label.position.y = 546 if activities and activities.is_active() else 674
