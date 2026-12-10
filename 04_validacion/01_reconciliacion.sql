-- ============================================================================
-- SCRIPT: 05_consultas_reconciliacion.sql
-- Compara OLTP, staging y DWH para demostrar que no hay pérdida ni duplicidad.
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









-- seccion 1 y 5 del SCRIPT: 07_validacion_archivos_externos.sql
-- 1. Conteos esperados: 26 polizas, 26 historias, 7 registros epidemiologicos
SELECT 'stg_ext_polizas' AS tabla, count(*) AS filas
FROM staging.stg_ext_polizas
UNION ALL
SELECT 'stg_ext_historias_medicas', count(*)
FROM staging.stg_ext_historias_medicas
UNION ALL
SELECT 'stg_ext_registro_epidemiologico', count(*)
FROM staging.stg_ext_registro_epidemiologico;

-- 5. Alineacion de llaves naturales con el OLTP
--    El archivo viene ordenado por cedula y coincide con id_poliza / id_historia.
SELECT count(*) AS polizas_alineadas
FROM staging.stg_ext_polizas p
JOIN oltp.poliza o
  ON o.id_poliza::text = p.nro_poliza
 AND o.ci_pac::text = p.cedula_paciente;

SELECT count(*) AS historias_alineadas
FROM staging.stg_ext_historias_medicas h
JOIN oltp.historia_medica o
  ON o.id_historia::text = h.nro_historia
 AND o.ci_pac::text = h.cedula_paciente;








 -- consultas de indicadores

 -- ============================================================================
-- INDICADORES (OLTP vs DWH) - PASO 7
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Ind. 1 (Margen por minuto) - OLTP
-- ----------------------------------------------------------------------------
SELECT round(sum(costo - gasto_equipos - honorario_equipo) / sum(duracion), 2) AS margen_por_minuto
FROM oltp.intervencion_realizada;

-- Ind. 1 (Margen por minuto) - DWH
SELECT round(sum(costo - gastos_equipos - honorario_equipo) / sum(duracion), 2) AS margen_por_minuto
FROM dwh.fact_intervencion;


-- ----------------------------------------------------------------------------
-- Ind. 2 (Prevalencia relativa de diagnósticos por especialidad y rango etario) - OLTP
-- ----------------------------------------------------------------------------
WITH base AS (
    SELECT
        upper(trim(e.descripcion)) AS especialidad, -- ajusta a e.nombre si oltp.especialidad usa 'nombre'
        CASE
            WHEN extract(year FROM age(r.f_elaboracion, p.f_nacimiento)) < 18 THEN '01. < 18'
            WHEN extract(year FROM age(r.f_elaboracion, p.f_nacimiento)) BETWEEN 18 AND 35 THEN '02. 18-35'
            WHEN extract(year FROM age(r.f_elaboracion, p.f_nacimiento)) BETWEEN 36 AND 55 THEN '03. 36-55'
            ELSE '04. 56+'
        END AS rango_etario,
        upper(trim(d.nombre)) AS diagnostico,
        count(*) AS cant_diagnosticos,
        sum(d.costo) AS costo_total
    FROM oltp.realiza r
    JOIN oltp.diagn d ON d.id_diagn = r.id_diagn
    JOIN oltp.medico m ON m.ci_medico = r.ci_medico
    JOIN oltp.especialidad e ON e.id_especialidad = m.id_especialidad
    JOIN oltp.pac p ON p.ci_pac = r.ci_pac
    GROUP BY 1, 2, 3
)
SELECT
    especialidad,
    rango_etario,
    diagnostico,
    cant_diagnosticos,
    round(cant_diagnosticos::numeric / sum(cant_diagnosticos) OVER (PARTITION BY especialidad) * 100, 2) AS prevalencia_relativa_pct,
    round(costo_total / cant_diagnosticos, 2) AS costo_promedio
FROM base
ORDER BY especialidad, rango_etario, diagnostico;

