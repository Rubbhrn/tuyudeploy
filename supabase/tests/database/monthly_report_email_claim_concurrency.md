# Validación concurrente de la reclamación de correo

El test pgTAP verifica la autorización, la reclamación secuencial, las
restricciones y los permisos. Para verificar el bloqueo real entre sesiones,
ejecuta este procedimiento solo en una base PostgreSQL de pruebas con un
informe generado desechable. No lo ejecutes en producción.

## Dos reclamaciones simultáneas

Sustituye los UUID por un usuario docente y un informe de prueba que pertenezcan
entre sí. En la sesión SQL A:

```sql
begin;
set local role service_role;
select * from public.claim_monthly_report_email(
  '<auth-user-id>', '<report-id>', '<attempt-token-a>'
);
select pg_sleep(10);
commit;
```

Durante esos diez segundos, ejecuta en la sesión SQL B:

```sql
begin;
set local role service_role;
select * from public.claim_monthly_report_email(
  '<auth-user-id>', '<report-id>', '<attempt-token-b>'
);
commit;
```

La sesión B debe esperar al bloqueo de fila de A. Tras el commit de A, su
condición `email_status in ('not_requested', 'failed')` ya no se cumple y debe
recibir `not_claimable`. Comprueba que el informe queda con un único token,
`<attempt-token-a>`, y `email_status = 'sending'`.

## Revocación que se confirma antes de reclamar

En una sesión, cambia el profesor de prueba a `pending` (y establece
`verified_at = null`, respetando la restricción del modelo) y confirma la
transacción. Después intenta reclamar desde otra sesión con el auth user e
informe correspondientes. El resultado debe ser `teacher_unavailable` y el
informe debe conservar su estado anterior.

Si la reclamación bloquea primero la fila del profesor, el cambio de estado
concurrente espera a que finalice la reclamación. En ese orden, la reclamación
se autorizó en su punto de serialización y el cambio de estado se aplica luego;
una solicitud posterior ya será rechazada.
