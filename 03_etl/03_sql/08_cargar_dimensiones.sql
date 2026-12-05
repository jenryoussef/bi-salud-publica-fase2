INSERT INTO dwh.dim_paciente (cedula,nombre,apellido,fecha_nacimiento,tipo_sangre,sexo_id,descripcion_sexo,edo_civil_id,descrip_edo_civil,nacionalidad,hipertenso,artritis,osteoporosis,diabetes)
SELECT NULLIF(btrim(cedula),'')::integer, NULLIF(btrim(nombre),''), NULLIF(btrim(apellido),''), NULLIF(left(btrim(fecha_nacimiento),10),'')::date,
       NULLIF(btrim(tipo_sangre),''), NULLIF(btrim(sexo_id),'')::integer, NULLIF(btrim(descripcion_sexo),''), NULLIF(btrim(edo_civil_id),'')::integer,
       NULLIF(btrim(descrip_edo_civil),''), NULLIF(btrim(nacionalidad),''),
       CASE WHEN upper(btrim(hipertenso)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(hipertenso)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(artritis)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(artritis)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(osteoporosis)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(osteoporosis)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(diabetes)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(diabetes)) IN ('NO','FALSE','0') THEN false END
FROM (SELECT DISTINCT ON (btrim(cedula)) * FROM staging.stg_paciente WHERE btrim(coalesce(cedula,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(cedula), fecha_actualizacion DESC NULLS LAST, fecha_carga DESC NULLS LAST) s
ON CONFLICT (cedula) DO UPDATE SET
 (nombre,apellido,fecha_nacimiento,tipo_sangre,sexo_id,descripcion_sexo,edo_civil_id,descrip_edo_civil,nacionalidad,hipertenso,artritis,osteoporosis,diabetes) =
 (EXCLUDED.nombre,EXCLUDED.apellido,EXCLUDED.fecha_nacimiento,EXCLUDED.tipo_sangre,EXCLUDED.sexo_id,EXCLUDED.descripcion_sexo,EXCLUDED.edo_civil_id,EXCLUDED.descrip_edo_civil,EXCLUDED.nacionalidad,EXCLUDED.hipertenso,EXCLUDED.artritis,EXCLUDED.osteoporosis,EXCLUDED.diabetes);

INSERT INTO dwh.dim_area (id_area,piso,pasillo,id_especialidad,descripcion_especialidad)
SELECT NULLIF(btrim(id_area),'')::integer, NULLIF(btrim(piso),'')::integer, NULLIF(btrim(pasillo),'')::integer,
       NULLIF(btrim(id_especialidad),'')::integer, NULLIF(btrim(descripcion_especialidad),'')
FROM (SELECT DISTINCT ON (btrim(id_area)) * FROM staging.stg_area WHERE btrim(coalesce(id_area,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(id_area), fecha_carga DESC NULLS LAST) s
ON CONFLICT (id_area) DO UPDATE SET (piso,pasillo,id_especialidad,descripcion_especialidad) =
(EXCLUDED.piso,EXCLUDED.pasillo,EXCLUDED.id_especialidad,EXCLUDED.descripcion_especialidad);

INSERT INTO dwh.dim_medico (cedula,cod_colegio_medicos,nombre,apellido,fecha_nacimiento,fecha_contratacion,sexo_id,descripcion_sexo,edo_civil_id,descrip_edo_civil,anos_exper,id_area,piso,pasillo)
SELECT NULLIF(btrim(cedula),'')::integer, NULLIF(btrim(cod_colegio_medicos),'')::integer, NULLIF(btrim(nombre),''), NULLIF(btrim(apellido),''),
       NULLIF(left(btrim(fecha_nacimiento),10),'')::date, NULLIF(left(btrim(fecha_contratacion),10),'')::date,
       NULLIF(btrim(sexo_id),'')::integer, NULLIF(btrim(descripcion_sexo),''), NULLIF(btrim(edo_civil_id),'')::integer,
       NULLIF(btrim(descrip_edo_civil),''), NULLIF(btrim(anos_exper),'')::integer, NULLIF(btrim(id_area),'')::integer,
       NULLIF(btrim(piso),'')::integer, NULLIF(btrim(pasillo),'')::integer
FROM (SELECT DISTINCT ON (btrim(cedula)) * FROM staging.stg_medico WHERE btrim(coalesce(cedula,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(cedula), fecha_carga DESC NULLS LAST) s
ON CONFLICT (cedula) DO UPDATE SET
(cod_colegio_medicos,nombre,apellido,fecha_nacimiento,fecha_contratacion,sexo_id,descripcion_sexo,edo_civil_id,descrip_edo_civil,anos_exper,id_area,piso,pasillo) =
(EXCLUDED.cod_colegio_medicos,EXCLUDED.nombre,EXCLUDED.apellido,EXCLUDED.fecha_nacimiento,EXCLUDED.fecha_contratacion,EXCLUDED.sexo_id,EXCLUDED.descripcion_sexo,EXCLUDED.edo_civil_id,EXCLUDED.descrip_edo_civil,EXCLUDED.anos_exper,EXCLUDED.id_area,EXCLUDED.piso,EXCLUDED.pasillo);

INSERT INTO dwh.dim_personal_sanit (ci_personal,nombre,apellido,funcion,area_id,sexo_id,descripcion_sexo,edo_civil_id,descrip_edo_civil,nacionalidad,piso,pasillo,id_especialidad,descripcion_especialidad)
SELECT NULLIF(btrim(ci_personal),'')::integer, NULLIF(btrim(nombre),''), NULLIF(btrim(apellido),''), NULLIF(btrim(funcion),''),
       NULLIF(btrim(area_id),'')::integer, NULLIF(btrim(sexo_id),'')::integer, NULLIF(btrim(descripcion_sexo),''),
       NULLIF(btrim(edo_civil_id),'')::integer, NULLIF(btrim(descrip_edo_civil),''), NULLIF(btrim(nacionalidad),''),
       NULLIF(btrim(piso),'')::integer, NULLIF(btrim(pasillo),'')::integer, NULLIF(btrim(id_especialidad),'')::integer,
       NULLIF(btrim(descripcion_especialidad),'')
FROM (SELECT DISTINCT ON (btrim(ci_personal)) * FROM staging.stg_personal_sanit WHERE btrim(coalesce(ci_personal,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(ci_personal), fecha_carga DESC NULLS LAST) s
ON CONFLICT (ci_personal) DO UPDATE SET
(nombre,apellido,funcion,area_id,sexo_id,descripcion_sexo,edo_civil_id,descrip_edo_civil,nacionalidad,piso,pasillo,id_especialidad,descripcion_especialidad) =
(EXCLUDED.nombre,EXCLUDED.apellido,EXCLUDED.funcion,EXCLUDED.area_id,EXCLUDED.sexo_id,EXCLUDED.descripcion_sexo,EXCLUDED.edo_civil_id,EXCLUDED.descrip_edo_civil,EXCLUDED.nacionalidad,EXCLUDED.piso,EXCLUDED.pasillo,EXCLUDED.id_especialidad,EXCLUDED.descripcion_especialidad);

INSERT INTO dwh.dim_diagnostico (id_diagnostico,descripcion_diagnostico,tipo_diagnostico,costo)
SELECT codigo::integer, NULLIF(btrim(descripcion),''), NULLIF(btrim(tipo),''), NULLIF(replace(btrim(costo),',','.'),'')::numeric(12,2)
FROM (SELECT DISTINCT ON (btrim(codigo)) * FROM staging.stg_catalogo_clinico WHERE origen='DIAGNOSTICO' AND btrim(coalesce(codigo,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(codigo), fecha_carga DESC NULLS LAST) s
ON CONFLICT (id_diagnostico) DO UPDATE SET (descripcion_diagnostico,tipo_diagnostico,costo) = (EXCLUDED.descripcion_diagnostico,EXCLUDED.tipo_diagnostico,EXCLUDED.costo);

INSERT INTO dwh.dim_intervencion (id_intervencion,descripcion_intervencion,tipo_intervencion)
SELECT codigo::integer, NULLIF(btrim(descripcion),''), NULLIF(btrim(tipo),'')
FROM (SELECT DISTINCT ON (btrim(codigo)) * FROM staging.stg_catalogo_clinico WHERE origen='INTERVENCION' AND btrim(coalesce(codigo,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(codigo), fecha_carga DESC NULLS LAST) s
ON CONFLICT (id_intervencion) DO UPDATE SET (descripcion_intervencion,tipo_intervencion) = (EXCLUDED.descripcion_intervencion,EXCLUDED.tipo_intervencion);

INSERT INTO dwh.dim_tratamiento (id_tratamiento,descripcion_tratamiento,costo)
SELECT codigo::integer, NULLIF(btrim(descripcion),''), NULLIF(replace(btrim(costo),',','.'),'')::numeric(12,2)
FROM (SELECT DISTINCT ON (btrim(codigo)) * FROM staging.stg_catalogo_clinico WHERE origen='TRATAMIENTO' AND btrim(coalesce(codigo,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(codigo), fecha_carga DESC NULLS LAST) s
ON CONFLICT (id_tratamiento) DO UPDATE SET (descripcion_tratamiento,costo) = (EXCLUDED.descripcion_tratamiento,EXCLUDED.costo);

INSERT INTO dwh.dim_riesgo (cod_riesgo,descripcion_riesgo)
SELECT CASE upper(btrim(codigo)) WHEN 'BAJO' THEN 1 WHEN 'MEDIO' THEN 2 WHEN 'ALTO' THEN 3 END, upper(btrim(descripcion))
FROM (SELECT DISTINCT ON (upper(btrim(codigo))) * FROM staging.stg_catalogo_clinico WHERE origen='RIESGO' AND upper(btrim(codigo)) IN ('BAJO','MEDIO','ALTO') ORDER BY upper(btrim(codigo)), fecha_carga DESC NULLS LAST) s
ON CONFLICT (cod_riesgo) DO UPDATE SET descripcion_riesgo = EXCLUDED.descripcion_riesgo;

INSERT INTO dwh.dim_tipo_servicio (cod_tipo_servicio,descripcion_tipo_servicio)
SELECT CASE upper(btrim(codigo)) WHEN 'DIAGNOSTICO' THEN 1 WHEN 'TRATAMIENTO' THEN 2 WHEN 'INTERVENCION' THEN 3 END, upper(btrim(descripcion))
FROM (SELECT DISTINCT ON (upper(btrim(codigo))) * FROM staging.stg_catalogo_clinico WHERE origen='TIPO_SERVICIO' AND upper(btrim(codigo)) IN ('DIAGNOSTICO','TRATAMIENTO','INTERVENCION') ORDER BY upper(btrim(codigo)), fecha_carga DESC NULLS LAST) s
ON CONFLICT (cod_tipo_servicio) DO UPDATE SET descripcion_tipo_servicio = EXCLUDED.descripcion_tipo_servicio;

INSERT INTO dwh.dim_estado_factura (cod_estado_factura,descripcion_estado_factura)
SELECT CASE upper(btrim(codigo)) WHEN 'PAGADA' THEN 1 WHEN 'PENDIENTE' THEN 2 END, upper(btrim(descripcion))
FROM (SELECT DISTINCT ON (upper(btrim(codigo))) * FROM staging.stg_catalogo_clinico WHERE origen='ESTADO_FACTURA' AND upper(btrim(codigo)) IN ('PAGADA','PENDIENTE') ORDER BY upper(btrim(codigo)), fecha_carga DESC NULLS LAST) s
ON CONFLICT (cod_estado_factura) DO UPDATE SET descripcion_estado_factura = EXCLUDED.descripcion_estado_factura;

INSERT INTO dwh.dim_proveedor (id_proveedor,nombre,rif,telefono,tipo_proveedor_id,descripcion_tipo_provee,edo_civil_id,descrip_edo_civil,ciudad_id,nombre_ciudad,direccion,tipo_proveedor,descrip_tipo,id_estado,descrip_estado)
SELECT id_proveedor::integer, NULLIF(btrim(nombre_proveedor),''), NULLIF(btrim(rif),''), NULLIF(btrim(telefono),''),
       NULLIF(btrim(tipo_proveedor_id),'')::integer, NULLIF(btrim(descripcion_tipo_provee),''), NULLIF(btrim(edo_civil_id),'')::integer,
       NULLIF(btrim(descrip_edo_civil),''), NULLIF(btrim(ciudad_id),'')::integer, NULLIF(btrim(nombre_ciudad),''), NULLIF(btrim(direccion),''),
       NULLIF(btrim(tipo_proveedor_id),'')::integer, NULLIF(btrim(descripcion_tipo_provee),''), NULLIF(btrim(id_estado),'')::integer,
       NULLIF(btrim(descrip_estado),'')
FROM (SELECT DISTINCT ON (btrim(id_proveedor)) * FROM staging.stg_medicamento_proveedor WHERE btrim(coalesce(id_proveedor,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(id_proveedor), fecha_carga DESC NULLS LAST, id_medicina DESC) s
ON CONFLICT (id_proveedor) DO UPDATE SET
(nombre,rif,telefono,tipo_proveedor_id,descripcion_tipo_provee,edo_civil_id,descrip_edo_civil,ciudad_id,nombre_ciudad,direccion,tipo_proveedor,descrip_tipo,id_estado,descrip_estado) =
(EXCLUDED.nombre,EXCLUDED.rif,EXCLUDED.telefono,EXCLUDED.tipo_proveedor_id,EXCLUDED.descripcion_tipo_provee,EXCLUDED.edo_civil_id,EXCLUDED.descrip_edo_civil,EXCLUDED.ciudad_id,EXCLUDED.nombre_ciudad,EXCLUDED.direccion,EXCLUDED.tipo_proveedor,EXCLUDED.descrip_tipo,EXCLUDED.id_estado,EXCLUDED.descrip_estado);

-- Dos proveedores del OLTP no suministran medicamentos en esta muestra. La
-- tabla staging de medicamentos no los contiene; se incorporan sin inventar
-- medicamentos ni alterar el conteo esperado de 20 filas de staging.
INSERT INTO dwh.dim_proveedor (id_proveedor,nombre,rif,telefono,tipo_proveedor_id,descripcion_tipo_provee,edo_civil_id,descrip_edo_civil,ciudad_id,nombre_ciudad,direccion,tipo_proveedor,descrip_tipo,id_estado,descrip_estado)
SELECT p.id_provee, p.nombre, p.rif, p.telefono, p.id_tipo, tp.descripcion,
       NULL, NULL, p.id_ciudad, c.nombre, p.direccion, p.id_tipo,
       tp.descripcion, c.id_estado, e.nombre
FROM oltp.provee p
JOIN oltp.tipo_provee tp ON tp.id_tipo = p.id_tipo
JOIN oltp.ciudad c ON c.id_ciudad = p.id_ciudad
JOIN oltp.estado e ON e.id_estado = c.id_estado
WHERE NOT EXISTS (
    SELECT 1 FROM staging.stg_medicamento_proveedor s
    WHERE s.id_proveedor = p.id_provee::text
)
ON CONFLICT (id_proveedor) DO UPDATE SET
(nombre,rif,telefono,tipo_proveedor_id,descripcion_tipo_provee,edo_civil_id,descrip_edo_civil,ciudad_id,nombre_ciudad,direccion,tipo_proveedor,descrip_tipo,id_estado,descrip_estado) =
(EXCLUDED.nombre,EXCLUDED.rif,EXCLUDED.telefono,EXCLUDED.tipo_proveedor_id,EXCLUDED.descripcion_tipo_provee,EXCLUDED.edo_civil_id,EXCLUDED.descrip_edo_civil,EXCLUDED.ciudad_id,EXCLUDED.nombre_ciudad,EXCLUDED.direccion,EXCLUDED.tipo_proveedor,EXCLUDED.descrip_tipo,EXCLUDED.id_estado,EXCLUDED.descrip_estado);

INSERT INTO dwh.dim_medicamento (sk_dim_proveedor,id_medicina,nombre_medicina,presentacion,posologia,efectos_secundarios,id_proveedor)
SELECT coalesce(p.sk_dim_proveedor,-1), s.id_medicina::integer, NULLIF(btrim(s.nombre_medicina),''), NULLIF(btrim(s.presentacion),''),
       NULLIF(btrim(s.posologia),''), NULLIF(btrim(s.efectos_secundarios),''), NULLIF(btrim(s.id_proveedor),'')::integer
FROM (SELECT DISTINCT ON (btrim(id_medicina)) * FROM staging.stg_medicamento_proveedor WHERE btrim(coalesce(id_medicina,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(id_medicina), fecha_carga DESC NULLS LAST) s
LEFT JOIN dwh.dim_proveedor p ON p.id_proveedor = NULLIF(btrim(s.id_proveedor),'')::integer
ON CONFLICT (id_medicina) DO UPDATE SET (sk_dim_proveedor,nombre_medicina,presentacion,posologia,efectos_secundarios,id_proveedor) =
(EXCLUDED.sk_dim_proveedor,EXCLUDED.nombre_medicina,EXCLUDED.presentacion,EXCLUDED.posologia,EXCLUDED.efectos_secundarios,EXCLUDED.id_proveedor);

INSERT INTO dwh.dim_poliza (nro_poliza,cedula_paciente,sk_dim_paciente,empresa,tipo_poliza,hospitalizacion,cirugia,maternidad,radiografias,examenes,ambulancia,cobertura,aprobada)
SELECT s.nro_poliza::integer, NULLIF(btrim(s.cedula_paciente),'')::integer, coalesce(p.sk_dim_paciente,-1), NULLIF(btrim(s.empresa),''), NULLIF(btrim(s.tipo_poliza),''),
       CASE WHEN upper(btrim(s.hospitalizacion)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.hospitalizacion)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(s.cirugia)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.cirugia)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(s.maternidad)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.maternidad)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(s.radiografias)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.radiografias)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(s.examenes)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.examenes)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(s.ambulancia)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.ambulancia)) IN ('NO','FALSE','0') THEN false END,
       NULLIF(replace(replace(btrim(s.cobertura),'.',''),',','.'),'')::numeric(12,2),
       CASE WHEN upper(btrim(s.aprobada)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.aprobada)) IN ('NO','FALSE','0') THEN false END
FROM (SELECT DISTINCT ON (btrim(nro_poliza)) * FROM staging.stg_ext_polizas WHERE btrim(coalesce(nro_poliza,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(nro_poliza), fecha_carga DESC NULLS LAST) s
LEFT JOIN dwh.dim_paciente p ON p.cedula = NULLIF(btrim(s.cedula_paciente),'')::integer
ON CONFLICT (nro_poliza) DO UPDATE SET
(cedula_paciente,sk_dim_paciente,empresa,tipo_poliza,hospitalizacion,cirugia,maternidad,radiografias,examenes,ambulancia,cobertura,aprobada) =
(EXCLUDED.cedula_paciente,EXCLUDED.sk_dim_paciente,EXCLUDED.empresa,EXCLUDED.tipo_poliza,EXCLUDED.hospitalizacion,EXCLUDED.cirugia,EXCLUDED.maternidad,EXCLUDED.radiografias,EXCLUDED.examenes,EXCLUDED.ambulancia,EXCLUDED.cobertura,EXCLUDED.aprobada);

INSERT INTO dwh.dim_historia_medica (nro_historia,cedula_paciente,sk_dim_paciente,sk_dim_fecha_historia,peso_actual,peso_ideal,tension,fumador,prob_respiratorio,presion_sistolica,presion_diastolica,imc)
SELECT s.nro_historia::integer, NULLIF(btrim(s.cedula_paciente),'')::integer, coalesce(p.sk_dim_paciente,-1),
       coalesce(t.sk_dim_tiempo,19000101), NULLIF(replace(btrim(s.peso_actual),',','.'),'')::numeric(6,2),
       NULLIF(replace(btrim(s.peso_ideal),',','.'),'')::numeric(6,2), NULLIF(btrim(s.tension),''),
       CASE WHEN upper(btrim(s.fumador)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.fumador)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN upper(btrim(s.prob_respiratorio)) IN ('SI','SÍ','TRUE','1') THEN true WHEN upper(btrim(s.prob_respiratorio)) IN ('NO','FALSE','0') THEN false END,
       CASE WHEN btrim(s.tension) ~ '^[0-9]+/[0-9]+$' THEN split_part(btrim(s.tension),'/',1)::integer END,
       CASE WHEN btrim(s.tension) ~ '^[0-9]+/[0-9]+$' THEN split_part(btrim(s.tension),'/',2)::integer END,
       NULL::numeric(5,2)
FROM (SELECT DISTINCT ON (btrim(nro_historia)) * FROM staging.stg_ext_historias_medicas WHERE btrim(coalesce(nro_historia,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(nro_historia), fecha_carga DESC NULLS LAST) s
LEFT JOIN dwh.dim_paciente p ON p.cedula = NULLIF(btrim(s.cedula_paciente),'')::integer
LEFT JOIN dwh.dim_tiempo t ON t.fecha_completa = CASE
  WHEN btrim(s.fecha_historia) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN left(btrim(s.fecha_historia),10)::date
  WHEN btrim(s.fecha_historia) ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$' THEN to_date(btrim(s.fecha_historia),'DD/MM/YYYY') END
ON CONFLICT (nro_historia) DO UPDATE SET
(cedula_paciente,sk_dim_paciente,sk_dim_fecha_historia,peso_actual,peso_ideal,tension,fumador,prob_respiratorio,presion_sistolica,presion_diastolica,imc) =
(EXCLUDED.cedula_paciente,EXCLUDED.sk_dim_paciente,EXCLUDED.sk_dim_fecha_historia,EXCLUDED.peso_actual,EXCLUDED.peso_ideal,EXCLUDED.tension,EXCLUDED.fumador,EXCLUDED.prob_respiratorio,EXCLUDED.presion_sistolica,EXCLUDED.presion_diastolica,EXCLUDED.imc);

INSERT INTO dwh.dim_registro_epidemiologico (num_registroe,cantidad_habi,enfermedad,cant_casos,situacion_actual)
SELECT num_registroe::integer, NULLIF(replace(btrim(cantidad_habi),'.',''),'')::integer, NULLIF(btrim(enfermedad),''),
       NULLIF(replace(btrim(cant_casos),'.',''),'')::integer, NULLIF(btrim(situacion_actual),'')
FROM (SELECT DISTINCT ON (btrim(num_registroe)) * FROM staging.stg_ext_registro_epidemiologico WHERE btrim(coalesce(num_registroe,'')) ~ '^[1-9][0-9]*$' ORDER BY btrim(num_registroe), fecha_carga DESC NULLS LAST) s
ON CONFLICT (num_registroe) DO UPDATE SET (cantidad_habi,enfermedad,cant_casos,situacion_actual) =
(EXCLUDED.cantidad_habi,EXCLUDED.enfermedad,EXCLUDED.cant_casos,EXCLUDED.situacion_actual);
