class_name ItemDefs
extends RefCounted

const ITEMS := {
	"cable_danado": {
		"name": "Cable pelado",
		"desc": "Un cable de corriente con la goma mordida por algún roedor aficionado al rock. Si lo conecto así, tocamos con efectos de fuego reales.",
	},
	"cinta": {
		"name": "Cinta aislante",
		"desc": "Medio rollo de cinta negra. En un garage de músicos vale más que el oro.",
	},
	"cable_reparado": {
		"name": "Cable reparado",
		"desc": "Pelado, vendado y orgulloso. Se ve feo, pero conduce.",
	},
}

const COMBOS := [
	{
		"a": "cable_danado",
		"b": "cinta",
		"result": "cable_reparado",
		"text": "Le doy tres vueltas de cinta al tramo pelado. Ningún electricista lo aprobaría, pero ningún electricista toca en esta banda.",
	},
]

const USES := {
	"cable_reparado@combo_amp": {"effect": "fix_amp", "consume": true},
	"cable_danado@combo_amp": {"text": "Conectar un cable pelado a un amplificador viejo. Qué gran idea para una película de bomberos."},
	"cinta@combo_amp": {"text": "Pegarle cinta al amplificador no lo va a encender. Solo lo va a dejar pegajoso."},
}

const FAIL_LINES := [
	"No creo que eso funcione.",
	"Intenté de todo con la imaginación. Nada.",
	"Eso no encaja, y mi dignidad tampoco.",
	"Mejor no. Ya rompimos suficientes cosas esta semana.",
]

static func name_of(id: String) -> String:
	return str(ITEMS.get(id, {}).get("name", id))

static func description_of(id: String) -> String:
	return str(ITEMS.get(id, {}).get("desc", ""))

static func icon_of(id: String) -> Texture2D:
	var path := "res://art/items/%s.png" % id
	if ResourceLoader.exists(path):
		return load(path)
	return null

static func combo_for(a: String, b: String) -> Dictionary:
	for combo in COMBOS:
		if (combo["a"] == a and combo["b"] == b) or (combo["a"] == b and combo["b"] == a):
			return combo
	return {}

static func use_for(item_id: String, target_prop: String) -> Dictionary:
	return USES.get("%s@%s" % [item_id, target_prop], {})

static func fail_line() -> String:
	return FAIL_LINES[randi() % FAIL_LINES.size()]
