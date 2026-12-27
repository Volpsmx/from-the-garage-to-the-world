class_name LocationManager
extends Node

signal location_changed(id: String)

const PIXEL_FILTER := CanvasItem.TEXTURE_FILTER_NEAREST
const BAND_MEMBER_SCRIPT := preload("res://scripts/world/band_member.gd")
const NEON_FLICKER_SCRIPT := preload("res://scripts/world/neon_flicker.gd")
const BARRIO_OFFSET := Vector2(1000, 0)
const FADE_TIME := 0.22

const LOCATIONS := {
	"garage": {
		"name": "El garage",
		"center": Vector2(320, 180),
		"walk": Rect2(72, 128, 463, 186),
		"spawns": {"default": Vector2(250, 238), "from_barrio": Vector2(253, 162)},
		"arrival": "",
	},
	"barrio": {
		"name": "El barrio",
		"center": Vector2(1320, 180),
		"walk": Rect2(1024, 184, 832, 146),
		"scroll": [1320.0, 1560.0],
		"spawns": {"default": Vector2(1082, 206), "from_garage": Vector2(1082, 206)},
		"arrival": "Aire fresco. Huele a asfalto, a tacos lejanos y a nada de cable quemado. Qué raro.",
	},
}

const BARRIO_INTERACTABLES := [
	["n_garage", "Puerta del garage", Vector2(1082, 190), "Mi garage."],
	["n_tienda", "Tienda de música", Vector2(1400, 190), "La tienda de música."],
	["n_cuervo", "El Cuervo Negro", Vector2(1552, 190), "Un bar con un cuervo de neón."],
	["n_jaula", "Jaula de Pepe", Vector2(1316, 190), "Una jaula con un periquito."],
	["n_cartel", "Cartel del barrio", Vector2(1148, 190), "Un cartel pegado en la pared."],
	["n_tacos", "Puesto de tacos", Vector2(1720, 192), "Un puesto de tacos."],
]

var world: Node2D
var current := "garage"
var transitioning := false
var instant := false
var chuy: Node2D
var _camera: Camera2D
var _vignette: Sprite2D
var _fade: ColorRect
var _fade_layer: CanvasLayer

func setup(owner_world: Node2D) -> void:
	world = owner_world
	_camera = world.get_node("RoomCamera")
	_build_barrio()
	_build_fade()
	GameState.game_loaded.connect(_on_game_loaded)
	if LOCATIONS.has(GameState.current_location) and GameState.current_location != "garage":
		_teleport(GameState.current_location, "default")

func _process(_delta: float) -> void:
	if world == null or world.player == null:
		return
	_follow()

func _follow() -> void:
	var info: Dictionary = LOCATIONS[current]
	var center: Vector2 = info["center"]
	if info.has("scroll"):
		var span: Array = info["scroll"]
		center.x = clampf(roundf(world.player.global_position.x), float(span[0]), float(span[1]))
	_camera.position = center

func is_busy() -> bool:
	return transitioning

func location_name(id: String = "") -> String:
	var key := current if id == "" else id
	return str(LOCATIONS.get(key, LOCATIONS["garage"])["name"])

func walk_rect() -> Rect2:
	return LOCATIONS[current]["walk"]

func spawn_point(id: String, spawn: String) -> Vector2:
	var spawns: Dictionary = LOCATIONS[id]["spawns"]
	return spawns.get(spawn, spawns["default"])

func go(id: String, spawn: String = "default") -> void:
	if transitioning or not LOCATIONS.has(id):
		return
	transitioning = true
	var player: CharacterBody2D = world.player
	player.cancel_walk()
	player.set_physics_process(false)
	world.interactions.reset_state()
	if not instant:
		await _fade_to(1.0)
	_teleport(id, spawn)
	if not instant:
		await _fade_to(0.0)
	player.set_physics_process(true)
	transitioning = false
	var arrival: String = str(LOCATIONS[id]["arrival"])
	var key := "visited_" + id
	if arrival != "" and not GameState.flags.has(key):
		GameState.flags[key] = 1
		world.interactions.say_player(arrival)
	else:
		GameState.flags[key] = 1
	location_changed.emit(id)

