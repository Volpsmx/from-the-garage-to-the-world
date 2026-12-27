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

func find(id: String) -> WorldInteractable:
	for n in get_nodes_in_group("world_interactables"):
		if n.interaction_id == id:
			return n
	return null

func run() -> void:
	await wait(20)
	var ic = m.interactions
	var gs = root.get_node("GameState")
	var save = root.get_node("SaveManager")
	check("inventario vacio al inicio", gs.inventory.is_empty())

	ic._choose(find("boxes"), "take_cable")
	await wait(500)
	check("cajas dan cable pelado", gs.has_item("cable_danado"))
	ic._execute(find("boxes"), "take_cable")
	check("cajas no dan un segundo cable", gs.inventory.size() == 1)

	var amp := find("combo_amp")
	ic._execute(amp, "power")
	await wait(2)
	check("amplificador roto no enciende", not gs.flags.has("amp_fixed") and ic._bubbles.size() == 1)

	ic.select_item("cable_danado")
	ic._apply_item("cable_danado", amp)
	check("cable pelado en el amp no se consume ni lo arregla", gs.has_item("cable_danado") and not gs.flags.has("amp_fixed"))
	ic.deselect_item()

	ic._choose(find("toolchest"), "take_tape")
	await wait(600)
	check("caja de herramientas da cinta", gs.has_item("cinta"))
	check("panel de inventario se abre al recoger", ic.inventory.panel.visible)

	ic.inventory_clicked("cinta")
	check("clic en objeto abre su menu", ic.menu.visible)
	ic.close_menu()
	ic.select_item("cinta")
	ic._apply_item("cinta", amp)
	check("cinta sola no arregla el amp", not gs.flags.has("amp_fixed"))
	ic.select_item("cinta")
	ic.inventory_clicked("cable_danado")
	await wait(2)
	check("combinar cable y cinta da cable reparado", gs.has_item("cable_reparado") and not gs.has_item("cable_danado") and not gs.has_item("cinta"))

	var morale0: int = gs.musicians[0]["morale"]
	save.save_game()
	gs.inventory.clear()
	gs.flags = {}
	save.load_game()
	check("inventario y flags sobreviven guardar y cargar", gs.has_item("cable_reparado") and gs.flags.has("took_cable_danado") and gs.flags.has("took_cinta"))

	ic.select_item("cable_reparado")
	ic._use_selected_on(amp)
	await wait(420)
	check("usar cable reparado en el amp lo arregla", gs.flags.has("amp_fixed") and not gs.has_item("cable_reparado"))
	check("arreglar el amp sube el animo", gs.musicians[0]["morale"] == mini(100, morale0 + 10))
	var morale_after: int = gs.musicians[0]["morale"]
	ic._apply_item("cable_reparado", amp)
	check("un objeto ya gastado no se puede usar otra vez", gs.musicians[0]["morale"] == morale_after)

	var morale1: int = gs.musicians[0]["morale"]
	ic._execute(amp, "power")
	ic._execute(amp, "power")
	check("amp encendido da un solo bonus por dia", gs.musicians[0]["morale"] == mini(100, morale1 + 5))

	ic.select_item("cinta")
	check("seleccion mueve el icono del cursor", ic.selected_item == "cinta")
	ic.deselect_item()
	check("deseleccionar limpia", ic.selected_item == "")

	var old := FileAccess.open("user://garage_world_save.json", FileAccess.WRITE)
	old.store_string('{"version": 1, "money": 123}')
	old.close()
	gs.inventory.append("cinta")
	check("partida vieja carga", save.load_game() and gs.money == 123 and gs.inventory.is_empty() and gs.flags.is_empty())

	print("FALLAS: ", fails)
	quit(1 if fails > 0 else 0)
