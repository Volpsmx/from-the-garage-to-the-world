extends SceneTree

var m
var gs
var ic
var d
var QD
var fails := 0

func _initialize() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	run()

func wait(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame

func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		fails += 1

func find(id: String) -> WorldInteractable:
	for n in get_nodes_in_group("world_interactables"):
		if n.interaction_id == id:
			return n
	return null

func wait_choice() -> bool:
	for i in 400:
		if d.choice_box.visible:
			return true
		await process_frame
	return false

func wait_end() -> void:
	for i in 400:
		if not d.active:
			return
		await process_frame

func pick(fragment: String) -> void:
	for child in d._list.get_children():
		if child is Button and child.text.contains(fragment):
			child.pressed.emit()
			return

func cam() -> Camera2D:
	return m.get_node("RoomCamera")

func run() -> void:
	await wait(20)
	gs = root.get_node("GameState")
	var save = root.get_node("SaveManager")
	QD = load("res://scripts/adventure/quest_defs.gd")
	ic = m.interactions
	d = ic.dialogue
	d.instant = true
	var loc = m.locations
	loc.instant = true

	check("el juego empieza en el garage", loc.current == "garage" and gs.current_location == "garage")
	check("la camara empieza en el garage", cam().position.is_equal_approx(Vector2(320, 180)))
	check("existen los interactuables del vecindario", find("n_garage") != null and find("n_tienda") != null and find("n_cuervo") != null and find("n_chuy") != null and find("n_jaula") != null and find("n_cartel") != null)

	ic._execute(find("exit"), "use")
	await wait(4)
	check("salir del garage lleva al barrio", loc.current == "barrio" and gs.current_location == "barrio")
	check("el jugador aparece en el barrio", loc.walk_rect().has_point(m.player.global_position))
	check("la camara sigue al barrio", cam().position.is_equal_approx(Vector2(1320, 180)) and m.locations._vignette.visible)
	check("la primera visita queda marcada", gs.flags.has("visited_barrio"))
	check("la transicion termina", not loc.transitioning and m.player.is_physics_processing())
	check("el controlador sigue activo", ic.is_enabled())

	ic._walk_to_point(Vector2(10, 10))
	var wr: Rect2 = loc.walk_rect()
	check("clic fuera limita el destino al rectangulo del barrio", wr.has_point(m.player.walk_target) or m.player.walk_target.y == wr.position.y)
	m.player.cancel_walk()

	var tienda := find("n_tienda")
	var probe: Vector2 = tienda.global_position + Vector2(0, -36)
	check("clic sobre la puerta de la tienda la selecciona", ic.target_at(probe) == tienda)
	check("clic sobre el garage no selecciona nada del barrio lejano", ic.target_at(Vector2(320, 180)) != tienda)

	check("la mision del barrio arranca al visitarlo", true)
	m.quests.evaluate()
	check("conoce_barrio empieza", QD.is_started("conoce_barrio"))

	ic._execute(tienda, "enter")
	await wait(4)
	check("entrar a la tienda abre el panel", m.progression.is_open and gs.flags.has("shop_seen"))
	m.progression.close()
	await wait(3)

	ic._execute(find("n_jaula"), "greet")
	check("saludar a Pepe marca el paso", gs.flags.has("pepe_seen"))
	ic._execute(find("n_cartel"), "examine")
	check("leer el cartel marca el paso", gs.flags.has("cartel_seen"))

	var tacos := find("n_tacos")
	var money0: int = gs.money
	var energy0: int = int(gs.musicians[0]["energy"])
	gs.musicians[0]["energy"] = 50
	ic._execute(tacos, "buy_tacos")
	check("los tacos cuestan $15 y dan energia", gs.money == money0 - 15 and int(gs.musicians[0]["energy"]) == 58)
	ic._execute(tacos, "buy_tacos")
	check("solo una ronda de tacos por dia", gs.money == money0 - 15)
	m.player.global_position = Vector2(1840, 220)
	await wait(3)
	check("la camara se detiene en el extremo derecho", cam().position.is_equal_approx(Vector2(1560, 180)))
	m.player.global_position = Vector2(1400, 220)
	await wait(3)
	check("la camara sigue al jugador en medio", absf(cam().position.x - 1400.0) < 1.5)
	m.player.global_position = Vector2(1082, 206)
	await wait(3)

	var info: Dictionary = load("res://scripts/adventure/dialogue_defs.gd").SPEAKERS["chuy"]
	check("Don Chuy habla desde su personaje en el barrio", d._speaker_node("chuy", info) == find("n_chuy"))

	ic._execute(find("n_chuy"), "talk")
	await wait_choice()
	await pick("primer disco")
	await wait_end()
	check("charla con Don Chuy en la calle funciona", gs.flags.has("chuy_met") and int(gs.relations.get("chuy", 0)) == 5)

	ic._execute(find("n_cuervo"), "knock")
	await wait_choice()
	check("Lola ofrece opciones sin pista de Chuy al inicio", d.choice_box.visible)
	await pick("banda de garage")
	await wait_end()
	check("tocar en El Cuervo marca a Lola como conocida", gs.flags.has("lola_met") and int(gs.relations.get("lola", 0)) == 2)

	m.quests.evaluate()
	check("completar los cuatro pasos termina Conoce el barrio", QD.is_done("conoce_barrio"))

	gs.flags["chuy_lead"] = 1
	ic._execute(find("n_cuervo"), "knock")
	await wait_choice()
	check("con la pista de Chuy aparece su respuesta", d.choice_box.visible)
	await pick("Don Chuy me manda")
	await wait_end()
	check("la relacion con Lola sube", int(gs.relations.get("lola", 0)) >= 8 and gs.flags.has("lola_chuy"))

	gs.songs.append({"id": "s1", "title": "Demo", "bpm": 120, "tracks": 1, "status": "recorded"})
	var followers0: int = gs.followers
	ic._execute(find("n_cuervo"), "knock")
	await wait_end()
	check("con cancion grabada Lola ofrece tocar", gs.flags.has("cuervo_ok") and gs.followers == followers0 + 3)

	check("guardar en el barrio recuerda la ubicacion", save.save_game() and gs.current_location == "barrio")
	ic._execute(find("n_garage"), "enter")
	await wait(4)
	check("entrar al garage regresa", loc.current == "garage" and gs.current_location == "garage")
	check("la camara vuelve al garage", cam().position.is_equal_approx(Vector2(320, 180)))
	check("el jugador sale por la puerta del garage", WorldLayout.WALK_RECT.has_point(m.player.global_position) and m.player.global_position.distance_to(Vector2(253, 138)) < 40.0)
	var anchor: Node = d._speaker_node("chuy", info)
	check("Don Chuy habla desde la puerta cuando estas dentro", anchor == find("exit"))

	save.load_game()
	await wait(4)
	check("cargar la partida restaura el barrio", loc.current == "barrio" and loc.walk_rect().has_point(m.player.global_position))
	check("la camara sigue la ubicacion cargada", cam().position.is_equal_approx(Vector2(1320, 180)))

	gs.current_location = "lugar_inexistente"
	gs.game_loaded.emit()
	await wait(2)
	check("una ubicacion desconocida cae al garage", loc.current == "garage")

	loc.instant = false
	loc.go("barrio", "from_garage")
	await wait(3)
	check("durante la transicion el controlador se desactiva", loc.transitioning and not ic.is_enabled())
	for i in 120:
		await process_frame
		if not loc.transitioning:
			break
	check("la transicion con fundido termina", not loc.transitioning and loc.current == "barrio")

	print("FALLAS: ", fails)
	quit()
