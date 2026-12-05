-- Segundo momento de la demostración: pago de una factura que estaba pendiente.
UPDATE oltp.factura
SET estado_cobro = 'PAGADA',
    f_pago = CURRENT_DATE,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE numero_factura = 1080 AND estado_cobro = 'PENDIENTE';

SELECT numero_factura, estado_cobro, f_pago, monto_total, fecha_actualizacion
FROM oltp.factura WHERE numero_factura = 1080;
