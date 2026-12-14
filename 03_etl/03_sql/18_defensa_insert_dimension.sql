-- PRUEBA DE DEFENSA 1: insertar un nuevo miembro de una dimensión.
-- Ejecutar en Supabase sobre el esquema OLTP, antes del ETL incremental.
-- El diagnóstico 9999 no tiene hechos asociados y es seguro para la demo.

BEGIN;

INSERT INTO oltp.diagn (id_diagn, tipo, nombre, descripcion, costo)
VALUES (9999, 'PRUEBA', 'Diagnóstico de defensa',
        'Registro creado durante la defensa', 123.45)
ON CONFLICT (id_diagn) DO UPDATE SET
    tipo = EXCLUDED.tipo,
    nombre = EXCLUDED.nombre,
    descripcion = EXCLUDED.descripcion,
    costo = EXCLUDED.costo;

COMMIT;

SELECT id_diagn, tipo, nombre, descripcion, costo
FROM oltp.diagn
WHERE id_diagn = 9999;