-- Ind. 2 (Prevalencia relativa de diagnósticos por especialidad y rango etario) - DWH
WITH base AS (
    SELECT
        upper(trim(a.descripcion_especialidad)) AS especialidad,
        CASE
            WHEN extract(year FROM age(t.fecha_completa, p.fecha_nacimiento)) < 18 THEN '01. < 18'
            WHEN extract(year FROM age(t.fecha_completa, p.fecha_nacimiento)) BETWEEN 18 AND 35 THEN '02. 18-35'
            WHEN extract(year FROM age(t.fecha_completa, p.fecha_nacimiento)) BETWEEN 36 AND 55 THEN '03. 36-55'
            ELSE '04. 56+'
        END AS rango_etario,
        upper(trim(d.descripcion_diagnostico)) AS diagnostico,
        count(*) AS cant_diagnosticos,
        sum(d.costo) AS costo_total
    FROM dwh.fact_diagnostico fd
    JOIN dwh.dim_diagnostico d ON d.sk_dim_diagnostico = fd.sk_dim_diagnostico
    JOIN dwh.dim_medico m ON m.sk_dim_medico = fd.sk_dim_medico
    JOIN dwh.dim_area a ON a.id_area = m.id_area
    JOIN dwh.dim_paciente p ON p.sk_dim_paciente = fd.sk_dim_paciente
    JOIN dwh.dim_tiempo t ON t.sk_dim_tiempo = fd.sk_dim_fecha_elaboracion
    GROUP BY 1, 2, 3
)
SELECT
    especialidad,
    rango_etario,
    diagnostico,
    cant_diagnosticos,
    round(cant_diagnosticos::numeric / sum(cant_diagnosticos) OVER (PARTITION BY especialidad) * 100, 2) AS prevalencia_relativa_pct,
    round(costo_total / cant_diagnosticos, 2) AS costo_promedio
FROM base
ORDER BY especialidad, rango_etario, diagnostico;


-- ----------------------------------------------------------------------------
-- Ind. 3 (Efectos secundarios por laboratorio) - OLTP
-- ----------------------------------------------------------------------------
SELECT upper(trim(p.nombre)) AS laboratorio, count(*) AS cant_eventos
FROM oltp.registro_efecto_secundario r
JOIN oltp.medicina m USING (id_medicina)
JOIN oltp.provee p USING (id_provee)
GROUP BY 1
ORDER BY 1;

-- Ind. 3 (Efectos secundarios por laboratorio) - DWH
SELECT upper(trim(pr.nombre)) AS laboratorio, sum(e.cant_eventos) AS cant_eventos
FROM dwh.fact_efecto_secundario e
JOIN dwh.dim_medicamento m USING (sk_dim_medicamento)
JOIN dwh.dim_proveedor pr ON pr.sk_dim_proveedor = m.sk_dim_proveedor
GROUP BY 1
ORDER BY 1;


-- ----------------------------------------------------------------------------
-- Ind. 4 (Ingresos y egresos por pagador) - OLTP
-- ----------------------------------------------------------------------------
SELECT f.tipo_cliente, count(*), sum(d.monto_facturado), sum(d.monto_egreso)
FROM oltp.factura f
JOIN oltp.detalle_factura d USING (numero_factura)
GROUP BY 1
ORDER BY 1;

-- Ind. 4 (Ingresos y egresos por pagador) - DWH
SELECT tipo_pagador, count(*), sum(costo_bolivares), sum(monto_egreso)
FROM dwh.fact_facturacion
GROUP BY 1
ORDER BY 1;


