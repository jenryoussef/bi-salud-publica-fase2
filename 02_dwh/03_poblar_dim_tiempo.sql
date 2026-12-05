-- ============================================================================
-- SCRIPT: 03_poblar_dim_tiempo.sql
-- DESCRIPCION: Poblacion automatica de DIM_TIEMPO entre 2014-2030 + fecha comodin
--              El rango empieza en 2014 porque las historias medicas del CSV
--              incluyen fechas de septiembre/octubre de 2014.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS dwh;

-- 1. Registro comodín para fechas nulas o desconocidas (ej. historia sin fecha)
INSERT INTO dwh.dim_tiempo (sk_dim_tiempo, fecha_completa, dia, mes, annio)
VALUES (19000101, '1900-01-01', 1, 1, 1900)
ON CONFLICT (sk_dim_tiempo) DO NOTHING;

-- 2. Serie completa desde 01/01/2014 hasta 31/12/2030
INSERT INTO dwh.dim_tiempo (sk_dim_tiempo, fecha_completa, dia, mes, annio)
SELECT
    TO_CHAR(fecha, 'YYYYMMDD')::INTEGER AS sk_dim_tiempo,
    fecha::DATE AS fecha_completa,
    EXTRACT(DAY FROM fecha)::INTEGER AS dia,
    EXTRACT(MONTH FROM fecha)::INTEGER AS mes,
    EXTRACT(YEAR FROM fecha)::INTEGER AS annio
FROM generate_series('2014-01-01'::DATE, '2030-12-31'::DATE, '1 day'::INTERVAL) AS fecha
ON CONFLICT (sk_dim_tiempo) DO NOTHING;

-- Consulta de verificación
SELECT COUNT(*) AS total_fechas, MIN(fecha_completa) AS desde, MAX(fecha_completa) AS hasta
FROM dwh.dim_tiempo;