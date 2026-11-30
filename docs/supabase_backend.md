# Backend Supabase de TuYu

Esta fase prepara el esquema remoto, el control de acceso y la función de vinculación. Flutter, Dart, Drift, SQLite, repositorios y pantallas no se modifican. La aplicación sigue usando solo sus datos locales; todavía no existe sincronización.

## Contrato de informes

El informe mensual está pensado para resumir, por profesor y periodo:

- Nombre del alumno.
- Emociones registradas y su frecuencia.
- Fecha y explicación opcional escrita por el niño al registrar la emoción.
- Juegos realizados, fecha y puntuación cuando el juego la tenga.
- Comparación con meses anteriores cuando exista historial suficiente.

Se excluyen las respuestas de `emotion_answers`, respuestas de pruebas de desbloqueo, stickers, saldos y movimientos de recompensas, y experiencia. No se crea una tabla remota para esos datos. `game_events` tampoco contiene columnas de recompensas.

## Datos locales revisados

`lib/core/database/tables.dart` define 15 tablas Drift. El esquema remoto solo contempla los campos necesarios para el contrato anterior:

- `students.name` y `students.schoolStage` (`lower`/`upper`).
- `emotion_records`: emoción de catálogo, `recordDate` y `notes`. La interfaz limita `notes` a 180 caracteres, pero la columna Drift no impone ese límite. El backend solo rechaza una explicación vacía no nula; no impone un tope en puntos de código que podría no coincidir con el conteo Unicode de la interfaz. `stickers` no se sincroniza.
- `emotion_answers`: pares de pregunta/respuesta excluidos expresamente.
- `game_results`: juego de catálogo, `completedAt` y `score` opcional. Drift no declara límites de puntuación; por eso el esquema conserva un entero opcional sin inventar rangos. No se copia el catálogo de juegos.
- Los identificadores locales son enteros y no son adecuados como IDs remotos globales. La futura outbox debe asignar y persistir un UUID por evento antes de enviarlo, y reutilizarlo en todos los reintentos.

Los valores de fecha y puntuación proceden del dispositivo. El backend valida tipos, referencias, pertenencia al perfil, campos obligatorios y unicidad del UUID, pero no puede demostrar que el reloj o el resultado del juego sean auténticos. Una identidad anónima correcta limita el evento al perfil propio; no convierte el contenido del evento en evidencia fiable. Tampoco hay una cuota de inserción de eventos por alumno: antes de producción hay que evaluar límites de volumen y abuso para que un perfil no pueda inflar indefinidamente los datos que leerá el profesor.

## Modelo remoto

La migración `supabase/migrations/20261117000100_create_reports_backend.sql` crea:

- `teachers`: registro administrativo, email normalizado, estado, identidad Auth y fecha de verificación.
- `students`: perfil ligado a un UID anónimo y a un profesor autorizado.
- `emotion_events`: UUID idempotente, alumno, nombre de emoción, fecha, explicación opcional y fecha de recepción.
- `game_events`: UUID idempotente, alumno, juego, fecha, puntuación opcional y fecha de recepción.
- `monthly_reports`: una fila por profesor y año/mes, con restricción UNIQUE; su generación y envío aún no están implementados.
- `private.teacher_link_attempts`: contador de intentos de vinculación, fuera de los esquemas expuestos por la API.

Los nombres de emoción y juego son instantáneas del catálogo local y deben ser no vacíos. `student_id` debe referenciar un perfil existente. La RLS comprueba que el UID anónimo sea dueño de ese perfil. Los UUID de eventos son claves primarias; futuros reintentos deben usar el mismo UUID y `ON CONFLICT DO NOTHING`/`ignoreDuplicates` para que repetir el envío no cree ni altere otro evento. Los clientes no tienen permiso de actualizar ni borrar eventos históricos.

Las columnas `created_at` de eventos las asigna PostgreSQL y no están incluidas en los permisos de inserción del cliente. `recorded_at` y `completed_at` sí proceden del cliente y pueden ser incorrectas o manipuladas. No hay un rango temporal artificial que rechace datos por un reloj local desajustado.

