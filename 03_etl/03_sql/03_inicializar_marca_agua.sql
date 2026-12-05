-- ============================================================================
-- SCRIPT: 03_inicializar_marca_agua.sql
-- Siembra etl.marca_agua con la fecha mínima para que la primera carga
-- incremental lea todo. Es idempotente: no sobrescribe marcas existentes.
-- ============================================================================

BEGIN;

INSERT INTO etl.marca_agua (tabla_origen, ultima_carga)
VALUES
    ('oltp.pac',                        '1900-01-01 00:00:00+00'),
    ('oltp.medico',                     '1900-01-01 00:00:00+00'),
    ('oltp.personal_sanitario',         '1900-01-01 00:00:00+00'),
    ('oltp.area',                       '1900-01-01 00:00:00+00'),
    ('oltp.diagn',                      '1900-01-01 00:00:00+00'),
    ('oltp.intervencion',               '1900-01-01 00:00:00+00'),
    ('oltp.tratamiento',                '1900-01-01 00:00:00+00'),
    ('oltp.medicina',                   '1900-01-01 00:00:00+00'),
    ('oltp.provee',                     '1900-01-01 00:00:00+00'),
    ('oltp.factura',                    '1900-01-01 00:00:00+00'),
    ('oltp.detalle_factura',            '1900-01-01 00:00:00+00'),
    ('oltp.intervencion_realizada',     '1900-01-01 00:00:00+00'),
    ('oltp.interv_medico',              '1900-01-01 00:00:00+00'),
    ('oltp.interv_personal',            '1900-01-01 00:00:00+00'),
    ('oltp.realiza',                    '1900-01-01 00:00:00+00'),
    ('oltp.prescribe',                  '1900-01-01 00:00:00+00'),
    ('oltp.aplica',                     '1900-01-01 00:00:00+00'),
    ('oltp.registro_efecto_secundario', '1900-01-01 00:00:00+00'),
    ('oltp.ingreso',                    '1900-01-01 00:00:00+00'),
    ('oltp.ocupa',                      '1900-01-01 00:00:00+00'),
    ('oltp.poliza',                     '1900-01-01 00:00:00+00'),
    ('oltp.historia_medica',            '1900-01-01 00:00:00+00'),
    ('oltp.registro_epidemiologico',    '1900-01-01 00:00:00+00'),
    ('file:polizas',                    '1900-01-01 00:00:00+00'),
    ('file:historias',                  '1900-01-01 00:00:00+00'),
    ('file:epidemiologia',              '1900-01-01 00:00:00+00')
ON CONFLICT (tabla_origen) DO NOTHING;

COMMIT;

SELECT tabla_origen, ultima_carga, actualizado_en
FROM etl.marca_agua
ORDER BY tabla_origen;
