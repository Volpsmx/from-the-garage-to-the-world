# Modo aventura

El juego combina simulación de banda con exploración al estilo de las aventuras gráficas clásicas. Esta guía explica cómo agregar objetos y personajes interactivos.

## Cómo se juega
- Clic en el piso: el personaje camina hasta ahí.
- Clic en un objeto o personaje: aparece su menú de acciones. Si está lejos, el personaje camina hacia él y luego ejecuta la acción.
- Examinar se ejecuta al instante: el personaje comenta el objeto en un globo de texto.
- E sigue funcionando: ejecuta la acción principal del objeto más cercano.
- Clic derecho o Esc cierran el menú. Mover al personaje con el teclado cancela cualquier caminata.

## Agregar un objeto
1. Agrega el punto de interacción en `art_source/pipeline/layout.py` (lista `EXTRA_INTERACT`) y regenera `world_layout.gd`, o usa uno existente.
2. Agrega su entrada en `DEFS` de `scripts/adventure/interaction_defs.gd`:

```gdscript
"vending": {
	"name": "Máquina de refrescos",
	"prop": "vending",
	"examine": "Texto al examinar.",
	"default": "buy_soda",
	"actions": [{
		"id": "buy_soda",
		"label": "Comprar refrescos ($8)",
		"requires": {"money": 8},
		"fail_money": "Texto si no alcanza el dinero.",
		"daily_limit": 2,
		"fail_limit": "Texto si ya se usó el máximo del día.",
	}],
},
```

3. Escribe el método `_act_buy_soda(item)` en `interaction_controller.gd`.

Campos disponibles: `name`, `prop` (objeto del cuarto cuyo sprite recibe el clic) o `hit` (radio del clic para objetos sin sprite propio), `examine`, `default` (acción de la tecla E), `actions`, `talk` (conversaciones de personajes). Una acción puede tener `requires` (por ahora `money`), `daily_limit`, y los textos de fallo.

## Inventario y objetos
- Tecla I o el botón Inventario abren el panel. Se abre solo al recoger algo.
- Clic en un objeto del panel: Examinar o Usar con... Después, clic en un objeto del cuarto o en otro objeto del panel. Esc o clic derecho cancelan.
- Los objetos se definen en `scripts/adventure/item_defs.gd` (`ITEMS`), con su icono de 24x24 en `art/items/<id>.png`.
- Combinaciones: lista `COMBOS` (dos objetos dan un tercero; el orden no importa).
- Usos sobre el escenario: `USES`, con la clave `objeto@id_interactable`. Pueden mostrar un texto o disparar un efecto (`_fx_<nombre>` en el controlador).
- Una acción con `"gives": "id_del_objeto"` entrega el objeto una sola vez y recuerda que ya lo dio.
- Una acción puede exigir un estado con `"requires": {"flag": "nombre"}`.

Puzle incluido: el amplificador combo no enciende. Hay un cable pelado en las cajas, cinta en la caja de herramientas (Jamie da la pista), se combinan y se usan sobre el amplificador.

## Conversaciones
Las conversaciones viven en `scripts/adventure/dialogue_defs.gd` (`TREES`) y las ejecuta `dialogue_controller.gd`. Se inician desde una acción con `"dialogue": "id_del_arbol"`.

Un árbol tiene un nodo inicial (`start`) y nodos con:
- `lines`: líneas `[quien_habla, "texto"]` que salen como globos de texto. Clic, Espacio o E las saltan; Esc cierra la conversación.
- `choices`: opciones del jugador con `text`, `next`, `effects`, `if` y `once`. Si no hay opciones, sigue `next`.
- `redirect`: lista de `{"if": condicion, "goto": nodo}` que se evalúa al entrar. Sirve para que un personaje salude distinto la primera vez, o cambie según la relación.
- `effects`: se aplican al entrar al nodo.
- `banter`: reproduce una de las bromas sueltas del personaje.

Condiciones (`if`): `flag`, `not_flag`, `item`, `money_min`, `rel_min: [id, valor]`, `rel_max: [id, valor]`. Todas deben cumplirse.

Efectos: `flag`, `rel: [id, cambio]`, `money` (positivo o negativo), `give` (objeto), `morale: [musico, cambio]`, `stat: [musico, atributo, cambio]`, `notify`.

