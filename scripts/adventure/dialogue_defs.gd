class_name DialogueDefs
extends RefCounted

const SPEAKERS := {
	"alex": {"name": "Alex", "color": Color("f0d060")},
	"jamie": {"name": "Jamie", "color": Color("ff9a3c")},
	"morgan": {"name": "Morgan", "color": Color("c08cff")},
	"riley": {"name": "Riley", "color": Color("6ee0ff")},
	"chuy": {"name": "Don Chuy", "color": Color("8fe07a"), "tag": true, "anchors": {"garage": "exit", "barrio": "n_chuy"}},
	"lola": {"name": "Doña Lola", "color": Color("ff8aa0"), "tag": true, "anchor": "n_cuervo"},
}

const RELATION_NAMES := {"jamie": "Jamie", "morgan": "Morgan", "riley": "Riley", "chuy": "Don Chuy", "lola": "Doña Lola"}

const TREES := {
	"lola": {
		"start": "entry",
		"nodes": {
			"entry": {
				"redirect": [{"if": {"flag": "lola_met"}, "goto": "again"}],
				"effects": [{"flag": "lola_met"}],
				"lines": [
					["lola", "Cerrado. Abrimos cuando oscurezca, o sea, siempre."],
					["alex", "Buenas noches. Venimos por lo del escenario."],
					["lola", "¿Cuál escenario? Aquí hay una tarima y un cuervo con malos modales."],
				],
				"next": "ask",
			},
			"ask": {
				"choices": [
					{"text": "Don Chuy me manda.", "if": {"flag": "chuy_lead"}, "effects": [{"rel": ["lola", 6]}, {"flag": "lola_chuy"}], "next": "chuy"},
					{"text": "Somos una banda de garage.", "effects": [{"rel": ["lola", 2]}], "next": "garage"},
					{"text": "¿Cuánto pagan?", "effects": [{"rel": ["lola", -2]}], "next": "pago"},
					{"text": "Ya me voy.", "next": ""},
				],
			},
			"chuy": {
				"lines": [
					["lola", "¿El del acordeón? Dile que todavía me debe un bolero."],
					["lola", "Si vienes de su parte, vuelve cuando tengas una canción grabada. Una buena."],
				],
				"next": "",
			},
			"garage": {
				"lines": [
					["lola", "Todos son de garage. Los buenos ya dejaron de decirlo."],
					["lola", "Vuelvan cuando tengan algo grabado y un amigo que me caiga bien."],
				],
				"next": "",
			},
			"pago": {
				"lines": [
					["lola", "Pago en cacahuates y exposición. Los cacahuates se acabaron."],
					["alex", "¿Y la exposición?"],
					["lola", "Esa sigue disponible. Hay mucha."],
				],
				"next": "",
			},
			"again": {
				"redirect": [
					{"if": {"flag": "lola_chuy", "rel_min": ["lola", 6], "recorded_min": 1, "not_flag": "cuervo_ok"}, "goto": "ok"},
				],
				"lines": [["lola", "¿Otra vez ustedes? El cuervo ya los vigila."]],
				"next": "again_ask",
			},
			"ok": {
				"effects": [
					{"flag": "cuervo_ok"},
					{"followers": 3},
					{"notify": "Doña Lola quiere verlos tocar en El Cuervo Negro. +3 seguidores."},
				],
				"lines": [
					["lola", "Don Chuy me pasó el aviso y a Pepe le gustó su canción. Eso dice mucho."],
					["lola", "Pásense un viernes. No prometo cacahuates, pero sí público."],
					["alex", "Aquí estaremos. Con cable pelado y todo."],
				],
				"next": "",
			},
			"again_ask": {
				"choices": [
					{"text": "Don Chuy me manda.", "if": {"flag": "chuy_lead"}, "once": true, "effects": [{"rel": ["lola", 6]}, {"flag": "lola_chuy"}], "next": "chuy"},
					{"text": "¿Cómo va el negocio?", "next": "negocio"},
					{"text": "Hasta luego.", "next": ""},
				],
			},
			"negocio": {
				"lines": [
					["lola", "El negocio va como el cuervo: callado, negro y comiendo cualquier cosa."],
				],
				"next": "again_ask",
			},
		},
	},
	"chuy": {
		"start": "entry",
		"nodes": {
			"entry": {
				"redirect": [{"if": {"flag": "chuy_met"}, "goto": "again"}],
				"effects": [{"flag": "chuy_met"}],
				"lines": [
					["chuy", "¡Ey, ustedes! ¿Otra vez van a tocar toda la noche?"],
					["chuy", "Mi periquito lleva tres días sin cantar. Dice que no puede competir."],
				],
				"next": "ask",
			},
			"ask": {
				"choices": [
					{"text": "Estamos preparando nuestro primer disco.", "effects": [{"rel": ["chuy", 5]}], "next": "disco"},
					{"text": "Es música experimental.", "effects": [{"rel": ["chuy", -3]}], "next": "exp"},
					{"text": "¿No quiere ser nuestro representante?", "effects": [{"rel": ["chuy", 4]}, {"flag": "chuy_rep"}], "next": "rep"},
					{"text": "¿Y si le invitamos a tocar la batería?", "effects": [{"rel": ["chuy", 8]}, {"flag": "chuy_accordion"}], "next": "bat"},
					{"text": "Perdón, bajamos el volumen.", "effects": [{"rel": ["chuy", 3]}], "next": "perdon"},
				],
			},
			"disco": {
				"lines": [
					["chuy", "¿Disco? ¿Con nombre y todo? Más vale que tenga una canción que se pueda tararear."],
					["chuy", "Si me gusta, les cuento un secreto del barrio."],
				],
				"next": "bye",
			},
			"exp": {
				"lines": [
					["chuy", "Experimental es como le dicen al ruido con pretensiones."],
					["chuy", "Pero el periquito movió la cabeza. Una vez. Quizá por casualidad."],
				],
				"next": "bye",
			},
			"rep": {
				"lines": [
					["chuy", "¿Yo? Fui bolerista en los ochenta. Si vendo algo, es mi acordeón."],
					["chuy", "Pero conozco a medio barrio. Eso también vale."],
				],
				"next": "bye",
			},
			"bat": {
				"lines": [
					["chuy", "Batería no. Mis rodillas ya no aguantan. Pero acordeón sí, mijo, acordeón sí."],
					["chuy", "Avísenme cuando necesiten a alguien que toque con alma y sin ensayar."],
				],
				"next": "bye",
			},
			"perdon": {
				"lines": [
					["chuy", "Gracias. Así sí se puede vivir. Pero que se escuche una canción, ¿eh? No quiero silencio, quiero música decente."],
				],
				"next": "bye",
			},
			"bye": {
				"lines": [["chuy", "Bueno, a trabajar. Y no se pasen de las doce."]],
				"next": "",
			},
			"again": {
				"redirect": [
					{"if": {"rel_min": ["chuy", 10], "not_flag": "chuy_gift"}, "goto": "gift"},
					{"if": {"rel_max": ["chuy", -1]}, "goto": "angry"},
				],
				"lines": [["chuy", "¿Qué se les ofrece, muchachos?"]],
				"next": "again_ask",
			},
			"gift": {
				"effects": [
					{"flag": "chuy_gift"},
					{"money": 20},
					{"notify": "Don Chuy te dio $20 para el primer disco."},
				],
				"lines": [
					["chuy", "Mire, no es mucho, pero es de buena fe. Para el primer disco."],
					["alex", "Don Chuy, no tenía que..."],
					["chuy", "No me lo agradezcan. Terminen una canción que me guste."],
				],
				"next": "again_ask",
			},
			"angry": {
				"lines": [["chuy", "Uno más y llamo a la patrulla. Ya lo dije."]],
				"next": "angry_ask",
			},
			"angry_ask": {
				"choices": [
					{"text": "Perdón, de verdad. Bajamos el volumen.", "effects": [{"rel": ["chuy", 5]}], "next": "forgive"},
					{"text": "Ya nos vamos.", "next": ""},
				],
			},
			"forgive": {
				"lines": [["chuy", "Está bien. Pero se los digo con cariño."]],
				"next": "",
			},
			"again_ask": {
				"choices": [
					{"text": "¿Cómo está el periquito?", "next": "periquito"},
					{"text": "Oiga, ¿y su acordeón?", "if": {"flag": "chuy_accordion"}, "next": "acordeon"},
					{"text": "¿Sabe de algún lugar para tocar?", "if": {"flag": "chuy_rep"}, "once": true, "effects": [{"rel": ["chuy", 2]}, {"flag": "chuy_lead"}], "next": "lugar"},
					{"text": "Ya arreglé el amplificador del garage.", "if": {"flag": "amp_fixed"}, "once": true, "effects": [{"rel": ["chuy", -2]}], "next": "amp"},
					{"text": "Hasta luego.", "next": ""},
				],
			},
			"periquito": {
				"lines": [
					["chuy", "Pepe está bien. Dice que ya se acostumbró al bajo."],
					["chuy", "Pero el sintetizador le da miedo."],
				],
				"next": "again_ask",
			},
			"acordeon": {
				"lines": [
					["chuy", "Lo tengo guardado. Cuando quieran lo saco y les enseño lo que es un fuelle."],
					["chuy", "Primero que su baterista me pida permiso."],
				],
				"next": "again_ask",
			},
			"lugar": {
				"lines": [
					["chuy", "El Cuervo Negro, en la esquina. Díganle al dueño que van de mi parte."],
					["chuy", "Bueno, mejor no. Pregunten bonito. Preguntar es gratis."],
				],
				"next": "again_ask",
			},
			"amp": {
				"lines": [["chuy", "¿Más volumen? Qué alegría. Ahora sí van a necesitar mis tapones."]],
				"next": "again_ask",
			},
		},
	},
	"jamie": {
		"start": "intro",
		"nodes": {
			"intro": {
				"redirect": [{"if": {"flag": "jamie_met"}, "goto": "root"}],
				"effects": [{"flag": "jamie_met"}],
				"lines": [["jamie", "¿Eh? Perdón, estaba contando compases. Voy en el once mil."]],
				"next": "root",
			},
			"root": {
				"lines": [["jamie", "¿Qué hay?"]],
				"choices": [
					{"text": "¿Cómo va la batería?", "next": "bat"},
					{"text": "¿Por qué empezaste a tocar?", "if": {"rel_min": ["jamie", 4]}, "next": "why"},
					{"text": "Ya arreglé el amplificador.", "if": {"flag": "amp_fixed"}, "once": true, "effects": [{"rel": ["jamie", 5]}], "next": "amp"},
					{"text": "Jamie, ¿practicamos juntos?", "if": {"rel_min": ["jamie", 12], "not_flag": "jamie_trick"}, "effects": [{"flag": "jamie_trick"}, {"stat": ["jamie", "technique", 2]}, {"morale": ["jamie", 5]}, {"notify": "Practicaron juntos: la técnica de Jamie sube +2."}], "next": "trick"},
					{"text": "Charlar un rato.", "next": "banter"},
					{"text": "Nada, solo saludaba.", "next": ""},
				],
			},
			"banter": {"banter": true, "next": ""},
			"bat": {
				"lines": [["jamie", "El platillo derecho ya parece queso suizo. Pegado con cinta, pero queso suizo."]],
				"choices": [
					{"text": "Te presto $40 para uno nuevo.", "if": {"money_min": 40, "not_flag": "jamie_cymbal"}, "effects": [{"money": -40}, {"flag": "jamie_cymbal"}, {"rel": ["jamie", 10]}, {"notify": "Le prestaste $40 a Jamie para un platillo nuevo."}], "next": "cymbal"},
					{"text": "Con cinta se arregla todo.", "effects": [{"rel": ["jamie", 2]}], "next": "tape"},
					{"text": "Ya lo resolveremos.", "next": ""},
				],
			},
			"cymbal": {
				"lines": [
					["jamie", "¿En serio? Te lo devuelvo con una canción. Y con un solo de batería que nadie pidió."],
					["alex", "Prefiero los $40."],
					["jamie", "Es el mismo trato."],
				],
				"next": "",
			},
			"tape": {
				"lines": [["jamie", "Exacto. Alguien que me entiende."]],
				"next": "",
			},
			"why": {
				"lines": [
					["jamie", "Mi abuela me prohibía golpear las ollas. Así que conseguí unas baquetas y ollas más grandes."],
					["jamie", "Descubrí que si golpeas con ritmo, ya no te regañan. Solo te miran raro."],
				],
				"choices": [
					{"text": "Bonita historia.", "effects": [{"rel": ["jamie", 4]}], "next": ""},
				],
			},
			"amp": {
				"lines": [
					["jamie", "¿En serio? ¡Ahora sí se va a sentir el bajo en el pecho!"],
					["jamie", "Tienes talento para reparar cosas. Y para fingir que no te dolió."],
				],
				"next": "",
			},
			"trick": {
				"lines": [
					["jamie", "El truco es no pensar en el siguiente golpe. Solo en el actual."],
					["alex", "Eso suena a que no sabes qué toca después."],
					["jamie", "Exacto. Por eso suena bien."],
				],
				"next": "",
			},
		},
	},
	"morgan": {
		"start": "intro",
		"nodes": {
			"intro": {
				"redirect": [{"if": {"flag": "morgan_met"}, "goto": "root"}],
				"effects": [{"flag": "morgan_met"}],
				"lines": [["morgan", "...Hola."]],
				"next": "root",
			},
			"root": {
				"lines": [["morgan", "¿Sí?"]],
				"choices": [
					{"text": "¿Todo bien, Morgan?", "next": "bien"},
					{"text": "¿Qué escuchas últimamente?", "if": {"rel_min": ["morgan", 4]}, "next": "music"},
					{"text": "Ya arreglé el amplificador.", "if": {"flag": "amp_fixed"}, "once": true, "effects": [{"rel": ["morgan", 4]}], "next": "amp"},
					{"text": "Morgan, ¿me recomiendas un disco?", "if": {"rel_min": ["morgan", 12], "not_flag": "morgan_disc"}, "effects": [{"flag": "morgan_disc"}, {"stat": ["morgan", "creativity", 2]}, {"notify": "Morgan te prestó un disco: su creatividad sube +2."}], "next": "disc"},
					{"text": "Charlar un rato.", "next": "banter"},
					{"text": "Nada, solo saludaba.", "next": ""},
				],
			},
			"banter": {"banter": true, "next": ""},
			"bien": {
				"lines": [["morgan", "Sí. Estoy en mi mundo, que tiene mejores bajos."]],
				"choices": [
					{"text": "Respeto tu silencio.", "effects": [{"rel": ["morgan", 5]}], "next": "respeto"},
					{"text": "Cuéntame de ese mundo.", "effects": [{"rel": ["morgan", 2]}], "next": "mundo"},
					{"text": "Ok, cuídate.", "next": ""},
				],
			},
			"respeto": {
				"lines": [["morgan", "...Gracias. De verdad."]],
				"next": "",
			},
			"mundo": {
				"lines": [
					["morgan", "Tiene un bajo de seis cuerdas y un público que no habla."],
					["morgan", "Es un lugar tranquilo."],
				],
				"next": "",
			},
			"music": {
				"lines": [["morgan", "Cosas con mucha línea de bajo. A veces las toco en mi cabeza antes de dormir."]],
				"choices": [
					{"text": "Si tocas un día, avísame.", "effects": [{"rel": ["morgan", 4]}], "next": "avisa"},
					{"text": "Interesante.", "next": ""},
				],
			},
			"avisa": {
				"lines": [["morgan", "Trato hecho. Pero no prometo palabras."]],
				"next": "",
			},
			"amp": {
				"lines": [["morgan", "Ahora el bajo tiene dónde sonar. Gracias."]],
				"next": "",
			},
			"disc": {
				"lines": [
					["morgan", "Toma. Escúchalo con el bajo al frente. Y el resto de la música muy lejos."],
					["alex", "Eso es difícil."],
					["morgan", "Es el punto."],
				],
				"next": "",
			},
		},
	},
	"riley": {
		"start": "intro",
		"nodes": {
			"intro": {
				"redirect": [{"if": {"flag": "riley_met"}, "goto": "root"}],
				"effects": [{"flag": "riley_met"}],
				"lines": [["riley", "¡Justo a tiempo! Estoy a punto de hacer un sonido que nadie ha oído."]],
				"next": "root",
			},
			"root": {
				"lines": [["riley", "Dime, ¿qué se te ofrece?"]],
				"choices": [
					{"text": "¿Qué sonido descubriste?", "next": "sound"},
					{"text": "¿Qué quieres hacer con el sinte?", "if": {"rel_min": ["riley", 4]}, "next": "dream"},
					{"text": "Ya arreglé el amplificador.", "if": {"flag": "amp_fixed"}, "once": true, "effects": [{"rel": ["riley", 5]}], "next": "amp"},
					{"text": "Riley, ¿me enseñas ese sonido?", "if": {"rel_min": ["riley", 12], "not_flag": "riley_sound"}, "effects": [{"flag": "riley_sound"}, {"stat": ["riley", "creativity", 2]}, {"morale": ["riley", 5]}, {"notify": "Riley te enseñó su sonido: su creatividad sube +2."}], "next": "teach"},
					{"text": "Charlar un rato.", "next": "banter"},
					{"text": "Nada, solo saludaba.", "next": ""},
				],
			},
			"banter": {"banter": true, "next": ""},
			"sound": {
				"lines": [["riley", "Se parece a una nevera enojada. Pero con armónicos."]],
				"choices": [
					{"text": "Grábalo, es un hit.", "effects": [{"rel": ["riley", 5]}], "next": "grab"},
					{"text": "Suena a problema.", "effects": [{"rel": ["riley", -1]}], "next": "prob"},
					{"text": "Mejor otro día.", "next": ""},
				],
			},
			"grab": {
				"lines": [["riley", "¡Lo sabía! Ya tengo el título: Frío Rencor."]],
				"next": "",
			},
			"prob": {
				"lines": [["riley", "Los problemas son el mejor material. Aunque no sean tuyos."]],
				"next": "",
			},
			"dream": {
				"lines": [["riley", "Quiero que algún día tengamos luces moradas. Y una máquina de humo pequeña. Pequeña, pero con ambición."]],
				"choices": [
					{"text": "Primero el garage, luego el humo.", "effects": [{"rel": ["riley", 4]}], "next": ""},
					{"text": "El humo me da tos.", "effects": [{"rel": ["riley", 1]}], "next": ""},
				],
			},
			"amp": {
				"lines": [["riley", "¡Perfecto! Ahora puedo enchufar el sinte sin apagar la luz de toda la cuadra."]],
				"next": "",
			},
			"teach": {
				"lines": [["riley", "Primero un filtro, luego un LFO lento, luego miedo. Mucho miedo."]],
				"next": "",
			},
		},
	},
}