-- ----------------------------------------------------------------------------
-- Ind. 5 (Antigüedad de cartera pendiente - aging - por aseguradora) - OLTP
-- ----------------------------------------------------------------------------
SELECT
    coalesce(upper(trim(a.nombre)), 'PERSONA / SIN ASEGURADORA') AS aseguradora,
    sum(CASE WHEN f.estado_cobro = 'PENDIENTE' AND (CURRENT_DATE - f.f_emision) BETWEEN 0 AND 30 THEN f.monto_total ELSE 0 END) AS tramo_0_30,
    sum(CASE WHEN f.estado_cobro = 'PENDIENTE' AND (CURRENT_DATE - f.f_emision) BETWEEN 31 AND 60 THEN f.monto_total ELSE 0 END) AS tramo_31_60,
    sum(CASE WHEN f.estado_cobro = 'PENDIENTE' AND (CURRENT_DATE - f.f_emision) BETWEEN 61 AND 90 THEN f.monto_total ELSE 0 END) AS tramo_61_90,
    sum(CASE WHEN f.estado_cobro = 'PENDIENTE' AND (CURRENT_DATE - f.f_emision) > 90 THEN f.monto_total ELSE 0 END) AS tramo_mas_90,
    sum(CASE WHEN f.estado_cobro = 'PENDIENTE' THEN f.monto_total ELSE 0 END) AS total_pendiente,
    round(
        sum(CASE WHEN f.estado_cobro = 'PENDIENTE' AND (CURRENT_DATE - f.f_emision) > 30 THEN f.monto_total ELSE 0 END)
        / nullif(sum(d.monto_facturado), 0) * 100, 2
    ) AS indice_morosidad_pct
FROM oltp.factura f
JOIN oltp.detalle_factura d USING (numero_factura)
LEFT JOIN oltp.aseguradora a USING (id_aseguradora)
GROUP BY 1
ORDER BY 1;

-- Ind. 5 (Antigüedad de cartera pendiente - aging - por aseguradora) - DWH
SELECT
    CASE WHEN ff.tipo_pagador = 'ASEGURADORA' THEN upper(trim(pol.empresa)) ELSE 'PERSONA / SIN ASEGURADORA' END AS aseguradora,
    sum(CASE WHEN (CURRENT_DATE - tf.fecha_completa) BETWEEN 0 AND 30 THEN ff.monto_pendiente ELSE 0 END) AS tramo_0_30,
    sum(CASE WHEN (CURRENT_DATE - tf.fecha_completa) BETWEEN 31 AND 60 THEN ff.monto_pendiente ELSE 0 END) AS tramo_31_60,
    sum(CASE WHEN (CURRENT_DATE - tf.fecha_completa) BETWEEN 61 AND 90 THEN ff.monto_pendiente ELSE 0 END) AS tramo_61_90,
    sum(CASE WHEN (CURRENT_DATE - tf.fecha_completa) > 90 THEN ff.monto_pendiente ELSE 0 END) AS tramo_mas_90,
    sum(ff.monto_pendiente) AS total_pendiente,
    round(
        sum(CASE WHEN (CURRENT_DATE - tf.fecha_completa) > 30 THEN ff.monto_pendiente ELSE 0 END)
        / nullif(sum(ff.costo_bolivares), 0) * 100, 2
    ) AS indice_morosidad_pct
FROM dwh.fact_facturacion ff
JOIN dwh.dim_tiempo tf ON tf.sk_dim_tiempo = ff.sk_dim_fecha_facturacion
JOIN dwh.dim_poliza pol ON pol.sk_dim_poliza = ff.sk_dim_poliza
GROUP BY 1
ORDER BY 1;


-- ----------------------------------------------------------------------------
-- Ind. 6 (Incidencia epidemiológica nacional vs atención hospitalaria) - OLTP
-- ----------------------------------------------------------------------------
WITH casos_hosp AS (
    SELECT
        r.id_diagn,
        count(*) AS casos_hospital
    FROM oltp.realiza r
    GROUP BY 1
)
SELECT
    upper(trim(est.nombre)) AS estado,
    upper(trim(enf.nombre)) AS enfermedad,
    re.cant_hab AS habitantes,
    re.cant_casos AS casos_nacionales,
    coalesce(ch.casos_hospital, 0) AS casos_hospital,
    round(re.cant_casos::numeric / nullif(re.cant_hab, 0) * 100000, 2) AS tasa_incidencia_100k,
    round(coalesce(ch.casos_hospital, 0)::numeric / nullif(re.cant_casos, 0) * 100, 2) AS participacion_hospital_pct
