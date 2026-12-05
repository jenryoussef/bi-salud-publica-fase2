-- ============================================================================
-- SCRIPT: 05_consultas_reconciliacion.sql
-- Compara OLTP, staging y DWH para demostrar que no hay pérdida ni duplicidad.
-- Ejecutar después de la carga inicial.
-- ============================================================================

-- 1. Conteos por proceso
SELECT 'pacientes' AS proceso,
       (SELECT count(*) FROM oltp.pac) AS oltp,
       (SELECT count(*) FROM staging.stg_paciente) AS staging,
       (SELECT count(*) FROM dwh.dim_paciente WHERE sk_dim_paciente > 0) AS dwh
UNION ALL
SELECT 'medicos',
       (SELECT count(*) FROM oltp.medico),
       (SELECT count(*) FROM staging.stg_medico),
       (SELECT count(*) FROM dwh.dim_medico WHERE sk_dim_medico > 0)
UNION ALL
SELECT 'personal_sanitario',
       (SELECT count(*) FROM oltp.personal_sanitario),
       (SELECT count(*) FROM staging.stg_personal_sanit),
       (SELECT count(*) FROM dwh.dim_personal_sanit WHERE sk_dim_personal_sanit > 0)
UNION ALL
SELECT 'areas',
       (SELECT count(*) FROM oltp.area),
       (SELECT count(*) FROM staging.stg_area),
       (SELECT count(*) FROM dwh.dim_area WHERE sk_dim_area > 0)
UNION ALL
SELECT 'polizas',
       (SELECT count(*) FROM oltp.poliza),
       (SELECT count(*) FROM staging.stg_ext_polizas),
       (SELECT count(*) FROM dwh.dim_poliza WHERE sk_dim_poliza > 0)
UNION ALL
SELECT 'historias',
       (SELECT count(*) FROM oltp.historia_medica),
       (SELECT count(*) FROM staging.stg_ext_historias_medicas),
       (SELECT count(*) FROM dwh.dim_historia_medica WHERE sk_dim_historia_medica > 0)
UNION ALL
SELECT 'facturas',
       (SELECT count(*) FROM oltp.factura),
       (SELECT count(*) FROM staging.stg_facturacion),
       (SELECT count(*) FROM dwh.fact_facturacion)
UNION ALL
SELECT 'intervenciones',
       (SELECT count(*) FROM oltp.intervencion_realizada),
       (SELECT count(*) FROM staging.stg_intervencion),
       (SELECT count(*) FROM dwh.fact_intervencion)
UNION ALL
SELECT 'diagnosticos',
       (SELECT count(*) FROM oltp.realiza),
       (SELECT count(*) FROM staging.stg_diagnostico),
       (SELECT count(*) FROM dwh.fact_diagnostico)
UNION ALL
SELECT 'prescripciones',
       (SELECT count(*) FROM oltp.prescribe),
       (SELECT count(*) FROM staging.stg_tratamiento),
       (SELECT count(*) FROM dwh.fact_tratamiento)
UNION ALL
SELECT 'efectos_secundarios',
       (SELECT count(*) FROM oltp.registro_efecto_secundario),
       (SELECT count(*) FROM staging.stg_efecto_secundario),
       (SELECT count(*) FROM dwh.fact_efecto_secundario)
UNION ALL
SELECT 'epidemiologia',
       (SELECT count(*) FROM oltp.registro_epidemiologico),
       (SELECT count(*) FROM staging.stg_ext_registro_epidemiologico),
       (SELECT count(*) FROM dwh.fact_epidemiologia);

-- 2. Puentes N:M
SELECT 'intervencion_medico' AS puente,
       (SELECT count(*) FROM oltp.interv_medico) AS origen,
       (SELECT count(*) FROM dwh.bridge_intervencion_medico) AS dwh
UNION ALL
SELECT 'intervencion_personal',
       (SELECT count(*) FROM oltp.interv_personal),
       (SELECT count(*) FROM dwh.bridge_intervencion_personal)
UNION ALL
SELECT 'tratamiento_medicamento',
       (SELECT count(*) FROM oltp.prescribe p
        JOIN oltp.aplica a ON a.id_tratamiento = p.id_tratamiento),
       (SELECT count(*) FROM dwh.bridge_tratamiento_medicamento);

-- 3. Sumas de control
SELECT 'cant_dias_tratamiento' AS concepto,
       (SELECT sum(cant_dias) FROM oltp.prescribe) AS oltp,
       (SELECT sum(cant_dias) FROM dwh.fact_tratamiento) AS dwh
