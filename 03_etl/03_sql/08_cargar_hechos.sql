-- Carga idempotente de hechos. Ejecutar después de trans_04_dimensiones.
-- Las fechas ausentes usan el miembro 19000101; claves requeridas no encontradas, -1;
-- relaciones opcionales sin dato, 0. Cada fuente se deduplica para tolerar staging acumulado.

INSERT INTO dwh.fact_facturacion (
  numero_factura, sk_dim_paciente, sk_dim_tipo_servicio, sk_dim_fecha_facturacion,
  sk_dim_poliza, sk_dim_estado_factura, sk_dim_fecha_historia_medica,
  sk_dim_historia_medica, sk_dim_area, sk_fecha_inicio, costo_bolivares,
  nro_poliza, dias_cubiertos_seguro, cant_dias, numero_cama, tipo_pagador,
  monto_egreso, monto_cobrado, monto_pendiente, monto_cubierto_seguro,
  sk_dim_fecha_pago, sk_dim_fecha_vencimiento
)
SELECT
  coalesce(nullif(trim(s.numero_factura), ''), nullif(trim(s.id_factura), ''))::int,
  coalesce(p.sk_dim_paciente, -1), coalesce(ts.sk_dim_tipo_servicio, -1),
  coalesce(tf.sk_dim_tiempo, 19000101),
  CASE WHEN nullif(trim(s.nro_poliza), '') IS NULL THEN 0 ELSE coalesce(pol.sk_dim_poliza, -1) END,
  coalesce(ef.sk_dim_estado_factura, -1),
  coalesce(th.sk_dim_tiempo, 19000101),
  CASE WHEN nullif(trim(s.nro_historia), '') IS NULL THEN 0 ELSE coalesce(h.sk_dim_historia_medica, -1) END,
  coalesce(a.sk_dim_area, -1), coalesce(ti.sk_dim_tiempo, 19000101),
  coalesce(nullif(replace(trim(s.costo_bolivares), ',', '.'), '')::numeric, 0),
  nullif(trim(s.nro_poliza), '')::int,
  coalesce(nullif(trim(s.dias_cubiertos_seguro), '')::int, 0),
  coalesce(nullif(trim(s.cant_dias), '')::int, 0),
  nullif(trim(s.numero_cama), '')::int,
  coalesce(nullif(upper(trim(s.tipo_pagador)), ''), 'DESCONOCIDO'),
  nullif(replace(trim(s.monto_egreso), ',', '.'), '')::numeric,
  coalesce(nullif(replace(trim(s.monto_cobrado), ',', '.'), '')::numeric, 0),
  coalesce(nullif(replace(trim(s.monto_pendiente), ',', '.'), '')::numeric, 0),
  coalesce(nullif(replace(trim(s.monto_cubierto_seguro), ',', '.'), '')::numeric, 0),
  coalesce(tp.sk_dim_tiempo, 19000101), coalesce(tv.sk_dim_tiempo, 19000101)
