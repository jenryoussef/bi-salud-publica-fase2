-- ============================================================================
-- SCRIPT: 05_extension_dwh_y_staging.sql
-- DESCRIPCIÓN: Parche integral (H-01 a H-10) - Esquemas, dim_tiempo 2014,
--              miembros -1/0, tablas puente, nuevos hechos/campos e índices.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. BLOQUEANTES (H-01 Esquemas, H-02 dim_tiempo 2014, H-03 Miembros -1 y 0)
-- ----------------------------------------------------------------------------
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dwh;

INSERT INTO dwh.dim_tiempo (sk_dim_tiempo, fecha_completa, dia, mes, annio)
VALUES (19000101, '1900-01-01', 1, 1, 1900)
ON CONFLICT (sk_dim_tiempo) DO NOTHING;

INSERT INTO dwh.dim_tiempo (sk_dim_tiempo, fecha_completa, dia, mes, annio)
SELECT
    TO_CHAR(fecha, 'YYYYMMDD')::INTEGER AS sk_dim_tiempo,
    fecha::DATE AS fecha_completa,
    EXTRACT(DAY FROM fecha)::INTEGER AS dia,
    EXTRACT(MONTH FROM fecha)::INTEGER AS mes,
    EXTRACT(YEAR FROM fecha)::INTEGER AS annio
FROM generate_series('2014-01-01'::DATE, '2014-12-31'::DATE, '1 day'::INTERVAL) AS fecha
ON CONFLICT (sk_dim_tiempo) DO NOTHING;

INSERT INTO dwh.dim_poliza (sk_dim_poliza, nro_poliza, empresa, tipo_poliza, hospitalizacion, cirugia, maternidad, radiografias, examenes, ambulancia, cobertura, aprobada)
VALUES
    (-1, -1, 'DESCONOCIDO', 'DESCONOCIDO', FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 0.00, FALSE),
    (0,   0, 'NO APLICA',   'NO APLICA',   FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, 0.00, FALSE)
ON CONFLICT (sk_dim_poliza) DO NOTHING;

INSERT INTO dwh.dim_area (sk_dim_area, id_area, piso, pasillo, id_especialidad, descripcion_especialidad)
VALUES
    (-1, -1, -1, -1, -1, 'DESCONOCIDO'),
    (0,   0,  0,  0,  0, 'NO APLICA')
ON CONFLICT (sk_dim_area) DO NOTHING;

INSERT INTO dwh.dim_tipo_servicio (sk_dim_tipo_servicio, cod_tipo_servicio, descripcion_tipo_servicio)
VALUES
    (-1, -1, 'DESCONOCIDO'),
    (0,   0, 'NO APLICA')
ON CONFLICT (sk_dim_tipo_servicio) DO NOTHING;

INSERT INTO dwh.dim_estado_factura (sk_dim_estado_factura, cod_estado_factura, descripcion_estado_factura)
VALUES
    (-1, -1, 'DESCONOCIDO'),
    (0,   0, 'NO APLICA')
ON CONFLICT (sk_dim_estado_factura) DO NOTHING;

INSERT INTO dwh.dim_historia_medica (sk_dim_historia_medica, nro_historia, peso_actual, peso_ideal, tension, fumador, prob_respiratorio)
VALUES
    (-1, -1, 0.00, 0.00, 'DESCONOCIDO', FALSE, FALSE),
    (0,   0, 0.00, 0.00, 'NO APLICA',   FALSE, FALSE)
ON CONFLICT (sk_dim_historia_medica) DO NOTHING;

INSERT INTO dwh.dim_paciente (sk_dim_paciente, cedula, nombre, apellido, fecha_nacimiento, tipo_sangre, sexo_id, descripcion_sexo, edo_civil_id, descrip_edo_civil, nacionalidad, hipertenso, artritis, osteoporosis, diabetes)
VALUES
    (-1, -1, 'DESCONOCIDO', 'DESCONOCIDO', '1900-01-01', 'N/D', -1, 'N/D', -1, 'DESCONOCIDO', 'DESCONOCIDO', FALSE, FALSE, FALSE, FALSE),
    (0,   0, 'NO APLICA',   'NO APLICA',   '1900-01-01', 'N/A',  0, 'N/A',  0, 'NO APLICA',   'NO APLICA',   FALSE, FALSE, FALSE, FALSE)
