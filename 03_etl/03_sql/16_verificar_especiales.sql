SELECT 'dim_paciente' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_paciente WHERE sk_dim_paciente IN (-1,0)
UNION ALL
SELECT 'dim_medico' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_medico WHERE sk_dim_medico IN (-1,0)
UNION ALL
SELECT 'dim_personal_sanit' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_personal_sanit WHERE sk_dim_personal_sanit IN (-1,0)
UNION ALL
SELECT 'dim_area' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_area WHERE sk_dim_area IN (-1,0)
UNION ALL
SELECT 'dim_poliza' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_poliza WHERE sk_dim_poliza IN (-1,0)
UNION ALL
SELECT 'dim_historia_medica' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_historia_medica WHERE sk_dim_historia_medica IN (-1,0)
UNION ALL
SELECT 'dim_diagnostico' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_diagnostico WHERE sk_dim_diagnostico IN (-1,0)
UNION ALL
SELECT 'dim_intervencion' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_intervencion WHERE sk_dim_intervencion IN (-1,0)
UNION ALL
SELECT 'dim_tratamiento' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_tratamiento WHERE sk_dim_tratamiento IN (-1,0)
UNION ALL
SELECT 'dim_riesgo' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_riesgo WHERE sk_dim_riesgo IN (-1,0)
UNION ALL
SELECT 'dim_tipo_servicio' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_tipo_servicio WHERE sk_dim_tipo_servicio IN (-1,0)
UNION ALL
SELECT 'dim_estado_factura' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_estado_factura WHERE sk_dim_estado_factura IN (-1,0)
UNION ALL
SELECT 'dim_proveedor' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_proveedor WHERE sk_dim_proveedor IN (-1,0)
UNION ALL
SELECT 'dim_medicamento' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_medicamento WHERE sk_dim_medicamento IN (-1,0)
UNION ALL
SELECT 'dim_registro_epidemiologico' AS dimension, count(*) AS miembros_especiales FROM dwh.dim_registro_epidemiologico WHERE sk_dim_registro_epidemiologico IN (-1,0)
ORDER BY dimension;
