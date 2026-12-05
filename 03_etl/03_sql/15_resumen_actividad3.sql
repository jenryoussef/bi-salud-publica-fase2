-- Resumen verificable de la Actividad 3. Tras la demostración incremental,
-- facturación y diagnósticos tienen una fila más que los mínimos iniciales.
SELECT table_schema AS esquema, count(*) AS tablas
FROM information_schema.tables
WHERE table_schema IN ('staging','dwh','etl') AND table_type='BASE TABLE'
GROUP BY table_schema ORDER BY table_schema;

SELECT 'staging.polizas' AS objeto, count(*) AS filas FROM staging.stg_ext_polizas
UNION ALL SELECT 'staging.historias', count(*) FROM staging.stg_ext_historias_medicas
UNION ALL SELECT 'staging.epidemiologia', count(*) FROM staging.stg_ext_registro_epidemiologico
UNION ALL SELECT 'dwh.dim_tiempo', count(*) FROM dwh.dim_tiempo
UNION ALL SELECT 'dwh.dim_paciente', count(*) FROM dwh.dim_paciente
UNION ALL SELECT 'dwh.dim_medico', count(*) FROM dwh.dim_medico
UNION ALL SELECT 'dwh.dim_personal_sanit', count(*) FROM dwh.dim_personal_sanit
UNION ALL SELECT 'dwh.dim_area', count(*) FROM dwh.dim_area
UNION ALL SELECT 'dwh.dim_poliza', count(*) FROM dwh.dim_poliza
UNION ALL SELECT 'dwh.dim_historia_medica', count(*) FROM dwh.dim_historia_medica
UNION ALL SELECT 'dwh.dim_diagnostico', count(*) FROM dwh.dim_diagnostico
UNION ALL SELECT 'dwh.dim_intervencion', count(*) FROM dwh.dim_intervencion
UNION ALL SELECT 'dwh.dim_tratamiento', count(*) FROM dwh.dim_tratamiento
UNION ALL SELECT 'dwh.dim_riesgo', count(*) FROM dwh.dim_riesgo
UNION ALL SELECT 'dwh.dim_tipo_servicio', count(*) FROM dwh.dim_tipo_servicio
UNION ALL SELECT 'dwh.dim_estado_factura', count(*) FROM dwh.dim_estado_factura
UNION ALL SELECT 'dwh.dim_proveedor', count(*) FROM dwh.dim_proveedor
UNION ALL SELECT 'dwh.dim_medicamento', count(*) FROM dwh.dim_medicamento
UNION ALL SELECT 'dwh.dim_registro_epidemiologico', count(*) FROM dwh.dim_registro_epidemiologico
UNION ALL SELECT 'dwh.fact_facturacion', count(*) FROM dwh.fact_facturacion
UNION ALL SELECT 'dwh.fact_intervencion', count(*) FROM dwh.fact_intervencion
UNION ALL SELECT 'dwh.fact_diagnostico', count(*) FROM dwh.fact_diagnostico
UNION ALL SELECT 'dwh.fact_tratamiento', count(*) FROM dwh.fact_tratamiento
UNION ALL SELECT 'dwh.fact_efecto_secundario', count(*) FROM dwh.fact_efecto_secundario
UNION ALL SELECT 'dwh.fact_epidemiologia', count(*) FROM dwh.fact_epidemiologia
UNION ALL SELECT 'dwh.bridge_intervencion_medico', count(*) FROM dwh.bridge_intervencion_medico
UNION ALL SELECT 'dwh.bridge_intervencion_personal', count(*) FROM dwh.bridge_intervencion_personal
UNION ALL SELECT 'dwh.bridge_tratamiento_medicamento', count(*) FROM dwh.bridge_tratamiento_medicamento
ORDER BY objeto;

SELECT 'historias_iso' AS control, count(*) AS valor
FROM staging.stg_ext_historias_medicas WHERE fecha_historia ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
UNION ALL SELECT 'historias_fecha_nula', count(*) FROM staging.stg_ext_historias_medicas WHERE fecha_historia IS NULL
UNION ALL SELECT 'ambulancia_desconocida', count(*) FROM staging.stg_ext_polizas WHERE ambulancia='NO ESPECIFICADO'
UNION ALL SELECT 'dias_tratamiento', sum(cant_dias) FROM dwh.fact_tratamiento
UNION ALL SELECT 'rechazos_inicial', count(*) FROM etl.rechazos WHERE id_ejecucion=(SELECT min(id) FROM etl.control_ejecucion)
UNION ALL SELECT 'egreso_nulo_staging', count(*) FROM staging.stg_facturacion WHERE monto_egreso IS NULL
UNION ALL SELECT 'egreso_nulo_dwh', count(*) FROM dwh.fact_facturacion WHERE monto_egreso IS NULL
UNION ALL SELECT 'jobs_ok', count(*) FROM etl.control_ejecucion WHERE estado='OK'
ORDER BY control;

SELECT numero_factura, tipo_pagador, monto_egreso, monto_cobrado,
       monto_pendiente, monto_cubierto_seguro,
       sk_dim_fecha_pago, sk_dim_fecha_vencimiento
FROM dwh.fact_facturacion WHERE numero_factura IN (1080,1301)
ORDER BY numero_factura;
