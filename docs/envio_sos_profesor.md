# Envío SOS al profesor

La función `send-sos-message` está preparada localmente, pero no está desplegada.
Flutter envía únicamente el texto del mensaje. La función valida la sesión del
alumno, obtiene el alumno y su profesor activo desde Supabase y envía el correo
con la configuración de Brevo del servidor. No acepta un destinatario indicado
por el cliente.

Cada envío incluye un `requestId` UUID generado por Flutter. La migración
`20261119000100_add_sos_message_idempotency.sql` añade un registro privado con
una restricción única global sobre ese identificador, el usuario autenticado,
un hash SHA-256 del texto y el estado del envío. Las funciones SQL de reclamo y
cierre son atómicas y solo se pueden invocar con `service_role`.

El primer reclamo crea el estado `processing`; solo esa llamada puede contactar
con Brevo. Los reintentos con el mismo identificador y el mismo texto consultan
el estado guardado: `sent` devuelve el resultado anterior, `rejected` mantiene
el rechazo, y `processing`/`ambiguous` devuelven un resultado sin confirmar sin
volver a contactar con Brevo. Reutilizar el UUID con otro alumno o con otro
texto se rechaza. Flutter conserva el identificador ante resultados ambiguos y
permite comprobarlos de forma segura. Ante un rechazo confirmado, una nueva
acción explícita obtiene un identificador nuevo.

No se reintenta automáticamente una llamada al proveedor. Una respuesta de
Brevo 2xx se registra como `sent` (Brevo aceptó la solicitud; esto no confirma
la entrega final al buzón); una respuesta 4xx definitiva se registra como
`rejected`; timeouts, errores de red, redirecciones y respuestas 5xx se
registran como `ambiguous`. Un proceso que se detenga en `processing` tampoco
se reenvía automáticamente. Esta política prioriza evitar correos duplicados y
puede dejar un envío sin confirmación aunque el correo no se haya entregado.
Los registros no se eliminan automáticamente para que un reintento tardío no
vuelva a enviar un correo. La tabla tiene una clave foránea a `auth.users` con
`ON DELETE CASCADE`: al eliminar una cuenta de Auth también se eliminan sus
solicitudes SOS y esos UUID dejan de quedar reservados.

### Revisión de solicitudes bloqueadas

Para investigar `processing` o `ambiguous`, personal con acceso restringido a
la base debe consultar por `request_id` el propietario, el estado y las marcas
de tiempo. La tabla no guarda el texto del mensaje ni el ID de respuesta de
Brevo. Después se puede contrastar la hora y el destinatario actual del alumno
con el registro transaccional de Brevo. La función no envía el `request_id` a
Brevo, así que esa correlación no es exacta y un cambio posterior del profesor
vinculado también puede dificultarla.

Un reintento del mismo UUID sirve para consultar el resultado guardado: nunca
desbloquea `processing` ni `ambiguous` para volver a enviar. No se deben borrar
filas ni cambiar manualmente su estado a `processing`. Actualmente no hay una
herramienta o RPC de administración para reconciliar un estado ambiguo. Si los
registros del proveedor no permiten confirmar el resultado, hay que dejar el
caso sin resolver y no reenviar automáticamente; crear una solicitud nueva
requiere una decisión humana consciente de que el correo anterior podría haber
llegado.

El límite de 300 se cuenta en puntos de código Unicode tanto en Flutter como en
el servidor. Por ello, una secuencia emoji unida por ZWJ cuenta por cada punto
de código que la compone, y un carácter acentuado representado con una marca
combinante puede contar como dos.

## Validación local

El 26 de noviembre de 2026 se aplicaron las ocho migraciones del repositorio en
una instancia temporal de PostgreSQL 18.7, enlazada solo a `127.0.0.1`. Como no
estaba instalado Docker/Podman, `auth` y `storage` se prepararon con esquemas
locales mínimos compatibles con las migraciones; esto no equivale a ejecutar
todo Supabase local ni valida el transporte real de Auth/PostgREST. Las cuatro
pruebas pgTAP se ejecutaron directamente con `psql`: 139 aserciones pasaron.
También se probaron reclamos y finalizaciones concurrentes en conexiones
PostgreSQL independientes, y el servicio Flutter se conectó por HTTP a un
handler Deno local con RPCs PostgreSQL reales y proveedor de correo simulado.
No se contactó Supabase Cloud ni se envió correo. La validación de Auth y el
proveedor de ese recorrido fueron simuladas; las pruebas Flutter y Deno cubren
sus respectivos componentes por separado. `supabase test db` no pudo ejecutar
su runner porque el CLI requiere Docker/Podman; se comprobó el resultado TAP
directamente con `psql`, incluyendo el plan y el número de aserciones.

La instancia se creó con binarios portables extraídos en una carpeta temporal,
un directorio de datos nuevo inicializado con `initdb`, y escucha limitada a
`127.0.0.1:54322`; no se registró un servicio de Windows. Para detener una
instancia creada de la misma forma, se usa su propio directorio de datos:

```powershell
pg_ctl -D "<directorio-temporal>\dbdata" -m fast -w stop
```

Ese comando detiene únicamente el clúster indicado. En esta validación el
clúster se detuvo al terminar las pruebas.

## Despliegue futuro

Después de revisar y autorizar el cambio:

1. Aplica primero la migración local nueva al proyecto remoto, tras revisar y
   autorizarla. Confirma que los secretos `SUPABASE_SERVICE_ROLE_KEY`,
   `BREVO_API_KEY` y `BREVO_SENDER_EMAIL` están configurados. El nombre
   del remitente es opcional; la función usa `TuYu` si falta.
2. Desde la raíz del repositorio, despliega solo esta función:

   ```powershell
   supabase functions deploy send-sos-message --project-ref lneujxdrmmncacarzddy
   ```

3. Verifica su configuración JWT (`verify_jwt = true`) y prueba el flujo con un
   buzón de ensayo antes de habilitarlo para alumnos.

No se deben copiar secretos a Flutter ni pasar el destinatario desde la app.
