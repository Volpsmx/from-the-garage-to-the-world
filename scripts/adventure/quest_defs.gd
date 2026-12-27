class_name QuestDefs
extends RefCounted

const ORDER := ["primer_local", "amp_mudo", "paz_vecinal", "conoce_barrio", "banda_unida", "hacerse_nombre"]

const QUESTS := {
	"primer_local": {
		"title": "El primer local",
		"main": true,
		"summary": "Don Chuy jura que el barrio tiene escenarios. Antes de salir a tocar, la banda tiene que estar lista.",
		"start": {},
		"steps": [
			{"id": "amp", "text": "Arreglar el amplificador del garage", "done": {"flag": "amp_fixed"}},
			{"id": "song", "text": "Grabar tu primera canción con la banda", "done": {"recorded_min": 1}},
			{"id": "rep", "text": "Ganarte a Don Chuy: ofrécele ser su representante", "done": {"flag": "chuy_rep"}},
			{"id": "lead", "text": "Preguntarle a Don Chuy dónde se puede tocar", "done": {"flag": "chuy_lead"}},
			{"id": "gig", "text": "Tocar tu primer toquín en la cartelera", "done": {"gigs_min": 1}},
		],
		"reward": [{"money": 60}, {"followers": 5}],
		"reward_text": "$60 y 5 seguidores",
	},
	"amp_mudo": {
		"title": "El amplificador mudo",
		"main": false,
		"summary": "El combo del garage no enciende. Alguien tiene que arreglarlo antes de que Riley lo intente con un martillo.",
		"start": {"flag": "amp_seen"},
		"steps": [
			{"id": "cable", "text": "Encontrar un cable de repuesto", "done": {"flag": "took_cable_danado"}},
			{"id": "tape", "text": "Conseguir cinta aislante", "done": {"flag": "took_cinta"}},
			{"id": "mix", "text": "Combinar el cable con la cinta", "done": {"flag": "made_cable_reparado"}},
			{"id": "fix", "text": "Conectar el cable reparado al amplificador", "done": {"flag": "amp_fixed"}},
		],
		"reward": [{"money": 25}],
		"reward_text": "$25",
	},
	"paz_vecinal": {
		"title": "Paz vecinal",
		"main": false,
		"summary": "Don Chuy es el vecino más cercano y el crítico más ruidoso. Convertirlo en aliado cuesta menos que pagarle los tapones.",
		"start": {"flag": "chuy_met"},
		"steps": [
			{"id": "rel", "text": "Llevarte bien con Don Chuy (relación 10)", "done": {"rel_min": ["chuy", 10]}},
			{"id": "gift", "text": "Recibir su apoyo para el primer disco", "done": {"flag": "chuy_gift"}},
		],
		"reward": [{"morale_all": 5}],
		"reward_text": "ánimo +5 para toda la banda",
	},
	"conoce_barrio": {
		"title": "Conoce el barrio",
		"main": false,
		"summary": "Más allá de la puerta del garage hay un barrio con tienda de música, un bar con cuervo y un periquito con opiniones.",
		"start": {"flag": "visited_barrio"},
		"steps": [
			{"id": "tienda", "text": "Echarle un vistazo a la tienda de música", "done": {"flag": "shop_seen"}},
			{"id": "pepe", "text": "Conocer a Pepe, el periquito de Don Chuy", "done": {"flag": "pepe_seen"}},
			{"id": "cartel", "text": "Leer el cartel de la calle", "done": {"flag": "cartel_seen"}},
			{"id": "cuervo", "text": "Tocar la puerta de El Cuervo Negro", "done": {"flag": "lola_met"}},
		],
		"reward": [{"money": 30}, {"followers": 2}],
		"reward_text": "$30 y 2 seguidores",
	},
	"banda_unida": {
		"title": "Banda unida",
		"main": false,
		"summary": "Una banda es más que tocar juntos. Conoce a Jamie, Morgan y Riley lo suficiente para que confíen en ti.",
		"start": {"any_flag": ["jamie_met", "morgan_met", "riley_met"]},
		"steps": [
			{"id": "jamie", "text": "Relación 12 con Jamie", "done": {"rel_min": ["jamie", 12]}},
			{"id": "morgan", "text": "Relación 12 con Morgan", "done": {"rel_min": ["morgan", 12]}},
			{"id": "riley", "text": "Relación 12 con Riley", "done": {"rel_min": ["riley", 12]}},
		],
		"reward": [{"morale_all": 10}],
		"reward_text": "ánimo +10 para toda la banda",
	},
	"hacerse_nombre": {
		"title": "Hacerse un nombre",
		"main": true,
		"summary": "Un toquín no hace una banda. Hay que repetirlo hasta que el barrio se sepa los coros.",
		"start": {"flag": "quest_primer_local_done"},
		"steps": [
			{"id": "gigs", "text": "Tocar 3 toquines", "done": {"gigs_min": 3}},
			{"id": "fans", "text": "Llegar a 30 seguidores", "done": {"followers_min": 30}},
			{"id": "songs", "text": "Tener 3 canciones grabadas", "done": {"recorded_min": 3}},
		],
		"reward": [{"money": 100}],
		"reward_text": "$100. El siguiente capítulo llegará en una próxima versión",
	},
}

static func started_key(id: String) -> String:
	return "quest_%s_started" % id

static func done_key(id: String) -> String:
	return "quest_%s_done" % id

static func step_key(id: String, step_id: String) -> String:
	return "qs_%s_%s" % [id, step_id]

static func is_started(id: String) -> bool:
	return GameState.flags.has(started_key(id))

static func is_done(id: String) -> bool:
	return GameState.flags.has(done_key(id))

static func step_done(id: String, step_id: String) -> bool:
	return GameState.flags.has(step_key(id, step_id))

static func current_step(id: String) -> String:
	for step in QUESTS[id]["steps"]:
		if not step_done(id, step["id"]):
			return str(step["text"])
	return ""

static func tracked() -> String:
	for id in ORDER:
		if QUESTS[id]["main"] and is_started(id) and not is_done(id):
			return id
	for id in ORDER:
		if is_started(id) and not is_done(id):
			return id
	return ""
