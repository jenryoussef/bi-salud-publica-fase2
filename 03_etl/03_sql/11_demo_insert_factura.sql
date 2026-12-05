-- Demostración incremental, ejecutar una sola vez tras la carga inicial.
-- La factura 1301 usa un diagnóstico nuevo del ingreso 96 para respetar la
-- restricción OLTP que impide facturar dos veces el mismo servicio clínico.
BEGIN;

INSERT INTO oltp.realiza (ci_medico, ci_pac, id_diagn, number_ingreso, f_elaboracion, fecha_actualizacion)
SELECT 11000007, 20364203, 21, 96, CURRENT_DATE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM oltp.factura WHERE numero_factura = 1301)
ON CONFLICT (ci_medico, ci_pac, id_diagn, number_ingreso, f_elaboracion) DO NOTHING;

INSERT INTO oltp.factura
    (numero_factura, number_ingreso, ci_pac, tipo_cliente, id_aseguradora,
     f_emision, f_pago, estado_cobro, monto_total, fecha_actualizacion)
SELECT 1301, 96, 20364203, 'ASEGURADORA', 7,
       CURRENT_DATE, NULL, 'PENDIENTE', 500.00, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM oltp.factura WHERE numero_factura = 1301);

INSERT INTO oltp.detalle_factura
    (numero_factura, nro_linea, tipo_servicio, id_realiza, monto_facturado,
     monto_egreso, fecha_actualizacion)
SELECT 1301, 1, 'DIAGNOSTICO', r.id_realiza, 500.00, 200.00, CURRENT_TIMESTAMP
FROM oltp.realiza r
WHERE r.ci_medico = 11000007 AND r.ci_pac = 20364203
  AND r.id_diagn = 21 AND r.number_ingreso = 96
  AND r.f_elaboracion = CURRENT_DATE
ORDER BY r.id_realiza DESC
LIMIT 1
ON CONFLICT DO NOTHING;

COMMIT;

SELECT numero_factura, estado_cobro, monto_total, fecha_actualizacion
FROM oltp.factura WHERE numero_factura = 1301;
