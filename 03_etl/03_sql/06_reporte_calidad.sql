-- ============================================================================
-- SCRIPT: 06_reporte_calidad.sql
-- Consulta el resultado de la última ejecución del ETL.
-- ============================================================================

-- 1. Última ejecución
SELECT id, job, tipo_carga, estado, inicio, fin, leidos, cargados, rechazados, detalle
FROM etl.control_ejecucion
ORDER BY id DESC
LIMIT 1;

-- 2. Detalle por proceso de la última ejecución
SELECT c.proceso,
       c.tabla_origen,
       c.tabla_destino,
       c.leidos,
       c.cargados,
       c.rechazados,
       c.advertencias,
       c.regla,
       c.detalle
FROM etl.control_calidad c
WHERE c.id_ejecucion = (SELECT max(id) FROM etl.control_ejecucion)
ORDER BY c.id;

-- 3. Resumen de la última ejecución
SELECT coalesce(sum(leidos), 0)       AS leidos,
       coalesce(sum(cargados), 0)     AS cargados,
       coalesce(sum(rechazados), 0)   AS rechazados,
       coalesce(sum(advertencias), 0) AS advertencias
FROM etl.control_calidad
WHERE id_ejecucion = (SELECT max(id) FROM etl.control_ejecucion);

-- 4. Rechazos agrupados por proceso y motivo
SELECT proceso, motivo, count(*) AS casos
FROM etl.rechazos
GROUP BY proceso, motivo
ORDER BY casos DESC, proceso;

-- 5. Historial de ejecuciones
SELECT id, job, tipo_carga, estado, inicio, fin, leidos, cargados, rechazados
FROM etl.control_ejecucion
ORDER BY id DESC;