ON CONFLICT (sk_dim_paciente) DO NOTHING;

INSERT INTO dwh.dim_personal_sanit (sk_dim_personal_sanit, ci_personal, nombre, apellido, funcion, area_id, sexo_id, descripcion_sexo, edo_civil_id, descrip_edo_civil, nacionalidad, piso, pasillo, id_especialidad, descripcion_especialidad)
VALUES
    (-1, -1, 'DESCONOCIDO', 'DESCONOCIDO', 'DESCONOCIDO', -1, -1, 'N/D', -1, 'DESCONOCIDO', 'DESCONOCIDO', -1, -1, -1, 'DESCONOCIDO'),
    (0,   0, 'NO APLICA',   'NO APLICA',   'NO APLICA',    0,  0, 'N/A',  0, 'NO APLICA',   'NO APLICA',    0,  0,  0, 'NO APLICA')
ON CONFLICT (sk_dim_personal_sanit) DO NOTHING;

INSERT INTO dwh.dim_riesgo (sk_dim_riesgo, cod_riesgo, descripcion_riesgo)
VALUES
    (-1, -1, 'DESCONOCIDO'),
    (0,   0, 'NO APLICA')
ON CONFLICT (sk_dim_riesgo) DO NOTHING;

INSERT INTO dwh.dim_intervencion (sk_dim_intervencion, id_intervencion, descripcion_intervencion, tipo_intervencion)
VALUES
    (-1, -1, 'DESCONOCIDO', 'N/D'),
    (0,   0, 'NO APLICA',   'N/A')
ON CONFLICT (sk_dim_intervencion) DO NOTHING;

INSERT INTO dwh.dim_medico (sk_dim_medico, cedula, cod_colegio_medicos, nombre, apellido, fecha_nacimiento, fecha_contratacion, sexo_id, descripcion_sexo, edo_civil_id, descrip_edo_civil, anos_exper, id_area, piso, pasillo)
VALUES
    (-1, -1, -1, 'DESCONOCIDO', 'DESCONOCIDO', '1900-01-01', '1900-01-01', -1, 'N/D', -1, 'DESCONOCIDO', 0, -1, -1, -1),
    (0,   0,  0, 'NO APLICA',   'NO APLICA',   '1900-01-01', '1900-01-01',  0, 'N/A',  0, 'NO APLICA',   0,  0,  0,  0)
ON CONFLICT (sk_dim_medico) DO NOTHING;

INSERT INTO dwh.dim_diagnostico (sk_dim_diagnostico, id_diagnostico, descripcion_diagnostico, tipo_diagnostico, costo)
VALUES
    (-1, -1, 'DESCONOCIDO', 'N/D', 0.00),
    (0,   0, 'NO APLICA',   'N/A', 0.00)
ON CONFLICT (sk_dim_diagnostico) DO NOTHING;

INSERT INTO dwh.dim_tratamiento (sk_dim_tratamiento, id_tratamiento, descripcion_tratamiento, costo)
VALUES
    (-1, -1, 'DESCONOCIDO', 0.00),
    (0,   0, 'NO APLICA',   0.00)
ON CONFLICT (sk_dim_tratamiento) DO NOTHING;

INSERT INTO dwh.dim_proveedor (sk_dim_proveedor, id_proveedor, nombre, rif, telefono, tipo_proveedor_id, descripcion_tipo_provee, edo_civil_id, descrip_edo_civil, ciudad_id, nombre_ciudad, direccion, tipo_proveedor, descrip_tipo, id_estado, descrip_estado)
VALUES
    (-1, -1, 'DESCONOCIDO', 'N/D', 'N/D', -1, 'DESCONOCIDO', -1, 'DESCONOCIDO', -1, 'DESCONOCIDO', 'DESCONOCIDO', -1, 'DESCONOCIDO', -1, 'DESCONOCIDO'),
    (0,   0, 'NO APLICA',   'N/A', 'N/A',  0, 'NO APLICA',    0, 'NO APLICA',    0, 'NO APLICA',   'NO APLICA',    0, 'NO APLICA',    0, 'NO APLICA')
