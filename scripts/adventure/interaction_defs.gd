class_name InteractionDefs
extends RefCounted

const DEFS := {
	"workbench": {
		"name": "Mesa de composición",
		"prop": "desk",
		"examine": "Cables, tazas de café frío y una laptop con más calcomanías que memoria. Aquí nacen los hits.",
		"default": "use",
		"actions": [{"id": "use", "label": "Componer y grabar"}],
	},
	"vending": {
		"name": "Máquina de refrescos",
		"prop": "vending",
		"examine": "Se traga monedas con mucho entusiasmo. Los refrescos salen helados, eso sí.",
		"default": "buy_soda",
		"actions": [{
			"id": "buy_soda",
			"label": "Comprar refrescos para la banda ($8)",
			"requires": {"money": 8},
			"fail_money": "Me faltan monedas. La máquina lo sabe y me mira con desprecio.",
			"daily_limit": 2,
			"fail_limit": "Ya se tomaron dos rondas hoy. Más azúcar y Riley empieza a ver colores.",
		}],
	},
	"sofa": {
		"name": "Sillón viejo",
		"prop": "sofa",
		"examine": "Los resortes rechinan en re menor. Perfecto para pensar, peligroso para levantarse.",
		"default": "use",
		"actions": [{"id": "use", "label": "Echarse un rato"}],
	},
	"instruments": {
		"name": "Rincón de instrumentos",
		"hit": 26.0,
		"examine": "Mi guitarra, unos cables que nadie quiere desenredar y un pedal que hace un ruido sospechoso.",
		"default": "use",
		"actions": [{"id": "use", "label": "Revisar el equipo"}],
	},
	"drums": {
		"name": "Batería usada",
		"prop": "drums",
		"examine": "Jamie la mantiene viva con cinta gris. Suena mejor de lo que se ve, y se ve peor de lo que suena.",
		"default": "use",
		"actions": [{"id": "use", "label": "Tocar la batería"}],
	},
	"synth": {
		"name": "Sintetizador",
		"prop": "synth",
		"examine": "Analógico y de segunda mano. Riley jura que tiene personalidad propia.",
		"default": "use",
		"actions": [{"id": "use", "label": "Tocar el sinte"}],
	},
	"mic": {
		"name": "Micrófono",
		"prop": "mic_stand",
		"examine": "Un micrófono con espuma amarilla que ha escuchado cosas que no repetiré.",
		"default": "use",
		"actions": [{"id": "use", "label": "Cantar"}],
	},
	"bandboard": {
		"name": "Tablón de la banda",
		"hit": 30.0,
		"examine": "Volantes, un anuncio de baterista que dice 'abstenerse de tocar jazz' y la cartelera de toquines.",
		"default": "use",
		"actions": [{"id": "use", "label": "Ver cartelera de toquines"}],
	},
	"exit": {
		"name": "Puerta del garage",
		"hit": 30.0,
		"examine": "Del otro lado se oye a Don Chuy, el vecino, regando sus plantas con rencor.",
		"default": "use",
		"actions": [
			{"id": "use", "label": "Salir al vecindario", "travel": "barrio", "spawn": "from_garage"},
			{"id": "neighbor", "label": "Hablar con el vecino", "dialogue": "chuy"},
		],
	},
	"toolchest": {
		"name": "Caja de herramientas",
		"prop": "toolchest",
		"examine": "Tornillos sueltos, un martillo sin mango y una galleta del 2019. Todo en perfecto desorden.",
		"default": "take_tape",
		"actions": [{
			"id": "take_tape",
			"label": "Rebuscar en la caja",
			"gives": "cinta",
			"text": "Entre tornillos y la galleta del 2019, aparece un rollo de cinta aislante. Hoy es mi día de suerte.",
			"text_empty": "Solo quedan tornillos sueltos y la galleta. Paso.",
		}],
	},
	"boxes": {
		"name": "Cajas de cables",
		"prop": "boxes",
		"examine": "Cables de todos los colores y ninguna etiqueta. Un sistema de organización muy confiado.",
		"default": "take_cable",
		"actions": [{
			"id": "take_cable",
			"label": "Rebuscar entre los cables",
			"gives": "cable_danado",
			"text": "Debajo de tres cables sanos hay uno con la goma mordida. Alguien aquí tiene un roedor fan del rock.",
			"text_empty": "Los demás cables están sanos. Qué aburrimiento.",
		}],
	},
	"combo_amp": {
		"name": "Amplificador combo",
		"prop": "combo_amp",
		"examine": "Un combo viejo que no enciende. Su cable de corriente está pelado como un plátano.",
		"examine_fixed": "Ya enciende. Lleva un cable vendado, pero tiene corazón de oro.",
		"examine_flag": "amp_seen",
		"fixed_flag": "amp_fixed",
		"default": "power",
		"actions": [{
			"id": "power",
			"label": "Encender",
			"requires": {"flag": "amp_fixed"},
			"fail_flag": "No enciende. El cable de corriente está pelado y no pienso jugar con fuego.",
			"daily_limit": 1,
			"fail_limit": "Ya lo calentamos hoy. Los tubos también merecen descanso.",
		}],
	},
	"n_garage": {
		"name": "Puerta del garage",
		"hit": 30.0,
		"hit_offset": Vector2(0, -34),
		"examine": "Mi garage. Desde afuera se ve más chico y más ruidoso, como si el edificio supiera lo que hacemos adentro.",
		"default": "enter",
		"actions": [{"id": "enter", "label": "Entrar al garage", "travel": "garage", "spawn": "from_barrio"}],
	},
	"n_chuy": {
		"name": "Don Chuy",
		"hit": 17.0,
		"node": "DonChuy",
		"examine": "Don Chuy riega unas macetas que ya están más que regadas. Lo hace, sobre todo, para vigilar el garage.",
		"default": "talk",
		"actions": [{"id": "talk", "label": "Hablar con Don Chuy", "dialogue": "chuy"}],
	},
	"n_tienda": {
		"name": "Tienda de música",
		"hit": 34.0,
		"hit_offset": Vector2(0, -36),
		"examine": "Guitarras en el aparador y un teclado que cuesta más que mi guitarra, mi batería y mi dignidad juntas.",
		"examine_flag": "shop_seen",
		"default": "enter",
		"actions": [{"id": "enter", "label": "Entrar a la tienda", "shop": true}],
	},
	"n_cuervo": {
		"name": "El Cuervo Negro",
		"hit": 32.0,
		"hit_offset": Vector2(0, -36),
		"examine": "Un bar con un cuervo de neón en la fachada. La puerta tiene una mirilla y mala disposición.",
		"default": "knock",
		"actions": [{"id": "knock", "label": "Tocar la puerta", "dialogue": "lola"}],
	},
	"n_jaula": {
		"name": "Jaula de Pepe",
		"hit": 15.0,
		"hit_offset": Vector2(0, -68),
		"examine": "Pepe, el periquito de Don Chuy, nos mira con la cabeza ladeada. Cualquiera diría que juzga.",
		"examine_flag": "pepe_seen",
		"default": "examine",
		"actions": [{"id": "greet", "label": "Saludar a Pepe", "say": "Hola, Pepe. Si quieres, te dedico una canción. Una sin sintetizador.", "flag": "pepe_seen"}],
	},
	"n_cartel": {
		"name": "Cartel del barrio",
		"hit": 20.0,
		"hit_offset": Vector2(0, -70),
		"examine": "Un cartel para un concierto de 'Los Vecinos Hartos'. Alguien les dibujó bigotes a todos y una nota: 'más bajo'.",
		"examine_flag": "cartel_seen",
		"default": "examine",
		"actions": [],
	},
	"n_tacos": {
		"name": "Puesto de tacos",
		"hit": 32.0,
		"hit_offset": Vector2(0, -30),
		"examine": "Tacos al pastor, humo, un cartel que dice 'sin fiado' y una fila de una sola persona: el vendedor, comiéndose uno.",
		"default": "buy_tacos",
		"actions": [{
			"id": "buy_tacos",
			"label": "Comprar tacos para la banda ($15)",
			"requires": {"money": 15},
			"fail_money": "Me faltan monedas. El señor del puesto me mira con piedad.",
			"daily_limit": 1,
			"fail_limit": "Ya comieron hoy. Dicen que otro taco y Morgan solo sabe tocar el estómago.",
		}],
	},
	"band_jamie": {
		"name": "Jamie",
		"hit": 17.0,
		"examine": "Jamie, el baterista. Lleva tres días sin soltar las baquetas, ni para comer.",
		"default": "talk",
		"actions": [{"id": "talk", "label": "Hablar con Jamie", "dialogue": "jamie"}],
		"talk": [
			[["alex", "Jamie, ¿sabes por qué el amplificador combo no prende?"], ["jamie", "Tiene el cable de corriente pelado. Cinta aislante hay en la caja de herramientas, y cables viejos en las cajas del fondo."], ["alex", "Qué convenientemente específico."]],
			[["jamie", "Si el vecino se queja otra vez, le digo que es percusión experimental."], ["alex", "¿Y si no se lo cree?"], ["jamie", "Entonces le cobro la entrada."]],
			[["jamie", "Pegué el platillo con cinta. Ahora suena a platillo con cinta."], ["alex", "Eso es un cambio de género musical."]],
			[["jamie", "Ensayar es como ir al gimnasio, pero con más ruido y menos reflejo en el espejo."]],
		],
	},
	"band_morgan": {
		"name": "Morgan",
		"hit": 17.0,
		"examine": "Morgan, el bajista. Habla poco, y lo que dice casi siempre tiene razón.",
		"default": "talk",
		"actions": [{"id": "talk", "label": "Hablar con Morgan", "dialogue": "morgan"}],
		"talk": [
			[["morgan", "El bajo no se escucha cuando está bien. Solo se nota cuando falta."], ["alex", "Qué consuelo."]],
			[["morgan", "Anoche soñé con un solo de bajo. Era largo. Nadie se quejó."], ["alex", "Eso sí que es un sueño."]],
			[["morgan", "No me mires así. Estoy afinando."], ["alex", "Llevas diez minutos con la misma cuerda."], ["morgan", "Es una cuerda importante."]],
		],
	},
	"band_riley": {
		"name": "Riley",
		"hit": 17.0,
		"examine": "Riley, la tecladista. Tiene más ideas que cables, y eso ya es decir.",
		"default": "talk",
		"actions": [{"id": "talk", "label": "Hablar con Riley", "dialogue": "riley"}],
		"talk": [
			[["riley", "Descubrí un sonido nuevo. Se parece a una nevera enojada."], ["alex", "Grábalo. Ya tenemos título de canción."]],
			[["riley", "Si tocamos en un estadio, quiero luces moradas. Y una máquina de humo pequeña."], ["alex", "Primero consigamos que el vecino no llame a la patrulla."]],
			[["riley", "Mi sinte tiene un botón que nadie sabe para qué sirve. Lo uso cuando estoy nerviosa."]],
		],
	},
}

