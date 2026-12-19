extends RefCounted

const VENUES := [
	{
		"id": "toquin_vacio",
		"name": "Toquín en Lote Baldío",
		"subtitle": "Generador de gasolina y tres perros callejeros",
		"tier": 1,
		"theme": "empty_lot",
		"capacity": 25,
		"minFollowers": 0,
		"minSongsFinished": 0,
		"basePay": 45,
		"ticketBonusPerFan": 1.5,
		"expenseCost": 15,
		"energyCost": 18,
		"description": "Un patio de tierra con una lona amarrada, extensiones eléctricas enredadas y cuatro conocidos que vinieron por las chelas.",
		"crowdMoodLabel": "Casi vacío, pero sirve para perder el miedo",
		"accentHex": "#d97706"
	},
	{
		"id": "fiesta_casa",
		"name": "Fiesta en Casa de los Rentería",
		"subtitle": "Sala sin muebles y vecinos a punto de llamar a la patrulla",
		"tier": 1,
		"theme": "house_party",
		"capacity": 55,
		"minFollowers": 15,
		"minSongsFinished": 1,
		"basePay": 110,
		"ticketBonusPerFan": 2,
		"expenseCost": 25,
		"energyCost": 20,
		"description": "Amplificadores junto al sillón, vasos rojos en el piso y el cumpleañero gritando que suban más el volumen.",
		"crowdMoodLabel": "Caótico, sudoroso y muy cercano",
		"accentHex": "#f59e0b"
	},
	{
		"id": "bar_mala_muerte",
		"name": "Bar \"El Cuervo Negro\"",
		"subtitle": "Bar de mala muerte con piso pegajoso y foco rojo",
		"tier": 2,
		"theme": "dive_bar",
		"capacity": 85,
		"minFollowers": 60,
		"minSongsFinished": 1,
		"basePay": 190,
		"ticketBonusPerFan": 2.8,
		"expenseCost": 45,
		"energyCost": 24,
		"description": "Mesas cojas, una rockola rota y parroquianos difíciles de convencer. Si aquí te aplauden, puedes tocar donde sea.",
		"crowdMoodLabel": "Escéptico al inicio, salvaje si prendes el riff",
		"accentHex": "#ef4444"
	},
	{
		"id": "cantina_oro",
		"name": "Cantina \"La Última Copa\"",
		"subtitle": "Espejos empañados, neón parpadeante y clientes nostálgicos",
		"tier": 2,
		"theme": "cantina",
		"capacity": 110,
		"minFollowers": 120,
		"minSongsFinished": 2,
		"basePay": 280,
		"ticketBonusPerFan": 3.2,
		"expenseCost": 60,
		"energyCost": 25,
		"description": "Entre botellas, mesas de dominó y humo denso, la cantina exige carácter. El dueño paga puntual si la gente pide otra ronda.",
		"crowdMoodLabel": "Bohemio y exigente",
		"accentHex": "#e11d48"
	},
	{
		"id": "boda_jardin",
		"name": "Boda en Salón Los Pinos",
		"subtitle": "Tíos bailando, luces de colores y un contrato jugoso",
		"tier": 2,
		"theme": "wedding",
		"capacity": 180,
		"minFollowers": 200,
		"minSongsFinished": 2,
		"basePay": 480,
		"ticketBonusPerFan": 2.5,
		"expenseCost": 90,
		"energyCost": 28,
		"description": "No es el templo del rock, pero paga la renta del cuarto y un amplificador nuevo. No rompas la pista antes del vals.",
		"crowdMoodLabel": "Festivo, elegante y propenso al descontrol",
		"accentHex": "#ec4899"
	},
	{
		"id": "foro_underground",
		"name": "Foro Subterráneo 303",
		"subtitle": "Escenario real, ingeniero de audio y público que sí viene a verte",
		"tier": 3,
		"theme": "indie_club",
		"capacity": 350,
		"minFollowers": 420,
		"minSongsFinished": 3,
		"basePay": 780,
		"ticketBonusPerFan": 4.5,
		"expenseCost": 180,
		"energyCost": 30,
		"description": "Paredes cubiertas de flyers, monitores de piso reales y un público que ya corea tus demos grabados en el garaje.",
		"crowdMoodLabel": "Entregado y listo para el pogo",
		"accentHex": "#06b6d4"
	},
	{
		"id": "festival_independiente",
		"name": "Festival Pulso Urbano",
		"subtitle": "Tarima al aire libre, dos pantallas laterales y prensa local",
		"tier": 4,
		"theme": "festival_local",
		"capacity": 1800,
		"minFollowers": 1200,
		"minSongsFinished": 4,
		"basePay": 2200,
		"ticketBonusPerFan": 3.5,
		"expenseCost": 520,
		"energyCost": 35,
		"description": "Tu nombre aparece en el cartel oficial. Sellos independientes y promotores miran desde la zona de prensa.",
		"crowdMoodLabel": "Masivo y eléctrico",
		"accentHex": "#10b981"
	},
	{
		"id": "teatro_metropolitano",
		"name": "Teatro Metropolitano",
		"subtitle": "Butacas de terciopelo, acústica de lujo y boletos agotados",
		"tier": 4,
		"theme": "theater",
		"capacity": 3400,
		"minFollowers": 3200,
		"minSongsFinished": 5,
		"basePay": 5400,
		"ticketBonusPerFan": 4.8,
		"expenseCost": 1200,
		"energyCost": 38,
		"description": "Escenario histórico con iluminación teatral, telón carmesí y un público que pagó exclusivamente por escuchar su disco.",
		"crowdMoodLabel": "Reverente y eufórico",
		"accentHex": "#8b5cf6"
	},
	{
		"id": "estadio_mundial",
		"name": "Estadio Horizonte Mundial",
		"subtitle": "45,000 almas, torres de sonido, pantallas gigantes y pirotecnia",
		"tier": 5,
		"theme": "stadium",
		"capacity": 45000,
		"minFollowers": 8500,
		"minSongsFinished": 6,
		"basePay": 24000,
		"ticketBonusPerFan": 2.2,
		"expenseCost": 5500,
		"energyCost": 45,
		"description": "El sueño imposible nacido entre cables viejos y paredes de ladrillo. Luces de teléfonos iluminando la noche entera.",
		"crowdMoodLabel": "Histórico e inolvidable",
		"accentHex": "#fbbf24"
	}
]