static func relation(id: String) -> int:
	return int(GameState.relations.get(id, 0))

static func check(cond: Dictionary) -> bool:
	if cond.has("flag") and not GameState.flags.has(str(cond["flag"])):
		return false
	if cond.has("not_flag") and GameState.flags.has(str(cond["not_flag"])):
		return false
	if cond.has("any_flag"):
		var found := false
		for key in cond["any_flag"]:
			if GameState.flags.has(str(key)):
				found = true
		if not found:
			return false
	if cond.has("item") and not GameState.has_item(str(cond["item"])):
		return false
	if cond.has("gigs_min") and GameState.gigs_played < int(cond["gigs_min"]):
		return false
	if cond.has("recorded_min"):
		var recorded := GameState.songs.filter(func(song): return song.get("status", "") != "draft")
		if recorded.size() < int(cond["recorded_min"]):
			return false
	if cond.has("followers_min") and GameState.followers < int(cond["followers_min"]):
		return false
	if cond.has("money_min") and GameState.money < int(cond["money_min"]):
		return false
	if cond.has("rel_min") and relation(str(cond["rel_min"][0])) < int(cond["rel_min"][1]):
		return false
	if cond.has("rel_max") and relation(str(cond["rel_max"][0])) > int(cond["rel_max"][1]):
		return false
	return true