static func get_def(id: String) -> Dictionary:
	return DEFS.get(id, {})

static func display_name(item: WorldInteractable) -> String:
	return str(get_def(item.interaction_id).get("name", item.title))

static func examine_text(item: WorldInteractable) -> String:
	var def := get_def(item.interaction_id)
	if def.has("examine_fixed") and GameState.flags.has(str(def.get("fixed_flag", ""))):
		return str(def["examine_fixed"])
	return str(def.get("examine", item.description))

static func default_action(item: WorldInteractable) -> String:
	return str(get_def(item.interaction_id).get("default", "use"))

static func actions_for(item: WorldInteractable) -> Array:
	var list: Array = [{"id": "examine", "label": "Examinar"}]
	var def := get_def(item.interaction_id)
	if def.has("actions"):
		list.append_array(def["actions"])
	else:
		list.append({"id": "use", "label": "Usar"})
	return list

static func find_action(item_id: String, action_id: String) -> Dictionary:
	if action_id == "examine":
		return {"id": "examine", "label": "Examinar"}
	for action in get_def(item_id).get("actions", [{"id": "use", "label": "Usar"}]):
		if action["id"] == action_id:
			return action
	return {}

static func talk_lines(item_id: String) -> Array:
	return get_def(item_id).get("talk", [])

