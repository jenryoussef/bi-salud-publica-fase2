-- ============================================================================
-- SCRIPT: 07_validacion_archivos_externos.sql
-- Verifica la Fase C: extracción de los 3 archivos externos a staging.
-- Ejecutar después de trans_02_extraer_archivos.ktr.
-- No modifica datos.
-- ============================================================================

-- 1. Conteos esperados: 26 polizas, 26 historias, 7 registros epidemiologicos
SELECT 'stg_ext_polizas' AS tabla, count(*) AS filas
FROM staging.stg_ext_polizas
UNION ALL
SELECT 'stg_ext_historias_medicas', count(*)
FROM staging.stg_ext_historias_medicas
UNION ALL
SELECT 'stg_ext_registro_epidemiologico', count(*)
FROM staging.stg_ext_registro_epidemiologico;

-- 2. Polizas: numeracion 1..26, cedulas completas, cobertura sin separador de miles
SELECT count(*) AS filas,
       min(nro_poliza::integer) AS min_nro,
       max(nro_poliza::integer) AS max_nro,
       count(DISTINCT nro_poliza) AS nros_distintos,
       count(*) FILTER (
           WHERE cedula_paciente IS NULL OR btrim(cedula_paciente) = ''
       ) AS sin_cedula,
       count(*) FILTER (WHERE cobertura LIKE '%.%') AS cobertura_con_punto
FROM staging.stg_ext_polizas;

SELECT nro_poliza, cedula_paciente, empresa, tipo_poliza,
       cobertura, aprobada
FROM staging.stg_ext_polizas
ORDER BY nro_poliza::integer
LIMIT 5;

-- 3. Historias: 26 filas, 12 fechas nulas, fechas no nulas en formato ISO
SELECT count(*) AS filas,
       count(*) FILTER (
           WHERE fecha_historia IS NULL OR btrim(fecha_historia) = ''
       ) AS fechas_nulas,
       count(*) FILTER (
           WHERE fecha_historia ~ '^\d{4}-\d{2}-\d{2}$'
       ) AS fechas_iso,
       count(*) FILTER (
           WHERE tension IS NULL OR btrim(tension) = ''
       ) AS sin_tension
FROM staging.stg_ext_historias_medicas;

SELECT nro_historia, cedula_paciente, fecha_historia,
       peso_actual, peso_ideal, tension, fumador, prob_respiratorio
FROM staging.stg_ext_historias_medicas
ORDER BY nro_historia::integer
LIMIT 5;

-- 4. Epidemiologia: 7 filas, cantidades numericas, catalogos normalizados
SELECT count(*) AS filas,
       count(DISTINCT num_registroe) AS nros_distintos,
       count(*) FILTER (
           WHERE cantidad_habi IS NULL OR cantidad_habi !~ '^\d+$'
       ) AS cantidad_habi_no_numerica,
       count(*) FILTER (
           WHERE cant_casos IS NULL OR cant_casos !~ '^\d+$'
       ) AS cant_casos_no_numerico,
       count(*) FILTER (WHERE fecha_registro IS NULL) AS sin_fecha_registro
FROM staging.stg_ext_registro_epidemiologico;

SELECT num_registroe, estado, cantidad_habi, enfermedad,
       cant_casos, situacion_actual, fecha_registro
FROM staging.stg_ext_registro_epidemiologico
ORDER BY num_registroe::integer;

SELECT enfermedad, count(*) AS filas
FROM staging.stg_ext_registro_epidemiologico
GROUP BY enfermedad
ORDER BY enfermedad;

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

-- 6. staging debe seguir teniendo 17 tablas:
--    14 del OLTP + 3 de los archivos externos.
SELECT count(*) AS tablas_staging
FROM information_schema.tables
WHERE table_schema = 'staging'
  AND table_type = 'BASE TABLE';
