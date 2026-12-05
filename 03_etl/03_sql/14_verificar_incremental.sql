SELECT 'staging.facturacion' AS indicador, count(*)::text AS valor FROM staging.stg_facturacion
UNION ALL SELECT 'dwh.fact_facturacion', count(*)::text FROM dwh.fact_facturacion
UNION ALL SELECT 'staging.diagnostico', count(*)::text FROM staging.stg_diagnostico
UNION ALL SELECT 'dwh.fact_diagnostico', count(*)::text FROM dwh.fact_diagnostico
UNION ALL SELECT 'factura_1301_estado', coalesce(max(cod_estado_factura::text),'AUSENTE') FROM staging.stg_facturacion WHERE id_factura='1301'
UNION ALL SELECT 'factura_1080_estado', coalesce(max(cod_estado_factura::text),'AUSENTE') FROM staging.stg_facturacion WHERE id_factura='1080'
UNION ALL SELECT 'factura_1080_cobrado', coalesce(max(monto_cobrado)::text,'AUSENTE') FROM dwh.fact_facturacion WHERE numero_factura=1080
UNION ALL SELECT 'factura_1080_pendiente', coalesce(max(monto_pendiente)::text,'AUSENTE') FROM dwh.fact_facturacion WHERE numero_factura=1080
ORDER BY indicador;

SELECT id, tipo_carga, estado, leidos, cargados, rechazados, inicio, fin, detalle
FROM etl.control_ejecucion ORDER BY id DESC LIMIT 2;
