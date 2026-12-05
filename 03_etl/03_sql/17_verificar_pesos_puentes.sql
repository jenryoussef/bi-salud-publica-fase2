WITH pesos AS (
  SELECT 'intervencion_medico' AS puente, sk_fact_intervencion AS sk_hecho,
         sum(peso) AS peso_total
  FROM dwh.bridge_intervencion_medico GROUP BY sk_fact_intervencion
  UNION ALL
  SELECT 'intervencion_personal', sk_fact_intervencion, sum(peso)
  FROM dwh.bridge_intervencion_personal GROUP BY sk_fact_intervencion
  UNION ALL
  SELECT 'tratamiento_medicamento', sk_fact_tratamiento, sum(peso)
  FROM dwh.bridge_tratamiento_medicamento GROUP BY sk_fact_tratamiento
)
SELECT puente, count(*) AS hechos_con_puente, min(peso_total) AS minimo,
       max(peso_total) AS maximo,
       count(*) FILTER (WHERE abs(peso_total-1) > 0.0002) AS pesos_invalidos
FROM pesos GROUP BY puente ORDER BY puente;