func _teleport(id: String, spawn: String) -> void:
	current = id
	GameState.current_location = id
	GameState.flags["visited_" + id] = 1
	var player: CharacterBody2D = world.player
	player.global_position = spawn_point(id, spawn)
	player.velocity = Vector2.ZERO
	_follow()
	_camera.reset_smoothing()
	_vignette.visible = id == "barrio"

func _on_game_loaded() -> void:
	var id := GameState.current_location
	if not LOCATIONS.has(id):
		id = "garage"
		GameState.current_location = id
	if id == current:
		return
	world.interactions.reset_state()
	_teleport(id, "default")

func _fade_to(target: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", target, FADE_TIME)
	await tween.finished

func _build_fade() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 30
	add_child(_fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade)

func _build_barrio() -> void:
	var bg := Sprite2D.new()
	bg.name = "BarrioArt"
	bg.texture = load("res://art/environment/barrio_bg.png")
	bg.centered = false
	bg.position = BARRIO_OFFSET
	bg.z_index = -100
	bg.texture_filter = PIXEL_FILTER
	world.add_child(bg)
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var glows := {
		"glow_barrio": {},
		"glow_barrio_signs": {"flicker_chance": 0.008, "pulse": 0.06, "pulse_speed": 2.4},
	}
	for glow_name in glows:
		var glow := Sprite2D.new()
		glow.name = "Barrio_" + glow_name
		glow.texture = load("res://art/fx/%s.png" % glow_name)
		glow.centered = false
		glow.position = BARRIO_OFFSET
		glow.material = add_mat
		glow.z_index = 50
		glow.texture_filter = PIXEL_FILTER
		world.add_child(glow)
		var settings: Dictionary = glows[glow_name]
		if not settings.is_empty():
			glow.set_script(NEON_FLICKER_SCRIPT)
			for key in settings:
				glow.set(key, settings[key])
	var mul_mat := CanvasItemMaterial.new()
	mul_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_vignette = Sprite2D.new()
	_vignette.name = "BarrioVignette"
	_vignette.texture = load("res://art/fx/vignette.png")
	_vignette.centered = false
	_vignette.position = -WorldLayout.ROOM_SIZE * 0.5
	_vignette.material = mul_mat
	_vignette.z_index = 60
	_vignette.texture_filter = PIXEL_FILTER
	_vignette.visible = false
	_camera.add_child(_vignette)
	var bounds := StaticBody2D.new()
	bounds.name = "BarrioBounds"
	world.add_child(bounds)
	var r: Rect2 = LOCATIONS["barrio"]["walk"]
	world._add_rect(bounds, Rect2(r.position.x - 40.0, r.position.y - 40.0, r.size.x + 80.0, 40.0))
	world._add_rect(bounds, Rect2(r.position.x - 40.0, r.end.y, r.size.x + 80.0, 40.0))
	world._add_rect(bounds, Rect2(r.position.x - 40.0, r.position.y, 40.0, r.size.y))
	world._add_rect(bounds, Rect2(r.end.x, r.position.y, 40.0, r.size.y))
	for entry in BARRIO_INTERACTABLES:
		world._add_interactable(entry[0], entry[1], entry[2], entry[3])
	chuy = BAND_MEMBER_SCRIPT.new()
	chuy.name = "DonChuy"
	chuy.position = BARRIO_OFFSET + Vector2(276, 206)
	world.add_child(chuy)
	chuy.setup(load("res://art/characters/chuy.png"), world.player)
	var body := StaticBody2D.new()
	chuy.add_child(body)
	world._add_rect(body, Rect2(-5.0, -4.0, 10.0, 4.0))
	world._add_interactable("n_chuy", "Don Chuy", chuy.position + Vector2(0, -14), "Don Chuy, el vecino.")
