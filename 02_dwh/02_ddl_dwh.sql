-- ============================================================================
-- SCRIPT: 02_ddl_dwh.sql
-- aqui esta el odelo imensional (Dimensiones y 4 tablas de hechos)
-- ============================================================================

-- Crea el esquema si no existe: permite ejecutar el script en una base limpia.
CREATE SCHEMA IF NOT EXISTS dwh;

-- -------------------------
-- 1. TABLAS DE DIMENSIONES
-- -------------------------

CREATE TABLE dwh.dim_tiempo (
    sk_dim_tiempo INTEGER PRIMARY KEY, 
    fecha_completa DATE NOT NULL UNIQUE,
    dia INTEGER NOT NULL,
    mes INTEGER NOT NULL,
    annio INTEGER NOT NULL
);

CREATE TABLE dwh.dim_poliza (
    sk_dim_poliza SERIAL PRIMARY KEY,
    nro_poliza INTEGER,
    empresa VARCHAR(100),
    tipo_poliza VARCHAR(50),
    hospitalizacion BOOLEAN,
    cirugia BOOLEAN,
    maternidad BOOLEAN,
    radiografias BOOLEAN,
    examenes BOOLEAN,
    ambulancia BOOLEAN,
    cobertura NUMERIC(12,2),
    aprobada BOOLEAN
);

CREATE TABLE dwh.dim_area (
    sk_dim_area SERIAL PRIMARY KEY,
    id_area INTEGER,
    piso INTEGER,
    pasillo INTEGER,
    id_especialidad INTEGER,
    descripcion_especialidad VARCHAR(100)
);

CREATE TABLE dwh.dim_tipo_servicio (
    sk_dim_tipo_servicio SERIAL PRIMARY KEY,
    cod_tipo_servicio INTEGER,
    descripcion_tipo_servicio VARCHAR(100)
);

CREATE TABLE dwh.dim_estado_factura (
    sk_dim_estado_factura SERIAL PRIMARY KEY,
    cod_estado_factura INTEGER,
    descripcion_estado_factura VARCHAR(50)
);

CREATE TABLE dwh.dim_historia_medica (
    sk_dim_historia_medica SERIAL PRIMARY KEY,
    nro_historia INTEGER,
    peso_actual NUMERIC(6,2),
    peso_ideal NUMERIC(6,2),
    tension VARCHAR(30),
    fumador BOOLEAN,
    prob_respiratorio BOOLEAN
);

CREATE TABLE dwh.dim_paciente (
    sk_dim_paciente SERIAL PRIMARY KEY,
    cedula INTEGER,
    nombre VARCHAR(60),
    apellido VARCHAR(60),
    fecha_nacimiento DATE,
    tipo_sangre VARCHAR(10),
    sexo_id INTEGER,
    descripcion_sexo VARCHAR(10),
    edo_civil_id INTEGER,
    descrip_edo_civil VARCHAR(50),
    nacionalidad VARCHAR(50),
    hipertenso BOOLEAN,
    artritis BOOLEAN,
    osteoporosis BOOLEAN,
    diabetes BOOLEAN
);

CREATE TABLE dwh.dim_personal_sanit (
    sk_dim_personal_sanit SERIAL PRIMARY KEY,
    ci_personal INTEGER,
    nombre VARCHAR(60),
    apellido VARCHAR(60),
    funcion VARCHAR(60),
    area_id INTEGER,
    sexo_id INTEGER,
    descripcion_sexo VARCHAR(10),
    edo_civil_id INTEGER,
    descrip_edo_civil VARCHAR(50),
    nacionalidad VARCHAR(50),
    piso INTEGER,
    pasillo INTEGER,
    id_especialidad INTEGER,
    descripcion_especialidad VARCHAR(100)
);

CREATE TABLE dwh.dim_riesgo (
    sk_dim_riesgo SERIAL PRIMARY KEY,
    cod_riesgo INTEGER,
    descripcion_riesgo VARCHAR(50)
);

CREATE TABLE dwh.dim_intervencion (
    sk_dim_intervencion SERIAL PRIMARY KEY,
    id_intervencion INTEGER,
    descripcion_intervencion VARCHAR(100),
    tipo_intervencion VARCHAR(20)
);

CREATE TABLE dwh.dim_medico (
    sk_dim_medico SERIAL PRIMARY KEY,
    cedula INTEGER,
    cod_colegio_medicos INTEGER,
    nombre VARCHAR(60),
    apellido VARCHAR(60),
    fecha_nacimiento DATE,
    fecha_contratacion DATE,
    sexo_id INTEGER,
    descripcion_sexo VARCHAR(10),
    edo_civil_id INTEGER,
    descrip_edo_civil VARCHAR(50),
    anos_exper INTEGER,
    id_area INTEGER,
    piso INTEGER,
    pasillo INTEGER
);

CREATE TABLE dwh.dim_diagnostico (
    sk_dim_diagnostico SERIAL PRIMARY KEY,
    id_diagnostico INTEGER,
    descripcion_diagnostico VARCHAR(100),
    tipo_diagnostico VARCHAR(20),
    costo NUMERIC(12,2)
);

CREATE TABLE dwh.dim_tratamiento (
    sk_dim_tratamiento SERIAL PRIMARY KEY,
    id_tratamiento INTEGER,
    descripcion_tratamiento VARCHAR(100),
    costo NUMERIC(12,2)
);