La comparación mensual se calculará con eventos históricos de los alumnos que correspondan al profesor. Antes de generar informes se debe decidir la zona horaria del periodo y si la pertenencia al mes sigue la relación actual alumno-profesor o una relación histórica. No hay aún tabla de historial de asignaciones.

`monthly_reports.recipient_email` puede ser una instantánea obsoleta después de un cambio de correo. Cualquier futuro generador/envío debe comprobar en el momento del envío que el profesor sigue activo y verificado, y resolver el destinatario desde su correo actual verificado; nunca debe enviar a ciegas a la dirección guardada en un informe antiguo.

## Alta, correo y revocación de profesores

No hay alta pública ni endpoint cliente para crear o editar profesores. Un administrador autorizado crea el registro `pending` y envía una invitación desde Supabase Auth. El trigger asocia la identidad cuando su email coincide; solo `email_confirmed_at` de Auth puede activar la cuenta y llenar `verified_at`.

Un cambio administrativo de `teachers.email` limpia `auth_user_id` y `verified_at`, y devuelve la cuenta a `pending` (si no estaba suspendida). Primero se actualiza el registro autorizado; después el administrador inicia la invitación o el flujo de cambio/verificación del correo con Supabase Auth. Cuando Auth confirma la identidad y el correo coincide, el trigger puede asociarlos. Si Auth actualiza el correo de una identidad docente, el trigger solo la activa si coincide con el registro autorizado y Auth confirma el nuevo correo. No se debe marcar `verified_at` manualmente para simular una confirmación. Si el profesor estaba suspendido, cambiar/verificar su correo no revoca esa suspensión; una eventual reincorporación requiere una decisión administrativa explícita.

La revocación se realiza suspendiendo el registro. RLS y la función de vinculación requieren estado activo y verificado, por lo que el profesor suspendido no puede consultar alumnos ni vincular nuevos. Si se elimina una identidad de Auth de profesor, un trigger la suspende y limpia su asociación antes de la acción de la clave foránea. Los perfiles de sus alumnos se conservan vinculados al registro suspendido; un administrador debe reasignarlos de forma controlada o borrar sus identidades anónimas. Una identidad nueva verificada no reactiva automáticamente un registro suspendido. El cliente no puede suspender profesores, cambiar correo ni reasignar alumnos.

La tabla `teachers` se administra desde un entorno administrativo protegido. No se versionan claves administrativas ni se concede escritura en esta tabla a `anon` o `authenticated`.

## Código docente y Edge Function

`supabase/functions/redeem-teacher-code` requiere JWT y verifica el token con Supabase Auth; acepta solo usuarios anónimos. Decodifica los pares hexadecimales según la lógica heredada de TuYu, normaliza el usuario Gmail y consulta el estado docente en SQL. Flutter envía código, nombre de alumno y etapa; cualquier campo adicional se rechaza. No puede elegir un `teacher_id`.

Los errores de código inválido, profesor inexistente, pendiente, suspendido o ya vinculado a otro profesor tienen respuesta genérica. El código no se almacena. Es reversible y permite probar usuarios Gmail; no es secreto, autenticación ni prueba de identidad. La verificación de correo de Supabase Auth y el estado de profesor son controles independientes y obligatorios.

La función limita el cuerpo a 4096 bytes, valida JSON/Content-Type y devuelve errores genéricos ante fallos inesperados sin registrar el cuerpo ni datos del menor. Mantiene el límite SQL de diez intentos por UID cada quince minutos. Crear identidades anónimas nuevas evita ese límite por UID; la cuota no es protección suficiente por sí sola.

## Protección contra abuso de identidades anónimas

`supabase/config.toml` habilita Auth anónimo y configura 30 altas anónimas por hora/IP en el entorno local, conforme al valor predeterminado documentado de Supabase Auth. Ese límite pertenece al endpoint de Auth; no limita directamente llamadas a la Edge Function. La configuración efectiva de un proyecto remoto se debe comprobar en su Dashboard.

