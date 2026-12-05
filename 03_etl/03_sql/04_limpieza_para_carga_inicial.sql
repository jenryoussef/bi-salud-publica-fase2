-- ============================================================================
-- SCRIPT: 04_limpieza_para_carga_inicial.sql
--
-- ADVERTENCIA: este script borra las filas de negocio del DWH para poder
-- ejecutar una carga inicial limpia. NO lo ejecutes después de una carga
-- exitosa salvo que quieras volver a cargar todo desde cero.
--
-- Conserva:
--   - dwh.dim_tiempo (6.210 filas)
--   - los miembros -1 y 0 de todas las dimensiones
--
-- No borra staging. Para limpiar staging usa el job de extracción.
-- ============================================================================

BEGIN;

-- 1. Puentes (referencian a los hechos)
DELETE FROM dwh.bridge_tratamiento_medicamento;
DELETE FROM dwh.bridge_intervencion_personal;
DELETE FROM dwh.bridge_intervencion_medico;

-- 2. Hechos (referencian a las dimensiones)
DELETE FROM dwh.fact_epidemiologia;
DELETE FROM dwh.fact_efecto_secundario;
DELETE FROM dwh.fact_tratamiento;
DELETE FROM dwh.fact_diagnostico;
DELETE FROM dwh.fact_intervencion;
DELETE FROM dwh.fact_facturacion;

-- 3. Dimensiones que dependen de otras dimensiones
DELETE FROM dwh.dim_medicamento       WHERE sk_dim_medicamento       > 0;
DELETE FROM dwh.dim_poliza            WHERE sk_dim_poliza            > 0;
DELETE FROM dwh.dim_historia_medica   WHERE sk_dim_historia_medica   > 0;

-- 4. Dimensiones independientes
DELETE FROM dwh.dim_registro_epidemiologico WHERE sk_dim_registro_epidemiologico > 0;
DELETE FROM dwh.dim_paciente          WHERE sk_dim_paciente          > 0;
DELETE FROM dwh.dim_medico            WHERE sk_dim_medico            > 0;
DELETE FROM dwh.dim_personal_sanit    WHERE sk_dim_personal_sanit    > 0;
DELETE FROM dwh.dim_area              WHERE sk_dim_area              > 0;
DELETE FROM dwh.dim_diagnostico       WHERE sk_dim_diagnostico       > 0;
DELETE FROM dwh.dim_intervencion      WHERE sk_dim_intervencion      > 0;
DELETE FROM dwh.dim_tratamiento       WHERE sk_dim_tratamiento       > 0;
DELETE FROM dwh.dim_riesgo            WHERE sk_dim_riesgo            > 0;
DELETE FROM dwh.dim_tipo_servicio     WHERE sk_dim_tipo_servicio     > 0;
DELETE FROM dwh.dim_estado_factura    WHERE sk_dim_estado_factura    > 0;
DELETE FROM dwh.dim_proveedor         WHERE sk_dim_proveedor         > 0;

COMMIT;

-- Verificación: los especiales deben seguir ahí y dim_tiempo intacta.
SELECT 'dim_tiempo' AS tabla, count(*) AS filas FROM dwh.dim_tiempo
UNION ALL
SELECT 'dim_paciente_especiales', count(*) FROM dwh.dim_paciente WHERE sk_dim_paciente IN (-1, 0)
UNION ALL
SELECT 'dim_medico_especiales', count(*) FROM dwh.dim_medico WHERE sk_dim_medico IN (-1, 0)
UNION ALL
SELECT 'dim_poliza_especiales', count(*) FROM dwh.dim_poliza WHERE sk_dim_poliza IN (-1, 0)
UNION ALL
SELECT 'dim_historia_especiales', count(*) FROM dwh.dim_historia_medica WHERE sk_dim_historia_medica IN (-1, 0);