CREATE TABLE dwh.dim_proveedor (
    sk_dim_proveedor SERIAL PRIMARY KEY,
    id_proveedor INTEGER,
    nombre VARCHAR(100),
    rif VARCHAR(30),
    telefono VARCHAR(30),
    tipo_proveedor_id INTEGER,
    descripcion_tipo_provee VARCHAR(50),
    edo_civil_id INTEGER,
    descrip_edo_civil VARCHAR(50),
    ciudad_id INTEGER,
    nombre_ciudad VARCHAR(60),
    direccion VARCHAR(150),
    tipo_proveedor INTEGER,
    descrip_tipo VARCHAR(60),
    id_estado INTEGER,
    descrip_estado VARCHAR(60)
);

CREATE TABLE dwh.dim_medicamento (
    sk_dim_medicamento SERIAL PRIMARY KEY,
    sk_dim_proveedor INTEGER REFERENCES dwh.dim_proveedor(sk_dim_proveedor),
    id_medicina INTEGER,
    nombre_medicina VARCHAR(100),
    presentacion VARCHAR(60),
    posologia VARCHAR(100),
    efectos_secundarios VARCHAR(100),
    id_proveedor INTEGER
);

CREATE TABLE dwh.dim_registro_epidemiologico (
    sk_dim_registro_epidemiologico SERIAL PRIMARY KEY,
    num_registroe INTEGER,
    cantidad_habi INTEGER,
    enfermedad VARCHAR(60),
    cant_casos INTEGER,
    situacion_actual VARCHAR(30)
);

-- -------------------------
-- 2. TABLAS DE HECHOS (4 PROCESOS DE NEGOCIO)
-- -------------------------

CREATE TABLE dwh.fact_facturacion (
    sk_fact_facturacion SERIAL PRIMARY KEY,
    sk_dim_paciente INTEGER NOT NULL REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_tipo_servicio INTEGER NOT NULL REFERENCES dwh.dim_tipo_servicio(sk_dim_tipo_servicio),
    sk_dim_fecha_facturacion INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_poliza INTEGER NOT NULL REFERENCES dwh.dim_poliza(sk_dim_poliza),
    sk_dim_estado_factura INTEGER NOT NULL REFERENCES dwh.dim_estado_factura(sk_dim_estado_factura),
    sk_dim_fecha_historia_medica INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_historia_medica INTEGER NOT NULL REFERENCES dwh.dim_historia_medica(sk_dim_historia_medica),
    sk_dim_area INTEGER NOT NULL REFERENCES dwh.dim_area(sk_dim_area),
    sk_fecha_inicio INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    costo_bolivares NUMERIC(14,2),
    nro_poliza INTEGER, -- Dimensión degenerada (DD)
    dias_cubiertos_seguro INTEGER,
    cant_dias INTEGER,
    numero_cama INTEGER
);

CREATE TABLE dwh.fact_intervencion (
    sk_dim_medico INTEGER NOT NULL REFERENCES dwh.dim_medico(sk_dim_medico),
    sk_dim_paciente INTEGER NOT NULL REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_intervencion INTEGER NOT NULL REFERENCES dwh.dim_intervencion(sk_dim_intervencion),
    sk_dim_personal_sanit_prim INTEGER NOT NULL REFERENCES dwh.dim_personal_sanit(sk_dim_personal_sanit),
    sk_dim_personal_sanit_secun INTEGER NOT NULL REFERENCES dwh.dim_personal_sanit(sk_dim_personal_sanit),
    sk_dim_fecha_practica INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_riesgo INTEGER NOT NULL REFERENCES dwh.dim_riesgo(sk_dim_riesgo),
    gastos_equipos NUMERIC(14,2),
    costo NUMERIC(14,2),
    honorario_equipo NUMERIC(14,2),
    duracion NUMERIC(8,2),
    PRIMARY KEY (
        sk_dim_medico, sk_dim_paciente, sk_dim_intervencion,
        sk_dim_personal_sanit_prim, sk_dim_personal_sanit_secun,
        sk_dim_fecha_practica, sk_dim_riesgo
    )
);

CREATE TABLE dwh.fact_diagnostico (
    sk_dim_medico INTEGER NOT NULL REFERENCES dwh.dim_medico(sk_dim_medico),
    sk_dim_paciente INTEGER NOT NULL REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_diagnostico INTEGER NOT NULL REFERENCES dwh.dim_diagnostico(sk_dim_diagnostico),
    sk_dim_fecha_elaboracion INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    num_ingreso INTEGER NOT NULL,
    PRIMARY KEY (
        sk_dim_medico, sk_dim_paciente, sk_dim_diagnostico,
        sk_dim_fecha_elaboracion, num_ingreso
    )
);

CREATE TABLE dwh.fact_tratamiento (
    sk_dim_medicamento INTEGER NOT NULL REFERENCES dwh.dim_medicamento(sk_dim_medicamento),
    sk_dim_tratamiento INTEGER NOT NULL REFERENCES dwh.dim_tratamiento(sk_dim_tratamiento),
    sk_dim_fecha_inicio INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_fecha_fin INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    sk_dim_medico INTEGER NOT NULL REFERENCES dwh.dim_medico(sk_dim_medico),
    sk_dim_paciente INTEGER NOT NULL REFERENCES dwh.dim_paciente(sk_dim_paciente),
    sk_dim_fecha_elaboracion_pres INTEGER NOT NULL REFERENCES dwh.dim_tiempo(sk_dim_tiempo),
    cant_dias INTEGER,
    numero_ingreso INTEGER NOT NULL,
    PRIMARY KEY (
        sk_dim_medicamento, sk_dim_tratamiento, sk_dim_fecha_inicio,
        sk_dim_medico, sk_dim_paciente, sk_dim_fecha_elaboracion_pres, numero_ingreso
    )
);