FROM oltp.registro_epidemiologico re
JOIN oltp.estado est ON est.id_estado = re.id_estado
JOIN oltp.enfermedad enf ON enf.id_enfermedad = re.id_enfermedad
LEFT JOIN casos_hosp ch ON ch.id_diagn = enf.id_diagn
ORDER BY 1, 2;

-- Ind. 6 (Incidencia epidemiológica nacional vs atención hospitalaria) - DWH
WITH casos_hosp AS (
    SELECT
        upper(trim(dd.descripcion_diagnostico)) AS enfermedad,
        count(*) AS casos_hospital
    FROM dwh.fact_diagnostico fd
    JOIN dwh.dim_diagnostico dd ON dd.sk_dim_diagnostico = fd.sk_dim_diagnostico
    GROUP BY 1
)
SELECT
    upper(trim(fe.estado)) AS estado,
    upper(trim(fe.enfermedad)) AS enfermedad,
    fe.cantidad_habi AS habitantes,
    fe.cant_casos AS casos_nacionales,
    coalesce(ch.casos_hospital, 0) AS casos_hospital,
    round(fe.cant_casos::numeric / nullif(fe.cantidad_habi, 0) * 100000, 2) AS tasa_incidencia_100k,
    round(coalesce(ch.casos_hospital, 0)::numeric / nullif(fe.cant_casos, 0) * 100, 2) AS participacion_hospital_pct
FROM dwh.fact_epidemiologia fe
LEFT JOIN casos_hosp ch ON ch.enfermedad = upper(trim(fe.enfermedad))
ORDER BY 1, 2;


-- ----------------------------------------------------------------------------
-- Ind. 7 (Cobertura efectiva de pólizas en intervenciones - RN-14) - OLTP
-- ----------------------------------------------------------------------------
WITH clasificacion AS (
    SELECT
        ir.id_interv_realizada,
        bool_or(p.tipo_poliza = 'PRINCIPAL' AND p.aprobada = 'SI' AND p.cirugia = 'SI') AS cubre_principal,
        bool_or(p.tipo_poliza = 'SECUNDARIA' AND p.aprobada = 'SI' AND p.cirugia = 'SI') AS cubre_secundaria
    FROM oltp.intervencion_realizada ir
    LEFT JOIN oltp.poliza p ON p.ci_pac = ir.ci_pac
    GROUP BY ir.id_interv_realizada
)
SELECT
    CASE
        WHEN coalesce(cubre_principal, false) THEN '1. Póliza principal'
        WHEN coalesce(cubre_secundaria, false) THEN '2. Solo póliza secundaria'
        ELSE '3. Sin cobertura efectiva (pago directo)'
    END AS tipo_cobertura,
    count(*) AS intervenciones,
    round(count(*)::numeric / sum(count(*)) OVER () * 100, 2) AS porcentaje
FROM clasificacion
GROUP BY 1
ORDER BY 1;

-- Ind. 7 (Cobertura efectiva de pólizas en intervenciones - RN-14) - DWH
WITH clasificacion AS (
    SELECT
        fi.id_interv_realizada,
        bool_or(pol.tipo_poliza = 'PRINCIPAL' AND pol.aprobada IS TRUE AND pol.cirugia IS TRUE) AS cubre_principal,
        bool_or(pol.tipo_poliza = 'SECUNDARIA' AND pol.aprobada IS TRUE AND pol.cirugia IS TRUE) AS cubre_secundaria
    FROM dwh.fact_intervencion fi
    LEFT JOIN dwh.dim_poliza pol
        ON pol.sk_dim_paciente = fi.sk_dim_paciente
       AND pol.sk_dim_poliza > 0
    GROUP BY fi.id_interv_realizada
)
SELECT
    CASE
        WHEN coalesce(cubre_principal, false) THEN '1. Póliza principal'
        WHEN coalesce(cubre_secundaria, false) THEN '2. Solo póliza secundaria'
        ELSE '3. Sin cobertura efectiva (pago directo)'
    END AS tipo_cobertura,
    count(*) AS intervenciones,
    round(count(*)::numeric / sum(count(*)) OVER () * 100, 2) AS porcentaje