static func find_member(name: String) -> Dictionary:
	for member in GameState.musicians:
		if str(member.get("name", "")).to_lower() == name.to_lower():
			return member
	return {}

static func apply(effects: Array) -> void:
	for effect in effects:
		if effect.has("flag"):
			GameState.flags[str(effect["flag"])] = 1
		if effect.has("rel"):
			var who: String = effect["rel"][0]
			var delta: int = int(effect["rel"][1])
			GameState.relations[who] = relation(who) + delta
			GameState.notify("Relación con %s: %s%d" % [RELATION_NAMES.get(who, who), "+" if delta >= 0 else "", delta])
		if effect.has("money"):
			if int(effect["money"]) >= 0:
				GameState.add_money(int(effect["money"]))
			else:
				GameState.spend_money(-int(effect["money"]))
		if effect.has("followers"):
			GameState.followers += int(effect["followers"])
			GameState.band_changed.emit()
		if effect.has("morale_all"):
			for each in GameState.musicians:
				each["morale"] = mini(100, int(each.get("morale", 0)) + int(effect["morale_all"]))
			GameState.band_changed.emit()
		if effect.has("give"):
			GameState.add_item(str(effect["give"]))
		if effect.has("morale"):
			var member := find_member(str(effect["morale"][0]))
			if not member.is_empty():
				member["morale"] = mini(100, int(member.get("morale", 0)) + int(effect["morale"][1]))
				GameState.band_changed.emit()
		if effect.has("stat"):
			var target := find_member(str(effect["stat"][0]))
			if not target.is_empty():
				var key: String = effect["stat"][1]
				target[key] = mini(100, int(target.get(key, 0)) + int(effect["stat"][2]))
				GameState.band_changed.emit()
		if effect.has("notify"):
			GameState.notify(str(effect["notify"]))

static func choice_key(tree_id: String, node_id: String, index: int) -> String:
	return "dlg_%s_%s_%d" % [tree_id, node_id, index]
