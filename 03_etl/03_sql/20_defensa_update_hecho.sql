-- PRUEBA DE DEFENSA 3: modificar un valor de la fuente de facturación.
-- Ejecutar en Supabase y luego correr job_02_carga_incremental.kjb.
-- La fecha_actualizacion fuerza la detección por marca de agua.

BEGIN;

UPDATE oltp.factura
SET estado_cobro = 'PAGADA',
    f_pago = CURRENT_DATE,
    monto_total = 4800.00,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE numero_factura = 1080;

COMMIT;

SELECT numero_factura, estado_cobro, f_pago, monto_total, fecha_actualizacion
FROM oltp.factura
WHERE numero_factura = 1080;

