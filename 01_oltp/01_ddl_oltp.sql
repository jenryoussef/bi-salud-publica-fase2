-- =====================================================================
-- Hospital SanaSalud - Fase 2
-- 01_ddl_oltp.sql : Modelo relacional transaccional (OLTP) extendido
-- Base: ESQUEMARELACIONAL.sql (23 tablas) + modificaciones M-01 a M-11
--       del informe de la Fase 1.
-- Resultado: 34 tablas en el esquema "oltp"
--            (22 originales conservadas/modificadas + 12 nuevas;
--             PRACTICA se reemplaza por INTERVENCION_REALIZADA,
--             INTERV_MEDICO e INTERV_PERSONAL).
-- Motor: PostgreSQL. Se puede ejecutar desde cero las veces que haga falta
--        (borra y recrea el esquema oltp).
-- =====================================================================

DROP SCHEMA IF EXISTS oltp CASCADE;
CREATE SCHEMA oltp;

-- ---------------------------------------------------------------------
-- 1. GEOGRAFIA, CATALOGOS Y PROVEEDORES (sin cambios, salvo M-01)
-- ---------------------------------------------------------------------
CREATE TABLE oltp.estado (
    id_estado        INTEGER      PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE oltp.ciudad (
    id_ciudad        INTEGER      PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL,
    id_estado        INTEGER      NOT NULL REFERENCES oltp.estado (id_estado)
);

-- M-01: DESC -> DESCRIPCION (DESC es palabra reservada de SQL)
CREATE TABLE oltp.tipo_provee (
    id_tipo          INTEGER      PRIMARY KEY,
    descripcion      VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE oltp.provee (
    id_provee        INTEGER      PRIMARY KEY,
    nombre           VARCHAR(150) NOT NULL,
    rif              VARCHAR(20)  UNIQUE,
    telefono         VARCHAR(30),
    fax              VARCHAR(30),
    id_tipo          INTEGER      NOT NULL REFERENCES oltp.tipo_provee (id_tipo),
    id_ciudad        INTEGER      NOT NULL REFERENCES oltp.ciudad (id_ciudad),
    direccion        VARCHAR(200)
);

CREATE TABLE oltp.especialidad (
    id_especialidad  INTEGER      PRIMARY KEY,
    descripcion      VARCHAR(100) NOT NULL UNIQUE          -- M-01
);

CREATE TABLE oltp.sx (
    id_sx            INTEGER      PRIMARY KEY,
    descripcion      VARCHAR(50)  NOT NULL UNIQUE          -- M-01
);

CREATE TABLE oltp.estado_civil (
    id_estado_civil  INTEGER      PRIMARY KEY,
    descripcion      VARCHAR(50)  NOT NULL UNIQUE          -- M-01
);

-- ---------------------------------------------------------------------
-- 2. PERSONAL: MEDICO, TIENE, AREA, TRABAJA, PERSONAL_SANITARIO
-- ---------------------------------------------------------------------
CREATE TABLE oltp.medico (
    ci_medico           BIGINT       PRIMARY KEY,
    cod_colegio_medico  INTEGER      NOT NULL UNIQUE,
    nombre              VARCHAR(100) NOT NULL,
    apellido            VARCHAR(100) NOT NULL,
    f_nacimiento        DATE,
    f_contratacion      DATE,
    id_sx               INTEGER      REFERENCES oltp.sx (id_sx),
    id_estado_civil     INTEGER      REFERENCES oltp.estado_civil (id_estado_civil),
    id_especialidad     INTEGER      NOT NULL REFERENCES oltp.especialidad (id_especialidad),
    id_ciudad           INTEGER      REFERENCES oltp.ciudad (id_ciudad),
    fecha_actualizacion TIMESTAMP    NOT NULL DEFAULT now()
);

-- RN-05: experiencia adicional del medico en otras especialidades
CREATE TABLE oltp.tiene (
    ci_medico        BIGINT   NOT NULL REFERENCES oltp.medico (ci_medico),
    id_especialidad  INTEGER  NOT NULL REFERENCES oltp.especialidad (id_especialidad),
    anos_experiencia INTEGER  CHECK (anos_experiencia >= 0),
    PRIMARY KEY (ci_medico, id_especialidad)
);

-- RN-02: cada area ocupa un piso completo (piso UNICO) y es de una sola
-- especialidad (id_especialidad UNICO: un area por especialidad).
-- "pasillo" = cantidad de pasillos habilitados en el piso (supuesto).
CREATE TABLE oltp.area (
    id_area              INTEGER  PRIMARY KEY,
    id_especialidad      INTEGER  NOT NULL UNIQUE REFERENCES oltp.especialidad (id_especialidad),
    ci_medico_encargado  BIGINT   NOT NULL REFERENCES oltp.medico (ci_medico),
    piso                 INTEGER  NOT NULL UNIQUE,
    pasillo              INTEGER
);

-- M-05: historial de area del medico. F -> F_INICIO, nuevo F_FIN,
-- y se define la clave primaria (la tabla original no tenia).
CREATE TABLE oltp.trabaja (
    id_medico            BIGINT   NOT NULL REFERENCES oltp.medico (ci_medico),
    id_area              INTEGER  NOT NULL REFERENCES oltp.area (id_area),
    f_inicio             DATE     NOT NULL,
    f_fin                DATE,
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    PRIMARY KEY (id_medico, id_area, f_inicio),
    CHECK (f_fin IS NULL OR f_fin >= f_inicio)
);

CREATE TABLE oltp.personal_sanitario (
    ci_personal      BIGINT       PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL,
    apellido         VARCHAR(100) NOT NULL,
    funcion          VARCHAR(100),
    id_area          INTEGER      NOT NULL REFERENCES oltp.area (id_area)
);

-- ---------------------------------------------------------------------
-- 3. CAMAS (RN-03): codigo de 4 digitos = 2 de piso + 2 de pasillo
--    (0304 = piso 3, pasillo 4). Como es numerico se guarda 304 (S-13).
-- ---------------------------------------------------------------------
CREATE TABLE oltp.cama (
    id_number_cama    INTEGER PRIMARY KEY,
    id_area_hospital  INTEGER NOT NULL REFERENCES oltp.area (id_area)
);

-- ---------------------------------------------------------------------
-- 4. DIAGNOSTICOS, TRATAMIENTOS, MEDICINAS E INTERVENCIONES (catalogos)
-- ---------------------------------------------------------------------
CREATE TABLE oltp.diagn (
    id_diagn     INTEGER       PRIMARY KEY,
    tipo         VARCHAR(50)   NOT NULL,
    nombre       VARCHAR(150)  NOT NULL UNIQUE,
    descripcion  VARCHAR(300),                               -- M-01
    costo        NUMERIC(14,2) NOT NULL CHECK (costo >= 0)   -- VES (S-01, S-06)
);

CREATE TABLE oltp.tratamiento (
    id_tratamiento  INTEGER       PRIMARY KEY,
    descripcion     VARCHAR(200)  NOT NULL UNIQUE,           -- M-01
    costo           NUMERIC(14,2) NOT NULL CHECK (costo >= 0)
);

CREATE TABLE oltp.medicina (
    id_medicina          INTEGER      PRIMARY KEY,
    nombre               VARCHAR(100) NOT NULL,
    presentacion         VARCHAR(100),
    posologia            VARCHAR(200),
    efectos_secundarios  VARCHAR(300),   -- texto informativo (efectos esperados)
    id_provee            INTEGER      NOT NULL REFERENCES oltp.provee (id_provee)
);

-- M-09: APLICA es catalogo (medicina-tratamiento). cant_dias es la
-- duracion estandar de referencia; f_inicio/f_fin no se usan como medidas.
CREATE TABLE oltp.aplica (
    id_medicina     INTEGER NOT NULL REFERENCES oltp.medicina (id_medicina),
    id_tratamiento  INTEGER NOT NULL REFERENCES oltp.tratamiento (id_tratamiento),
    cant_dias       INTEGER CHECK (cant_dias > 0),
    f_inicio        DATE,
    f_fin           DATE,
    PRIMARY KEY (id_medicina, id_tratamiento)
);

CREATE TABLE oltp.intervencion (
    id_intervencion  INTEGER      PRIMARY KEY,
    descripcion      VARCHAR(200) NOT NULL UNIQUE,           -- M-01
    tipo             VARCHAR(50)  NOT NULL
);

-- ---------------------------------------------------------------------
-- 5. PACIENTE (M-10: se agregan los atributos que no cambian en el tiempo)
-- ---------------------------------------------------------------------
CREATE TABLE oltp.pac (
    ci_pac               BIGINT       PRIMARY KEY,
    nombre               VARCHAR(100) NOT NULL,
    apellido             VARCHAR(100) NOT NULL,
    f_nacimiento         DATE,
    tipo_sangre          VARCHAR(3)   CHECK (tipo_sangre IN ('O+','O-','A+','A-','B+','B-','AB+','AB-')),
    nacionalidad         VARCHAR(50),
    id_estado_civil      INTEGER      REFERENCES oltp.estado_civil (id_estado_civil),
    id_sx                INTEGER      REFERENCES oltp.sx (id_sx),
    id_ciudad            INTEGER      REFERENCES oltp.ciudad (id_ciudad),
    hipertenso           VARCHAR(12)  NOT NULL DEFAULT 'DESCONOCIDO' CHECK (hipertenso   IN ('SI','NO','DESCONOCIDO')),
    artritis             VARCHAR(12)  NOT NULL DEFAULT 'DESCONOCIDO' CHECK (artritis     IN ('SI','NO','DESCONOCIDO')),
    osteoporosis         VARCHAR(12)  NOT NULL DEFAULT 'DESCONOCIDO' CHECK (osteoporosis IN ('SI','NO','DESCONOCIDO')),
    diabetes             VARCHAR(12)  NOT NULL DEFAULT 'DESCONOCIDO' CHECK (diabetes     IN ('SI','NO','DESCONOCIDO')),
    fecha_actualizacion  TIMESTAMP    NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 6. INGRESO (M-02, nueva) - RN-10
--    Unifica ocupacion de cama, diagnosticos, tratamientos e intervenciones.
--    UNIQUE (number_ingreso, ci_pac) permite que las demas tablas garanticen
--    que el paciente del servicio es el mismo paciente del ingreso.
-- ---------------------------------------------------------------------
CREATE TABLE oltp.ingreso (
    number_ingreso       INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    f_ingreso            DATE    NOT NULL,
    f_egreso             DATE,
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    CHECK (f_egreso IS NULL OR f_egreso >= f_ingreso),
    UNIQUE (number_ingreso, ci_pac)
);

-- ---------------------------------------------------------------------
-- 7. OCUPA (M-02, M-03): PK (number_ingreso, cama, f_inicio); se agrega f_fin
-- ---------------------------------------------------------------------
CREATE TABLE oltp.ocupa (
    number_ingreso         INTEGER       NOT NULL,
    ci_pac                 BIGINT        NOT NULL,
    id_number_cama         INTEGER       NOT NULL REFERENCES oltp.cama (id_number_cama),
    f_inicio               DATE          NOT NULL,
    f_fin                  DATE,
    cantidad_dias          INTEGER       NOT NULL CHECK (cantidad_dias > 0),
    dias_cubiertos_seguro  INTEGER       NOT NULL DEFAULT 0,
    costo_diario           NUMERIC(12,2) NOT NULL CHECK (costo_diario >= 0),
    status                 VARCHAR(20)   NOT NULL CHECK (status IN ('ACTIVA','FINALIZADA')),
    fecha_actualizacion    TIMESTAMP     NOT NULL DEFAULT now(),
    PRIMARY KEY (number_ingreso, id_number_cama, f_inicio),
    FOREIGN KEY (number_ingreso, ci_pac) REFERENCES oltp.ingreso (number_ingreso, ci_pac),
    CHECK (dias_cubiertos_seguro BETWEEN 0 AND cantidad_dias),
    CHECK (f_fin IS NULL OR f_fin >= f_inicio)
);

-- ---------------------------------------------------------------------
-- 8. DIAGNOSTICOS REALIZADOS (M-02, M-03): PK propia id_realiza;
--    la clave original se conserva como restriccion UNIQUE.
-- ---------------------------------------------------------------------
CREATE TABLE oltp.realiza (
    id_realiza           INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ci_medico            BIGINT  NOT NULL REFERENCES oltp.medico (ci_medico),
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    id_diagn             INTEGER NOT NULL REFERENCES oltp.diagn (id_diagn),
    number_ingreso       INTEGER NOT NULL,
    f_elaboracion        DATE    NOT NULL,
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    FOREIGN KEY (number_ingreso, ci_pac) REFERENCES oltp.ingreso (number_ingreso, ci_pac),
    UNIQUE (ci_medico, ci_pac, id_diagn, number_ingreso, f_elaboracion)
);

-- ---------------------------------------------------------------------
-- 9. PRESCRIPCIONES (M-02, M-03, M-09): PK propia id_prescripcion;
--    se agregan periodo (f_inicio, f_fin), cant_dias y dosis_diarias.
-- ---------------------------------------------------------------------
CREATE TABLE oltp.prescribe (
    id_prescripcion      INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ci_medico            BIGINT  NOT NULL REFERENCES oltp.medico (ci_medico),
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    id_tratamiento       INTEGER NOT NULL REFERENCES oltp.tratamiento (id_tratamiento),
    number_ingreso       INTEGER NOT NULL,
    f_elaboracion        DATE    NOT NULL,
    f_inicio             DATE    NOT NULL,
    f_fin                DATE    NOT NULL,
    cant_dias            INTEGER NOT NULL CHECK (cant_dias > 0),
    dosis_diarias        INTEGER NOT NULL CHECK (dosis_diarias > 0),
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    FOREIGN KEY (number_ingreso, ci_pac) REFERENCES oltp.ingreso (number_ingreso, ci_pac),
    CHECK (f_fin >= f_inicio),
    UNIQUE (ci_medico, ci_pac, id_tratamiento, number_ingreso, f_elaboracion)
);

-- ---------------------------------------------------------------------
-- 10. INTERVENCIONES (M-04): PRACTICA se reemplaza por tres tablas.
--     Las medidas se guardan UNA vez por evento (S-05).
-- ---------------------------------------------------------------------
CREATE TABLE oltp.intervencion_realizada (
    id_interv_realizada  INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    number_ingreso       INTEGER NOT NULL,
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    id_intervencion      INTEGER NOT NULL REFERENCES oltp.intervencion (id_intervencion),
    f                    DATE    NOT NULL,
    riesgo               VARCHAR(10)   NOT NULL CHECK (riesgo IN ('BAJO','MEDIO','ALTO')),
    duracion             INTEGER       NOT NULL CHECK (duracion > 0),            -- minutos (S-01)
    gasto_equipos        NUMERIC(14,2) NOT NULL CHECK (gasto_equipos >= 0),
    honorario_equipo     NUMERIC(14,2) NOT NULL CHECK (honorario_equipo >= 0),
    costo                NUMERIC(14,2) NOT NULL CHECK (costo >= 0),              -- cobrado al paciente
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    FOREIGN KEY (number_ingreso, ci_pac) REFERENCES oltp.ingreso (number_ingreso, ci_pac)
);

CREATE TABLE oltp.interv_medico (
    id_interv_realizada  INTEGER NOT NULL REFERENCES oltp.intervencion_realizada (id_interv_realizada),
    ci_medico            BIGINT  NOT NULL REFERENCES oltp.medico (ci_medico),
    PRIMARY KEY (id_interv_realizada, ci_medico)
);

CREATE TABLE oltp.interv_personal (
    id_interv_realizada  INTEGER NOT NULL REFERENCES oltp.intervencion_realizada (id_interv_realizada),
    ci_personal          BIGINT  NOT NULL REFERENCES oltp.personal_sanitario (ci_personal),
    PRIMARY KEY (id_interv_realizada, ci_personal)
);

-- ---------------------------------------------------------------------
-- 11. ASEGURADORAS Y POLIZAS (M-07) - se alimentan de POLIZAS_DE_SEGUROS.csv
-- ---------------------------------------------------------------------
CREATE TABLE oltp.aseguradora (
    id_aseguradora  INTEGER      PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE oltp.poliza (
    id_poliza            INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    id_aseguradora       INTEGER NOT NULL REFERENCES oltp.aseguradora (id_aseguradora),
    tipo_poliza          VARCHAR(10)  NOT NULL CHECK (tipo_poliza IN ('PRINCIPAL','SECUNDARIA')),
    titular              VARCHAR(2)   NOT NULL CHECK (titular IN ('SI','NO')),
    hospitalizacion      VARCHAR(15)  NOT NULL CHECK (hospitalizacion IN ('SI','NO','NO ESPECIFICADO')),
    cirugia              VARCHAR(15)  NOT NULL CHECK (cirugia         IN ('SI','NO','NO ESPECIFICADO')),
    maternidad           VARCHAR(15)  NOT NULL CHECK (maternidad      IN ('SI','NO','NO ESPECIFICADO')),
    radiografias         VARCHAR(15)  NOT NULL CHECK (radiografias    IN ('SI','NO','NO ESPECIFICADO')),
    examenes             VARCHAR(15)  NOT NULL CHECK (examenes        IN ('SI','NO','NO ESPECIFICADO')),
    ambulancia           VARCHAR(15)  NOT NULL CHECK (ambulancia      IN ('SI','NO','NO ESPECIFICADO')),
    cobertura            NUMERIC(14,2) NOT NULL CHECK (cobertura >= 0),   -- monto maximo asegurado (VES)
    aprobada             VARCHAR(2)   NOT NULL CHECK (aprobada IN ('SI','NO')),
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (ci_pac, id_aseguradora, tipo_poliza)
);

-- ---------------------------------------------------------------------
-- 12. FACTURACION (M-06) - RN-11, RN-12, RN-13
--     Una factura por servicio (S-07); sin pagos parciales.
-- ---------------------------------------------------------------------
CREATE TABLE oltp.factura (
    numero_factura       INTEGER PRIMARY KEY,
    number_ingreso       INTEGER NOT NULL,
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    tipo_cliente         VARCHAR(12) NOT NULL CHECK (tipo_cliente IN ('PERSONA','ASEGURADORA')),
    id_aseguradora       INTEGER REFERENCES oltp.aseguradora (id_aseguradora),
    f_emision            DATE    NOT NULL,
    f_pago               DATE,
    estado_cobro         VARCHAR(10) NOT NULL CHECK (estado_cobro IN ('PAGADA','PENDIENTE')),
    monto_total          NUMERIC(14,2) NOT NULL CHECK (monto_total >= 0),
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    FOREIGN KEY (number_ingreso, ci_pac) REFERENCES oltp.ingreso (number_ingreso, ci_pac),
    -- aseguradora obligatoria si el cliente es una aseguradora (y solo en ese caso)
    CHECK ((tipo_cliente = 'ASEGURADORA' AND id_aseguradora IS NOT NULL)
        OR (tipo_cliente = 'PERSONA'     AND id_aseguradora IS NULL)),
    -- PAGADA <=> tiene fecha de pago, y esta no puede ser anterior a la emision
    CHECK ((estado_cobro = 'PAGADA'    AND f_pago IS NOT NULL AND f_pago >= f_emision)
        OR (estado_cobro = 'PENDIENTE' AND f_pago IS NULL))
);

CREATE TABLE oltp.detalle_factura (
    numero_factura       INTEGER NOT NULL REFERENCES oltp.factura (numero_factura),
    nro_linea            INTEGER NOT NULL,
    tipo_servicio        VARCHAR(12) NOT NULL CHECK (tipo_servicio IN ('DIAGNOSTICO','TRATAMIENTO','INTERVENCION')),
    id_realiza           INTEGER REFERENCES oltp.realiza (id_realiza),
    id_prescripcion      INTEGER REFERENCES oltp.prescribe (id_prescripcion),
    id_interv_realizada  INTEGER REFERENCES oltp.intervencion_realizada (id_interv_realizada),
    monto_facturado      NUMERIC(14,2) NOT NULL CHECK (monto_facturado >= 0),
    monto_egreso         NUMERIC(14,2) CHECK (monto_egreso >= 0),   -- NULL si no se conoce (S-08)
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    PRIMARY KEY (numero_factura, nro_linea),
    -- exactamente UNA referencia de origen, coherente con el tipo de servicio
    CHECK ((tipo_servicio = 'DIAGNOSTICO'  AND id_realiza IS NOT NULL AND id_prescripcion IS NULL     AND id_interv_realizada IS NULL)
        OR (tipo_servicio = 'TRATAMIENTO'  AND id_realiza IS NULL     AND id_prescripcion IS NOT NULL AND id_interv_realizada IS NULL)
        OR (tipo_servicio = 'INTERVENCION' AND id_realiza IS NULL     AND id_prescripcion IS NULL     AND id_interv_realizada IS NOT NULL))
);
-- Cada servicio se factura una sola vez
CREATE UNIQUE INDEX uq_detfact_realiza  ON oltp.detalle_factura (id_realiza)          WHERE id_realiza IS NOT NULL;
CREATE UNIQUE INDEX uq_detfact_prescrip ON oltp.detalle_factura (id_prescripcion)     WHERE id_prescripcion IS NOT NULL;
CREATE UNIQUE INDEX uq_detfact_interv   ON oltp.detalle_factura (id_interv_realizada) WHERE id_interv_realizada IS NOT NULL;

-- ---------------------------------------------------------------------
-- 13. EFECTOS SECUNDARIOS (M-08) - RN-08
-- ---------------------------------------------------------------------
CREATE TABLE oltp.registro_efecto_secundario (
    id_registro          INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    id_prescripcion      INTEGER      NOT NULL REFERENCES oltp.prescribe (id_prescripcion),
    id_medicina          INTEGER      NOT NULL REFERENCES oltp.medicina (id_medicina),
    f_registro           DATE         NOT NULL,
    efecto               VARCHAR(100) NOT NULL,
    fecha_actualizacion  TIMESTAMP    NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 14. HISTORIAS MEDICAS (M-10) - se alimenta de HISTORIAS_MEDICAS.csv
--     f_registro puede ser NULL (el CSV trae registros sin fecha).
-- ---------------------------------------------------------------------
CREATE TABLE oltp.historia_medica (
    id_historia          INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ci_pac               BIGINT  NOT NULL REFERENCES oltp.pac (ci_pac),
    f_registro           DATE,
    edad                 INTEGER CHECK (edad BETWEEN 0 AND 120),
    peso_actual          NUMERIC(6,2) CHECK (peso_actual > 0),       -- kg
    peso_ideal           NUMERIC(6,2) CHECK (peso_ideal > 0),        -- kg
    tension_sistolica    INTEGER CHECK (tension_sistolica  BETWEEN 40 AND 300),   -- mmHg
    tension_diastolica   INTEGER CHECK (tension_diastolica BETWEEN 20 AND 200),   -- mmHg
    fumador              VARCHAR(12) NOT NULL CHECK (fumador            IN ('SI','NO','DESCONOCIDO')),
    prob_respiratorios   VARCHAR(12) NOT NULL CHECK (prob_respiratorios IN ('SI','NO','DESCONOCIDO')),
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 15. EPIDEMIOLOGIA (M-11) - se alimenta de EPIDEMIOLOGIA.txt
-- ---------------------------------------------------------------------
CREATE TABLE oltp.enfermedad (
    id_enfermedad  INTEGER      PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL UNIQUE,
    id_diagn       INTEGER      REFERENCES oltp.diagn (id_diagn)   -- NULL si no hay equivalente
);

CREATE TABLE oltp.registro_epidemiologico (
    id_registro          INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    id_estado            INTEGER NOT NULL REFERENCES oltp.estado (id_estado),
    id_enfermedad        INTEGER NOT NULL REFERENCES oltp.enfermedad (id_enfermedad),
    f_corte              DATE    NOT NULL,       -- el TXT no trae fecha (S-12)
    cant_hab             INTEGER NOT NULL CHECK (cant_hab > 0),
    cant_casos           INTEGER NOT NULL CHECK (cant_casos >= 0),
    sit_actual           VARCHAR(12) NOT NULL CHECK (sit_actual IN ('ALARMA','EXITO','CONTROLADO')),
    fecha_actualizacion  TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (id_estado, id_enfermedad, f_corte)
);

-- ---------------------------------------------------------------------
-- 16. AUDITORIA PARA LA CARGA INCREMENTAL
--     fecha_actualizacion se actualiza sola en cada UPDATE. El ETL
--     incremental lee las filas con fecha_actualizacion > ultima carga.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION oltp.fn_set_fecha_actualizacion()
RETURNS trigger AS $$
BEGIN
    NEW.fecha_actualizacion := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_upd_medico      BEFORE UPDATE ON oltp.medico                       FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_trabaja     BEFORE UPDATE ON oltp.trabaja                      FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_pac         BEFORE UPDATE ON oltp.pac                          FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_ingreso     BEFORE UPDATE ON oltp.ingreso                      FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_ocupa       BEFORE UPDATE ON oltp.ocupa                        FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_realiza     BEFORE UPDATE ON oltp.realiza                      FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_prescribe   BEFORE UPDATE ON oltp.prescribe                    FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_interv      BEFORE UPDATE ON oltp.intervencion_realizada       FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_poliza      BEFORE UPDATE ON oltp.poliza                       FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_factura     BEFORE UPDATE ON oltp.factura                      FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_detfactura  BEFORE UPDATE ON oltp.detalle_factura              FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_efecto      BEFORE UPDATE ON oltp.registro_efecto_secundario   FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_historia    BEFORE UPDATE ON oltp.historia_medica              FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();
CREATE TRIGGER trg_upd_epi         BEFORE UPDATE ON oltp.registro_epidemiologico      FOR EACH ROW EXECUTE FUNCTION oltp.fn_set_fecha_actualizacion();

-- ---------------------------------------------------------------------
-- 17. INDICES (claves foraneas y columnas de busqueda del ETL)
-- ---------------------------------------------------------------------
CREATE INDEX ix_ciudad_estado      ON oltp.ciudad (id_estado);
CREATE INDEX ix_pac_ciudad         ON oltp.pac (id_ciudad);
CREATE INDEX ix_medico_especial    ON oltp.medico (id_especialidad);
CREATE INDEX ix_ingreso_pac        ON oltp.ingreso (ci_pac);
CREATE INDEX ix_ocupa_pac          ON oltp.ocupa (ci_pac);
CREATE INDEX ix_ocupa_cama         ON oltp.ocupa (id_number_cama);
CREATE INDEX ix_realiza_ingreso    ON oltp.realiza (number_ingreso);
CREATE INDEX ix_realiza_pac        ON oltp.realiza (ci_pac);
CREATE INDEX ix_realiza_fecha      ON oltp.realiza (f_elaboracion);
CREATE INDEX ix_prescribe_ingreso  ON oltp.prescribe (number_ingreso);
CREATE INDEX ix_prescribe_pac      ON oltp.prescribe (ci_pac);
CREATE INDEX ix_interv_ingreso     ON oltp.intervencion_realizada (number_ingreso);
CREATE INDEX ix_interv_pac         ON oltp.intervencion_realizada (ci_pac);
CREATE INDEX ix_interv_fecha       ON oltp.intervencion_realizada (f);
CREATE INDEX ix_factura_pac        ON oltp.factura (ci_pac);
CREATE INDEX ix_factura_emision    ON oltp.factura (f_emision);
CREATE INDEX ix_factura_estado     ON oltp.factura (estado_cobro);
CREATE INDEX ix_factura_asegur     ON oltp.factura (id_aseguradora);
CREATE INDEX ix_poliza_pac         ON oltp.poliza (ci_pac);
CREATE INDEX ix_efecto_prescrip    ON oltp.registro_efecto_secundario (id_prescripcion);
CREATE INDEX ix_historia_pac       ON oltp.historia_medica (ci_pac);
CREATE INDEX ix_epi_estado         ON oltp.registro_epidemiologico (id_estado);

-- Fin del script. Verifica: SELECT count(*) FROM information_schema.tables
--                           WHERE table_schema = 'oltp';   -- debe dar 34
