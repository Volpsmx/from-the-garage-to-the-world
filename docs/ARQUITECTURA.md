# Arquitectura

Godot 4.6, renderizador GL Compatibility, ventana de 1280x720 con estiramiento `canvas_items`. El mundo mide 640x360 unidades de arte con una cámara a zoom 2. El barrio mide 880x360 y se dibuja desplazado 1000 unidades a la derecha del garage. Toda la escena del garage se arma por código en `scripts/world/world.gd`.

## Autoloads
- `GameState`: dinero, seguidores, músicos, canciones, equipo comprado y conciertos tocados.
- `TimeManager`: hora y día del juego.
- `SaveManager`: guarda y carga la partida en JSON. Las partidas viejas siguen cargando.

## Mundo (`scripts/world`)
- `world.gd`: construye cuarto, props, jugador, banda y HUD.
- `world_layout.gd`: posiciones, colisiones y puntos de interacción (generado por `art_source/pipeline/layout.py`).
- `activity_controller.gd`: tocar instrumentos, cantar, sillón, grabar a la banda y guardar la canción con sus eventos.
- `activity_fx.gd`: animación de batería y sinte con las hojas de `art/playing`, micrófono y notas flotantes.
- `progression.gd`: cartelera, tienda, eventos y resultado de cada concierto.
- `gig_stage.gd` y `gig_backdrops.gd`: escena del concierto (nueve escenarios, banda, público, luces).
- `gear_visuals.gd`: muestra en el garage el equipo comprado.
- `location_manager.gd`: lugares del mundo (garage y barrio), fundido entre ellos, cámara que sigue al jugador en el barrio y ubicación guardada con la partida.

## Aventura (`scripts/adventure`)
- `interaction_defs.gd`: datos de cada objeto y personaje: nombre, texto de examinar, acciones, condiciones y diálogos. Es el único lugar que hay que tocar para agregar un objeto interactivo.
- `interaction_controller.gd`: ratón (resaltado, menú contextual, caminar con clic), globos de texto y ejecución de acciones. Las acciones son métodos `_act_<id>`.
- `item_defs.gd`: objetos del inventario, combinaciones y usos sobre el escenario. `inventory_ui.gd`: panel de inventario (tecla I).
- `dialogue_defs.gd`: árboles de conversación, condiciones y efectos. `dialogue_controller.gd`: ejecuta la conversación y el panel de respuestas.
- `quest_defs.gd`: misiones, objetivos y recompensas. `quest_manager.gd`: evalúa el progreso y avisa. `journal_ui.gd`: diario (tecla J).
- `GameState.flags`: diccionario persistente (se guarda en el JSON de la partida) para estados, contadores y límites diarios.

## Música (`scripts/music`)
- `instrument_bank.gd`: instrumentos sintetizados por código (22050 Hz). La mezcla de la banda se escribe como WAV 16 bits mono en `user://recordings` y la canción como JSON en `user://songs`.
- `music_editor.gd`: editor con piano roll.

## Datos (`scripts/data`)
- `game_content.gd`: lugares, equipo y eventos base.
- `extra_events.gd`: más eventos.

## Fórmulas del concierto
- Rendimiento = 0.5 x calidad + 0.3 x habilidad de la banda + 0.8 x bono de equipo + (ánimo - 50) x 0.2 + azar entre -8 y 8, menos 12 si la energía es menor a 35, limitado de 5 a 100.
- Asistentes = mínimo entre aforo y (8 + seguidores x 0.9) x (0.6 + rendimiento / 100).
- Ganancia neta = pago base + asistentes x bono por entrada - gastos.
- Seguidores ganados = máximo entre 2 y asistentes x (0.35 + rendimiento / 200).

## Pruebas
Se prueba abriendo el proyecto con scripts de `SceneTree` en modo headless (`godot --headless -s res://prueba.gd`). Hay cuatro pruebas en `tests/` (`test_interaccion.gd`, `test_inventario.gd`, `test_dialogos.gd` y `test_misiones.gd`); se ejecutan con `godot --rendering-driver opengl3 --audio-driver Dummy -s res://tests/<nombre>.gd` y terminan con `FALLAS: 0`. Faltan pruebas para música, conciertos y guardado completo: buena tarea para empezar.