Los personajes sin sprite (como Don Chuy, que habla desde el otro lado de la puerta) se definen en `SPEAKERS` con un `anchor`: el punto de interacción sobre el que sale su globo.

Relaciones: `GameState.relations` guarda un número por personaje (`jamie`, `morgan`, `riley`, `chuy`, `lola`). Sube o baja con las respuestas y desbloquea temas y recompensas. Se guarda con la partida.

## Misiones y diario
Las misiones se definen en `scripts/adventure/quest_defs.gd` y las evalúa `quest_manager.gd` cada medio segundo. El diario (tecla J) las lista y el objetivo actual se muestra bajo el cuadro de estado.

Cada misión tiene:
- `title`, `summary` y `main` (principal o secundaria).
- `start`: condición para que aparezca. Con `{}` empieza desde el inicio; también puede depender de otra misión (`{"flag": "quest_<id>_done"}`).
- `steps`: objetivos con `text` y una condición `done`. Pueden cumplirse en cualquier orden.
- `reward`: efectos que se aplican una sola vez, y `reward_text` para el aviso.

Las condiciones son las mismas de las conversaciones (`flag`, `not_flag`, `any_flag`, `item`, `money_min`, `rel_min`, `rel_max`) más `gigs_min`, `recorded_min` y `followers_min`. Los efectos también: `money`, `followers`, `morale_all`, `morale`, `stat`, `give`, `flag`, `rel`.

El progreso se guarda en `GameState.flags` (`quest_<id>_started`, `qs_<id>_<paso>`, `quest_<id>_done`), así que cada objetivo cumplido se queda cumplido aunque cambie la condición, y cada recompensa se paga una sola vez. Una partida vieja que ya cumpla condiciones cobra las recompensas la primera vez que se evalúa.

Misiones incluidas: El primer local y Hacerse un nombre (principales), El amplificador mudo, Paz vecinal, Conoce el barrio y Banda unida (secundarias).

## Estado persistente
Todo lo que deba recordarse va en `GameState.flags`, que se guarda y se carga con la partida. Las partidas anteriores sin ese campo cargan con el diccionario vacío.

## Qué sigue
Nuevos escenarios con navegación entre ellos (el vecindario, la tienda, el bar), más puzles y misiones musicales. El orden está descrito en las issues del repositorio.

## Ubicaciones y exploración
El garage y el barrio viven en el mismo mundo, separados por un desplazamiento (el barrio empieza en x=1000). `scripts/world/location_manager.gd` guarda la lista `LOCATIONS` con, para cada lugar: nombre, centro de cámara, rectángulo donde se puede caminar, puntos de aparición (`spawns`) y, si la escena es más ancha que la pantalla, `scroll` (rango horizontal de la cámara).

- Una acción de un objeto con `"travel": "id_lugar"` (y opcionalmente `"spawn"`) cambia de lugar con un fundido a negro. No hace falta código nuevo.
- Una acción con `"shop": true` abre la tienda, y una con `"say": "texto"` hace que el personaje comente algo (con `"flag"` opcional para marcar el paso).
- `hit_offset` en la definición de un objeto mueve el centro del área de clic respecto al punto donde camina el personaje. Sirve para puertas: el personaje llega hasta la banqueta y el clic cubre la puerta dibujada.
- `node` en la definición enlaza a un personaje del mundo para que brille al pasar el cursor.
- Un hablante con `anchors: {"lugar": "interactuable"}` sale del punto que corresponde al lugar actual (Don Chuy habla desde la puerta dentro del garage y desde su cuerpo en la calle).
- La ubicación actual se guarda con la partida (`GameState.current_location`). Al cargar, el juego regresa al jugador al punto de aparición por defecto de ese lugar. Una ubicación desconocida cae al garage.

Para agregar un lugar: dibuja su fondo en `art_source/pipeline/barrio.py` (o un módulo nuevo), agrégalo a `LOCATIONS`, crea sus interactuables en el gestor y agrega las definiciones en `interaction_defs.gd`.

Lugares incluidos:
- El barrio: la puerta del garage, la casa de Don Chuy (él mismo y la jaula de Pepe), la tienda de música (abre el panel de tienda), El Cuervo Negro (Doña Lola, árbol `lola`), un cartel de la calle y el puesto de tacos (comida para la banda, una vez al día).
- Misión secundaria incluida: Conoce el barrio.
