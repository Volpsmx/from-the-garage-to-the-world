# Arquitectura

Godot 4.3, renderizador GL Compatibility, ventana de 1280x720 con estiramiento `canvas_items`. El mundo mide 640x360 unidades de arte con una cámara a zoom 2. Toda la escena del garage se arma por código en `scripts/world/world.gd`.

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
Se prueba abriendo el proyecto con scripts de `SceneTree` en modo headless (`godot --headless -s res://prueba.gd`). Aún no hay pruebas automáticas en el repositorio; es una buena tarea para empezar.
