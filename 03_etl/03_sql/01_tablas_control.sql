-- ============================================================================
-- SCRIPT: 01_tablas_control.sql
-- Crea el esquema etl y las tablas de control del ETL en Supabase.
--
-- Este esquema es auxiliar: no forma parte del modelo dimensional y no altera
-- los conteos esperados de staging (17 tablas) ni dwh (25 tablas).
--
-- Ejecutar una sola vez en el SQL Editor de Supabase o con psql.
-- Es idempotente: usa CREATE SCHEMA/TABLE/INDEX IF NOT EXISTS.
-- ============================================================================

BEGIN;

CREATE SCHEMA IF NOT EXISTS etl;

-- ----------------------------------------------------------------------------
-- 1. Ejecuciones del ETL
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS etl.control_ejecucion (
    id              BIGSERIAL PRIMARY KEY,
    job             TEXT        NOT NULL,
    tipo_carga      TEXT        NOT NULL CHECK (tipo_carga IN ('INICIAL', 'INCREMENTAL')),
    inicio          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fin             TIMESTAMPTZ,
    estado          TEXT        NOT NULL DEFAULT 'EN_PROCESO'
                                CHECK (estado IN ('EN_PROCESO', 'OK', 'ERROR', 'PARCIAL')),
    leidos          INTEGER     NOT NULL DEFAULT 0 CHECK (leidos >= 0),
    cargados        INTEGER     NOT NULL DEFAULT 0 CHECK (cargados >= 0),
    rechazados      INTEGER     NOT NULL DEFAULT 0 CHECK (rechazados >= 0),
    detalle         TEXT
);

COMMENT ON TABLE  etl.control_ejecucion IS 'Una fila por ejecución de un job ETL.';
COMMENT ON COLUMN etl.control_ejecucion.tipo_carga IS 'INICIAL o INCREMENTAL.';
COMMENT ON COLUMN etl.control_ejecucion.estado IS 'EN_PROCESO, OK, ERROR o PARCIAL.';

CREATE INDEX IF NOT EXISTS idx_etl_control_ejecucion_inicio
    ON etl.control_ejecucion (inicio DESC);

-- ----------------------------------------------------------------------------
-- 2. Detalle de calidad por proceso
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS etl.control_calidad (
    id              BIGSERIAL PRIMARY KEY,
    id_ejecucion    BIGINT      REFERENCES etl.control_ejecucion (id) ON DELETE CASCADE,
    proceso         TEXT        NOT NULL,
    tabla_origen    TEXT,
    tabla_destino   TEXT,
    leidos          INTEGER     NOT NULL DEFAULT 0 CHECK (leidos >= 0),
    cargados        INTEGER     NOT NULL DEFAULT 0 CHECK (cargados >= 0),
    rechazados      INTEGER     NOT NULL DEFAULT 0 CHECK (rechazados >= 0),
    advertencias    INTEGER     NOT NULL DEFAULT 0 CHECK (advertencias >= 0),
    regla           TEXT,
    detalle         TEXT,
    fecha_registro  TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE  etl.control_calidad IS 'Resumen de leídos, cargados, rechazados y advertencias por proceso.';
COMMENT ON COLUMN etl.control_calidad.regla IS 'Regla de limpieza o validación aplicada.';

CREATE INDEX IF NOT EXISTS idx_etl_control_calidad_ejecucion
    ON etl.control_calidad (id_ejecucion);
CREATE INDEX IF NOT EXISTS idx_etl_control_calidad_proceso
    ON etl.control_calidad (proceso);

-- ----------------------------------------------------------------------------
-- 3. Registros rechazados
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS etl.rechazos (
    id              BIGSERIAL PRIMARY KEY,
    id_ejecucion    BIGINT      REFERENCES etl.control_ejecucion (id) ON DELETE CASCADE,
    proceso         TEXT,
    tabla_origen    TEXT,
    clave           TEXT,
    motivo          TEXT        NOT NULL,
    dato_crudo      TEXT,
    fecha           TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE  etl.rechazos IS 'Filas que no pudieron cargarse, con el motivo y el dato original.';

CREATE INDEX IF NOT EXISTS idx_etl_rechazos_ejecucion
    ON etl.rechazos (id_ejecucion);
CREATE INDEX IF NOT EXISTS idx_etl_rechazos_proceso
    ON etl.rechazos (proceso);

-- ----------------------------------------------------------------------------
-- 4. Marca de agua para cargas incrementales
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS etl.marca_agua (
    tabla_origen    TEXT        PRIMARY KEY,
    ultima_carga    TIMESTAMPTZ NOT NULL DEFAULT '1900-01-01 00:00:00+00',
    actualizado_en  TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE  etl.marca_agua IS 'Última fecha de carga por tabla o archivo de origen.';
COMMENT ON COLUMN etl.marca_agua.ultima_carga IS 'Se usa como filtro: fecha_actualizacion > ultima_carga.';

COMMIT;
