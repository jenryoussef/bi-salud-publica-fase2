-- ============================================================================
-- SCRIPT: 04_poblar_miembros_desconocidos.sql
-- DESCRIPCION: Crea los miembros -1 (DESCONOCIDO) y 0 (NO APLICA) en todas
--              las dimensiones. Esto permite cargar hechos cuyas claves
--              naturales no existen en la fuente, por ejemplo:
--                - facturas de pacientes sin poliza o sin historia medica;
--                - intervenciones sin segundo personal sanitario;
--                - facturas sin area identificable.
--
-- ORDEN DE EJECUCION:
--   01_ddl_staging.sql
--   02_ddl_dwh.sql
--   03_poblar_dim_tiempo.sql
--   04_poblar_miembros_desconocidos.sql  (este script)
--   creacion_de_indices_para_dashboard.sql
--
-- Es idempotente: se puede ejecutar varias veces sin duplicar filas.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS dwh;

-- ----------------------------------------------------------------------------
-- 1. DIM_PROVEEDOR
--    Se inserta primero porque DIM_MEDICAMENTO tiene una FK hacia ella.
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_proveedor (
    sk_dim_proveedor, id_proveedor, nombre, rif, telefono,
    tipo_proveedor_id, descripcion_tipo_provee, edo_civil_id,
    descrip_edo_civil, ciudad_id, nombre_ciudad, direccion,
    tipo_proveedor, descrip_tipo, id_estado, descrip_estado
)
VALUES
    (-1, NULL, 'DESCONOCIDO', NULL, NULL,
     NULL, 'DESCONOCIDO', NULL,
     'DESCONOCIDO', NULL, 'DESCONOCIDO', NULL,
     NULL, 'DESCONOCIDO', NULL, 'DESCONOCIDO'),
    (0, NULL, 'NO APLICA', NULL, NULL,
     NULL, 'NO APLICA', NULL,
     'NO APLICA', NULL, 'NO APLICA', NULL,
     NULL, 'NO APLICA', NULL, 'NO APLICA')
ON CONFLICT (sk_dim_proveedor) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 2. DIM_MEDICAMENTO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_medicamento (
    sk_dim_medicamento, sk_dim_proveedor, id_medicina, nombre_medicina,
    presentacion, posologia, efectos_secundarios, id_proveedor
)
VALUES
    (-1, -1, NULL, 'DESCONOCIDO', NULL, NULL, NULL, NULL),
    (0, 0, NULL, 'NO APLICA', NULL, NULL, NULL, NULL)
ON CONFLICT (sk_dim_medicamento) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 3. DIM_POLIZA
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_poliza (
    sk_dim_poliza, nro_poliza, empresa, tipo_poliza, hospitalizacion,
    cirugia, maternidad, radiografias, examenes, ambulancia, cobertura, aprobada
)
VALUES
    (-1, NULL, 'DESCONOCIDO', 'DESCONOCIDO', NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL),
    (0, NULL, 'NO APLICA', 'NO APLICA', NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL)
ON CONFLICT (sk_dim_poliza) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 4. DIM_AREA
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_area (
    sk_dim_area, id_area, piso, pasillo, id_especialidad, descripcion_especialidad
)
VALUES
    (-1, NULL, NULL, NULL, NULL, 'DESCONOCIDO'),
    (0, NULL, NULL, NULL, NULL, 'NO APLICA')
ON CONFLICT (sk_dim_area) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 5. DIM_TIPO_SERVICIO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_tipo_servicio (
    sk_dim_tipo_servicio, cod_tipo_servicio, descripcion_tipo_servicio
)
VALUES
    (-1, NULL, 'DESCONOCIDO'),
    (0, NULL, 'NO APLICA')
ON CONFLICT (sk_dim_tipo_servicio) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 6. DIM_ESTADO_FACTURA
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_estado_factura (
    sk_dim_estado_factura, cod_estado_factura, descripcion_estado_factura
)
VALUES
    (-1, NULL, 'DESCONOCIDO'),
    (0, NULL, 'NO APLICA')
