# From the Garage to the World

Juego de gestión de banda y creación musical en Godot 4.6. Empiezas en un garage con tres músicos, ensayas, grabas canciones, tocas en lugares cada vez más grandes y compras equipo para crecer, desde un lote baldío hasta un estadio.

Proyecto abierto: cualquiera puede proponer mejoras. Las aprueba el mantenedor.

![Garage](docs/img/garage.png)

![Concierto en el Foro Subterráneo](docs/img/concierto-foro.png)

![Concierto en el estadio](docs/img/concierto-estadio.png)

| Cartelera | Tienda |
|---|---|
| ![Cartelera](docs/img/cartelera.png) | ![Tienda](docs/img/tienda.png) |

## Qué incluye

- Garage en vista 3/4 con pixel art, banda con IA de movimiento propio y equipo visible.
- Tocar guitarra, batería, sintetizador y micrófono, sentarse en el sillón y grabar a la banda en la computadora.
- Editor de canciones con piano roll, pistas MIDI e importación de WAV.
- Sonido generado por código (guitarra y bajo tipo Karplus-Strong, batería, sinte y voz).
- Cartelera con 9 lugares, cada uno con su escenario, la banda tocando tu grabación y público que reacciona.
- Tienda de equipo (se ve en el garage y en el escenario), seguidores, dinero, energía y ánimo.
- 20 eventos aleatorios de la vida de la banda.

## Cómo correrlo

1. Instala Godot 4.6 (versión estándar, no .NET).
2. Abre `project.godot`.
3. Ejecuta la escena principal.

Controles: WASD o flechas para moverte, E para interactuar. Con el ratón: clic en el piso para caminar, clic en un objeto o en un compañero para abrir su menú de acciones (Examinar, Usar, Hablar...), clic derecho o Esc para cerrarlo. Las puertas llevan de un lugar a otro: sal del garage y recorre el barrio (tienda de música, El Cuervo Negro, el puesto de tacos y Don Chuy). J abre el diario de misiones. I abre el inventario: clic en un objeto suyo para examinarlo o usarlo con otra cosa del cuarto o con otro objeto del inventario. Dentro de un instrumento: teclas A S D F G H J K, Espacio para riff automático, R para grabar una toma, E o Esc para salir.

## Estructura

| Carpeta | Contenido |
|---|---|
| `scripts/autoload` | Estado del juego, tiempo y guardado |
| `scripts/world` | Garage, actividades, conciertos, progresión |
| `scripts/music` | Editor de canciones y banco de instrumentos |
| `scripts/data` | Lugares, equipo y eventos |
| `art` | Arte final del juego |
| `art_source` | Hojas originales y scripts en Python que generan el arte |
| `docs` | Documentación técnica |

Más detalle en `docs/ARQUITECTURA.md` y `docs/ARTE.md`.

## Cómo colaborar

Todas las ideas son bienvenidas: lugares, instrumentos, estilos de música, personajes, eventos, minijuegos, arte o música. No hace falta saber programar. Cuéntanos qué imaginas en un issue o en Discussions, o mándalo directo como pull request. Lee `CONTRIBUTING.md`. En `docs/TAREAS_INICIALES.md` hay ideas para empezar.

## Licencias

- Código: MIT (`LICENSE`).
- Arte y audio: CC BY 4.0 (`LICENSE-ART.md`).

---

# English summary

Band-management and music-creation game built with Godot 4.6. Rehearse in a garage, record songs, play venues from an empty lot to a stadium, and buy gear that shows up on stage. Open the project in Godot 4.6 and run the main scene. Contributions are welcome through pull requests, which the maintainer reviews. See `CONTRIBUTING.md`.
