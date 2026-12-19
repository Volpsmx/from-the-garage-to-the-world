class_name ExtraEvents
extends RefCounted

const EVENTS := [
	{
		"id": "dj_radio",
		"title": "Una radio local los invita a una entrevista",
		"description": "Un locutor de la radio universitaria escuchó su demo y quiere platicar en vivo mañana temprano.",
		"tag": "Impulso",
		"choices": [
			{"label": "Ir con toda la banda y tocar una acústica en cabina", "effectText": "-12 de energía · +40 seguidores", "energyDelta": -12, "followersDelta": 40},
			{"label": "Mandar solo a Alex con la maqueta", "effectText": "+15 seguidores · sin gastar energía", "followersDelta": 15},
		]
	},
	{
		"id": "lost_guitar_pick",
		"title": "Se perdió la bolsa de las cuerdas nuevas",
		"description": "Morgan jura que las dejó en el camión. Hay ensayo en una hora.",
		"tag": "Equipo",
		"choices": [
			{"label": "Correr a la tienda de música por cuerdas nuevas", "effectText": "-$30 · Ánimo +3", "moneyDelta": -30, "moodDelta": 3},
			{"label": "Tocar con las cuerdas viejas y apretar los dientes", "effectText": "Ánimo -6", "moodDelta": -6},
		]
	},
	{
		"id": "tacos_night",
		"title": "Noche de tacos después del ensayo",
		"description": "Alguien propone cerrar la noche en el puesto de la esquina. Todos tienen hambre.",
		"tag": "Convivencia",
		"choices": [
			{"label": "Invitar a todos los tacos", "effectText": "-$45 · Ánimo +10 · Cohesión +6", "moneyDelta": -45, "moodDelta": 10, "cohesionDelta": 6},
			{"label": "Cada quien paga lo suyo y se van a dormir", "effectText": "Ánimo +2", "moodDelta": 2},
		]
	},
	{
		"id": "flyer_wall",
		"title": "Pegaron su cartel en la pared del Oxxo",
		"description": "Un fan anónimo imprimió y pegó el cartel de la banda por todo el barrio.",
		"tag": "Impulso",
		"choices": [
			{"label": "Subirlo a redes y agradecer", "effectText": "+30 seguidores · Ánimo +5", "followersDelta": 30, "moodDelta": 5},
			{"label": "Pagar $25 por imprimir más y repartirlos", "effectText": "-$25 · +60 seguidores", "moneyDelta": -25, "followersDelta": 60},
		]
	},
	{
		"id": "power_cut",
		"title": "Se fue la luz en toda la cuadra",
		"description": "Justo cuando empezaban la mejor toma del día. Oscuridad total.",
		"tag": "Vida de Ensayo",
		"choices": [
			{"label": "Ensayar a la luz de las velas, versión desenchufada", "effectText": "Cohesión +8 · Energía -4", "cohesionDelta": 8, "energyDelta": -4},
			{"label": "Dar el día por perdido y jugar cartas", "effectText": "Ánimo +6", "moodDelta": 6},
		]
	},
	{
		"id": "rival_band",
		"title": "Otra banda del barrio los reta",
		"description": "Los Tlacuaches del Sur dicen que ellos llenan más que ustedes. Hay burlas en redes.",
		"tag": "Rivalidad",
		"choices": [
			{"label": "Aceptar el reto y ensayar el doble", "effectText": "Energía -10 · +35 seguidores", "energyDelta": -10, "followersDelta": 35},
			{"label": "Ignorarlos y seguir con lo suyo", "effectText": "Cohesión +5", "cohesionDelta": 5},
		]
	},
	{
		"id": "sick_singer",
		"title": "Alex amaneció sin voz",
		"description": "La garganta no da para gritar. El festival del barrio es el sábado.",
		"tag": "Salud",
		"choices": [
			{"label": "Comprar miel, té y descansar todo el día", "effectText": "-$15 · Energía +10", "moneyDelta": -15, "energyDelta": 10},
			{"label": "Seguir ensayando de todos modos", "effectText": "Ánimo -8 · Energía -8", "moodDelta": -8, "energyDelta": -8},
		]
	},
	{
		"id": "old_fan_gift",
		"title": "Una señora les trajo pan y un billete",
		"description": "Doña Chela vive enfrente y dice que su música le recuerda a su juventud.",
		"tag": "Comunidad",
		"choices": [
			{"label": "Aceptar el pan y tocarle una canción en su patio", "effectText": "Ánimo +9 · +12 seguidores", "moodDelta": 9, "followersDelta": 12},
			{"label": "Agradecer y seguir ensayando", "effectText": "+$20", "moneyDelta": 20},
		]
	},
	{
		"id": "label_scout",
		"title": "Un cazatalentos pasó por el ensayo",
		"description": "Dice que trabaja para un sello independiente y que quiere ver algo más pulido.",
		"tag": "Industria",
		"choices": [
			{"label": "Pedirle su tarjeta y mandar la mejor grabación", "effectText": "-$20 · +50 seguidores", "moneyDelta": -20, "followersDelta": 50},
			{"label": "Fingir que ya tienen sello", "effectText": "Ánimo +4 · +10 seguidores", "moodDelta": 4, "followersDelta": 10},
		]
	},
	{
		"id": "rent_hike",
		"title": "El dueño del garage subió la renta",
		"description": "Quiere un poco más cada mes o busca otro inquilino.",
		"tag": "Dinero",
		"choices": [
			{"label": "Negociar y pagar la mitad de la diferencia", "effectText": "-$60 · Cohesión +4", "moneyDelta": -60, "cohesionDelta": 4},
			{"label": "Prometer tocarle en su fiesta de cumpleaños", "effectText": "Energía -6 · Ánimo +2", "energyDelta": -6, "moodDelta": 2},
		]
	},
	{
		"id": "street_busk",
		"title": "Una tarde libre en el parque",
		"description": "Hace buen clima y alguien propone tocar en la plaza con la gorra en el piso.",
		"tag": "Calle",
		"choices": [
			{"label": "Salir a tocar a la plaza", "effectText": "+$35 · +20 seguidores · Energía -6", "moneyDelta": 35, "followersDelta": 20, "energyDelta": -6},
			{"label": "Quedarse a descansar en el sillón", "effectText": "Energía +8 · Ánimo +4", "energyDelta": 8, "moodDelta": 4},
		]
	},
	{
		"id": "riley_new_sound",
		"title": "Riley descubre un sonido nuevo en el sinte",
		"description": "Giró una perilla al azar y salió un timbre que nadie había oído.",
		"tag": "Creatividad",
		"choices": [
			{"label": "Grabar una idea con ese sonido", "effectText": "Cohesión +6 · Energía -4", "cohesionDelta": 6, "energyDelta": -4},
			{"label": "Anotarlo para después", "effectText": "Ánimo +3", "moodDelta": 3},
		]
	},
	{
		"id": "bad_review",
		"title": "Alguien los criticó en un foro",
		"description": "Dice que suenan a todas las bandas de garage. Algunos del grupo se enojaron.",
		"tag": "Redes",
		"choices": [
			{"label": "Contestar con humor y una canción nueva", "effectText": "+15 seguidores · Ánimo -2", "followersDelta": 15, "moodDelta": -2},
			{"label": "No responder y seguir tocando", "effectText": "Cohesión +4", "cohesionDelta": 4},
		]
	},
	{
		"id": "jamie_late",
		"title": "Jamie llegó tarde con la batería sin afinar",
		"description": "Se le pasó el camión y llegó corriendo al ensayo.",
		"tag": "Convivencia",
		"choices": [
			{"label": "Esperar a que afine y ensayar sin prisa", "effectText": "Energía -3 · Cohesión +3", "energyDelta": -3, "cohesionDelta": 3},
			{"label": "Regañarlo frente a todos", "effectText": "Cohesión -6 · Ánimo -6", "cohesionDelta": -6, "moodDelta": -6},
		]
	},
	{
		"id": "lucky_find",
		"title": "Encontraron un billete en la funda de la guitarra",
		"description": "Seguramente se les cayó a alguien en un toquín viejo.",
		"tag": "Suerte",
		"choices": [
			{"label": "Quedárselo y comprar cuerdas", "effectText": "+$40", "moneyDelta": 40},
			{"label": "Pagar la ronda de refrescos de la banda", "effectText": "Ánimo +8 · Cohesión +4", "moodDelta": 8, "cohesionDelta": 4},
		]
	},
]