const GEAR := [
	{
		"id": "acoustic_foam",
		"name": "Paneles Acústicos Pro",
		"category": "room",
		"cost": 160,
		"description": "Reduce rebotes en pared y mejora la claridad de las grabaciones y ensayos.",
		"bonusSkill": 4,
		"bonusQuality": 8,
		"bonusMoodRecovery": 2,
		"visualKey": "foam"
	},
	{
		"id": "neon_sign",
		"name": "Letrero Neón Personalizado",
		"category": "room",
		"cost": 220,
		"description": "Iluminación nocturna de estudio real. Eleva la inspiración y el ánimo en cada sesión.",
		"bonusSkill": 2,
		"bonusQuality": 4,
		"bonusMoodRecovery": 8,
		"visualKey": "neon"
	},
	{
		"id": "vintage_sofa",
		"name": "Sofá Chester & Mesa de Café",
		"category": "room",
		"cost": 280,
		"description": "Descanso mucho más efectivo entre ensayos y menos fricción entre integrantes.",
		"bonusSkill": 0,
		"bonusQuality": 2,
		"bonusMoodRecovery": 15,
		"visualKey": "sofa_pro"
	},
	{
		"id": "tube_amp",
		"name": "Amplificador de Bulbos 100W",
		"category": "instrument",
		"cost": 420,
		"description": "Tono cálido y pegada demoledora para guitarra y bajo en vivo.",
		"bonusSkill": 8,
		"bonusQuality": 10,
		"bonusMoodRecovery": 0,
		"visualKey": "amp_pro"
	},
	{
		"id": "studio_monitors",
		"name": "Monitores de Estudio & Interfaz 8ch",
		"category": "studio",
		"cost": 540,
		"description": "Desbloquea mezcla precisa y eleva la calidad de todas tus canciones grabadas.",
		"bonusSkill": 6,
		"bonusQuality": 16,
		"bonusMoodRecovery": 2,
		"visualKey": "monitors_pro"
	},
	{
		"id": "analog_rack",
		"name": "Rack de Efectos Analógicos & Cymbals Pro",
		"category": "instrument",
		"cost": 790,
		"description": "Platillos de bronce martillado y módulos de cinta para el sintetizador de Riley.",
		"bonusSkill": 12,
		"bonusQuality": 14,
		"bonusMoodRecovery": 4,
		"visualKey": "rack_pro"
	}
]

