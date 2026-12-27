extends SceneTree

var m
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

func screen(world_pos: Vector2) -> Vector2:
	return root.get_canvas_transform() * world_pos

func move_mouse(world_pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = screen(world_pos)
	e.global_position = e.position
	Input.parse_input_event(e)

func click(world_pos: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	move_mouse(world_pos)
	await wait(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = button
		e.pressed = pressed
		e.position = screen(world_pos)
		e.global_position = e.position
		Input.parse_input_event(e)
		await wait(1)

func run() -> void:
	await wait(20)
	var ic = m.interactions
	var gs = root.get_node("GameState")
	check("controlador creado", ic != null)

	check("clic en bateria detecta drums", ic.target_at(Vector2(496, 150)) != null and ic.target_at(Vector2(496, 150)).interaction_id == "drums")
	check("suelo vacio no detecta objeto", ic.target_at(Vector2(300, 240)) == null)

	await click(Vector2(496, 150))
	check("menu abierto con 2 acciones", ic.menu.visible and ic.menu_item.interaction_id == "drums")
	ic.close_menu()
	await click(Vector2(496, 150), MOUSE_BUTTON_RIGHT)
	check("clic derecho cierra menu", not ic.menu.visible)

	ic.open_menu(ic.target_at(Vector2(496, 150)), Vector2(400, 300))
	await wait(2)
	var buttons: Array = ic._menu_box.get_children().filter(func(c): return c is Button)
	check("menu tiene Examinar y Tocar", buttons.size() == 2)
	buttons[0].pressed.emit()
	await wait(3)
	check("examinar crea globo de texto", ic._bubbles.size() == 1)
	ic._clear_bubbles()
	ic._sequence_id += 1

	var start: Vector2 = m.player.global_position
	await click(Vector2(240, 215))
	await wait(240)
	check("caminar con clic acerca al jugador", m.player.global_position.distance_to(Vector2(240, 215)) < 14.0)

	var money0: int = gs.money
	var vend: WorldInteractable
	for n in get_nodes_in_group("world_interactables"):
		if n.interaction_id == "vending":
			vend = n
	ic._choose(vend, "buy_soda")
	await wait(420)
	check("comprar refresco camina y cobra $8", gs.money == money0 - 8)
	check("refresco sube energia", gs.musicians[0]["energy"] == 100 and ic.pending_item == null)
	gs.musicians[0]["energy"] = 50
	ic._execute(vend, "buy_soda")
	ic._execute(vend, "buy_soda")
	check("limite diario: solo 2 rondas", gs.money == money0 - 16)
	check("energia tras 2 rondas", gs.musicians[0]["energy"] == 54)
	gs.money = 3
	ic._execute(vend, "buy_soda")
	check("sin dinero no cobra", gs.money == 3)
	gs.money = money0

	var jamie: WorldInteractable
	for n in get_nodes_in_group("world_interactables"):
		if n.interaction_id == "band_jamie":
			jamie = n
	m.interact_with(jamie)
	await wait(3)
	check("E con Jamie inicia conversacion", ic.dialogue.active)
	ic.dialogue.abort()
	await wait(5)
	check("abortar la conversacion libera al jugador", not ic.dialogue.active and m.player.is_physics_processing())
	ic.clear_speech()

	var save = root.get_node("SaveManager")
	gs.flags["prueba"] = 7
	save.save_game()
	gs.flags = {}
	save.load_game()
	check("flags sobreviven guardar y cargar", int(gs.flags.get("prueba", 0)) == 7)

	var drums: WorldInteractable
	for n in get_nodes_in_group("world_interactables"):
		if n.interaction_id == "drums":
			drums = n
	ic._choose(drums, "use")
	await wait(360)
	check("usar bateria desde lejos inicia la actividad", m.activities.is_active())
	check("controlador se apaga durante la actividad", not ic.is_enabled())
	m.activities.stop()
	await wait(5)
	check("controlador vuelve tras la actividad", ic.is_enabled())

	print("FALLAS: ", fails)
	quit(1 if fails > 0 else 0)