static func next_banter(item_id: String) -> Array:
	var lines := talk_lines(item_id)
	if lines.is_empty():
		return []
	var key := "talk_" + item_id.trim_prefix("band_")
	var count := int(GameState.flags.get(key, 0))
	GameState.flags[key] = count + 1
	return lines[count % lines.size()]

static func use_key(item_id: String, action_id: String) -> String:
	return "%s_%s_day_%d" % [item_id, action_id, TimeManager.day]

static func count_use(item_id: String, action_id: String) -> void:
	var key := use_key(item_id, action_id)
	GameState.flags[key] = int(GameState.flags.get(key, 0)) + 1

static func blocked_reason(item_id: String, action_id: String) -> String:
	var action := find_action(item_id, action_id)
	if action.is_empty():
		return ""
	var requires: Dictionary = action.get("requires", {})
	if requires.has("money") and GameState.money < int(requires["money"]):
		return str(action.get("fail_money", "No me alcanza el dinero."))
	if requires.has("flag") and not GameState.flags.has(str(requires["flag"])):
		return str(action.get("fail_flag", "Todavía no puedo hacer eso."))
	if action.has("daily_limit"):
		if int(GameState.flags.get(use_key(item_id, action_id), 0)) >= int(action["daily_limit"]):
			return str(action.get("fail_limit", "Por hoy ya fue suficiente."))
	return ""
