-- Cargar después de los hechos. Se conservan SK de hechos existentes en recargas.
-- Un peso por participante evita duplicar las métricas del hecho al analizar N:M.

WITH participantes AS (
  SELECT DISTINCT ON (nullif(trim(id_interv_realizada), '')::int,
                      nullif(trim(cedula_medico), '')::int)
    nullif(trim(id_interv_realizada), '')::int AS id_interv_realizada,
    nullif(trim(cedula_medico), '')::int AS cedula_medico,
    nullif(upper(trim(rol)), '') AS rol
  FROM staging.stg_intervencion_medico
  WHERE nullif(trim(id_interv_realizada), '') IS NOT NULL
    AND nullif(trim(cedula_medico), '') IS NOT NULL
  ORDER BY nullif(trim(id_interv_realizada), '')::int,
           nullif(trim(cedula_medico), '')::int, fecha_carga DESC NULLS LAST
), claves AS (
  SELECT f.sk_fact_intervencion, coalesce(m.sk_dim_medico, -1) AS sk_dim_medico,
         p.rol
  FROM participantes p
  JOIN dwh.fact_intervencion f ON f.id_interv_realizada = p.id_interv_realizada
  LEFT JOIN dwh.dim_medico m ON m.cedula = p.cedula_medico
), pesados AS (
  SELECT sk_fact_intervencion, sk_dim_medico, rol,
         round(1.0 / count(*) OVER (PARTITION BY sk_fact_intervencion), 4) AS peso
  FROM claves
)
INSERT INTO dwh.bridge_intervencion_medico
  (sk_fact_intervencion, sk_dim_medico, rol, peso)
SELECT sk_fact_intervencion, sk_dim_medico, rol, peso
FROM pesados
WHERE true
ON CONFLICT (sk_fact_intervencion, sk_dim_medico) DO UPDATE SET
  rol=EXCLUDED.rol, peso=EXCLUDED.peso;

WITH participantes AS (
  SELECT DISTINCT ON (nullif(trim(id_interv_realizada), '')::int,
                      nullif(trim(ci_personal), '')::int)
    nullif(trim(id_interv_realizada), '')::int AS id_interv_realizada,
    nullif(trim(ci_personal), '')::int AS ci_personal,
    coalesce(nullif(trim(orden), '')::int, 1) AS orden
  FROM staging.stg_intervencion_personal
  WHERE nullif(trim(id_interv_realizada), '') IS NOT NULL
    AND nullif(trim(ci_personal), '') IS NOT NULL
  ORDER BY nullif(trim(id_interv_realizada), '')::int,
           nullif(trim(ci_personal), '')::int, fecha_carga DESC NULLS LAST
), claves AS (
  SELECT f.sk_fact_intervencion, coalesce(ps.sk_dim_personal_sanit, -1) AS sk_dim_personal_sanit,
         p.orden
  FROM participantes p
  JOIN dwh.fact_intervencion f ON f.id_interv_realizada = p.id_interv_realizada
  LEFT JOIN dwh.dim_personal_sanit ps ON ps.ci_personal = p.ci_personal
), pesados AS (
  SELECT sk_fact_intervencion, sk_dim_personal_sanit, orden,
         round(1.0 / count(*) OVER (PARTITION BY sk_fact_intervencion), 4) AS peso
  FROM claves
)
INSERT INTO dwh.bridge_intervencion_personal
  (sk_fact_intervencion, sk_dim_personal_sanit, orden, peso)
SELECT sk_fact_intervencion, sk_dim_personal_sanit, orden, peso
FROM pesados
WHERE true
ON CONFLICT (sk_fact_intervencion, sk_dim_personal_sanit) DO UPDATE SET
  orden=EXCLUDED.orden, peso=EXCLUDED.peso;

WITH medicamentos AS (
  SELECT DISTINCT ON (nullif(trim(id_prescripcion), '')::int,
                      nullif(trim(id_medicina), '')::int)
    nullif(trim(id_prescripcion), '')::int AS id_prescripcion,
    nullif(trim(id_medicina), '')::int AS id_medicina,
    nullif(trim(dosis), '') AS dosis
  FROM staging.stg_tratamiento_medicamento
  WHERE nullif(trim(id_prescripcion), '') IS NOT NULL
    AND nullif(trim(id_medicina), '') IS NOT NULL
  ORDER BY nullif(trim(id_prescripcion), '')::int,
           nullif(trim(id_medicina), '')::int, fecha_carga DESC NULLS LAST
), claves AS (
  SELECT f.sk_fact_tratamiento, coalesce(m.sk_dim_medicamento, -1) AS sk_dim_medicamento,
         s.dosis
  FROM medicamentos s
  JOIN dwh.fact_tratamiento f ON f.id_prescripcion = s.id_prescripcion
  LEFT JOIN dwh.dim_medicamento m ON m.id_medicina = s.id_medicina
), pesados AS (
  SELECT sk_fact_tratamiento, sk_dim_medicamento, dosis,
         round(1.0 / count(*) OVER (PARTITION BY sk_fact_tratamiento), 4) AS peso
  FROM claves
)
INSERT INTO dwh.bridge_tratamiento_medicamento
  (sk_fact_tratamiento, sk_dim_medicamento, dosis, peso)
SELECT sk_fact_tratamiento, sk_dim_medicamento, dosis, peso
FROM pesados
WHERE true
ON CONFLICT (sk_fact_tratamiento, sk_dim_medicamento) DO UPDATE SET
  dosis=EXCLUDED.dosis, peso=EXCLUDED.peso;
