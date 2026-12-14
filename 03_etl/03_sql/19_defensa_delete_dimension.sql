-- PRUEBA DE DEFENSA 2: eliminar el miembro de dimensión creado para la demo.
-- Ejecutar en Supabase DESPUÉS de haber ejecutado el ETL incremental.
-- El DWH conserva el miembro histórico; la eliminación se realiza en la fuente OLTP.

BEGIN;

DELETE FROM oltp.diagn
WHERE id_diagn = 9999
  AND nombre = 'Diagnóstico de defensa';

COMMIT;

SELECT id_diagn, tipo, nombre, descripcion, costo
FROM oltp.diagn
WHERE id_diagn = 9999;

