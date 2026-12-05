-- ============================================================================
-- SCRIPT: 01_ddl_staging.sql
-- estas son las ablas de aterrizaje (staging) para OLTP y 3 archivos externos
-- =================================================================================

-- Crea el esquema si no existe: permite ejecutar el script en una base limpia.
CREATE SCHEMA IF NOT EXISTS staging;

-- 1. Tablas espejo desde OLTP (sin restricciones FK para permitir limpieza en ETL)
DROP TABLE IF EXISTS staging.stg_paciente CASCADE;
CREATE TABLE staging.stg_paciente (
    cedula VARCHAR(30),
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    fecha_nacimiento VARCHAR(30),
    tipo_sangre VARCHAR(20),
    sexo_id VARCHAR(20),
    descripcion_sexo VARCHAR(20),
    edo_civil_id VARCHAR(20),
    descrip_edo_civil VARCHAR(50),
    nacionalidad VARCHAR(50),
    hipertenso VARCHAR(20),
    artritis VARCHAR(20),
    osteoporosis VARCHAR(20),
    diabetes VARCHAR(20),
    fecha_actualizacion TIMESTAMP,
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_medico CASCADE;
CREATE TABLE staging.stg_medico (
    cedula VARCHAR(30),
    cod_colegio_medicos VARCHAR(30),
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    fecha_nacimiento VARCHAR(30),
    fecha_contratacion VARCHAR(30),
    sexo_id VARCHAR(20),
    descripcion_sexo VARCHAR(20),
    edo_civil_id VARCHAR(20),
    descrip_edo_civil VARCHAR(50),
    anos_exper VARCHAR(20),
    id_area VARCHAR(20),
    piso VARCHAR(20),
    pasillo VARCHAR(20),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_personal_sanit CASCADE;
CREATE TABLE staging.stg_personal_sanit (
    ci_personal VARCHAR(30),
    nombre VARCHAR(100),
    apellido VARCHAR(100),
    funcion VARCHAR(100),
    area_id VARCHAR(20),
    sexo_id VARCHAR(20),
    descripcion_sexo VARCHAR(20),
    edo_civil_id VARCHAR(20),
    descrip_edo_civil VARCHAR(50),
    nacionalidad VARCHAR(50),
    piso VARCHAR(20),
    pasillo VARCHAR(20),
    id_especialidad VARCHAR(20),
    descripcion_especialidad VARCHAR(100),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_area CASCADE;
CREATE TABLE staging.stg_area (
    id_area VARCHAR(20),
    piso VARCHAR(20),
    pasillo VARCHAR(20),
    id_especialidad VARCHAR(20),
    descripcion_especialidad VARCHAR(100),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_catalogo_clinico CASCADE;
CREATE TABLE staging.stg_catalogo_clinico (
    origen VARCHAR(30), -- 'DIAGNOSTICO', 'INTERVENCION', 'TRATAMIENTO', 'RIESGO', 'TIPO_SERVICIO', 'ESTADO_FACTURA'
    codigo VARCHAR(30),
    descripcion VARCHAR(150),
    tipo VARCHAR(50),
    costo VARCHAR(30),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_medicamento_proveedor CASCADE;
CREATE TABLE staging.stg_medicamento_proveedor (
    id_medicina VARCHAR(30),
    nombre_medicina VARCHAR(100),
    presentacion VARCHAR(100),
    posologia VARCHAR(150),
    efectos_secundarios VARCHAR(150),
    id_proveedor VARCHAR(30),
    nombre_proveedor VARCHAR(100),
    rif VARCHAR(30),
    telefono VARCHAR(30),
    tipo_proveedor_id VARCHAR(20),
    descripcion_tipo_provee VARCHAR(100),
    edo_civil_id VARCHAR(20),
    descrip_edo_civil VARCHAR(50),
    ciudad_id VARCHAR(20),
    nombre_ciudad VARCHAR(100),
    direccion VARCHAR(150),
    id_estado VARCHAR(20),
    descrip_estado VARCHAR(100),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tablas transaccionales de hechos en Staging
DROP TABLE IF EXISTS staging.stg_facturacion CASCADE;
CREATE TABLE staging.stg_facturacion (
    id_factura VARCHAR(30),
    cedula_paciente VARCHAR(30),
    cod_tipo_servicio VARCHAR(30),
    fecha_facturacion VARCHAR(30),
    nro_poliza VARCHAR(30),
    cod_estado_factura VARCHAR(30),
    nro_historia VARCHAR(30),
    id_area VARCHAR(30),
    fecha_inicio VARCHAR(30),
    costo_bolivares VARCHAR(30),
    dias_cubiertos_seguro VARCHAR(20),
    cant_dias VARCHAR(20),
    numero_cama VARCHAR(20),
    fecha_actualizacion TIMESTAMP,
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_intervencion CASCADE;
CREATE TABLE staging.stg_intervencion (
    id_registro VARCHAR(30),
    cedula_medico VARCHAR(30),
    cedula_paciente VARCHAR(30),
    id_intervencion VARCHAR(30),
    ci_personal_prim VARCHAR(30),
    ci_personal_secun VARCHAR(30),
    fecha_practica VARCHAR(30),
    cod_riesgo VARCHAR(30),
    gastos_equipos VARCHAR(30),
    costo VARCHAR(30),
    honorario_equipo VARCHAR(30),
    duracion VARCHAR(30),
    fecha_actualizacion TIMESTAMP,
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_diagnostico CASCADE;
CREATE TABLE staging.stg_diagnostico (
    id_registro VARCHAR(30),
    cedula_medico VARCHAR(30),
    cedula_paciente VARCHAR(30),
    id_diagnostico VARCHAR(30),
    fecha_elaboracion VARCHAR(30),
    num_ingreso VARCHAR(30),
    fecha_actualizacion TIMESTAMP,
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_tratamiento CASCADE;
CREATE TABLE staging.stg_tratamiento (
    id_registro VARCHAR(30),
    id_medicina VARCHAR(30),
    id_tratamiento VARCHAR(30),
    fecha_inicio VARCHAR(30),
    fecha_fin VARCHAR(30),
    cedula_medico VARCHAR(30),
    cedula_paciente VARCHAR(30),
    fecha_elaboracion_pres VARCHAR(30),
    cant_dias VARCHAR(20),
    numero_ingreso VARCHAR(30),
    fecha_actualizacion TIMESTAMP,
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tablas de Staging para los 3 Archivos Externos (Excel / CSV)
DROP TABLE IF EXISTS staging.stg_ext_polizas CASCADE;
CREATE TABLE staging.stg_ext_polizas (
    nro_poliza VARCHAR(30),
    cedula_paciente VARCHAR(30),
    empresa VARCHAR(100),
    tipo_poliza VARCHAR(50),
    hospitalizacion VARCHAR(20),
    cirugia VARCHAR(20),
    maternidad VARCHAR(20),
    radiografias VARCHAR(20),
    examenes VARCHAR(20),
    ambulancia VARCHAR(20),
    cobertura VARCHAR(30),
    aprobada VARCHAR(20),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_ext_historias_medicas CASCADE;
CREATE TABLE staging.stg_ext_historias_medicas (
    nro_historia VARCHAR(30),
    cedula_paciente VARCHAR(30),
    fecha_historia VARCHAR(30),
    peso_actual VARCHAR(20),
    peso_ideal VARCHAR(20),
    tension VARCHAR(30),
    fumador VARCHAR(20),
    prob_respiratorio VARCHAR(20),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS staging.stg_ext_registro_epidemiologico CASCADE;
CREATE TABLE staging.stg_ext_registro_epidemiologico (
    num_registroe VARCHAR(30),
    cantidad_habi VARCHAR(30),
    enfermedad VARCHAR(100),
    cant_casos VARCHAR(30),
    situacion_actual VARCHAR(50),
    estado VARCHAR(50),
    fecha_registro VARCHAR(30),
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);