ON CONFLICT (sk_dim_proveedor) DO NOTHING;

INSERT INTO dwh.dim_medicamento (sk_dim_medicamento, sk_dim_proveedor, id_medicina, nombre_medicina, presentacion, posologia, efectos_secundarios, id_proveedor)
VALUES
    (-1, -1, -1, 'DESCONOCIDO', 'DESCONOCIDO', 'DESCONOCIDO', 'DESCONOCIDO', -1),
    (0,   0,  0, 'NO APLICA',   'NO APLICA',   'NO APLICA',   'NO APLICA',    0)
ON CONFLICT (sk_dim_medicamento) DO NOTHING;

INSERT INTO dwh.dim_registro_epidemiologico (sk_dim_registro_epidemiologico, num_registroe, cantidad_habi, enfermedad, cant_casos, situacion_actual)
VALUES
    (-1, -1, 0, 'DESCONOCIDO', 0, 'DESCONOCIDO'),
    (0,   0, 0, 'NO APLICA',   0, 'NO APLICA')
ON CONFLICT (sk_dim_registro_epidemiologico) DO NOTHING;


-- ----------------------------------------------------------------------------
-- 2. EXTENSIÓN DE STAGING (Cardinalidad real + Indicadores 3, 4, 5, 7 y 8)
-- ----------------------------------------------------------------------------
ALTER TABLE staging.stg_facturacion
    ADD COLUMN IF NOT EXISTS numero_factura VARCHAR(30),
    ADD COLUMN IF NOT EXISTS tipo_pagador VARCHAR(30),
    ADD COLUMN IF NOT EXISTS monto_egreso VARCHAR(30),
    ADD COLUMN IF NOT EXISTS monto_cobrado VARCHAR(30),
    ADD COLUMN IF NOT EXISTS monto_pendiente VARCHAR(30),
    ADD COLUMN IF NOT EXISTS monto_cubierto_seguro VARCHAR(30),
    ADD COLUMN IF NOT EXISTS fecha_pago VARCHAR(30),
    ADD COLUMN IF NOT EXISTS fecha_vencimiento VARCHAR(30);

ALTER TABLE staging.stg_intervencion
    ADD COLUMN IF NOT EXISTS id_interv_realizada VARCHAR(30),
    ADD COLUMN IF NOT EXISTS nro_poliza VARCHAR(30);

ALTER TABLE staging.stg_diagnostico
    ADD COLUMN IF NOT EXISTS id_diag_realizado VARCHAR(30);

ALTER TABLE staging.stg_tratamiento
    ADD COLUMN IF NOT EXISTS id_prescripcion VARCHAR(30);