FROM (
  SELECT DISTINCT ON (coalesce(nullif(trim(numero_factura), ''), nullif(trim(id_factura), '')))
    * FROM staging.stg_facturacion
  WHERE coalesce(nullif(trim(numero_factura), ''), nullif(trim(id_factura), '')) IS NOT NULL
  ORDER BY coalesce(nullif(trim(numero_factura), ''), nullif(trim(id_factura), '')),
    fecha_actualizacion DESC NULLS LAST, fecha_carga DESC NULLS LAST
) s
LEFT JOIN dwh.dim_paciente p ON p.cedula = nullif(trim(s.cedula_paciente), '')::int
LEFT JOIN dwh.dim_tipo_servicio ts ON upper(trim(ts.descripcion_tipo_servicio)) = upper(trim(s.cod_tipo_servicio))
LEFT JOIN dwh.dim_tiempo tf ON tf.fecha_completa = left(nullif(trim(s.fecha_facturacion), ''), 10)::date
LEFT JOIN dwh.dim_poliza pol ON pol.nro_poliza = nullif(trim(s.nro_poliza), '')::int
LEFT JOIN dwh.dim_estado_factura ef ON upper(trim(ef.descripcion_estado_factura)) = upper(trim(s.cod_estado_factura))
LEFT JOIN dwh.dim_historia_medica h ON h.nro_historia = nullif(trim(s.nro_historia), '')::int
LEFT JOIN dwh.dim_tiempo th ON th.sk_dim_tiempo = h.sk_dim_fecha_historia
LEFT JOIN dwh.dim_area a ON a.id_area = nullif(trim(s.id_area), '')::int
LEFT JOIN dwh.dim_tiempo ti ON ti.fecha_completa = left(nullif(trim(s.fecha_inicio), ''), 10)::date
LEFT JOIN dwh.dim_tiempo tp ON tp.fecha_completa = left(nullif(trim(s.fecha_pago), ''), 10)::date
LEFT JOIN dwh.dim_tiempo tv ON tv.fecha_completa = left(nullif(trim(s.fecha_vencimiento), ''), 10)::date
WHERE true
ON CONFLICT (numero_factura) DO UPDATE SET
  sk_dim_paciente=EXCLUDED.sk_dim_paciente, sk_dim_tipo_servicio=EXCLUDED.sk_dim_tipo_servicio,
  sk_dim_fecha_facturacion=EXCLUDED.sk_dim_fecha_facturacion, sk_dim_poliza=EXCLUDED.sk_dim_poliza,
  sk_dim_estado_factura=EXCLUDED.sk_dim_estado_factura,
  sk_dim_fecha_historia_medica=EXCLUDED.sk_dim_fecha_historia_medica,
  sk_dim_historia_medica=EXCLUDED.sk_dim_historia_medica, sk_dim_area=EXCLUDED.sk_dim_area,
  sk_fecha_inicio=EXCLUDED.sk_fecha_inicio, costo_bolivares=EXCLUDED.costo_bolivares,
  nro_poliza=EXCLUDED.nro_poliza, dias_cubiertos_seguro=EXCLUDED.dias_cubiertos_seguro,
  cant_dias=EXCLUDED.cant_dias, numero_cama=EXCLUDED.numero_cama,
  tipo_pagador=EXCLUDED.tipo_pagador, monto_egreso=EXCLUDED.monto_egreso,
  monto_cobrado=EXCLUDED.monto_cobrado, monto_pendiente=EXCLUDED.monto_pendiente,
  monto_cubierto_seguro=EXCLUDED.monto_cubierto_seguro,
  sk_dim_fecha_pago=EXCLUDED.sk_dim_fecha_pago,
  sk_dim_fecha_vencimiento=EXCLUDED.sk_dim_fecha_vencimiento;

INSERT INTO dwh.fact_intervencion (
  id_interv_realizada, sk_dim_medico, sk_dim_paciente, sk_dim_intervencion,
  sk_dim_personal_sanit_prim, sk_dim_personal_sanit_secun, sk_dim_fecha_practica,
  sk_dim_riesgo, sk_dim_poliza, gastos_equipos, costo, honorario_equipo, duracion
)
SELECT
  coalesce(nullif(trim(s.id_interv_realizada), ''), nullif(trim(s.id_registro), ''))::int,
  coalesce(m.sk_dim_medico, -1), coalesce(p.sk_dim_paciente, -1),
  coalesce(i.sk_dim_intervencion, -1), coalesce(ps1.sk_dim_personal_sanit, -1),
  CASE WHEN nullif(trim(s.ci_personal_secun), '') IS NULL THEN 0 ELSE coalesce(ps2.sk_dim_personal_sanit, -1) END,
  coalesce(t.sk_dim_tiempo, 19000101), coalesce(r.sk_dim_riesgo, -1),
  CASE WHEN nullif(trim(s.nro_poliza), '') IS NULL THEN 0 ELSE coalesce(pol.sk_dim_poliza, -1) END,
  coalesce(nullif(replace(trim(s.gastos_equipos), ',', '.'), '')::numeric, 0),
  coalesce(nullif(replace(trim(s.costo), ',', '.'), '')::numeric, 0),
  coalesce(nullif(replace(trim(s.honorario_equipo), ',', '.'), '')::numeric, 0),
  coalesce(nullif(replace(trim(s.duracion), ',', '.'), '')::numeric, 0)
