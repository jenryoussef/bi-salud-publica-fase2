-- =====================================================================
-- 06_verificacion_oltp.sql
-- Verifica los volumenes minimos del enunciado de la Fase 2 y la
-- consistencia de los datos de prueba. Todas las filas deben decir OK.
-- =====================================================================
SELECT elemento, minimo, obtenido,
       CASE WHEN obtenido >= minimo THEN 'OK' ELSE 'FALTA' END AS resultado
FROM (
    SELECT 'Pacientes'                          AS elemento,  30 AS minimo, (SELECT COUNT(*) FROM oltp.pac)                          AS obtenido
    UNION ALL SELECT 'Medicos',                                10,          (SELECT COUNT(*) FROM oltp.medico)
    UNION ALL SELECT 'Areas (una por especialidad)',           10,          (SELECT COUNT(*) FROM oltp.area)
    UNION ALL SELECT 'Personal sanitario',                     10,          (SELECT COUNT(*) FROM oltp.personal_sanitario)
    UNION ALL SELECT 'Diagnosticos realizados',               100,          (SELECT COUNT(*) FROM oltp.realiza)
    UNION ALL SELECT 'Prescripciones',                        100,          (SELECT COUNT(*) FROM oltp.prescribe)
    UNION ALL SELECT 'Intervenciones realizadas',              50,          (SELECT COUNT(*) FROM oltp.intervencion_realizada)
    UNION ALL SELECT 'Facturas (total)',                      200,          (SELECT COUNT(*) FROM oltp.factura)
    UNION ALL SELECT 'Facturas PAGADAS',                        1,          (SELECT COUNT(*) FROM oltp.factura WHERE estado_cobro = 'PAGADA')
    UNION ALL SELECT 'Facturas PENDIENTES',                     1,          (SELECT COUNT(*) FROM oltp.factura WHERE estado_cobro = 'PENDIENTE')
    UNION ALL SELECT 'Ocupaciones de cama',                    40,          (SELECT COUNT(*) FROM oltp.ocupa)
    UNION ALL SELECT 'Meses distintos con facturacion',        12,          (SELECT COUNT(DISTINCT date_trunc('month', f_emision)) FROM oltp.factura)
    UNION ALL SELECT 'Pacientes con historia medica (CSV)',    26,          (SELECT COUNT(DISTINCT ci_pac) FROM oltp.historia_medica)
    UNION ALL SELECT 'Pacientes con poliza (CSV)',             26,          (SELECT COUNT(DISTINCT ci_pac) FROM oltp.poliza)
    UNION ALL SELECT 'Registros epidemiologicos (TXT)',         7,          (SELECT COUNT(*) FROM oltp.registro_epidemiologico)
) t
ORDER BY 1;

-- Consistencia: cada fila debe dar 0
SELECT 'Facturas cuyo monto no cuadra con su detalle' AS control, COUNT(*) AS filas_con_problema
FROM oltp.factura f
JOIN (SELECT numero_factura, SUM(monto_facturado) AS s FROM oltp.detalle_factura GROUP BY 1) d USING (numero_factura)
WHERE f.monto_total <> d.s
UNION ALL
SELECT 'Servicios sin factura (diagnosticos)', COUNT(*) FROM oltp.realiza r
WHERE NOT EXISTS (SELECT 1 FROM oltp.detalle_factura d WHERE d.id_realiza = r.id_realiza)
UNION ALL
SELECT 'Servicios sin factura (prescripciones)', COUNT(*) FROM oltp.prescribe p
WHERE NOT EXISTS (SELECT 1 FROM oltp.detalle_factura d WHERE d.id_prescripcion = p.id_prescripcion)
UNION ALL
SELECT 'Servicios sin factura (intervenciones)', COUNT(*) FROM oltp.intervencion_realizada i
WHERE NOT EXISTS (SELECT 1 FROM oltp.detalle_factura d WHERE d.id_interv_realizada = i.id_interv_realizada)
UNION ALL
SELECT 'Medicos en mas de un area a la vez (RN-05)', COUNT(*) FROM oltp.trabaja a
JOIN oltp.trabaja b ON a.id_medico = b.id_medico
 AND (a.id_area, a.f_inicio) <> (b.id_area, b.f_inicio)
 AND daterange(a.f_inicio, COALESCE(a.f_fin, 'infinity'), '[]') && daterange(b.f_inicio, COALESCE(b.f_fin, 'infinity'), '[]')
UNION ALL
SELECT 'Camas fuera del area/piso que indica su codigo (RN-03)', COUNT(*) FROM oltp.cama c
JOIN oltp.area a ON a.id_area = c.id_area_hospital
WHERE c.id_number_cama / 100 <> a.piso;




SELECT 'Pacientes Base' AS elemento, COUNT(*) AS total FROM oltp.pac 
UNION ALL 
SELECT 'Médicos', COUNT(*) FROM oltp.medico 
UNION ALL 
SELECT 'Áreas Hospitalarias', COUNT(*) FROM oltp.area 
UNION ALL 
SELECT 'Personal Sanitario', COUNT(*) FROM oltp.personal_sanitario 
UNION ALL 
SELECT 'Diagnósticos Realizados', COUNT(*) FROM oltp.realiza 
UNION ALL 
SELECT 'Prescripciones', COUNT(*) FROM oltp.prescribe 
UNION ALL 
SELECT 'Intervenciones Realizadas', COUNT(*) FROM oltp.intervencion_realizada 
UNION ALL 
SELECT 'Facturas Totales', COUNT(*) FROM oltp.factura 
UNION ALL 
SELECT 'Ocupaciones de Cama', COUNT(*) FROM oltp.ocupa;