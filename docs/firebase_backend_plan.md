# Firebase para TuYu

La app guarda actualmente una sola partida en el dispositivo mediante `StorageService`. `PlayerRepository` ya define el punto de intercambio para conectar una implementación remota sin acoplar Firestore a las vistas.

## Datos sugeridos

- `students/{uid}`: nombre visible, mascota, curso y progreso. No guardar datos que no sean necesarios.
- `teacherCodes/{hash}`: correo del docente, estado activo y, si aplica, centro o clase. Esta colección solo debe consultarse desde backend con Admin SDK.
- `teacherRequests/{requestId}`: estado y fecha de una solicitud de ayuda, sin copiar la conversación completa salvo que sea imprescindible.

## Código del profesor

El código de clase debería ser un identificador aleatorio asociado a un correo en la base de datos, no un correo cifrado que la app pueda descifrar. La app enviaría el código a una función callable; el backend normalizaría y comprobaría el código, consultaría Firestore, enviaría el mensaje con un proveedor de correo y devolvería únicamente el resultado. Las claves del proveedor de correo se guardan como secretos del backend, nunca en Flutter.

El envío se iniciará desde SOS cuando el alumno escriba el mensaje. El destinatario será el correo asociado en el backend al código de clase, pero el texto no tiene que decir explícitamente que va dirigido al profesor. Antes de activarlo hay que acordar el contenido y los datos que puede incluir. La app no debe mostrar ni descifrar la dirección de correo.

## Configuración necesaria

1. Crear o seleccionar el proyecto Firebase del centro/equipo.
2. Instalar Firebase CLI y FlutterFire CLI, iniciar sesión y ejecutar `flutterfire configure` desde la raíz del proyecto.
3. Añadir `firebase_core`, `firebase_auth`, `cloud_firestore` y `cloud_functions`; inicializar Firebase con `DefaultFirebaseOptions`.
4. Definir autenticación y reglas antes de escribir datos. Como mínimo, las reglas de perfiles deben limitar acceso al UID autenticado y denegar el acceso del cliente a `teacherCodes`.
5. Desplegar una Cloud Function callable para validar el código y enviar el correo. Configurar el proveedor de correo y sus secretos en el servidor.
6. Sustituir `StorageService` por una implementación Firestore de `PlayerRepository` cuando estén disponibles el proyecto, el esquema acordado y las reglas.

No se han añadido dependencias ni inicialización Firebase porque el repositorio no incluye proyecto Firebase, `firebase_options.dart`, credenciales ni un esquema de códigos/correos. Mantener el almacenamiento local permite que la app siga compilando mientras se configura el backend.

## Referencias oficiales

- [Configuración de Firebase para Flutter](https://firebase.google.com/docs/flutter/setup)
- [Reglas de seguridad de Firestore](https://firebase.google.com/docs/firestore/security/get-started)
- [Cloud Functions for Firebase](https://firebase.google.com/docs/functions)
