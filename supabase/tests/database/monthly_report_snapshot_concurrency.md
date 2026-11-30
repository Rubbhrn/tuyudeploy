# Prueba de concurrencia para la captura mensual

Esta prueba requiere PostgreSQL real y un esquema desechable con las migraciones
TuYu aplicadas. No es una prueba Deno ni se ha ejecutado en este repositorio.
No utilizar el proyecto Supabase de producción. Ejecutar las sesiones con un rol
que pueda preparar fixtures; para invocar el RPC, usar las credenciales de
`service_role` en un entorno local desechable.

Preparar un profesor activo/verificado, su usuario Auth y un alumno vinculado;
conservar sus UUID como `TEACHER_ID`, `AUTH_USER_ID` y `STUDENT_ID`. Fijar el
JWT role a `service_role` en la sesión que invoca el RPC:

```sql
select set_config('request.jwt.claim.role', 'service_role', false);
select set_config('request.jwt.claims', '{"role":"service_role"}', false);
```

## Transacción iniciada antes de la captura y confirmada después

1. En sesión A, iniciar `BEGIN`, insertar una emoción del alumno en el periodo y
   dejar abierta la transacción sin confirmar.
2. En sesión B, invocar una vez:

```sql
select public.capture_monthly_report_snapshot(
  'TEACHER_ID', 'AUTH_USER_ID', 2026, 3
);
```

3. Confirmar que la emoción no aparece en el JSON devuelto. La inserción no era
   visible al comenzar la sentencia de captura.
4. En sesión A, ejecutar `COMMIT`.
5. En sesión B, invocar de nuevo y comprobar que ahora aparece exactamente una
   vez.

## Inserciones posteriores con fechas de actividad a ambos lados

1. Guardar el JSON devuelto por una captura como `captura_1`.
2. Después de terminar esa llamada, insertar dos eventos confirmados: uno con
   `recorded_at` anterior al último evento que contenía `captura_1` y otro con
   `recorded_at` posterior. Repetir para `completed_at` si se verifica el tipo
   de juegos.
3. `captura_1` permanece inmutable y no puede cambiar por las inserciones.
4. Una nueva invocación debe incluir cada nuevo evento que caiga dentro del
   intervalo mensual `[inicio, fin)` de Europe/Madrid.

La garantía MVCC corresponde a una invocación SQL individual. La captura no
persiste un snapshot reutilizable entre llamadas; por ello, una repetición
posterior puede incluir eventos confirmados después de la primera captura.
