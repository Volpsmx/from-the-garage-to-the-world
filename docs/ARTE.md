# Arte

Todo el arte final está en `art/`. Los scripts de Python de `art_source/pipeline` lo generan o lo recortan a partir de las hojas de `art_source`.

Requisitos: `pip install -r art_source/pipeline/requirements.txt` (Pillow, NumPy, SciPy).

| Script | Qué hace |
|---|---|
| `build_art.py` | Regenera todo el arte y `world_layout.gd` |
| `bg.py`, `props.py` | Cuarto y objetos del garage |
| `chars2.py` | Hojas de caminata de los cuatro músicos y de Don Chuy |
| `instruments.py` | Animaciones de batería y sintetizador desde `art_source/instrument_sheet.png` |
| `performers.py` | Se ejecuta después de `instruments.py`. Deja en `art/playing/` solo al baterista, para que el instrumento mantenga siempre el tamaño de `art/props/drums.png`, y construye las hojas del tecladista desde las hojas de caminata (cuerpo de pie detrás del sinte y antebrazos hasta las teclas) |
| `barrio.py` | Fondo del barrio (880x360), sus luces de neón y el vecindario de noche |
| `crowd.py` | Público del concierto (12 personajes, 2 cuadros) |
| `gear.py` | Equipo de la tienda visible en el juego |
| `layout.py` | Genera `scripts/world/world_layout.gd` |

## Convenciones
- Hojas de personaje: 5 columnas x 4 filas de 32x42 px (abajo, izquierda, derecha, arriba; la columna 5 es reposo).
- Filtro de textura `nearest`, sin suavizado.
- Escena de concierto: 427x240 unidades escaladas x3.
