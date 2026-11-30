# Bancos locales de preguntas

Los juegos de TuYu consultan sus catálogos de preguntas en local. No necesitan
Supabase ni conexión a Internet para cargar el contenido educativo.

## Banco general

`assets/data/game_question_bank.json` contiene las 264 preguntas del catálogo
general que se incluye como asset de Flutter y se persiste en la tabla Drift
`game_questions`.
Lo utilizan Espejo, Detective, Reto emocional, Ruleta, Tren y las preguntas
extra de Tres en raya. El asset actual no contiene refranes. Las instalaciones
anteriores pueden conservar en SQLite sus diez entradas históricas; no se
eliminan durante la migración y el juego de Refranes ya no las consulta.

## Refranes

`assets/data/proverbs.json` contiene el catálogo actual e independiente de 30
refranes: 15 para `lower` y 15 para `upper`. Se carga en la tabla Drift
`proverbs` y se consulta mediante `ProverbRepository`. Cada partida selecciona
diez refranes distintos de la etapa del alumno. Estos 30 registros no se
insertan en `game_questions`; la migración de Drift conserva cualquier fila
anterior que ya estuviera allí.

El JSON declara una versión de catálogo. Cuando la versión cambia, TuYu valida
el catálogo y reemplaza sus filas dentro de una transacción, retirando los
refranes antiguos. La versión y los refranes se guardan juntos en SQLite.

## Historial de Supabase

Los bancos de preguntas y refranes son exclusivamente locales. Se distribuyen
con Flutter mediante los assets JSON `assets/data/game_question_bank.json` y
`assets/data/proverbs.json`; la aplicación los carga y gestiona en SQLite/Drift.
Los juegos no dependen de una tabla remota `game_question_bank`.

La antigua migración SQL se conserva en
`supabase/archive/migrations/20261120000100_create_game_question_bank.sql`
exclusivamente como referencia histórica. La prueba SQL de esa tabla y el script
que exportaba preguntas desde la migración también se conservan archivados en
`supabase/archive/tests/database/` y `supabase/archive/scripts/`.

## Protección de migraciones pendientes

Ejecuta `./scripts/check_supabase_migration_guard.ps1` desde PowerShell para
comprobar que las migraciones retiradas no se han vuelto a colocar en
`supabase/migrations`. El script termina con código distinto de cero si detecta
una de ellas. La migración `20261120000200_seed_authorized_teachers.sql` se
retiró de `supabase/migrations` y no debe ejecutarse automáticamente. El script
comprueba que las migraciones protegidas no estén en el directorio activo; no
las ejecuta.