Antes de habilitar altas anónimas en producción, se debe configurar CAPTCHA (por ejemplo Turnstile o hCaptcha) en Supabase Auth y proporcionar el token desde el cliente al crear la identidad. Esto requerirá integración Flutter posterior. Supabase Auth aplica límites por IP en la creación de usuarios anónimos; confirmar y ajustar el valor real del proyecto. No hay un limitador por IP implementado en `redeem-teacher-code`; si se necesita uno específico para la función, debe añadirse en infraestructura confiable, sin aceptar una IP arbitraria enviada por el cliente.

Referencias oficiales: [Anonymous Sign-Ins](https://supabase.com/docs/guides/auth/auth-anonymous), [CAPTCHA Protection](https://supabase.com/docs/guides/auth/auth-captcha) y [Auth Rate Limits](https://supabase.com/docs/guides/auth/rate-limits).

## Identidad y permisos

La identidad de alumno usa Supabase Anonymous Auth. Si se borran datos locales, se cierra la sesión anónima o se cambia de dispositivo, ese UID puede perderse; no se usan identificadores de dispositivo como autenticación.

RLS está activado en todas las tablas públicas creadas por la migración. Los permisos cliente son explícitos:

- `teachers`: un profesor activo/verificado lee solo su registro; no crea ni edita profesores.
- `students`: un alumno anónimo lee su perfil; un profesor activo/verificado lee alumnos vinculados. El cliente no inserta, actualiza ni reasigna perfiles.
- `emotion_events` y `game_events`: el alumno solo inserta y lee eventos de su propio perfil; el profesor activo/verificado lee los eventos de sus alumnos. El cliente no modifica ni elimina eventos ya insertados.
- `monthly_reports`: solo el profesor activo/verificado dueño de la fila puede leerla. El cliente no crea ni modifica informes.
- `private.teacher_link_attempts`: sin permisos de tabla para roles cliente. Las funciones privilegiadas viven en `private`; sus RPC públicas son wrappers `SECURITY INVOKER` concedidos únicamente a `service_role`.

El secreto `service_role` solo debe configurarse como secreto de Edge Function; nunca incluirlo en Flutter ni en el repositorio. `.env.example` contiene placeholders.

## Privacidad y decisiones antes de producción

No se deben usar datos reales de menores hasta resolver y documentar:

- Base jurídica y consentimiento/autorización aplicable.
- Información comprensible para familias y centros: finalidad, datos, destinatarios y derechos.
- Minimización: nombre y datos emocionales son sensibles; no recopilar campos adicionales sin necesidad.
- Retención, plazos, borrado y tratamiento de copias de seguridad.
- Procedimiento administrativo para borrar un alumno: borrar su identidad anónima elimina su perfil y eventos asociados por cascada; debe definirse quién autoriza y ejecuta esa acción.
- Reasignación y revocación de profesores, incluyendo trazabilidad administrativa.
- Gestión de incidentes y protección de secretos.
- Copias de seguridad, acceso a ellas y plazos reales de eliminación.

El código no implementa consentimiento, panel de administración, retención automática, borrado solicitado por familias ni procedimiento de incidentes. No se afirma cumplimiento normativo.

## Configuración y pruebas

No hay proyecto remoto ni credenciales configuradas. No se ha aplicado la migración a una base externa. Para validar en local, con Supabase CLI, Docker y Deno instalados:

```powershell
supabase start
supabase test db
deno test supabase/functions/_shared
```

`supabase test db` usa pgTAP contra la base local del stack; no usar `--linked` ni una URL remota para esta revisión. Ejecutar `deno test supabase/functions/_shared` para probar el decodificador y la validación del cuerpo de la función. Las pruebas Edge con Auth real/desplegado y CAPTCHA requieren configuración adicional y aún no están preparadas. Las pruebas que estén en el repositorio no deben considerarse pasadas hasta ejecutarlas y registrar su resultado.

En esta revisión las pruebas no se pudieron ejecutar: no están instalados Supabase CLI, Docker, Deno ni `psql`. Instalar Supabase CLI y Docker para levantar el stack local; instalar Deno para las pruebas unitarias; después ejecutar los comandos anteriores. No apuntar `supabase test db` a un proyecto remoto.

Quedan fuera de esta fase: sincronización/outbox Flutter, PDFs, Storage, Brevo, cron y generación de informes.
