# Publicar el proyecto en GitHub

1. Crea un repositorio vacío en GitHub (público), sin README ni licencia (ya vienen en el proyecto).
2. En la carpeta del proyecto:
   ```
   git init -b main
   git add .
   git commit -s -m "Primera versión"
   git remote add origin https://github.com/TU_USUARIO/from-the-garage-to-the-world.git
   git push -u origin main
   ```
3. Edita `.github/CODEOWNERS` y cambia `TU_USUARIO_DE_GITHUB` por tu usuario.
4. Protege la rama principal: Settings > Branches > Add branch protection rule, rama `main`.
   - Require a pull request before merging
   - Require approvals (1)
   - Require review from Code Owners
   - Do not allow bypassing the above settings (opcional)
5. En Settings > General, desactiva "Allow merge commits" si prefieres historial limpio (squash).
6. Activa Issues y Discussions. Crea issues a partir de `docs/TAREAS_INICIALES.md`.
7. En Settings > Collaborators, da permiso de escritura solo a quien quieras. Los demás colaboran con forks.
8. Agrega capturas al README y publica una versión (Releases) con el proyecto en zip o el APK.