FROM clasificacion
GROUP BY 1
ORDER BY 1;


-- ----------------------------------------------------------------------------
-- Ind. 8 (Riesgo cardiometabólico: desviación de peso y tensión) - OLTP
-- ----------------------------------------------------------------------------
WITH ultima_historia AS (
    SELECT DISTINCT ON (h.ci_pac)
        h.ci_pac,
        h.peso_actual,
        h.peso_ideal,
        h.tension_sistolica,
        h.tension_diastolica
    FROM oltp.historia_medica h
    ORDER BY h.ci_pac, h.f_registro DESC NULLS LAST, h.id_historia DESC
)
SELECT
    grupo_clinico,
    count(*) AS total_pacientes,
    count(*) FILTER (WHERE (peso_actual - peso_ideal) > 0.20 * peso_ideal) AS con_desviacion_peso,
    round(count(*) FILTER (WHERE (peso_actual - peso_ideal) > 0.20 * peso_ideal)::numeric / nullif(count(*), 0) * 100, 2) AS desviacion_peso_pct,
    count(*) FILTER (WHERE tension_sistolica >= 140 OR tension_diastolica >= 90) AS con_tension_elevada,
    round(count(*) FILTER (WHERE tension_sistolica >= 140 OR tension_diastolica >= 90)::numeric / nullif(count(*), 0) * 100, 2) AS tension_elevada_pct
FROM (
    SELECT 'Hipertensos' AS grupo_clinico, u.*
    FROM oltp.pac p
    JOIN ultima_historia u USING (ci_pac)
    WHERE p.hipertenso = 'SI'
    UNION ALL
    SELECT 'Diabéticos' AS grupo_clinico, u.*
    FROM oltp.pac p
    JOIN ultima_historia u USING (ci_pac)
    WHERE p.diabetes = 'SI'
) g
GROUP BY 1
ORDER BY 1;

-- Ind. 8 (Riesgo cardiometabólico: desviación de peso y tensión) - DWH
WITH ultima_historia AS (
    SELECT DISTINCT ON (h.sk_dim_paciente)
        h.sk_dim_paciente,
        h.peso_actual,
        h.peso_ideal,
        h.presion_sistolica,
        h.presion_diastolica
    FROM dwh.dim_historia_medica h
    WHERE h.sk_dim_historia_medica > 0
      AND h.sk_dim_paciente > 0
    ORDER BY h.sk_dim_paciente, NULLIF(h.sk_dim_fecha_historia, 19000101) DESC NULLS LAST, h.nro_historia DESC
)
SELECT
    grupo_clinico,
    count(*) AS total_pacientes,
    count(*) FILTER (WHERE (peso_actual - peso_ideal) > 0.20 * peso_ideal) AS con_desviacion_peso,
    round(count(*) FILTER (WHERE (peso_actual - peso_ideal) > 0.20 * peso_ideal)::numeric / nullif(count(*), 0) * 100, 2) AS desviacion_peso_pct,
    count(*) FILTER (WHERE presion_sistolica >= 140 OR presion_diastolica >= 90) AS con_tension_elevada,
    round(count(*) FILTER (WHERE presion_sistolica >= 140 OR presion_diastolica >= 90)::numeric / nullif(count(*), 0) * 100, 2) AS tension_elevada_pct
FROM (
    SELECT 'Hipertensos' AS grupo_clinico, u.*
    FROM dwh.dim_paciente p
    JOIN ultima_historia u USING (sk_dim_paciente)
    WHERE p.sk_dim_paciente > 0 AND p.hipertenso IS TRUE
    UNION ALL
    SELECT 'Diabéticos' AS grupo_clinico, u.*
    FROM dwh.dim_paciente p
    JOIN ultima_historia u USING (sk_dim_paciente)
    WHERE p.sk_dim_paciente > 0 AND p.diabetes IS TRUE
) g
GROUP BY 1
ORDER BY 1;