const EVENTS := [
	{
		"id": "neighbor_complaint",
		"title": "El vecino tocó la puerta con la escoba",
		"description": "Eran las 11:30 PM y el bombo de Jamie hacía vibrar las ventanas de toda la cuadra. La policía municipal dio una advertencia.",
		"tag": "Vida de Ensayo",
		"choices": [
			{
				"label": "Invitarle un café y prometer terminar a las 10 PM",
				"effectText": "-$20 · Ánimo +6 · Cohesión +4",
				"moneyDelta": -20,
				"moodDelta": 6,
				"cohesionDelta": 4
			},
			{
				"label": "Subirle al sintetizador y grabar la última toma rápido",
				"effectText": "+18 seguidores del barrio · Energía -8",
				"followersDelta": 18,
				"energyDelta": -8
			}
		]
	},
	{
		"id": "broken_cable",
		"title": "Falla eléctrica en el amplificador principal",
		"description": "Justo en medio del ensayo empezó a oler a fusible quemado. El cable de poder del ampli hizo corto.",
		"tag": "Equipo",
		"choices": [
			{
				"label": "Comprar refacciones originales hoy mismo",
				"effectText": "-$55 · Cohesión +5",
				"moneyDelta": -55,
				"cohesionDelta": 5
			},
			{
				"label": "Parchearlo con cinta aislante y seguir tocando",
				"effectText": "Ánimo -5 · Ahorras dinero",
				"moodDelta": -5
			}
		]
	},
	{
		"id": "viral_clip",
		"title": "Alguien grabó el ensayo desde la calle",
		"description": "Un clip de 20 segundos del sintetizador de Riley y la guitarra de Alex circuló en redes locales con comentarios pidiendo fecha en vivo.",
		"tag": "Impulso",
		"choices": [
			{
				"label": "Responder a todos y anunciar fecha en el próximo bar",
				"effectText": "+45 seguidores · Ánimo +10",
				"followersDelta": 45,
				"moodDelta": 10
			},
			{
				"label": "Pagar $40 en volantes impresos para el fin de semana",
				"effectText": "-$40 · +95 seguidores",
				"moneyDelta": -40,
				"followersDelta": 95
			}
		]
	},
	{
		"id": "band_friction",
		"title": "Diferencias creativas sobre el coro",
		"description": "Morgan quiere un bajo más funk y oscuro; Alex insiste en guitarras crudas de garage. La tensión se siente en el cuarto.",
		"tag": "Convivencia",
		"choices": [
			{
				"label": "Probar ambas ideas en el DAW y votar sin egos",
				"effectText": "Cohesión +10 · Energía -6",
				"cohesionDelta": 10,
				"energyDelta": -6
			},
			{
				"label": "Pedir pizza y dejar la discusión para mañana",
				"effectText": "-$35 · Ánimo +12 · Cohesión +4",
				"moneyDelta": -35,
				"moodDelta": 12,
				"cohesionDelta": 4
			}
		]
	},
	{
		"id": "wedding_request",
		"title": "El tío del novio exige una canción sorpresa",
		"description": "Un contacto de eventos busca banda versátil pero con actitud propia. Ofrecen propina extra si aceptan una petición rara.",
		"tag": "Oportunidad",
		"choices": [
			{
				"label": "Adaptarla con el sintetizador al estilo de la banda",
				"effectText": "+$140 · +30 seguidores · Energía -8",
				"moneyDelta": 140,
				"followersDelta": 30,
				"energyDelta": -8
			},
			{
				"label": "Mantener el repertorio original intacto",
				"effectText": "Cohesión +6 · +40 seguidores fieles",
				"cohesionDelta": 6,
				"followersDelta": 40
			}
		]
	}
]
