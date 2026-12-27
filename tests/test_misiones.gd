extends SceneTree

var m
var gs
var qm
var QD
var fails := 0
var messages: Array = []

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

func all_messages() -> String:
	return "\n".join(messages) + "\n" + "\n".join(qm._queue)

func run() -> void:
	await wait(20)
	gs = root.get_node("GameState")
	var save = root.get_node("SaveManager")
	qm = m.quests
	QD = load("res://scripts/adventure/quest_defs.gd")
	var ic = m.interactions
	gs.notification_requested.connect(func(t): messages.append(t))

	check("la mision principal arranca sola", QD.is_started("primer_local") and not QD.is_done("primer_local"))
	check("el rastreador muestra el primer objetivo", qm.tracker.text.contains("El primer local") and qm.tracker.text.contains("Arreglar el amplificador"))
	check("las misiones secundarias no empiezan solas", not QD.is_started("amp_mudo") and not QD.is_started("paz_vecinal") and not QD.is_started("banda_unida") and not QD.is_started("hacerse_nombre"))

	var amp := find("combo_amp")
	ic._execute(amp, "examine")
	qm.evaluate()
	check("examinar el amplificador abre su mision", QD.is_started("amp_mudo"))
	check("la mision principal sigue siendo la rastreada", QD.tracked() == "primer_local")

	ic._execute(find("boxes"), "take_cable")
	qm.evaluate()
	check("recoger el cable marca su objetivo", QD.step_done("amp_mudo", "cable") and not QD.step_done("amp_mudo", "tape"))
	ic._execute(find("toolchest"), "take_tape")
	ic.select_item("cinta")
	ic.inventory_clicked("cable_danado")
	qm.evaluate()
	check("combinar marca su objetivo", QD.step_done("amp_mudo", "tape") and QD.step_done("amp_mudo", "mix"))

	var money0: int = gs.money
	ic._apply_item("cable_reparado", amp)
	qm.evaluate()
	check("arreglar el amp completa la mision secundaria", QD.is_done("amp_mudo") and QD.step_done("primer_local", "amp"))
	check("la recompensa se paga una sola vez", gs.money == money0 + 25)
	qm.evaluate()
	qm.evaluate()
	check("evaluar de nuevo no repite recompensas", gs.money == money0 + 25)
	check("los avisos incluyen la mision completada", all_messages().contains("Misión completada: El amplificador mudo"))
	check("el rastreador avanza al siguiente objetivo", qm.tracker.text.contains("Grabar tu primera canción"))

	gs.flags["chuy_rep"] = 1
	gs.flags["chuy_lead"] = 1
	gs.songs.append({"id": "s1", "title": "Uno", "status": "recorded"})
	gs.songs.append({"id": "d1", "title": "Borrador", "status": "draft"})
	qm.evaluate()
	check("las canciones borrador no cuentan como grabadas", QD.step_done("primer_local", "song") and not QD.is_done("primer_local"))
	var money1: int = gs.money
	var fans1: int = gs.followers
	gs.gigs_played = 1
	qm.evaluate()
	check("tocar el primer toquin completa la mision principal", QD.is_done("primer_local"))
	check("recompensa principal: dinero y seguidores", gs.money == money1 + 60 and gs.followers == fans1 + 5)
	check("al terminar el capitulo 1 empieza el 2", QD.is_started("hacerse_nombre") and QD.tracked() == "hacerse_nombre")

	gs.gigs_played = 3
	gs.followers = 30
	gs.songs.append({"id": "s2", "title": "Dos", "status": "recorded"})
	qm.evaluate()
	check("capitulo 2 necesita sus tres objetivos", not QD.is_done("hacerse_nombre"))
	gs.songs.append({"id": "s3", "title": "Tres", "status": "recorded"})
	var money2: int = gs.money
	qm.evaluate()
	check("capitulo 2 se completa con $100", QD.is_done("hacerse_nombre") and gs.money == money2 + 100)
	check("sin misiones activas el rastreador queda vacio o en una secundaria", QD.tracked() == "" or not QD.QUESTS[QD.tracked()]["main"])

	var morale0: int = gs.musicians[0]["morale"]
	gs.flags["chuy_met"] = 1
	gs.relations["chuy"] = 10
	gs.flags["chuy_gift"] = 1
	qm.evaluate()
	check("paz vecinal se completa y sube el animo", QD.is_done("paz_vecinal") and gs.musicians[0]["morale"] == mini(100, morale0 + 5))

	gs.flags["jamie_met"] = 1
	gs.relations["jamie"] = 12
	qm.evaluate()
	check("banda unida empieza con un solo personaje conocido", QD.is_started("banda_unida") and not QD.is_done("banda_unida"))
	gs.relations["morgan"] = 12
	gs.relations["riley"] = 12
	qm.evaluate()
	check("banda unida se completa con los tres", QD.is_done("banda_unida"))

	qm.journal.toggle()
	check("el diario se abre y congela al jugador", qm.journal.is_open and not m.player.is_physics_processing() and not ic.is_enabled())
	var texts: Array = []
	for n in qm.journal._content.get_children():
		for c in n.get_children() if not (n is Label) else [n]:
			if c is Label:
				texts.append(c.text)
	var joined := "\n".join(texts)
	check("el diario lista completadas y secciones", joined.contains("Completadas") and joined.contains("El primer local") and joined.contains("[x] Arreglar el amplificador"))
	qm.journal.toggle()
	check("cerrar el diario libera al jugador", not qm.journal.is_open and m.player.is_physics_processing())

	ic.dialogue.instant = true
	ic.dialogue.start("riley")
	await wait(3)
	qm.journal.toggle()
	check("el diario no se abre durante una conversacion", not qm.journal.is_open)
	ic.dialogue.abort()
	await wait(5)

	var money3: int = gs.money
	save.save_game()
	var keep: bool = gs.flags.has("quest_primer_local_done")
	gs.flags = {}
	save.load_game()
	qm.evaluate()
	check("el progreso de misiones sobrevive guardar y cargar", keep and QD.is_done("primer_local") and QD.is_done("hacerse_nombre"))
	check("cargar no vuelve a pagar recompensas", gs.money == money3)

	var old := FileAccess.open("user://garage_world_save.json", FileAccess.WRITE)
	old.store_string('{"version": 1, "money": 450}')
	old.close()
	save.load_game()
	qm.evaluate()
	qm.refresh_tracker()
	check("una partida vieja arranca la mision principal sin completar nada", QD.is_started("primer_local") and not QD.is_done("primer_local") and gs.money == 450)

	print("FALLAS: ", fails)
	quit(1 if fails > 0 else 0)