ON CONFLICT (sk_dim_estado_factura) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 7. DIM_HISTORIA_MEDICA
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_historia_medica (
    sk_dim_historia_medica, nro_historia, peso_actual, peso_ideal,
    tension, fumador, prob_respiratorio
)
VALUES
    (-1, NULL, NULL, NULL, NULL, NULL, NULL),
    (0, NULL, NULL, NULL, NULL, NULL, NULL)
ON CONFLICT (sk_dim_historia_medica) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 8. DIM_PACIENTE
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_paciente (
    sk_dim_paciente, cedula, nombre, apellido, fecha_nacimiento, tipo_sangre,
    sexo_id, descripcion_sexo, edo_civil_id, descrip_edo_civil, nacionalidad,
    hipertenso, artritis, osteoporosis, diabetes
)
VALUES
    (-1, NULL, 'DESCONOCIDO', 'DESCONOCIDO', NULL, NULL,
     NULL, 'SIN DATO', NULL, 'DESCONOCIDO', 'DESCONOCIDO',
     NULL, NULL, NULL, NULL),
    (0, NULL, 'NO APLICA', 'NO APLICA', NULL, NULL,
     NULL, 'NO APLICA', NULL, 'NO APLICA', 'NO APLICA',
     NULL, NULL, NULL, NULL)
ON CONFLICT (sk_dim_paciente) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 9. DIM_PERSONAL_SANIT
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_personal_sanit (
    sk_dim_personal_sanit, ci_personal, nombre, apellido, funcion, area_id,
    sexo_id, descripcion_sexo, edo_civil_id, descrip_edo_civil, nacionalidad,
    piso, pasillo, id_especialidad, descripcion_especialidad
)
VALUES
    (-1, NULL, 'DESCONOCIDO', 'DESCONOCIDO', 'DESCONOCIDO', NULL,
     NULL, 'SIN DATO', NULL, 'DESCONOCIDO', 'DESCONOCIDO',
     NULL, NULL, NULL, 'DESCONOCIDO'),
    (0, NULL, 'NO APLICA', 'NO APLICA', 'NO APLICA', NULL,
     NULL, 'NO APLICA', NULL, 'NO APLICA', 'NO APLICA',
     NULL, NULL, NULL, 'NO APLICA')
ON CONFLICT (sk_dim_personal_sanit) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 10. DIM_RIESGO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_riesgo (
    sk_dim_riesgo, cod_riesgo, descripcion_riesgo
)
VALUES
    (-1, NULL, 'DESCONOCIDO'),
    (0, NULL, 'NO APLICA')
ON CONFLICT (sk_dim_riesgo) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 11. DIM_INTERVENCION
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_intervencion (
    sk_dim_intervencion, id_intervencion, descripcion_intervencion, tipo_intervencion
)
VALUES
    (-1, NULL, 'DESCONOCIDO', 'DESCONOCIDO'),
    (0, NULL, 'NO APLICA', 'NO APLICA')
ON CONFLICT (sk_dim_intervencion) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 12. DIM_MEDICO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_medico (
    sk_dim_medico, cedula, cod_colegio_medicos, nombre, apellido,
    fecha_nacimiento, fecha_contratacion, sexo_id, descripcion_sexo,
    edo_civil_id, descrip_edo_civil, anos_exper, id_area, piso, pasillo
)
VALUES
    (-1, NULL, NULL, 'DESCONOCIDO', 'DESCONOCIDO',
     NULL, NULL, NULL, 'SIN DATO',
     NULL, 'DESCONOCIDO', NULL, NULL, NULL, NULL),
    (0, NULL, NULL, 'NO APLICA', 'NO APLICA',
     NULL, NULL, NULL, 'NO APLICA',
     NULL, 'NO APLICA', NULL, NULL, NULL, NULL)
ON CONFLICT (sk_dim_medico) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 13. DIM_DIAGNOSTICO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_diagnostico (
    sk_dim_diagnostico, id_diagnostico, descripcion_diagnostico,
    tipo_diagnostico, costo
)
VALUES
    (-1, NULL, 'DESCONOCIDO', 'DESCONOCIDO', NULL),
    (0, NULL, 'NO APLICA', 'NO APLICA', NULL)
ON CONFLICT (sk_dim_diagnostico) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 14. DIM_TRATAMIENTO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_tratamiento (
    sk_dim_tratamiento, id_tratamiento, descripcion_tratamiento, costo
)
VALUES
    (-1, NULL, 'DESCONOCIDO', NULL),
    (0, NULL, 'NO APLICA', NULL)
