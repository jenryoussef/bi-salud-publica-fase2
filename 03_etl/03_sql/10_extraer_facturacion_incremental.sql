WITH delta AS MATERIALIZED (
select
    f.numero_factura::text              as id_factura,
    f.numero_factura::text              as numero_factura,
    f.ci_pac::text                      as cedula_paciente,
    d.tipo_servicio                     as cod_tipo_servicio,
    f.f_emision::text                   as fecha_facturacion,
    pol.id_poliza::text                 as nro_poliza,
    f.estado_cobro                      as cod_estado_factura,
    h.id_historia::text                 as nro_historia,
    oc.id_area_hospital::text           as id_area,
    oc.f_inicio::text                   as fecha_inicio,
    d.monto_facturado::text             as costo_bolivares,
    oc.dias_cubiertos_seguro::text      as dias_cubiertos_seguro,
    oc.cantidad_dias::text              as cant_dias,
    oc.id_number_cama::text             as numero_cama,
    greatest(f.fecha_actualizacion, d.fecha_actualizacion) as fecha_actualizacion,
    f.tipo_cliente::text                as tipo_pagador,
    d.monto_egreso::text                as monto_egreso,
    (case when f.estado_cobro = 'PAGADA' then f.monto_total else 0 end)::text as monto_cobrado,
    (case when f.estado_cobro = 'PENDIENTE' then f.monto_total else 0 end)::text as monto_pendiente,
    (case when f.tipo_cliente = 'ASEGURADORA' and pol.id_aseguradora = f.id_aseguradora
          then least(d.monto_facturado, pol.cobertura) else 0 end)::text as monto_cubierto_seguro,
    f.f_pago::text                      as fecha_pago,
    (f.f_emision + 30)::text            as fecha_vencimiento
from oltp.factura f
join oltp.detalle_factura d
  on d.numero_factura = f.numero_factura
join oltp.ingreso i
  on i.number_ingreso = f.number_ingreso
 and i.ci_pac = f.ci_pac
left join lateral (
    select o.id_number_cama,
           o.f_inicio,
           o.cantidad_dias,
           o.dias_cubiertos_seguro,
           c.id_area_hospital
    from oltp.ocupa o
    join oltp.cama c
      on c.id_number_cama = o.id_number_cama
    where o.number_ingreso = f.number_ingreso
      and o.ci_pac = f.ci_pac
    order by o.f_inicio desc
    limit 1
) oc on true
left join lateral (
    select p.id_poliza, p.id_aseguradora, p.cobertura
    from oltp.poliza p
    where p.ci_pac = f.ci_pac
      and (f.tipo_cliente = 'PERSONA' or p.id_aseguradora = f.id_aseguradora)
    order by p.id_poliza
    limit 1
) pol on true
left join lateral (
    select hm.id_historia
    from oltp.historia_medica hm
    where hm.ci_pac = f.ci_pac
    order by hm.id_historia
    limit 1
) h on true

where greatest(f.fecha_actualizacion, d.fecha_actualizacion) > COALESCE(
    (SELECT ultima_carga FROM etl.marca_agua WHERE tabla_origen = 'oltp.factura'),
    '1900-01-01 00:00:00+00'::timestamptz
)
), removed AS (
    DELETE FROM staging.stg_facturacion old
    USING delta
    WHERE old.id_factura = delta.id_factura
    RETURNING old.id_factura
)
INSERT INTO staging.stg_facturacion (id_factura, numero_factura, cedula_paciente, cod_tipo_servicio, fecha_facturacion, nro_poliza, cod_estado_factura, nro_historia, id_area, fecha_inicio, costo_bolivares, dias_cubiertos_seguro, cant_dias, numero_cama, fecha_actualizacion, tipo_pagador, monto_egreso, monto_cobrado, monto_pendiente, monto_cubierto_seguro, fecha_pago, fecha_vencimiento)
SELECT delta.id_factura, delta.numero_factura, delta.cedula_paciente, delta.cod_tipo_servicio, delta.fecha_facturacion, delta.nro_poliza, delta.cod_estado_factura, delta.nro_historia, delta.id_area, delta.fecha_inicio, delta.costo_bolivares, delta.dias_cubiertos_seguro, delta.cant_dias, delta.numero_cama, delta.fecha_actualizacion, delta.tipo_pagador, delta.monto_egreso, delta.monto_cobrado, delta.monto_pendiente, delta.monto_cubierto_seguro, delta.fecha_pago, delta.fecha_vencimiento
FROM delta
WHERE delta.fecha_actualizacion > COALESCE(
    (SELECT ultima_carga FROM etl.marca_agua WHERE tabla_origen = 'oltp.factura'),
    '1900-01-01 00:00:00+00'::timestamptz
);

WITH delta AS MATERIALIZED (
    SELECT r.id_realiza::text AS id_registro, r.ci_medico::text AS cedula_medico,
           r.ci_pac::text AS cedula_paciente, r.id_diagn::text AS id_diagnostico,
           r.f_elaboracion::text AS fecha_elaboracion,
           r.number_ingreso::text AS num_ingreso,
           r.fecha_actualizacion, r.id_realiza::text AS id_diag_realizado
    FROM oltp.realiza r
    WHERE r.fecha_actualizacion > COALESCE(
        (SELECT ultima_carga FROM etl.marca_agua WHERE tabla_origen='oltp.realiza'),
        '1900-01-01 00:00:00+00'::timestamptz)
), removed AS (
    DELETE FROM staging.stg_diagnostico old USING delta
    WHERE old.id_registro = delta.id_registro RETURNING old.id_registro
)
INSERT INTO staging.stg_diagnostico
    (id_registro,cedula_medico,cedula_paciente,id_diagnostico,
     fecha_elaboracion,num_ingreso,fecha_actualizacion,id_diag_realizado)
SELECT id_registro,cedula_medico,cedula_paciente,id_diagnostico,
       fecha_elaboracion,num_ingreso,fecha_actualizacion,id_diag_realizado
FROM delta;
