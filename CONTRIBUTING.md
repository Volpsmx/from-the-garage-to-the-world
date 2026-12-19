# Cómo colaborar

Gracias por querer ayudar. Cualquiera puede proponer cambios; el mantenedor revisa y aprueba cada uno antes de que entre al proyecto.

## Flujo

1. Haz un fork del repositorio y crea una rama con un nombre claro (`arreglo-bateria`, `nuevo-lugar-festival`).
2. Haz cambios pequeños y enfocados. Un cambio por pull request.
3. Abre el proyecto en Godot 4.3, ejecútalo y confirma que no aparecen errores en el depurador.
4. Abre un pull request y llena la plantilla. Explica qué cambia y cómo lo probaste. Si cambia lo visual, adjunta una captura.
5. El mantenedor puede pedir ajustes. Cuando lo apruebe, se integra.

Nada se integra directamente a la rama principal sin revisión.

## Reglas del proyecto

- No romper lo que ya funciona. Un cambio nuevo no debe quitar ni degradar funciones existentes.
- Godot 4.3, GDScript, indentación con tabuladores y tipos explícitos cuando sea posible.
- Código sin comentarios innecesarios: nombres claros y funciones cortas.
- Los textos del juego están en español.
- No subas la carpeta `.godot/`. Los archivos `.import` sí se suben.
- Pixel art: respeta la paleta y la escala del juego (personajes de unos 36 px de alto, escena de 640x360). Usa los scripts de `art_source/pipeline` cuando el arte se genere por código.
- Sin dependencias nuevas sin discutirlo antes en un issue.

## Qué puedes aportar

Mira `docs/TAREAS_INICIALES.md` y los issues abiertos. También son bienvenidos errores reportados, balance del juego, nuevos eventos, escenarios, instrumentos, música y traducciones.

## Derechos de tus aportaciones

Al enviar un pull request confirmas que el trabajo es tuyo o que tienes permiso para compartirlo, y aceptas que se publique bajo las licencias del proyecto (MIT para código, CC BY 4.0 para arte y audio). Firma tus commits con `git commit -s` (Signed-off-by).

No incluyas material con derechos de terceros: música, imágenes, tipografías o código copiado sin licencia compatible.