FROM (
  SELECT DISTINCT ON (coalesce(nullif(trim(id_interv_realizada), ''), nullif(trim(id_registro), '')))
    * FROM staging.stg_intervencion
  WHERE coalesce(nullif(trim(id_interv_realizada), ''), nullif(trim(id_registro), '')) IS NOT NULL
  ORDER BY coalesce(nullif(trim(id_interv_realizada), ''), nullif(trim(id_registro), '')),
    fecha_actualizacion DESC NULLS LAST, fecha_carga DESC NULLS LAST
) s
LEFT JOIN dwh.dim_medico m ON m.cedula = nullif(trim(s.cedula_medico), '')::int
LEFT JOIN dwh.dim_paciente p ON p.cedula = nullif(trim(s.cedula_paciente), '')::int
LEFT JOIN dwh.dim_intervencion i ON i.id_intervencion = nullif(trim(s.id_intervencion), '')::int
LEFT JOIN dwh.dim_personal_sanit ps1 ON ps1.ci_personal = nullif(trim(s.ci_personal_prim), '')::int
LEFT JOIN dwh.dim_personal_sanit ps2 ON ps2.ci_personal = nullif(trim(s.ci_personal_secun), '')::int
LEFT JOIN dwh.dim_tiempo t ON t.fecha_completa = left(nullif(trim(s.fecha_practica), ''), 10)::date
LEFT JOIN dwh.dim_riesgo r ON upper(trim(r.descripcion_riesgo)) = upper(trim(s.cod_riesgo))
LEFT JOIN dwh.dim_poliza pol ON pol.nro_poliza = nullif(trim(s.nro_poliza), '')::int
WHERE true
ON CONFLICT (id_interv_realizada) DO UPDATE SET
  sk_dim_medico=EXCLUDED.sk_dim_medico, sk_dim_paciente=EXCLUDED.sk_dim_paciente,
  sk_dim_intervencion=EXCLUDED.sk_dim_intervencion,
  sk_dim_personal_sanit_prim=EXCLUDED.sk_dim_personal_sanit_prim,
  sk_dim_personal_sanit_secun=EXCLUDED.sk_dim_personal_sanit_secun,
  sk_dim_fecha_practica=EXCLUDED.sk_dim_fecha_practica,
  sk_dim_riesgo=EXCLUDED.sk_dim_riesgo, sk_dim_poliza=EXCLUDED.sk_dim_poliza,
  gastos_equipos=EXCLUDED.gastos_equipos, costo=EXCLUDED.costo,
  honorario_equipo=EXCLUDED.honorario_equipo, duracion=EXCLUDED.duracion;

INSERT INTO dwh.fact_diagnostico (
  id_diag_realizado, sk_dim_medico, sk_dim_paciente, sk_dim_diagnostico,
  sk_dim_fecha_elaboracion, num_ingreso
)
SELECT
  coalesce(nullif(trim(s.id_diag_realizado), ''), nullif(trim(s.id_registro), ''))::int,
  coalesce(m.sk_dim_medico, -1), coalesce(p.sk_dim_paciente, -1),
  coalesce(d.sk_dim_diagnostico, -1), coalesce(t.sk_dim_tiempo, 19000101),
  coalesce(nullif(trim(s.num_ingreso), '')::int, 0)