-- Tablas de Staging para detalle N:M (H-04) y Efectos Secundarios (Ind. 3)
DROP TABLE IF EXISTS staging.stg_intervencion_medico CASCADE;
CREATE TABLE staging.stg_intervencion_medico (
    id_interv_realizada VARCHAR(30),
    cedula_medico VARCHAR(30),
    rol VARCHAR(30),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_intervencion_personal CASCADE;
CREATE TABLE staging.stg_intervencion_personal (
    id_interv_realizada VARCHAR(30),
    ci_personal VARCHAR(30),
    orden VARCHAR(10),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_tratamiento_medicamento CASCADE;
CREATE TABLE staging.stg_tratamiento_medicamento (
    id_prescripcion VARCHAR(30),
    id_tratamiento VARCHAR(30),
    id_medicina VARCHAR(30),
    dosis VARCHAR(100),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_efecto_secundario CASCADE;
CREATE TABLE staging.stg_efecto_secundario (
    id_registro_efecto VARCHAR(30),
    id_medicina VARCHAR(30),
    cedula_paciente VARCHAR(30),
    fecha_reporte VARCHAR(30),
    severidad VARCHAR(30),
    descripcion_efecto VARCHAR(150),
    fecha_actualizacion TIMESTAMP,
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ----------------------------------------------------------------------------
-- 3. EXTENSIÓN DE DIMENSIONES (Indicadores 7 y 8)
-- ----------------------------------------------------------------------------
-- Ind. 7: Vincular póliza con paciente para evaluar cobertura total vs siniestros
ALTER TABLE dwh.dim_poliza
    ADD COLUMN IF NOT EXISTS cedula_paciente INTEGER,
    ADD COLUMN IF NOT EXISTS sk_dim_paciente INTEGER DEFAULT -1 REFERENCES dwh.dim_paciente(sk_dim_paciente);

-- Ind. 8: Vincular historia médica con paciente, fecha y presión sistólica/diastólica numérica
ALTER TABLE dwh.dim_historia_medica
    ADD COLUMN IF NOT EXISTS cedula_paciente INTEGER,
    ADD COLUMN IF NOT EXISTS sk_dim_paciente INTEGER DEFAULT -1 REFERENCES dwh.dim_paciente(sk_dim_paciente),
    ADD COLUMN IF NOT EXISTS sk_dim_fecha_historia INTEGER DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    ADD COLUMN IF NOT EXISTS presion_sistolica INTEGER,
    ADD COLUMN IF NOT EXISTS presion_diastolica INTEGER,
    ADD COLUMN IF NOT EXISTS imc NUMERIC(5,2);


-- ----------------------------------------------------------------------------
-- 4. EXTENSIÓN DE HECHOS EXISTENTES (H-04 Grano limpio, H-08 Clave natural, Ind. 4, 5, 7)
-- ----------------------------------------------------------------------------
-- FACT_FACTURACION: Clave natural + campos financieros y de aging (Ind. 4, 5 y 7)
ALTER TABLE dwh.fact_facturacion
    ADD COLUMN IF NOT EXISTS numero_factura INTEGER,
    ADD COLUMN IF NOT EXISTS tipo_pagador VARCHAR(30),
    ADD COLUMN IF NOT EXISTS monto_egreso NUMERIC(14,2) DEFAULT 0.00,
    ADD COLUMN IF NOT EXISTS monto_cobrado NUMERIC(14,2) DEFAULT 0.00,
    ADD COLUMN IF NOT EXISTS monto_pendiente NUMERIC(14,2) DEFAULT 0.00,
    ADD COLUMN IF NOT EXISTS monto_cubierto_seguro NUMERIC(14,2) DEFAULT 0.00,
    ADD COLUMN IF NOT EXISTS sk_dim_fecha_pago INTEGER DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    ADD COLUMN IF NOT EXISTS sk_dim_fecha_vencimiento INTEGER DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo);

-- FACT_DIAGNOSTICO: Identificador único de evento para cargas incrementales (H-08)
ALTER TABLE dwh.fact_diagnostico
    ADD COLUMN IF NOT EXISTS id_diag_realizado INTEGER;

-- FACT_INTERVENCION: Grano 1 fila por intervención realizada (evita duplicar costos/duración)
DROP TABLE IF EXISTS dwh.fact_intervencion CASCADE;
CREATE TABLE dwh.fact_intervencion (
    sk_fact_intervencion SERIAL PRIMARY KEY,
    id_interv_realizada INTEGER UNIQUE,
    sk_dim_medico INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_medico(sk_dim_medico),
    sk_dim_paciente INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_intervencion INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_intervencion(sk_dim_intervencion),
    sk_dim_personal_sanit_prim INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_personal_sanit(sk_dim_personal_sanit),
    sk_dim_personal_sanit_secun INTEGER NOT NULL DEFAULT 0 REFERENCES dwh.dim_personal_sanit(sk_dim_personal_sanit),
    sk_dim_fecha_practica INTEGER NOT NULL DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_riesgo INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_riesgo(sk_dim_riesgo),
    sk_dim_poliza INTEGER NOT NULL DEFAULT 0 REFERENCES dwh.dim_poliza(sk_dim_poliza),
    gastos_equipos NUMERIC(14,2) DEFAULT 0.00,
    costo NUMERIC(14,2) DEFAULT 0.00,
    honorario_equipo NUMERIC(14,2) DEFAULT 0.00,
    duracion NUMERIC(8,2) DEFAULT 0.00
);

-- FACT_TRATAMIENTO: Grano 1 fila por prescripción (conserva cant_dias = 2.532 sin fan-out)
DROP TABLE IF EXISTS dwh.fact_tratamiento CASCADE;
CREATE TABLE dwh.fact_tratamiento (
    sk_fact_tratamiento SERIAL PRIMARY KEY,
    id_prescripcion INTEGER UNIQUE,
    sk_dim_medicamento INTEGER NOT NULL DEFAULT 0 REFERENCES dwh.dim_medicamento(sk_dim_medicamento),
    sk_dim_tratamiento INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_tratamiento(sk_dim_tratamiento),
    sk_dim_fecha_inicio INTEGER NOT NULL DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_fecha_fin INTEGER NOT NULL DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_medico INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_medico(sk_dim_medico),
    sk_dim_paciente INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_fecha_elaboracion_pres INTEGER NOT NULL DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    cant_dias INTEGER DEFAULT 0,
    numero_ingreso INTEGER NOT NULL DEFAULT 0
);


-- ----------------------------------------------------------------------------
-- 5. NUEVAS TABLAS DE HECHOS (Indicador 3 e Indicador 6)
-- ----------------------------------------------------------------------------
-- Ind. 3: Eventos reales de efectos secundarios por medicamento/laboratorio
DROP TABLE IF EXISTS dwh.fact_efecto_secundario CASCADE;
CREATE TABLE dwh.fact_efecto_secundario (
    sk_fact_efecto SERIAL PRIMARY KEY,
    id_registro_efecto INTEGER UNIQUE,
    sk_dim_medicamento INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_medicamento(sk_dim_medicamento),
    sk_dim_paciente INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_fecha_reporte INTEGER NOT NULL DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    severidad VARCHAR(30),
    descripcion_efecto VARCHAR(150),
    cant_eventos INTEGER NOT NULL DEFAULT 1
);

-- Ind. 6: Hechos epidemiológicos por estado y fecha (cruce con diagnósticos hospitalarios)
DROP TABLE IF EXISTS dwh.fact_epidemiologia CASCADE;
CREATE TABLE dwh.fact_epidemiologia (
    sk_fact_epidemiologia SERIAL PRIMARY KEY,
    num_registroe INTEGER UNIQUE,
    sk_dim_registro_epidemiologico INTEGER NOT NULL DEFAULT -1 REFERENCES dwh.dim_registro_epidemiologico(sk_dim_registro_epidemiologico),
    sk_dim_fecha_registro INTEGER NOT NULL DEFAULT 19000101 REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    estado VARCHAR(60),
    enfermedad VARCHAR(60),
    situacion_actual VARCHAR(30),
    cantidad_habi INTEGER DEFAULT 0,
    cant_casos INTEGER DEFAULT 0
);


-- ----------------------------------------------------------------------------
-- 6. TABLAS PUENTE PARA CARDINALIDAD N:M (H-04)
-- ----------------------------------------------------------------------------
-- Puente 1: Múltiples médicos por intervención (permite cruzar áreas sin duplicar costos)
DROP TABLE IF EXISTS dwh.bridge_intervencion_medico CASCADE;
CREATE TABLE dwh.bridge_intervencion_medico (
    sk_fact_intervencion INTEGER NOT NULL REFERENCES dwh.fact_intervencion(sk_fact_intervencion) ON DELETE CASCADE,
    sk_dim_medico INTEGER NOT NULL REFERENCES dwh.dim_medico(sk_dim_medico),
    rol VARCHAR(30),
    peso NUMERIC(6,4) NOT NULL DEFAULT 1.0000, -- 1.0 si es 1 médico; 0.5 si son 2 médicos
    PRIMARY KEY (sk_fact_intervencion, sk_dim_medico)
);

-- Puente 2: De 1 a 3 miembros del personal sanitario por intervención
DROP TABLE IF EXISTS dwh.bridge_intervencion_personal CASCADE;
CREATE TABLE dwh.bridge_intervencion_personal (
    sk_fact_intervencion INTEGER NOT NULL REFERENCES dwh.fact_intervencion(sk_fact_intervencion) ON DELETE CASCADE,
    sk_dim_personal_sanit INTEGER NOT NULL REFERENCES dwh.dim_personal_sanit(sk_dim_personal_sanit),
    orden INTEGER DEFAULT 1,
    peso NUMERIC(6,4) NOT NULL DEFAULT 1.0000, -- 1/N según cantidad de personal asignado
    PRIMARY KEY (sk_fact_intervencion, sk_dim_personal_sanit)
);

-- Puente 3: Múltiples medicamentos por prescripción (211 filas sin inflar cant_dias)
DROP TABLE IF EXISTS dwh.bridge_tratamiento_medicamento CASCADE;
CREATE TABLE dwh.bridge_tratamiento_medicamento (
    sk_fact_tratamiento INTEGER NOT NULL REFERENCES dwh.fact_tratamiento(sk_fact_tratamiento) ON DELETE CASCADE,
    sk_dim_medicamento INTEGER NOT NULL REFERENCES dwh.dim_medicamento(sk_dim_medicamento),
    dosis VARCHAR(100),
    peso NUMERIC(6,4) NOT NULL DEFAULT 1.0000,
    PRIMARY KEY (sk_fact_tratamiento, sk_dim_medicamento)
);


-- ----------------------------------------------------------------------------
-- 7. UNICIDAD EN CLAVES NATURALES (H-07, H-08) E ÍNDICES DE DASHBOARD (H-09)
-- ----------------------------------------------------------------------------
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_paciente_cedula ON dwh.dim_paciente(cedula);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_medico_cedula ON dwh.dim_medico(cedula);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_personal_ci ON dwh.dim_personal_sanit(ci_personal);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_area_id ON dwh.dim_area(id_area);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_poliza_nro ON dwh.dim_poliza(nro_poliza);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_historia_nro ON dwh.dim_historia_medica(nro_historia);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_diagnostico_id ON dwh.dim_diagnostico(id_diagnostico);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_intervencion_id ON dwh.dim_intervencion(id_intervencion);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_tratamiento_id ON dwh.dim_tratamiento(id_tratamiento);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_medicamento_id ON dwh.dim_medicamento(id_medicina);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_proveedor_id ON dwh.dim_proveedor(id_proveedor);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_reg_epid_nro ON dwh.dim_registro_epidemiologico(num_registroe);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_tipo_serv_cod ON dwh.dim_tipo_servicio(cod_tipo_servicio);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_estado_fact_cod ON dwh.dim_estado_factura(cod_estado_factura);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dim_riesgo_cod ON dwh.dim_riesgo(cod_riesgo);

-- Clave natural única en fact_facturacion y fact_diagnostico (H-08)
CREATE UNIQUE INDEX IF NOT EXISTS uq_fact_facturacion_nro ON dwh.fact_facturacion(numero_factura);
CREATE UNIQUE INDEX IF NOT EXISTS uq_fact_diagnostico_id ON dwh.fact_diagnostico(id_diag_realizado);

-- Índices adicionales para rutas de consulta del Dashboard (H-09)
CREATE INDEX IF NOT EXISTS idx_fact_fact_hist_inicio ON dwh.fact_facturacion(sk_dim_fecha_historia_medica, sk_fecha_inicio);
CREATE INDEX IF NOT EXISTS idx_fact_fact_pago ON dwh.fact_facturacion(sk_dim_fecha_pago);
CREATE INDEX IF NOT EXISTS idx_fact_interv_pac_int ON dwh.fact_intervencion(sk_dim_paciente, sk_dim_intervencion);
CREATE INDEX IF NOT EXISTS idx_fact_interv_poliza ON dwh.fact_intervencion(sk_dim_poliza);
CREATE INDEX IF NOT EXISTS idx_fact_diag_pac_diag ON dwh.fact_diagnostico(sk_dim_paciente, sk_dim_diagnostico);
CREATE INDEX IF NOT EXISTS idx_fact_trat_pac_trat ON dwh.fact_tratamiento(sk_dim_paciente, sk_dim_tratamiento);
CREATE INDEX IF NOT EXISTS idx_fact_efecto_med_fecha ON dwh.fact_efecto_secundario(sk_dim_medicamento, sk_dim_fecha_reporte);
CREATE INDEX IF NOT EXISTS idx_fact_epid_fecha_est ON dwh.fact_epidemiologia(sk_dim_fecha_registro, estado);