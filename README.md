# TuYu

TuYu es una aplicación multiplataforma hecha con Flutter para actividades de educación emocional. El proyecto incluye registro de alumnos, mascotas personalizables, registros de emociones, juegos y progreso guardado localmente.

## Tecnologías

- Flutter y Dart.
- SQLite mediante Drift para la persistencia local.
- Aplicación dirigida a Android, iOS y Web.

## Estructura

- `lib/`: código de la aplicación, organizado en funciones, vistas, controladores, modelos y servicios.
- `test/`: pruebas automatizadas del proyecto.
- `assets/`: imágenes, audio y fuentes utilizadas por la aplicación.
- `web/`: recursos de la versión web, incluidos los archivos de SQLite WASM y el worker de Drift.

La aplicación conserva los datos del alumno en el dispositivo mediante SQLite/Drift. Este repositorio también contiene la configuración de las plataformas Flutter y los recursos de la interfaz.