FROM (
  SELECT DISTINCT ON (coalesce(nullif(trim(id_diag_realizado), ''), nullif(trim(id_registro), '')))
    * FROM staging.stg_diagnostico
  WHERE coalesce(nullif(trim(id_diag_realizado), ''), nullif(trim(id_registro), '')) IS NOT NULL
  ORDER BY coalesce(nullif(trim(id_diag_realizado), ''), nullif(trim(id_registro), '')),
    fecha_actualizacion DESC NULLS LAST, fecha_carga DESC NULLS LAST
) s
LEFT JOIN dwh.dim_medico m ON m.cedula = nullif(trim(s.cedula_medico), '')::int
LEFT JOIN dwh.dim_paciente p ON p.cedula = nullif(trim(s.cedula_paciente), '')::int
LEFT JOIN dwh.dim_diagnostico d ON d.id_diagnostico = nullif(trim(s.id_diagnostico), '')::int
LEFT JOIN dwh.dim_tiempo t ON t.fecha_completa = left(nullif(trim(s.fecha_elaboracion), ''), 10)::date
WHERE true
ON CONFLICT (id_diag_realizado) DO UPDATE SET
  sk_dim_medico=EXCLUDED.sk_dim_medico, sk_dim_paciente=EXCLUDED.sk_dim_paciente,
  sk_dim_diagnostico=EXCLUDED.sk_dim_diagnostico,
  sk_dim_fecha_elaboracion=EXCLUDED.sk_dim_fecha_elaboracion,
  num_ingreso=EXCLUDED.num_ingreso;

INSERT INTO dwh.fact_tratamiento (
  id_prescripcion, sk_dim_medicamento, sk_dim_tratamiento, sk_dim_fecha_inicio,
  sk_dim_fecha_fin, sk_dim_medico, sk_dim_paciente,
  sk_dim_fecha_elaboracion_pres, cant_dias, numero_ingreso
)
SELECT
  coalesce(nullif(trim(s.id_prescripcion), ''), nullif(trim(s.id_registro), ''))::int,
  CASE WHEN nullif(trim(s.id_medicina), '') IS NULL THEN 0 ELSE coalesce(med.sk_dim_medicamento, -1) END,
  coalesce(tr.sk_dim_tratamiento, -1), coalesce(ti.sk_dim_tiempo, 19000101),
  coalesce(tf.sk_dim_tiempo, 19000101), coalesce(m.sk_dim_medico, -1),
  coalesce(p.sk_dim_paciente, -1), coalesce(te.sk_dim_tiempo, 19000101),
  coalesce(nullif(trim(s.cant_dias), '')::int, 0),
  coalesce(nullif(trim(s.numero_ingreso), '')::int, 0)
FROM (
  SELECT DISTINCT ON (coalesce(nullif(trim(id_prescripcion), ''), nullif(trim(id_registro), '')))
    * FROM staging.stg_tratamiento
  WHERE coalesce(nullif(trim(id_prescripcion), ''), nullif(trim(id_registro), '')) IS NOT NULL
  ORDER BY coalesce(nullif(trim(id_prescripcion), ''), nullif(trim(id_registro), '')),
    fecha_actualizacion DESC NULLS LAST, fecha_carga DESC NULLS LAST
) s
LEFT JOIN dwh.dim_medicamento med ON med.id_medicina = nullif(trim(s.id_medicina), '')::int
LEFT JOIN dwh.dim_tratamiento tr ON tr.id_tratamiento = nullif(trim(s.id_tratamiento), '')::int
LEFT JOIN dwh.dim_tiempo ti ON ti.fecha_completa = left(nullif(trim(s.fecha_inicio), ''), 10)::date
LEFT JOIN dwh.dim_tiempo tf ON tf.fecha_completa = left(nullif(trim(s.fecha_fin), ''), 10)::date
LEFT JOIN dwh.dim_medico m ON m.cedula = nullif(trim(s.cedula_medico), '')::int
LEFT JOIN dwh.dim_paciente p ON p.cedula = nullif(trim(s.cedula_paciente), '')::int
LEFT JOIN dwh.dim_tiempo te ON te.fecha_completa = left(nullif(trim(s.fecha_elaboracion_pres), ''), 10)::date
WHERE true
ON CONFLICT (id_prescripcion) DO UPDATE SET
  sk_dim_medicamento=EXCLUDED.sk_dim_medicamento,
  sk_dim_tratamiento=EXCLUDED.sk_dim_tratamiento,
  sk_dim_fecha_inicio=EXCLUDED.sk_dim_fecha_inicio,
  sk_dim_fecha_fin=EXCLUDED.sk_dim_fecha_fin,
  sk_dim_medico=EXCLUDED.sk_dim_medico, sk_dim_paciente=EXCLUDED.sk_dim_paciente,
  sk_dim_fecha_elaboracion_pres=EXCLUDED.sk_dim_fecha_elaboracion_pres,
  cant_dias=EXCLUDED.cant_dias, numero_ingreso=EXCLUDED.numero_ingreso;