UNION ALL
SELECT 'monto_facturado',
       (SELECT sum(monto_facturado) FROM oltp.detalle_factura),
       (SELECT sum(costo_bolivares) FROM dwh.fact_facturacion)
UNION ALL
SELECT 'monto_pagado',
       (SELECT sum(monto_total) FROM oltp.factura WHERE estado_cobro = 'PAGADA'),
       (SELECT sum(monto_cobrado) FROM dwh.fact_facturacion)
UNION ALL
SELECT 'monto_pendiente',
       (SELECT sum(monto_total) FROM oltp.factura WHERE estado_cobro = 'PENDIENTE'),
       (SELECT sum(monto_pendiente) FROM dwh.fact_facturacion);

-- 4. Dimensiones: filas de negocio y miembros especiales
SELECT 'dim_paciente' AS dimension,
       count(*) FILTER (WHERE sk_dim_paciente > 0) AS negocio,
       count(*) FILTER (WHERE sk_dim_paciente IN (-1, 0)) AS especiales
FROM dwh.dim_paciente
UNION ALL
SELECT 'dim_medico', count(*) FILTER (WHERE sk_dim_medico > 0), count(*) FILTER (WHERE sk_dim_medico IN (-1, 0)) FROM dwh.dim_medico
UNION ALL
SELECT 'dim_personal_sanit', count(*) FILTER (WHERE sk_dim_personal_sanit > 0), count(*) FILTER (WHERE sk_dim_personal_sanit IN (-1, 0)) FROM dwh.dim_personal_sanit
UNION ALL
SELECT 'dim_area', count(*) FILTER (WHERE sk_dim_area > 0), count(*) FILTER (WHERE sk_dim_area IN (-1, 0)) FROM dwh.dim_area
UNION ALL
SELECT 'dim_poliza', count(*) FILTER (WHERE sk_dim_poliza > 0), count(*) FILTER (WHERE sk_dim_poliza IN (-1, 0)) FROM dwh.dim_poliza
UNION ALL
SELECT 'dim_historia_medica', count(*) FILTER (WHERE sk_dim_historia_medica > 0), count(*) FILTER (WHERE sk_dim_historia_medica IN (-1, 0)) FROM dwh.dim_historia_medica
UNION ALL
SELECT 'dim_diagnostico', count(*) FILTER (WHERE sk_dim_diagnostico > 0), count(*) FILTER (WHERE sk_dim_diagnostico IN (-1, 0)) FROM dwh.dim_diagnostico
UNION ALL
SELECT 'dim_intervencion', count(*) FILTER (WHERE sk_dim_intervencion > 0), count(*) FILTER (WHERE sk_dim_intervencion IN (-1, 0)) FROM dwh.dim_intervencion
UNION ALL
SELECT 'dim_tratamiento', count(*) FILTER (WHERE sk_dim_tratamiento > 0), count(*) FILTER (WHERE sk_dim_tratamiento IN (-1, 0)) FROM dwh.dim_tratamiento
UNION ALL
SELECT 'dim_riesgo', count(*) FILTER (WHERE sk_dim_riesgo > 0), count(*) FILTER (WHERE sk_dim_riesgo IN (-1, 0)) FROM dwh.dim_riesgo
UNION ALL
SELECT 'dim_tipo_servicio', count(*) FILTER (WHERE sk_dim_tipo_servicio > 0), count(*) FILTER (WHERE sk_dim_tipo_servicio IN (-1, 0)) FROM dwh.dim_tipo_servicio
UNION ALL
SELECT 'dim_estado_factura', count(*) FILTER (WHERE sk_dim_estado_factura > 0), count(*) FILTER (WHERE sk_dim_estado_factura IN (-1, 0)) FROM dwh.dim_estado_factura
UNION ALL
SELECT 'dim_proveedor', count(*) FILTER (WHERE sk_dim_proveedor > 0), count(*) FILTER (WHERE sk_dim_proveedor IN (-1, 0)) FROM dwh.dim_proveedor
UNION ALL
SELECT 'dim_medicamento', count(*) FILTER (WHERE sk_dim_medicamento > 0), count(*) FILTER (WHERE sk_dim_medicamento IN (-1, 0)) FROM dwh.dim_medicamento
UNION ALL
SELECT 'dim_registro_epidemiologico', count(*) FILTER (WHERE sk_dim_registro_epidemiologico > 0), count(*) FILTER (WHERE sk_dim_registro_epidemiologico IN (-1, 0)) FROM dwh.dim_registro_epidemiologico;