ON CONFLICT (sk_dim_tratamiento) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 15. DIM_REGISTRO_EPIDEMIOLOGICO
-- ----------------------------------------------------------------------------
INSERT INTO dwh.dim_registro_epidemiologico (
    sk_dim_registro_epidemiologico, num_registroe, cantidad_habi,
    enfermedad, cant_casos, situacion_actual
)
VALUES
    (-1, NULL, NULL, 'DESCONOCIDO', NULL, NULL),
    (0, NULL, NULL, 'NO APLICA', NULL, NULL)
ON CONFLICT (sk_dim_registro_epidemiologico) DO NOTHING;

-- ----------------------------------------------------------------------------
-- DIM_TIEMPO: el miembro desconocido es 19000101 y se crea en
-- 03_poblar_dim_tiempo.sql. No se inserta aquí para no duplicar la fecha
-- comodín.
-- ----------------------------------------------------------------------------

-- Verificación rápida: cada dimensión debe tener sus dos miembros especiales.
-- dim_tiempo solo tiene el comodín 19000101, creado en 03_poblar_dim_tiempo.sql.
SELECT 'dim_poliza' AS dimension,
       COUNT(*) FILTER (WHERE sk_dim_poliza IN (-1, 0)) AS miembros
FROM dwh.dim_poliza
UNION ALL
SELECT 'dim_area', COUNT(*) FILTER (WHERE sk_dim_area IN (-1, 0))
FROM dwh.dim_area
UNION ALL
SELECT 'dim_tipo_servicio', COUNT(*) FILTER (WHERE sk_dim_tipo_servicio IN (-1, 0))
FROM dwh.dim_tipo_servicio
UNION ALL
SELECT 'dim_estado_factura', COUNT(*) FILTER (WHERE sk_dim_estado_factura IN (-1, 0))
FROM dwh.dim_estado_factura
UNION ALL
SELECT 'dim_historia_medica', COUNT(*) FILTER (WHERE sk_dim_historia_medica IN (-1, 0))
FROM dwh.dim_historia_medica
UNION ALL
SELECT 'dim_paciente', COUNT(*) FILTER (WHERE sk_dim_paciente IN (-1, 0))
FROM dwh.dim_paciente
UNION ALL
SELECT 'dim_personal_sanit', COUNT(*) FILTER (WHERE sk_dim_personal_sanit IN (-1, 0))
FROM dwh.dim_personal_sanit
UNION ALL
SELECT 'dim_riesgo', COUNT(*) FILTER (WHERE sk_dim_riesgo IN (-1, 0))
FROM dwh.dim_riesgo
UNION ALL
SELECT 'dim_intervencion', COUNT(*) FILTER (WHERE sk_dim_intervencion IN (-1, 0))
FROM dwh.dim_intervencion
UNION ALL
SELECT 'dim_medico', COUNT(*) FILTER (WHERE sk_dim_medico IN (-1, 0))
FROM dwh.dim_medico
UNION ALL
SELECT 'dim_diagnostico', COUNT(*) FILTER (WHERE sk_dim_diagnostico IN (-1, 0))
FROM dwh.dim_diagnostico
UNION ALL
SELECT 'dim_tratamiento', COUNT(*) FILTER (WHERE sk_dim_tratamiento IN (-1, 0))
FROM dwh.dim_tratamiento
UNION ALL
SELECT 'dim_proveedor', COUNT(*) FILTER (WHERE sk_dim_proveedor IN (-1, 0))
FROM dwh.dim_proveedor
UNION ALL
SELECT 'dim_medicamento', COUNT(*) FILTER (WHERE sk_dim_medicamento IN (-1, 0))
FROM dwh.dim_medicamento
UNION ALL
SELECT 'dim_registro_epidemiologico', COUNT(*) FILTER (WHERE sk_dim_registro_epidemiologico IN (-1, 0))
FROM dwh.dim_registro_epidemiologico
UNION ALL
SELECT 'dim_tiempo', COUNT(*) FILTER (WHERE sk_dim_tiempo = 19000101)
FROM dwh.dim_tiempo
ORDER BY 1;
