extends SceneTree

var m
var d
var gs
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

func texts() -> Array:
	var out: Array = []
	for child in d._list.get_children():
		if child is Button:
			out.append(child.text)
	return out

func has_text(part: String) -> bool:
	for t in texts():
		if t.contains(part):
			return true
	return false

func pick(part: String) -> void:
	await wait_choice()
	for child in d._list.get_children():
		if child is Button and child.text.contains(part):
			child.pressed.emit()
			return
	print("no encontre opcion: ", part, " en ", texts())

func rel(id: String) -> int:
	return int(gs.relations.get(id, 0))

func member(name: String) -> Dictionary:
	for mm in gs.musicians:
		if str(mm["name"]).to_lower() == name:
			return mm
	return {}

func find(id: String) -> WorldInteractable:
	for n in get_nodes_in_group("world_interactables"):
		if n.interaction_id == id:
			return n
	return null

func run() -> void:
	await wait(20)
	var ic = m.interactions
	d = ic.dialogue
	gs = root.get_node("GameState")
	var save = root.get_node("SaveManager")
	d.instant = true

	d.start("chuy")
	await wait_choice()
	check("Don Chuy ofrece 5 respuestas la primera vez", texts().size() == 5)
	check("el jugador queda congelado durante la conversacion", not m.player.is_physics_processing() and not ic.is_enabled())
	await pick("primer disco")
	await wait_end()
	check("primera charla con Chuy: relacion +5 y flag", rel("chuy") == 5 and gs.flags.has("chuy_met"))
	check("al terminar el jugador vuelve a moverse", m.player.is_physics_processing() and ic.is_enabled())

	d.start("chuy")
	await wait_choice()
	check("segunda charla usa el menu de regreso", has_text("periquito") and not has_text("primer disco"))
	check("opciones con condicion ocultas", not has_text("acordeón") and not has_text("lugar") and not has_text("amplificador"))
	await pick("Hasta luego")
	await wait_end()
	check("sin relacion suficiente no hay regalo", not gs.flags.has("chuy_gift"))

	gs.relations["chuy"] = 10
	var money0: int = gs.money
	d.start("chuy")
	await wait_choice()
	check("con relacion 10 Don Chuy regala $20", gs.money == money0 + 20 and gs.flags.has("chuy_gift"))
	await pick("Hasta luego")
	await wait_end()
	d.start("chuy")
	await wait_choice()
	check("el regalo no se repite", gs.money == money0 + 20)
	await pick("Hasta luego")
	await wait_end()

	gs.relations["chuy"] = -3
	d.start("chuy")
	await wait_choice()
	check("con relacion negativa Chuy se enoja", has_text("Perdón"))
	await pick("Perdón")
	await wait_end()
	check("disculparse sube la relacion", rel("chuy") == 2)

	gs.money = 30
	d.start("jamie")
	await wait_choice()
	check("Jamie con relacion 0 muestra 3 temas", texts().size() == 3 and has_text("batería") and has_text("Charlar"))
	await pick("¿Cómo va la batería?")
	await wait_choice()
	check("prestar dinero requiere tener $40", not has_text("$40") and has_text("cinta"))
	await pick("Ya lo resolveremos")
	await wait_end()
	gs.money = 100
	d.start("jamie")
	await pick("¿Cómo va la batería?")
	await wait_choice()
	check("con dinero aparece la opcion de prestar", has_text("$40"))
	await pick("$40")
	await wait_end()
	check("prestar $40 cobra, sube relacion y marca", gs.money == 60 and rel("jamie") == 10 and gs.flags.has("jamie_cymbal"))

	d.start("jamie")
	await wait_choice()
	check("con relacion 10 aparece el tema personal", has_text("empezaste"))
	check("el tema de practicar sigue oculto bajo relacion 12", not has_text("practicamos"))
	await pick("¿Cómo va la batería?")
	await wait_choice()
	check("la opcion de prestar ya no se ofrece de nuevo", not has_text("$40") and has_text("cinta"))
	await pick("Ya lo resolveremos")
	await wait_end()

	gs.flags["amp_fixed"] = 1
	d.start("jamie")
	await wait_choice()
	check("con el amplificador arreglado aparece ese tema", has_text("amplificador"))
	await pick("amplificador")
	await wait_end()
	check("tema unico sube la relacion y no se repite", rel("jamie") == 15)
	d.start("jamie")
	await wait_choice()
	check("el tema del amplificador desaparece tras usarlo", not has_text("amplificador"))
	check("con relacion 15 aparece practicar", has_text("practicamos"))
	var tech0: int = member("jamie")["technique"]
	await pick("practicamos")
	await wait_end()
	check("practicar sube la tecnica de Jamie", member("jamie")["technique"] == tech0 + 2 and gs.flags.has("jamie_trick"))

	d.start("jamie")
	await wait_choice()
	check("practicar solo se ofrece una vez", not has_text("practicamos"))
	await pick("Charlar un rato")
	await wait_end()
	check("charlar avanza las bromas", int(gs.flags.get("talk_jamie", 0)) == 1)

	d.start("riley")
	await wait_choice()
	d.abort()
	await wait_end()
	await wait(3)
	check("Esc cierra la conversacion a media eleccion", not d.active and not d.choice_box.visible and m.player.is_physics_processing())

	m.interact_with(find("band_morgan"))
	await wait_choice()
	check("E con Morgan abre su conversacion", d.active and has_text("Todo bien"))
	d.abort()
	await wait_end()

	ic._execute(find("exit"), "neighbor")
	await wait_choice()
	check("la puerta ofrece hablar con el vecino", d.active)
	d.abort()
	await wait_end()

	save.save_game()
	var saved: Dictionary = gs.relations.duplicate()
	gs.relations = {}
	save.load_game()
	check("relaciones sobreviven guardar y cargar", gs.relations == saved or int(gs.relations.get("jamie", -1)) == int(saved["jamie"]))

	print("FALLAS: ", fails)
	quit(1 if fails > 0 else 0)