INSERT INTO dwh.fact_efecto_secundario (
  id_registro_efecto, sk_dim_medicamento, sk_dim_paciente,
  sk_dim_fecha_reporte, severidad, descripcion_efecto, cant_eventos
)
SELECT
  nullif(trim(s.id_registro_efecto), '')::int,
  coalesce(med.sk_dim_medicamento, -1), coalesce(p.sk_dim_paciente, -1),
  coalesce(t.sk_dim_tiempo, 19000101), nullif(upper(trim(s.severidad)), ''),
  nullif(trim(s.descripcion_efecto), ''), 1
FROM (
  SELECT DISTINCT ON (nullif(trim(id_registro_efecto), ''))
    * FROM staging.stg_efecto_secundario
  WHERE nullif(trim(id_registro_efecto), '') IS NOT NULL
  ORDER BY nullif(trim(id_registro_efecto), ''),
    fecha_actualizacion DESC NULLS LAST, fecha_carga DESC NULLS LAST
) s
LEFT JOIN dwh.dim_medicamento med ON med.id_medicina = nullif(trim(s.id_medicina), '')::int
LEFT JOIN dwh.dim_paciente p ON p.cedula = nullif(trim(s.cedula_paciente), '')::int
LEFT JOIN dwh.dim_tiempo t ON t.fecha_completa = left(nullif(trim(s.fecha_reporte), ''), 10)::date
WHERE true
ON CONFLICT (id_registro_efecto) DO UPDATE SET
  sk_dim_medicamento=EXCLUDED.sk_dim_medicamento,
  sk_dim_paciente=EXCLUDED.sk_dim_paciente,
  sk_dim_fecha_reporte=EXCLUDED.sk_dim_fecha_reporte,
  severidad=EXCLUDED.severidad,
  descripcion_efecto=EXCLUDED.descripcion_efecto,
  cant_eventos=EXCLUDED.cant_eventos;

INSERT INTO dwh.fact_epidemiologia (
  num_registroe, sk_dim_registro_epidemiologico, sk_dim_fecha_registro,
  estado, enfermedad, situacion_actual, cantidad_habi, cant_casos
)
SELECT
  nullif(trim(s.num_registroe), '')::int,
  coalesce(e.sk_dim_registro_epidemiologico, -1),
  coalesce(t.sk_dim_tiempo, 19000101),
  nullif(upper(trim(s.estado)), ''), nullif(upper(trim(s.enfermedad)), ''),
  nullif(upper(trim(s.situacion_actual)), ''),
  coalesce(nullif(trim(s.cantidad_habi), '')::int, 0),
  coalesce(nullif(trim(s.cant_casos), '')::int, 0)
FROM (
  SELECT DISTINCT ON (nullif(trim(num_registroe), ''))
    * FROM staging.stg_ext_registro_epidemiologico
  WHERE nullif(trim(num_registroe), '') IS NOT NULL
  ORDER BY nullif(trim(num_registroe), ''), fecha_carga DESC NULLS LAST
) s
LEFT JOIN dwh.dim_registro_epidemiologico e ON e.num_registroe = nullif(trim(s.num_registroe), '')::int
LEFT JOIN dwh.dim_tiempo t ON t.fecha_completa = left(nullif(trim(s.fecha_registro), ''), 10)::date
WHERE true
ON CONFLICT (num_registroe) DO UPDATE SET
  sk_dim_registro_epidemiologico=EXCLUDED.sk_dim_registro_epidemiologico,
  sk_dim_fecha_registro=EXCLUDED.sk_dim_fecha_registro,
  estado=EXCLUDED.estado, enfermedad=EXCLUDED.enfermedad,
  situacion_actual=EXCLUDED.situacion_actual,
  cantidad_habi=EXCLUDED.cantidad_habi, cant_casos=EXCLUDED.cant_casos;
